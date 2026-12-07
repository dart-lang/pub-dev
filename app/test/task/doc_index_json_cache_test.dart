// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:_pub_shared/data/package_api.dart' show UploadInfo;
import 'package:_pub_shared/data/task_api.dart' show UploadTaskResultResponse;
import 'package:_pub_shared/data/task_payload.dart';
import 'package:gcloud/storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:indexed_blob/indexed_blob.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/task/backend.dart';
import 'package:pub_dev/task/cloudcompute/fakecloudcompute.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';

import '../frontend/handlers/_utils.dart';
import '../shared/test_services.dart';

extension on FakeCloudInstance {
  Payload get payload =>
      Payload.fromJson(json.decode(arguments.first) as Map<String, dynamic>);
}

FakeCloudCompute get _cloud => taskWorkerCloudCompute as FakeCloudCompute;

void main() {
  testWithProfile(
    'caches >1 MiB doc/index.json in Redis without caching >1 MiB archives',
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'oxygen',
          versions: [GeneratedTestVersion(version: '1.0.0')],
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
    fn: () async {
      await taskBackend.backfillTrackingState();
      clockControl.elapse(minutes: 5);
      await taskBackend.runOneLoopCycle();
      final instance = (await _cloud.listInstances().toList()).single;
      _cloud.fakeStartInstance(instance.instanceName);
      final v = instance.payload.versions.single;

      final api = createPubApiClient(authToken: v.token);
      final uploadInfo = await api.taskUploadResult('oxygen', v.version);
      final blobId = uploadInfo.blobId;

      // Build deterministic incompressible JSON (~1.5 MiB raw -> >1.1 MiB gzipped)
      // so both `doc/index.json` and `doc/package.tar.gz` exceed the 1 MiB
      // general task-result cache cutoff while staying under the 8 MiB
      // `doc/index.json` cutoff.
      final rng = Random(42);
      final randomBytes = Uint8List.fromList(
        List<int>.generate(1150 * 1024, (_) => rng.nextInt(256)),
      );
      final largeJsonString = json.encode({
        'payload': base64.encode(randomBytes),
      });
      final largeJsonGz = Uint8List.fromList(
        gzip.encode(utf8.encode(largeJsonString)),
      );
      expect(largeJsonGz.length, greaterThan(1024 * 1024));

      final largeArchiveGz = Uint8List.fromList(gzip.encode(randomBytes));
      expect(largeArchiveGz.length, greaterThan(1024 * 1024));

      final output = await BlobIndexPair.build(blobId, (addFile) async {
        await addFile(
          'doc/index.html',
          Stream.value('<h1>oxygen</h1>').transform(utf8.fuse(gzip).encoder),
        );
        await addFile('doc/index.json', Stream.value(largeJsonGz));
        await addFile('doc/package.tar.gz', Stream.value(largeArchiveGz));
        await addFile(
          'log.txt',
          Stream.value('ok').transform(utf8.fuse(gzip).encoder),
        );
      });

      await _uploadTaskOutput(uploadInfo, output);
      await api.taskUploadFinished('oxygen', v.version);
      _cloud.fakeTerminateInstance(instance.instanceName);

      // 1. Requests populate Redis for `doc/index.json` (>1 MiB) but NOT for
      //    `doc/package.tar.gz` (>1 MiB).
      final gzJsonResponse = await issueGet(
        '/documentation/oxygen/1.0.0/index.json',
        headers: {'Accept-Encoding': 'gzip'},
      );
      expect(gzJsonResponse.statusCode, 200);
      expect(gzJsonResponse.headers['Content-Encoding'], 'gzip');
      final gzJsonBody = await gzJsonResponse.read().expand((c) => c).toList();
      expect(gzJsonBody, equals(largeJsonGz));

      final gzArchiveResponse = await issueGet(
        '/documentation/oxygen/1.0.0/package.tar.gz',
        headers: {'Accept-Encoding': 'gzip'},
      );
      expect(gzArchiveResponse.statusCode, 200);

      // 2. Delete the `.blob` from storage: `index.json` still serves 200 from
      //    Redis, whereas `package.tar.gz` misses Redis and returns 404.
      final taskBucket = storageService.bucket(
        activeConfiguration.taskResultBucketName!,
      );
      await taskBucket.delete(blobId);

      final cachedJsonResponse = await issueGet(
        '/documentation/oxygen/1.0.0/index.json',
        headers: {'Accept-Encoding': 'gzip'},
      );
      expect(cachedJsonResponse.statusCode, 200);
      expect(
        await cachedJsonResponse.read().expand((c) => c).toList(),
        equals(largeJsonGz),
      );

      final uncachedArchiveResponse = await issueGet(
        '/documentation/oxygen/1.0.0/package.tar.gz',
        headers: {'Accept-Encoding': 'gzip'},
      );
      expect(uncachedArchiveResponse.statusCode, 404);
    },
  );
}

Future<void> _uploadTaskOutput(
  UploadTaskResultResponse uploadInfo,
  BlobIndexPair output,
) async {
  final client = http.Client();
  try {
    await _upload(
      client,
      uploadInfo.blob,
      () => Stream.value(output.blob),
      output.blob.length,
      filename: uploadInfo.blobId,
    );
    await _upload(
      client,
      uploadInfo.index,
      () => Stream.value(output.index.asBytes()),
      output.index.asBytes().length,
      filename: 'blob.index',
      contentType: 'application/json',
    );
  } finally {
    client.close();
  }
}

Future<void> _upload(
  http.Client client,
  UploadInfo destination,
  Stream<List<int>> Function() content,
  int length, {
  required String filename,
  String contentType = 'application/octet-stream',
}) async {
  final req = http.MultipartRequest('POST', Uri.parse(destination.url))
    ..fields.addAll(destination.fields ?? {})
    ..followRedirects = false
    ..files.add(
      http.MultipartFile(
        'file',
        content(),
        length,
        filename: filename,
        contentType: MediaType.parse(contentType),
      ),
    );
  final res = await http.Response.fromStream(await client.send(req));
  if (res.statusCode < 200 || res.statusCode >= 300) {
    fail('Unexpected upload status ${res.statusCode}: ${res.body}');
  }
}
