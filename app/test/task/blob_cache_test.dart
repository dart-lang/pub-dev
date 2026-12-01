// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:_pub_shared/data/package_api.dart' show UploadInfo;
import 'package:_pub_shared/data/task_api.dart' show UploadTaskResultResponse;
import 'package:_pub_shared/data/task_payload.dart';
import 'package:clock/clock.dart';
import 'package:gcloud/storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:indexed_blob/indexed_blob.dart';
import 'package:pub_dev/database/database.dart';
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
  test(
    'HashIndexLruCache tracks byte size, recency order, TTL, and package eviction',
    () {
      var now = DateTime.utc(2026, 12, 1, 12);
      withClock(Clock(() => now), () {
        final idxA = BlobIndexReader.empty();
        final hashA = HashIndex(idxA.asBytes());
        final size = hashA.asBytes().length;

        // Capacity holds at most 2 entries of `size`.
        final lru = HashIndexLruCache(maxBytes: size * 2);
        lru.put('index:pkg_a/1.0.0', hashA, ttl: const Duration(minutes: 2));
        lru.put('subindex:blob_a/0', hashA);
        expect(lru.currentBytes, size * 2);
        expect(lru.keys, ['index:pkg_a/1.0.0', 'subindex:blob_a/0']);

        // Accessing `index:pkg_a/1.0.0` promotes it so `subindex:blob_a/0` is LRU.
        expect(lru.lookup('index:pkg_a/1.0.0'), same(hashA));
        expect(lru.keys, ['subindex:blob_a/0', 'index:pkg_a/1.0.0']);

        // Inserting a third entry evicts `subindex:blob_a/0`.
        lru.put('subindex:blob_a/1', hashA);
        expect(lru.currentBytes, size * 2);
        expect(lru.keys, ['index:pkg_a/1.0.0', 'subindex:blob_a/1']);
        expect(lru.lookup('subindex:blob_a/0'), isNull);

        // Overwriting an existing key keeps `currentBytes` exact.
        lru.put('subindex:blob_a/1', hashA);
        expect(lru.currentBytes, size * 2);

        // TTL expiry removes the expired entry and decrements `currentBytes`.
        now = now.add(const Duration(minutes: 2));
        expect(lru.lookup('index:pkg_a/1.0.0'), isNull);
        expect(lru.currentBytes, size);
        expect(lru.keys, ['subindex:blob_a/1']);

        // Package removal drops all `index:<pkg>/*` entries and leaves others intact.
        lru.put('index:pkg_a/1.0.0', hashA);
        lru.put('index:pkg_b/1.0.0', hashA);
        // `maxBytes` is `2 * size`, so `subindex:blob_a/1` was evicted.
        expect(lru.keys, ['index:pkg_a/1.0.0', 'index:pkg_b/1.0.0']);
        lru.removePackage('pkg_a');
        expect(lru.keys, ['index:pkg_b/1.0.0']);
        expect(lru.currentBytes, size);
      });
    },
  );

  testWithProfile(
    'caches blob subindices in Redis and per-isolate LRU without caching empty indices',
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
      final peerBackend = TaskBackend(primaryDatabase, taskBucket);

      await taskBackend.backfillTrackingState();

      // Before analysis finishes, `peerBackend` observes no docs (`HashIndex.empty()`
      // in Redis), which must not stick in `peerBackend`'s in-isolate cache once
      // `taskBackend` finishes the upload and purges Redis.
      expect(
        await peerBackend.dartdocFile('oxygen', '1.0.0', 'index.html'),
        isNull,
      );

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

      // `peerBackend` immediately sees the finished docs without waiting for
      // the in-isolate TTL because `HashIndex.empty()` was not cached locally.
      final peerIndexHtml = await peerBackend.dartdocFile(
        'oxygen',
        '1.0.0',
        'index.html',
      );
      expect(peerIndexHtml, isNotNull);

      // Find pages in distinct subindex blocks via `readSubindex` so we know
      // the exact subindex indices without magic upper bounds.
      final pageBySubindex = <int, List<String>>{};
      for (var i = 0; i < 400; i++) {
        int? touchedSubindex;
        final probe = BlobIndexReader.fromBytes(
          output.index.asBytes(),
          (start, end) async => output.blob.sublist(start, end),
          readSubindex: (subindex, start, end) async {
            touchedSubindex = subindex;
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
      final targetSubindex = subindices.first;
      final subindexedDocPath = pageBySubindex[targetSubindex]!.first;

      // First read warms both Redis (`taskResultIndex` + `taskResultSubindex` +
      // `gzippedTaskResult`) and `taskBackend`'s in-isolate `HashIndex` LRU.
      final expectedBytes = await taskBackend.dartdocFile(
        'oxygen',
        '1.0.0',
        subindexedDocPath,
      );
      expect(expectedBytes, isNotNull);

      // Delete the backing `.blob` and `blob.index` from GCS. A fresh
      // `TaskBackend` instance (cold in-isolate LRU) must still resolve the
      // main index, subindex, and cached content from Redis alone.
      final indexObjectName = '$runtimeVersion/oxygen/1.0.0/blob.index';
      await taskBucket.delete(blobId);
      await taskBucket.delete(indexObjectName);

      final coldIsolateBackend = TaskBackend(primaryDatabase, taskBucket);
      expect(
        await coldIsolateBackend.dartdocFile(
          'oxygen',
          '1.0.0',
          subindexedDocPath,
        ),
        equals(expectedBytes),
      );

      // Purge the exact Redis index and subindex entries: `coldIsolateBackend`
      // still serves from its in-isolate `HashIndex` LRU (with
      // `gzippedTaskResult` cached by `blobId`) until the 2-minute main-index
      // TTL expires.
      await cache.taskResultIndex('oxygen', '1.0.0').purge();
      await cache.taskResultSubindex(blobId, targetSubindex).purge();
      expect(
        await coldIsolateBackend.dartdocFile(
          'oxygen',
          '1.0.0',
          subindexedDocPath,
        ),
        equals(expectedBytes),
      );

      // After the 2-minute main-index TTL elapses, `coldIsolateBackend` re-reads
      // from Redis/GCS and observes the missing index.
      clockControl.elapse(minutes: 3);
      expect(
        await coldIsolateBackend.dartdocFile(
          'oxygen',
          '1.0.0',
          subindexedDocPath,
        ),
        isNull,
      );

      // Verify actual eviction in `TaskBackend`: size the cache so it holds
      // `mainIndex + 1 subindex`, read cold pages from `firstSub` then
      // `secondSub`, and verify `firstSub` is evicted while `mainIndex` and
      // `secondSub` remain with exact byte accounting.
      final firstSub = subindices[0];
      final secondSub = subindices[1];
      final firstSubColdPage = pageBySubindex[firstSub]![1];
      final secondSubColdPage = pageBySubindex[secondSub]![1];
      await taskBucket.writeBytes(blobId, output.blob);
      await taskBucket.writeBytes(indexObjectName, output.index.asBytes());
      await cache.taskResultIndex('oxygen', '1.0.0').purge();

      final mainIndexSize = output.index.asBytes().length;
      int? firstSubSize;
      int? secondSubSize;
      await BlobIndexReader.fromBytes(
        output.index.asBytes(),
        (s, e) async => output.blob.sublist(s, e),
        readSubindex: (sub, s, e) async {
          if (sub == firstSub) firstSubSize = e - s;
          if (sub == secondSub) secondSubSize = e - s;
          return HashIndex(output.blob.sublist(s, e));
        },
      ).listFiles().drain<void>();
      final maxForMainPlusOneSub =
          mainIndexSize + max<int>(firstSubSize!, secondSubSize!);

      final tinyCacheBackend = TaskBackend(
        primaryDatabase,
        taskBucket,
        hashIndexCacheMaxBytes: maxForMainPlusOneSub,
      );
      expect(
        await tinyCacheBackend.dartdocFile('oxygen', '1.0.0', firstSubColdPage),
        isNotNull,
      );
      expect(tinyCacheBackend.debugHashIndexCache.keys, [
        'index:oxygen/1.0.0',
        'subindex:$blobId/$firstSub',
      ]);
      expect(
        tinyCacheBackend.debugHashIndexCache.currentBytes,
        mainIndexSize + firstSubSize!,
      );

      // Reading `secondSubColdPage` promotes `index:oxygen/1.0.0` on lookup and
      // inserts `secondSub`, evicting `firstSub` (now least-recently used).
      expect(
        await tinyCacheBackend.dartdocFile(
          'oxygen',
          '1.0.0',
          secondSubColdPage,
        ),
        isNotNull,
      );
      expect(tinyCacheBackend.debugHashIndexCache.keys, [
        'index:oxygen/1.0.0',
        'subindex:$blobId/$secondSub',
      ]);
      expect(
        tinyCacheBackend.debugHashIndexCache.currentBytes,
        mainIndexSize + secondSubSize!,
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
