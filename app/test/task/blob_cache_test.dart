// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:_pub_shared/data/package_api.dart' show UploadInfo;
import 'package:_pub_shared/data/task_api.dart' show UploadTaskResultResponse;
import 'package:_pub_shared/data/task_payload.dart';
import 'package:gcloud/storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:indexed_blob/indexed_blob.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/redis_cache.dart';
import 'package:pub_dev/shared/versions.dart' show runtimeVersion;
import 'package:pub_dev/task/backend.dart';
import 'package:pub_dev/task/cloudcompute/fakecloudcompute.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';

import '../shared/test_services.dart';

extension on FakeCloudInstance {
  Payload get payload =>
      Payload.fromJson(json.decode(arguments.first) as Map<String, dynamic>);
}

FakeCloudCompute get _cloud => taskWorkerCloudCompute as FakeCloudCompute;

void main() {
  testWithProfile(
    'caches indexed_blob subindices in Redis across sibling file lookups',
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
      final taskBucket = storageService.bucket(
        activeConfiguration.taskResultBucketName!,
      );

      await taskBackend.backfillTrackingState();
      clockControl.elapse(minutes: 5);
      await taskBackend.runOneLoopCycle();
      final instance = (await _cloud.listInstances().toList()).single;
      _cloud.fakeStartInstance(instance.instanceName);
      final v = instance.payload.versions.single;

      final api = createPubApiClient(authToken: v.token);
      final uploadInfo = await api.taskUploadResult('oxygen', v.version);
      final blobId = uploadInfo.blobId;

      // Build an indexed blob with `indexSizeThresholdKiB: 1` so 400 entries
      // split across multiple subindex blocks.
      final output = await BlobIndexPair.build(blobId, (addFile) async {
        await addFile(
          'doc/index.html',
          Stream.value('<h1>oxygen</h1>').transform(utf8.fuse(gzip).encoder),
        );
        for (var i = 0; i < 400; i++) {
          await addFile(
            'doc/page_$i.html',
            Stream.value('<p>page $i</p>').transform(utf8.fuse(gzip).encoder),
          );
        }
        await addFile(
          'log.txt',
          Stream.value('ok').transform(utf8.fuse(gzip).encoder),
        );
      }, indexSizeThresholdKiB: 1);
      expect(output.index.hasSubindexes, isTrue);

      await _uploadTaskOutput(uploadInfo, output);
      await api.taskUploadFinished('oxygen', v.version);
      _cloud.fakeTerminateInstance(instance.instanceName);

      // Map pages to their subindex index and byte range `(start, end)`.
      final pageBySubindex = <int, List<String>>{};
      final subindexRanges = <int, (int start, int end)>{};
      for (var i = 0; i < 400; i++) {
        int? touchedSubindex;
        final probe = BlobIndexReader.fromBytes(
          output.index.asBytes(),
          (start, end) async => output.blob.sublist(start, end),
          readSubindex: (subindex, start, end) async {
            touchedSubindex = subindex;
            subindexRanges[subindex] = (start, end);
            return HashIndex(output.blob.sublist(start, end));
          },
        );
        await probe.lookup('doc/page_$i.html');
        if (touchedSubindex case final sub?) {
          (pageBySubindex[sub] ??= <String>[]).add('page_$i.html');
        }
      }
      expect(pageBySubindex.length, greaterThanOrEqualTo(2));
      final subindices = pageBySubindex.keys.toList()..sort();
      final warmSubindex = subindices[0];
      final coldSubindex = subindices[1];

      final firstWarmPage = pageBySubindex[warmSubindex]![0];
      final secondWarmPage = pageBySubindex[warmSubindex]![1];
      final thirdWarmPage = pageBySubindex[warmSubindex]![2];
      final coldSubPage = pageBySubindex[coldSubindex]![0];

      // Clear any subindex entries populated when `taskUploadFinished`
      // inspected `summary.json` and `doc/index.html`.
      for (final subindex in subindices) {
        await cache.taskResultSubindex(blobId, subindex).purge();
      }

      // Reading `firstWarmPage` populates `taskResultIndex` and
      // `taskResultSubindex(blobId, warmSubindex)` in Redis, while leaving
      // `coldSubindex` uncached.
      expect(
        await taskBackend.dartdocFile('oxygen', '1.0.0', firstWarmPage),
        isNotNull,
      );
      expect(
        await cache.taskResultSubindex(blobId, warmSubindex).get(),
        isNotNull,
      );
      expect(
        await cache.taskResultSubindex(blobId, coldSubindex).get(),
        isNull,
      );

      // Overwrite the subindex ranges inside the `.blob` object in storage with
      // valid 0-entry `HashIndex` headers while leaving file-entry bytes intact,
      // and delete `blob.index` from storage.
      final emptyHeaderBytes = (await BlobIndexPair.build(
        blobId,
        (_) async {},
      )).index.asBytes();
      final patchedBlob = Uint8List.fromList(output.blob);
      for (final (start, end) in subindexRanges.values) {
        patchedBlob.fillRange(start, end, 0);
        patchedBlob.setRange(
          start,
          start + emptyHeaderBytes.length,
          emptyHeaderBytes,
        );
      }
      await taskBucket.writeBytes(blobId, patchedBlob);
      await taskBucket.delete('$runtimeVersion/oxygen/1.0.0/blob.index');

      // `secondWarmPage` was never read before (not in `gzippedTaskResult`),
      // yet resolves its offset via the cached `warmSubindex` in Redis and
      // fetches its content from the intact file-entry prefix of `.blob`.
      final secondBytes = await taskBackend.dartdocFile(
        'oxygen',
        '1.0.0',
        secondWarmPage,
      );
      expect(secondBytes, isNotNull);
      expect(
        utf8.decode(gzip.decode(secondBytes!)),
        equals(
          '<p>page ${secondWarmPage.substring(5, secondWarmPage.length - 5)}</p>',
        ),
      );

      // `coldSubPage` misses Redis and reads the patched 0-entry subindex from
      // storage, returning `null`.
      expect(
        await taskBackend.dartdocFile('oxygen', '1.0.0', coldSubPage),
        isNull,
      );

      // Purging `warmSubindex` from Redis causes a subsequent cold sibling
      // lookup (`thirdWarmPage`) to fall back to storage as well.
      await cache.taskResultSubindex(blobId, warmSubindex).purge();
      expect(
        await taskBackend.dartdocFile('oxygen', '1.0.0', thirdWarmPage),
        isNull,
      );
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
