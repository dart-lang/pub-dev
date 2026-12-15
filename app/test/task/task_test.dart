// Copyright (c) 2022, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:_pub_shared/data/package_api.dart' show UploadInfo;
import 'package:_pub_shared/data/task_payload.dart';
import 'package:clock/clock.dart';
import 'package:gcloud/storage.dart' show Bucket;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:indexed_blob/indexed_blob.dart';
import 'package:pana/pana.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:pub_dev/shared/versions.dart' show runtimeVersion;
import 'package:pub_dev/task/backend.dart';
import 'package:pub_dev/task/cloudcompute/fakecloudcompute.dart';
import 'package:pub_dev/task/models.dart';
import 'package:pub_dev/tool/test_profile/importer.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart' hide AuthenticationException;

import '../shared/handlers_test_utils.dart';
import '../shared/test_services.dart';

extension on FakeCloudInstance {
  /// First argument is always a JSON blob with the [Payload].
  Payload get payload =>
      Payload.fromJson(json.decode(arguments.first) as Map<String, dynamic>);
}

/// Get hold of the [FakeCloudCompute]
FakeCloudCompute get cloud => taskWorkerCloudCompute as FakeCloudCompute;

void main() {
  testWithProfile(
    'tasks can scheduled and processed',
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'oxygen',
          versions: [
            GeneratedTestVersion(version: '1.0.0'),
            GeneratedTestVersion(version: '1.1.0'),
            GeneratedTestVersion(version: '1.2.0'),
            GeneratedTestVersion(version: '2.0.0-dev'),
          ],
        ),
        GeneratedTestPackage(name: 'neon'),
        GeneratedTestPackage(name: 'flutter_titanium'),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
    fn: () async {
      await taskBackend.backfillTrackingState();

      // Check that the log is missing.
      final log1 = await taskBackend.taskLog('oxygen', '1.2.0');
      expect(log1, 'no log - version is not tracked');

      // Check that the dartdoc is missing
      final dartdoc1 = await taskBackend.dartdocFile(
        'oxygen',
        '1.2.0',
        'index.html',
      );
      expect(dartdoc1, isNull);

      // 5 minutes after start of scheduling we expect there to be 3 instances
      clockControl.elapse(minutes: 5);
      await taskBackend.runOneLoopCycle();
      final instances = await cloud.listInstances().toList();
      expect(instances, hasLength(3));

      for (final instance in instances) {
        cloud.fakeStartInstance(instance.instanceName);
      }

      for (final instance in instances) {
        clockControl.elapse(minutes: 1);
        final payload = instance.payload;

        for (final v in payload.versions) {
          // Note: We might change this assertion if we decide to analyse more
          //       versions of a package.
          expect(
            payload.package != 'oxygen' || v.version != '1.0.0',
            isTrue,
            reason:
                'oxygen 1.0.0 should not be analyzed when 1.1.0 and 1.2.0 exists',
          );

          // Use token to get the upload information
          final api = createPubApiClient(authToken: v.token);
          final uploadInfo = await api.taskUploadResult(
            payload.package,
            v.version,
          );

          // Upload the minimum result, log file
          final c = http.Client();
          try {
            // Create a fake output
            final blobId = uploadInfo.blobId;
            final output = await BlobIndexPair.build(blobId, (addFile) async {
              await addFile(
                'doc/index.html',
                Stream.value(
                  '<h1>dartdoc for ${payload.package} version ${v.version}</h1>',
                ).transform(utf8.fuse(gzip).encoder),
              );
              await addFile(
                'log.txt',
                Stream.value(
                  'This is a pana log file',
                ).transform(utf8.fuse(gzip).encoder),
              );
            });

            // Upload dartdoc results
            await upload(
              c,
              uploadInfo.blob,
              () => Stream.value(output.blob),
              output.blob.length,
              filename: uploadInfo.blobId,
            );
            await upload(
              c,
              uploadInfo.index,
              () => Stream.value(output.index.asBytes()),
              output.index.asBytes().length,
              filename: 'blob.index',
              contentType: 'application/json',
            );
          } finally {
            c.close();
          }

          // Report the task as finished
          await api.taskUploadFinished(payload.package, v.version);
        }

        cloud.fakeTerminateInstance(instance.instanceName);
      }

      // Check that we can get the log file
      final log2 = await taskBackend.taskLog('oxygen', '1.2.0');
      expect(log2, contains('This is a pana log file'));

      // Check that we can get the generated dartdoc
      final dartdoc2 = await taskBackend.dartdocFile(
        'oxygen',
        '1.2.0',
        'index.html',
      );
      expect(dartdoc2, isNotNull);
      expect(
        utf8.decode(gzip.decode(dartdoc2!)),
        contains('dartdoc for oxygen version 1.2.0'),
      );

      // All instances should be terminated, api.taskUploadFinished terminate
      // when all versions for the instance is done. And fake instances take 1
      // minute to simulate termination.
      clockControl.elapse(minutes: 15);
      await taskBackend.runOneLoopCycle();
      expect(await cloud.listInstances().toList(), hasLength(0));
    },
  );

  testWithProfile(
    'failing instances will be retried',
    fn: () async {
      await taskBackend.backfillTrackingState();

      // We are going to let the task timeout, if this happens we should only
      // try to scheduled it until we hit the [taskRetryLimit].
      for (var i = 0; i < taskRetryLimit; i++) {
        await taskBackend.runOneScanPackagesUpdate(_isNotAborted);

        // Within 24 hours an instance should be created
        await clockControl.elapseUntil(
          () async {
            await taskBackend.runOneInstanceCreation(_isNotAborted);
            return cloud.listInstances().isNotEmpty;
          },
          timeout: Duration(days: 1),
          step: Duration(minutes: 15),
        );

        // If nothing happens, then it should be killed within 24 hours.
        // Actually, it'll happen much sooner, like ~2 hours, but we'll leave the
        // test some wiggle room.
        await clockControl.elapseUntil(
          () async {
            await taskBackend.runOneInstanceDeletion(_isNotAborted);
            return cloud.listInstances().isEmpty;
          },
          timeout: Duration(days: 1),
          step: Duration(minutes: 15),
        );
      }

      // Once we've exceeded the [taskRetryLimit], we shouldn't see any instances
      // created for the next day...
      assert(taskRetriggerInterval > Duration(days: 1));
      await expectLater(
        clockControl.elapseUntil(
          () async {
            await taskBackend.runOneLoopCycle();
            return cloud.listInstances().isNotEmpty;
          },
          timeout: Duration(days: 1),
          step: Duration(minutes: 10),
        ),
        throwsA(isA<TimeoutException>()),
      );

      // But the task should be retried after [taskRetriggerInterval], this is a
      // long time, but for sanity we do re-analyze everything occasionally.
      await clockControl.elapseUntil(
        () async {
          await taskBackend.runOneLoopCycle();
          return cloud.listInstances().isNotEmpty;
        },
        timeout: taskRetriggerInterval + Duration(days: 1),
        step: Duration(hours: 2),
      );
    },
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'neon',
          versions: [GeneratedTestVersion(version: '1.0.0')],
          publisher: 'example.com',
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
  );

  testWithProfile(
    'Limit to 5 latest major versions',
    fn: () async {
      await taskBackend.backfillTrackingState();
      await taskBackend.runOneLoopCycle();

      // We expect there to be one instance with less than 10 versions to be
      // analyzed, this even though there really is 20 versions.
      final instances = await cloud.listInstances().toList();
      expect(instances, hasLength(1));
      expect(
        instances.first.payload.versions.map((vt) => vt.version),
        containsAll(['6.0.0', '5.1.0', '4.0.0', '3.2.0', '2.0.0']),
      );
      expect(
        instances.first.payload.versions.map((vt) => vt.version).toList(),
        hasLength(5),
      );
    },
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'neon',
          versions: [
            GeneratedTestVersion(version: '6.0.0'),
            GeneratedTestVersion(version: '5.1.0'),
            GeneratedTestVersion(version: '5.0.0'),
            GeneratedTestVersion(version: '4.0.0'),
            GeneratedTestVersion(version: '3.2.0'),
            GeneratedTestVersion(version: '3.1.0'),
            GeneratedTestVersion(version: '3.0.0'),
            GeneratedTestVersion(version: '2.0.0'),
            GeneratedTestVersion(version: '1.0.0'),
          ],
          publisher: 'example.com',
          isDiscontinued: true,
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
  );

  testWithProfile(
    'continued scan finds new packages',
    fn: () async {
      await taskBackend.backfillTrackingState();
      await taskBackend.runOneLoopCycle();
      expect(await cloud.listInstances().toList(), hasLength(0));

      // Create a package
      await importProfile(
        profile: TestProfile(
          defaultUser: 'admin@pub.dev',
          generatedPackages: [
            GeneratedTestPackage(
              name: 'neon',
              versions: [GeneratedTestVersion(version: '1.0.0')],
              publisher: 'example.com',
            ),
          ],
        ),
      );

      await taskBackend.runOneLoopCycle();
      expect(await cloud.listInstances().toList(), hasLength(1));
    },
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
  );

  testWithProfile(
    'analyzed packages stay idle',
    fn: () async {
      await taskBackend.backfillTrackingState();
      await taskBackend.runOneLoopCycle();
      final instances = await cloud.listInstances().toList();
      // There is only one package, so we should only get one instance
      expect(instances, hasLength(1));

      final instance = instances.first;
      final payload = instance.payload;

      // There should only be one version
      expect(payload.versions, hasLength(1));

      final v = payload.versions.first;
      // Use token to get the upload information
      final api = createPubApiClient(authToken: v.token);
      final uploadInfo = await api.taskUploadResult(payload.package, v.version);

      // Upload the minimum result, log file
      final c = http.Client();
      try {
        // Create a fake output
        final blobId = uploadInfo.blobId;
        final output = await BlobIndexPair.build(blobId, (addFile) async {
          await addFile(
            'log.txt',
            Stream.value(
              'This is a pana log file',
            ).transform(utf8.fuse(gzip).encoder),
          );
        });

        // Upload dartdoc results
        await upload(
          c,
          uploadInfo.blob,
          () => Stream.value(output.blob),
          output.blob.length,
          filename: uploadInfo.blobId,
        );
        await upload(
          c,
          uploadInfo.index,
          () => Stream.value(output.index.asBytes()),
          output.index.asBytes().length,
          filename: 'blob.index',
          contentType: 'application/json',
        );
      } finally {
        c.close();
      }

      // Report the task as finished
      await api.taskUploadFinished(payload.package, v.version);

      // Leave time for the instance to be deleted (takes 1 min in fake cloud)
      clockControl.elapse(minutes: 5);
      await taskBackend.runOneLoopCycle();

      // We don't expect anything to be scheduled for the next 7 days.
      await clockControl.elapseUntil(
        () async {
          await taskBackend.runOneLoopCycle();
          return cloud.listInstances().isEmpty;
        },
        timeout: Duration(days: 7),
        step: Duration(minutes: 5),
      );
    },
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'neon',
          versions: [GeneratedTestVersion(version: '1.0.0')],
          publisher: 'example.com',
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
  );

  testWithProfile(
    'continued scan finds new versions',
    fn: () async {
      await taskBackend.backfillTrackingState();
      {
        await taskBackend.runOneLoopCycle();
        final instances = await cloud.listInstances().toList();
        // There is only one package, so we should only get one instance
        expect(instances, hasLength(1));

        final instance = instances.first;
        final payload = instance.payload;

        // There should only be one version
        expect(payload.versions, hasLength(1));

        final v = payload.versions.first;
        // Use token to get the upload information
        final api = createPubApiClient(authToken: v.token);
        final uploadInfo = await api.taskUploadResult(
          payload.package,
          v.version,
        );

        // Upload the minimum result, log file and empty pana-report
        final c = http.Client();
        try {
          // Create a fake output
          final blobId = uploadInfo.blobId;
          final output = await BlobIndexPair.build(blobId, (addFile) async {
            await addFile(
              'log.txt',
              Stream.value(
                'This is a pana log file',
              ).transform(utf8.fuse(gzip).encoder),
            );
          });

          // Upload dartdoc results
          await upload(
            c,
            uploadInfo.blob,
            () => Stream.value(output.blob),
            output.blob.length,
            filename: uploadInfo.blobId,
          );
          await upload(
            c,
            uploadInfo.index,
            () => Stream.value(output.index.asBytes()),
            output.index.asBytes().length,
            filename: 'blob.index',
            contentType: 'application/json',
          );
        } finally {
          c.close();
        }

        // Report the task as finished
        await api.taskUploadFinished(payload.package, v.version);
      }

      // Leave time for the instance to be deleted (takes 1 min in fake cloud)
      clockControl.elapse(minutes: 5);
      await taskBackend.runOneLoopCycle();

      // We don't expect anything to be scheduled for the next 3 days.
      await clockControl.elapseUntil(() async {
        await taskBackend.runOneLoopCycle();
        return cloud.listInstances().isEmpty;
      }, timeout: Duration(days: 3));

      // Create a new version of existing package, this should trigger analysis
      await importProfile(
        profile: TestProfile(
          defaultUser: 'admin@pub.dev',
          generatedPackages: [
            GeneratedTestPackage(
              name: 'neon',
              versions: [GeneratedTestVersion(version: '2.0.0')],
              publisher: 'example.com',
            ),
          ],
        ),
      );

      clockControl.elapse(minutes: 15);
      await taskBackend.runOneLoopCycle();

      {
        final instances = await cloud.listInstances().toList();
        // Arbitrary async delay in order to prevent flaky test timeouts.
        // TODO: remove once we find the root cause
        await Future.delayed(Duration.zero);

        // There is only one package, so we should only get one instance
        expect(instances, hasLength(1));

        final instance = instances.first;
        final payload = instance.payload;

        // There should only be one version
        expect(payload.versions, hasLength(1));
        //expect(payload.versions.map((v) => v.version), contains('2.0.0'));

        final v = payload.versions.first;
        expect(v.version, equals('2.0.0'));
      }
    },
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'neon',
          versions: [GeneratedTestVersion(version: '1.0.0')],
          publisher: 'example.com',
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
  );

  testWithProfile(
    'handleUploadFinished authorizes before reading bucket or writing dependencies',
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
      await taskBackend.runOneLoopCycle();

      final instances = await cloud.listInstances().toList();
      expect(instances, hasLength(1));
      final instance = instances.single;
      final versionPayload = instance.payload.versions.single;

      // Upload a valid result with a dependency using the real worker token.
      final api = createPubApiClient(authToken: versionPayload.token);
      final uploadInfo = await api.taskUploadResult('oxygen', '1.0.0');
      final client = http.Client();
      try {
        final output = await BlobIndexPair.build(uploadInfo.blobId, (
          addFile,
        ) async {
          await addFile(
            'summary.json',
            Stream.value(
              json.encode(
                Summary(
                  createdAt: clock.now().toUtc(),
                  runtimeInfo: PanaRuntimeInfo(
                    panaVersion: '0.0.0',
                    sdkVersion: '0.0.0',
                  ),
                  allDependencies: ['neon'],
                ),
              ),
            ).transform(utf8.fuse(gzip).encoder),
          );
        });
        await upload(
          client,
          uploadInfo.blob,
          () => Stream.value(output.blob),
          output.blob.length,
          filename: uploadInfo.blobId,
        );
        await upload(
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

      shelf.Request finishedRequest(String package, {String? token}) {
        return shelf.Request(
          'POST',
          Uri.parse('https://pub.dev/api/tasks/$package/1.0.0/finished'),
          headers: {if (token != null) 'authorization': 'Bearer $token'},
        );
      }

      // Missing, invalid, and unknown-package callbacks fail before touching
      // the storage bucket.
      final failingBucket = _FailingBucket();
      final guardedBackend = TaskBackend(primaryDatabase, failingBucket);
      await expectLater(
        guardedBackend.handleUploadFinished(
          finishedRequest('oxygen'),
          'oxygen',
          '1.0.0',
        ),
        throwsA(isA<AuthenticationException>()),
      );
      await expectLater(
        guardedBackend.handleUploadFinished(
          finishedRequest('oxygen', token: 'invalid-token'),
          'oxygen',
          '1.0.0',
        ),
        throwsA(isA<TaskAbortedException>()),
      );
      await expectLater(
        guardedBackend.handleUploadFinished(
          finishedRequest('nonexistent', token: 'invalid-token'),
          'nonexistent',
          '1.0.0',
        ),
        throwsA(isA<NotFoundException>()),
      );
      expect(failingBucket.calls, 0);

      // An invalid token through the API does not insert task dependencies.
      final badApi = createPubApiClient(authToken: 'invalid-token');
      await expectApiException(
        badApi.taskUploadFinished('oxygen', '1.0.0'),
        status: 400,
        code: 'TaskAborted',
      );
      expect(
        await primaryDatabase.withRetry((db) => db.taskDependencies.fetch()),
        isEmpty,
      );

      // The valid token completes the task and records the dependency.
      await api.taskUploadFinished('oxygen', '1.0.0');
      final dependencies = await primaryDatabase.withRetry(
        (db) => db.taskDependencies.fetch(),
      );
      expect(dependencies.map((d) => d.dependency).toList(), ['neon']);

      // Replaying the consumed token fails before touching the bucket.
      await expectLater(
        guardedBackend.handleUploadFinished(
          finishedRequest('oxygen', token: versionPayload.token),
          'oxygen',
          '1.0.0',
        ),
        throwsA(isA<TaskAbortedException>()),
      );
      expect(failingBucket.calls, 0);

      cloud.fakeTerminateInstance(instance.instanceName);
    },
  );

  testWithProfile(
    're-analyzes when dependency is updated',
    fn: () async {
      await taskBackend.backfillTrackingState();
      await taskBackend.runOneLoopCycle();
      // There should be 2 packages for analysis now
      expect(await cloud.listInstances().toList(), hasLength(2));

      // We finish both packages, by uploading a response.
      for (final instance in await cloud.listInstances().toList()) {
        final payload = instance.payload;

        // There should only be one version
        expect(payload.versions, hasLength(1));

        final v = payload.versions.first;
        // Use token to get the upload information
        final api = createPubApiClient(authToken: v.token);
        final uploadInfo = await api.taskUploadResult(
          payload.package,
          v.version,
        );

        // Upload the minimum result, log file and non-empty pana-report
        final c = http.Client();
        try {
          // Create a fake output
          final blobId = uploadInfo.blobId;
          final output = await BlobIndexPair.build(blobId, (addFile) async {
            await addFile(
              'log.txt',
              Stream.value(
                'This is a pana log file',
              ).transform(utf8.fuse(gzip).encoder),
            );
            await addFile(
              'summary.json',
              Stream.value(
                json.encode(
                  Summary(
                    createdAt: clock.now().toUtc(),
                    runtimeInfo: PanaRuntimeInfo(
                      panaVersion: '0.0.0',
                      sdkVersion: '0.0.0',
                    ),
                    allDependencies: [
                      // oxygen has a dependency on neon!
                      if (payload.package == 'oxygen') 'neon',
                    ],
                  ),
                ),
              ).transform(utf8.fuse(gzip).encoder),
            );
          });

          // Upload dartdoc results
          await upload(
            c,
            uploadInfo.blob,
            () => Stream.value(output.blob),
            output.blob.length,
            filename: uploadInfo.blobId,
          );
          await upload(
            c,
            uploadInfo.index,
            () => Stream.value(output.index.asBytes()),
            output.index.asBytes().length,
            filename: 'blob.index',
            contentType: 'application/json',
          );
        } finally {
          c.close();
        }

        // Report the task as finished
        await api.taskUploadFinished(payload.package, v.version);
        cloud.fakeTerminateInstance(instance.instanceName);
      }

      // Leave time for the instance to be deleted (takes 1 min in fake cloud)
      clockControl.elapse(minutes: 15);
      await taskBackend.runOneLoopCycle();

      // We don't expect anything to be scheduled now
      expect(await cloud.listInstances().toList(), isEmpty);

      // Create a new version of neon package, this should trigger analysis
      // of neon, but also of oxygen
      await importProfile(
        profile: TestProfile(
          defaultUser: 'admin@pub.dev',
          generatedPackages: [
            GeneratedTestPackage(
              name: 'neon',
              versions: [GeneratedTestVersion(version: '2.0.0')],
              publisher: 'example.com',
            ),
          ],
        ),
      );

      clockControl.elapse(minutes: 15);
      await taskBackend.runOneLoopCycle();

      // Expect that neon is scheduled within 15 minutes
      expect(
        await cloud.listInstances().map((i) => i.payload.package).toList(),
        contains('neon'),
      );

      // Since oxygen was recently scheduled, we expect that it won't have been
      // scheduled yet.
      clockControl.elapse(minutes: 15);
      await taskBackend.runOneLoopCycle();
      expect(
        await cloud.listInstances().map((i) => i.payload.package).toList(),
        isNot(contains('oxygen')),
      );

      // At some point oxygen must also be retriggered, by this can be offset by
      // the [taskDependencyRetriggerCoolOff] delay.
      await clockControl.elapseUntil(
        () async {
          await taskBackend.runOneLoopCycle();
          return cloud.listInstances().any(
            (i) => i.payload.package == 'oxygen',
          );
        },
        timeout: taskDependencyRetriggerCoolOff + Duration(minutes: 15),
        step: Duration(hours: 2),
      );
    },
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'neon',
          versions: [GeneratedTestVersion(version: '1.0.0')],
          publisher: 'example.com',
        ),
        GeneratedTestPackage(
          name: 'oxygen',
          versions: [GeneratedTestVersion(version: '1.0.0')],
          publisher: 'example.com',
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
  );

  testWithProfile(
    'new version during ongoing analysis',
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'neon',
          versions: [GeneratedTestVersion(version: '1.0.0')],
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
    fn: () async {
      await taskBackend.backfillTrackingState();
      await taskBackend.runOneLoopCycle();
      late VersionTokenPair v;
      {
        final instances = await cloud.listInstances().toList();
        // There is only one package, so we should only get one instance
        expect(instances, hasLength(1));

        final instance = instances.first;
        final payload = instance.payload;

        // There should only be one version
        expect(payload.versions, hasLength(1));
        v = payload.versions.first;

        // Create new versions, removing the token from the first version
        await importProfile(
          profile: TestProfile(
            defaultUser: 'admin@pub.dev',
            generatedPackages: [
              GeneratedTestPackage(
                name: 'neon',
                versions: [
                  GeneratedTestVersion(version: '1.1.0'),
                  GeneratedTestVersion(version: '1.2.0'),
                  GeneratedTestVersion(version: '2.0.0'),
                  GeneratedTestVersion(version: '3.0.0'),
                  GeneratedTestVersion(version: '4.0.0'),
                  GeneratedTestVersion(version: '5.0.0'),
                ],
              ),
            ],
          ),
        );

        clockControl.elapse(minutes: 15);
        await taskBackend.runOneLoopCycle();

        // verify token is now aborted
        final versionState = await primaryDatabase.withRetry(
          (schema) => schema.lookupVersionState('neon', v.version),
        );
        expect(versionState?.secretToken, isNull);
        final abortedTokens = await primaryDatabase.withRetry(
          (schema) => schema.listAbortedTokens('neon'),
        );
        expect(abortedTokens, isNotEmpty);
        expect(abortedTokens.where((x) => x.token == v.token), isNotEmpty);

        // Use token to get the upload information
        final api = createPubApiClient(authToken: v.token);
        await expectApiException(
          api.taskUploadResult(payload.package, v.version),
          status: 400,
          code: 'TaskAborted',
          message: 'neon/1.0.0 has been aborted.',
        );

        // Report the task as finished
        await expectApiException(
          api.taskUploadFinished(payload.package, v.version),
          status: 400,
          code: 'TaskAborted',
          message: 'neon/1.0.0 has been aborted.',
        );
      }
      // Leave time for the instance to be deleted (takes 1 min in fake cloud)
      clockControl.elapse(minutes: 5);
      await taskBackend.runOneLoopCycle();

      {
        clockControl.elapse(minutes: maxTaskExecutionTime.inMinutes + 1);
        // Create new version, removing the token from the aborted list
        await importProfile(
          profile: TestProfile(
            defaultUser: 'admin@pub.dev',
            generatedPackages: [
              GeneratedTestPackage(
                name: 'neon',
                versions: [GeneratedTestVersion(version: '6.0.0')],
              ),
            ],
          ),
        );
        final abortedTokens = await primaryDatabase.withRetry(
          (schema) => schema.listAbortedTokens('neon'),
        );
        expect(abortedTokens.where((x) => x.token == v.token), isEmpty);

        // Report the task as finished
        final api = createPubApiClient(authToken: v.token);
        await expectApiException(
          api.taskUploadFinished('neon', v.version),
          status: 400,
          code: 'TaskAborted',
          message: 'The provided token is invalid or expired.',
        );
      }
    },
  );

  testWithProfile(
    'update skips unchanged rows and deletes removed entries',
    testProfile: TestProfile(
      defaultUser: 'admin@pub.dev',
      generatedPackages: [
        GeneratedTestPackage(
          name: 'neon',
          versions: [
            GeneratedTestVersion(version: '1.0.0'),
            GeneratedTestVersion(version: '1.1.0'),
          ],
        ),
      ],
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
    ),
    fn: () async {
      await taskBackend.backfillTrackingState();

      final expires = clock.now().add(const Duration(hours: 1));
      final tokenA = AbortedTokenInfo(token: 'token-a', expires: expires);
      final tokenB = AbortedTokenInfo(token: 'token-b', expires: expires);

      final initial = await primaryDatabase.withRetry(
        (db) => db.lookupVersions('neon'),
      );
      expect(initial.keys, containsAll(['1.0.0', '1.1.0']));

      await primaryDatabase.transactWithRetry((db) async {
        await db.updateTaskAbortedTokens(
          'neon',
          abortedTokens: [tokenA, tokenB],
        );
      });

      // modify rows directly:
      await primaryDatabase.transactWithRetry((db) async {
        for (final v in ['1.0.0', '1.1.0']) {
          await db.taskVersions
              .byKey(runtimeVersion, 'neon', v)
              .update((_, set) => set(attempts: toExpr(7)))
              .execute();
        }
        await db.taskAbortedTokens
            .where(
              (t) =>
                  t.runtimeVersion.equalsValue(runtimeVersion) &
                  t.package.equalsValue('neon') &
                  t.workerToken.equalsValue('token-a'),
            )
            .update(
              (_, set) =>
                  set(expiresAt: toExpr(expires.add(const Duration(days: 1)))),
            )
            .execute();
      });

      await primaryDatabase.transactWithRetry((db) async {
        await db.updateTaskVersions(
          'neon',
          versions: {
            // unchanged compared to oldVersions -> must be skipped
            '1.0.0': initial['1.0.0']!,
            // changed compared to oldVersions -> must be written
            '1.1.0': PackageVersionStateInfo(
              scheduled: initialTimestamp,
              attempts: 3,
            ),
          },
          oldVersions: initial,
        );
        await db.updateTaskAbortedTokens(
          'neon',
          abortedTokens: [tokenA, tokenB],
          oldAbortedTokens: [tokenA, tokenB],
        );
      });

      final afterSkip = await primaryDatabase.withRetry(
        (db) async => (
          await db.lookupVersions('neon'),
          await db.listAbortedTokens('neon'),
        ),
      );
      expect(afterSkip.$1['1.0.0']!.attempts, 7); // skipped
      expect(afterSkip.$1['1.1.0']!.attempts, 3); // written
      // unchanged tokens are skipped, so the expiry is preserved
      final tokenAAfter = afterSkip.$2.singleWhere((t) => t.token == 'token-a');
      expect(tokenAAfter.expires.isAfter(expires), isTrue);
      expect(afterSkip.$2.map((t) => t.token).toSet(), {'token-a', 'token-b'});
      // tokens are listed with the latest expiring first
      expect(afterSkip.$2.map((t) => t.token), ['token-a', 'token-b']);

      // Remove a version and a token: both must be deleted.
      final current = afterSkip.$1;
      await primaryDatabase.transactWithRetry((db) async {
        await db.updateTaskVersions(
          'neon',
          versions: {'1.0.0': current['1.0.0']!},
          oldVersions: current,
        );
        await db.updateTaskAbortedTokens(
          'neon',
          abortedTokens: [tokenB],
          oldAbortedTokens: afterSkip.$2,
        );
      });

      final afterDelete = await primaryDatabase.withRetry(
        (db) async => (
          await db.lookupVersions('neon'),
          await db.listAbortedTokens('neon'),
        ),
      );
      expect(afterDelete.$1.keys, ['1.0.0']);
      expect(afterDelete.$2.map((t) => t.token), ['token-b']);
    },
  );

  group('derivePendingVersions', () {
    final t0 = DateTime.utc(2026, 1, 1, 12);

    PackageVersionStateInfo running(DateTime scheduled, {int attempts = 0}) =>
        PackageVersionStateInfo(
          scheduled: initialTimestamp,
          attempts: attempts,
        ).scheduleNew(
          scheduled: scheduled,
          zone: 'z',
          instanceName: 'i1',
          secretToken: 'token',
        );

    test('running version is not re-attempted on dependency change', () {
      final versions = {'1.0.0': running(t0)};
      final pending = derivePendingVersions(
        versions: versions,
        lastDependencyChanged: t0.add(Duration(minutes: 5)),
        at: t0.add(Duration(minutes: 10)),
      );
      // Re-selecting would bump attempts to 2 and replace the secret token
      // of the instance that is still working on it.
      expect(pending, isEmpty);
    });

    test('dependency change is picked up only after the cool-off', () {
      // Completed (attempts == 0): only the dependency clause can match.
      final versions = {'1.0.0': running(t0).complete(pana: true, docs: true)};
      final dep = t0.add(Duration(minutes: 5));
      expect(
        derivePendingVersions(
          versions: versions,
          lastDependencyChanged: dep,
          at: t0.add(taskDependencyRetriggerCoolOff),
        ),
        isEmpty,
      );
      expect(
        derivePendingVersions(
          versions: versions,
          lastDependencyChanged: dep,
          at: t0.add(taskDependencyRetriggerCoolOff).add(Duration(minutes: 1)),
        ),
        ['1.0.0'],
      );
      // No dependency change since scheduling.
      expect(
        derivePendingVersions(
          versions: versions,
          lastDependencyChanged: t0.subtract(Duration(minutes: 5)),
          at: t0.add(taskDependencyRetriggerCoolOff).add(Duration(minutes: 1)),
        ),
        isEmpty,
      );
    });

    test('versions are pending whenever pendingAt has passed', () {
      for (final attempts in [0, 1, 2, 3]) {
        for (final depMin in [-10, 5, 600]) {
          final versions = {
            '1.0.0': PackageVersionStateInfo(scheduled: t0, attempts: attempts),
          };
          final dep = t0.add(Duration(minutes: depMin));
          final pendingAt = derivePendingAt(
            versions: versions,
            lastDependencyChanged: dep,
          );
          final reason = 'attempts=$attempts depMin=$depMin';
          expect(
            derivePendingVersions(
              versions: versions,
              lastDependencyChanged: dep,
              at: pendingAt.add(Duration(seconds: 1)),
            ),
            isNotEmpty,
            reason: reason,
          );
          // Not pending before pendingAt.
          expect(
            derivePendingVersions(
              versions: versions,
              lastDependencyChanged: dep,
              at: pendingAt.subtract(Duration(seconds: 1)),
            ),
            isEmpty,
            reason: reason,
          );
        }
      }
    });
  });
}

extension<T> on Stream<T> {
  Future<bool> get isNotEmpty async {
    return !await this.isEmpty;
  }
}

Future<void> upload(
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

  if (400 <= res.statusCode && res.statusCode < 500) {
    fail('HTTP error, status = ${res.statusCode}, body: ${res.body}');
  }
  if (500 <= res.statusCode && res.statusCode < 600) {
    fail(
      'HTTP intermittent error, status = ${res.statusCode}, body: ${res.body}',
    );
  }
  if (200 <= res.statusCode && res.statusCode < 300) {
    return;
  }

  // Unhandled response code -> retry
  fail('Unhandled HTTP status = ${res.statusCode}, body: ${res.body}');
}

bool _isNotAborted() => false;

final class _FailingBucket implements Bucket {
  int calls = 0;

  @override
  Object? noSuchMethod(Invocation invocation) {
    calls++;
    throw StateError('Unexpected bucket access: ${invocation.memberName}');
  }
}
