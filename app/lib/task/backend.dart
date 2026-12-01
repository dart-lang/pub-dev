import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:_pub_shared/data/package_api.dart' as package_api;
import 'package:_pub_shared/data/task_api.dart' as api;
import 'package:_pub_shared/data/task_payload.dart';
import 'package:_pub_shared/worker/limits.dart';
import 'package:basics/basics.dart' show MapBasics;
import 'package:chunked_stream/chunked_stream.dart' show MaximumSizeExceeded;
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:convert/convert.dart';
import 'package:crypto/crypto.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:gcloud/storage.dart' show Bucket;
import 'package:googleapis/storage/v1.dart' show DetailedApiRequestError;
import 'package:indexed_blob/indexed_blob.dart'
    show BlobIndexReader, BlobSliceReader, HashIndex;
import 'package:logging/logging.dart' show Logger;
import 'package:meta/meta.dart';
import 'package:pana/models.dart' show Summary;
import 'package:pool/pool.dart' show Pool;
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/api_export/api_exporter.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/package/models.dart';
import 'package:pub_dev/package/upload_signer_service.dart';
import 'package:pub_dev/scorecard/backend.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:pub_dev/shared/redis_cache.dart';
import 'package:pub_dev/shared/storage.dart';
import 'package:pub_dev/shared/utils.dart'
    show canonicalizeVersion, isNewer, VersionIterableExt;
import 'package:pub_dev/shared/versions.dart'
    show
        runtimeVersion,
        gcBeforeRuntimeVersion,
        shouldGCVersion,
        acceptedRuntimeVersions;
import 'package:pub_dev/shared/versions.dart'
    as shared_versions
    show runtimeVersion;
import 'package:pub_dev/task/cloudcompute/cloudcompute.dart';
import 'package:pub_dev/task/global_lock.dart';
import 'package:pub_dev/task/handlers.dart';
import 'package:pub_dev/task/loops/delete_instances.dart';
import 'package:pub_dev/task/loops/scan_packages_updated.dart';
import 'package:pub_dev/task/models.dart'
    show
        AbortedTokenInfo,
        FinishedTaskVersion,
        FinishedTaskVersions,
        PackageStateInfo,
        PackageVersionStateInfo,
        PackageVersionStatus,
        TaskVersionRowExt,
        derivePendingAt,
        initialTimestamp,
        maxTaskExecutionTime;
import 'package:pub_dev/task/scheduler.dart';
import 'package:pub_semver/pub_semver.dart' show Version;
import 'package:shelf/shelf.dart' as shelf;
import 'package:typed_sql/typed_sql.dart' hide AuthenticationException;

final _log = Logger('pub.task.backend');

/// The maximum gzipped length of task results that we are putting in the cache.
/// Larger content will be still served, but not from the cache.
const _gzippedTaskResultCacheSizeThreshold = 1 * 1024 * 1024;

final gzippedUtf8JsonCodec = json.fuse(utf8).fuse(gzip);

/// Register a [CloudCompute] pool for task workers in the current
/// service scope.
///
/// This is mainly used to inject a fake [CloudCompute] for testing.
void registerTaskWorkerCloudCompute(CloudCompute workerPool) =>
    ss.register(#_taskWorkerCloudCompute, workerPool);

/// Get the active [CloudCompute] pool for task workers.
CloudCompute get taskWorkerCloudCompute =>
    ss.lookup(#_taskWorkerCloudCompute) as CloudCompute;

/// Sets the task backend service.
void registerTaskBackend(TaskBackend backend) =>
    ss.register(#_taskBackend, backend);

/// The active task backend service.
TaskBackend get taskBackend => ss.lookup(#_taskBackend) as TaskBackend;

/// Maximum total byte capacity of the per-isolate [HashIndex] LRU cache.
const _hashIndexIsolateCacheMaxBytes = 48 * 1024 * 1024;

/// In-isolate TTL for `(package, version)` main `blob.index` entries.
///
/// Subindex blocks are keyed by immutable `blobId`, whereas `(package, version)`
/// main indices can advance to a new `blobId` when another instance finishes
/// re-analyzing the version.
const _mainHashIndexIsolateCacheTtl = Duration(minutes: 2);

class TaskBackend {
  final PrimaryDatabase _database;
  final Bucket _bucket;
  final HashIndexLruCache _hashIndexCache;

  /// If [stop] has been called to stop background processes.
  ///
  /// `null` when not started yet, or we have been fully stopped.
  Completer<void>? _aborted;

  /// If background processes created by [start] have stopped.
  ///
  /// This won't be resolved if [start] has not been called!
  /// `null` when not started yet.
  Completer<void>? _stopped;

  ScanPackagesUpdatedState _scanPackagesUpdatedState =
      ScanPackagesUpdatedState.init();
  DeleteInstancesState _deleteInstancesState = DeleteInstancesState.init();
  CreateInstancesState _createInstanesState = CreateInstancesState.init();

  TaskBackend(
    this._database,
    this._bucket, {
    @visibleForTesting
    int hashIndexCacheMaxBytes = _hashIndexIsolateCacheMaxBytes,
  }) : _hashIndexCache = HashIndexLruCache(maxBytes: hashIndexCacheMaxBytes);

  /// Exposes the per-isolate [HashIndex] LRU cache for tests.
  @visibleForTesting
  HashIndexLruCache get debugHashIndexCache => _hashIndexCache;

  /// Start continuous background processes for scheduling of tasks.
  ///
  /// Calling [start] without first calling [stop] is an error.
  Future<void> start() async {
    if (_aborted != null) {
      throw StateError('TaskBackend.start() has already been called!');
    }
    // Note: During testing we call [start] and [stop] in a [FakeAsync.run],
    //       this only works because the completers are created here.
    //       If we create the completers in the constructor which gets called
    //       outside [FakeAsync.run], then this won't work.
    //       In the future we hopefully support running the entire service using
    //       FakeAsync, but this point we rely on completers being created when
    //       [start] is called -- and not in the [TaskBackend] constructor.
    final aborted = _aborted = Completer();
    final stopped = _stopped = Completer();

    final scanLoop = _createLoop(
      name: 'scan-packages',
      aborted: aborted,
      fn: runOneScanPackagesUpdate,
    );
    final deleteLoop = _createLoop(
      name: 'delete-instances',
      aborted: aborted,
      fn: runOneInstanceDeletion,
    );
    final createLoop = _createLoop(
      name: 'create-instances',
      aborted: aborted,
      fn: runOneInstanceCreation,
    );

    scheduleMicrotask(() async {
      // Wait for background process to finish
      await Future.wait([scanLoop, deleteLoop, createLoop]);

      // Report background processes as stopped
      stopped.complete();
    });
  }

  Future<void> _createLoop({
    required String name,
    required Completer aborted,
    required Future<Duration> Function(bool Function() isAbortedFn) fn,
  }) {
    return Future.microtask(() async {
      try {
        // A lock for this task loop makes sure we only have one
        // process at the time that tries to update the state.
        final lock = GlobalLock.create(
          '$runtimeVersion/task/$name-loop',
          expiration: Duration(minutes: 25),
        );

        while (!aborted.isCompleted) {
          try {
            await lock.withClaim((claim) async {
              bool isAbortedFn() => !claim.valid || aborted.isCompleted;
              while (!isAbortedFn()) {
                final delay = await fn(isAbortedFn);

                if (isAbortedFn()) {
                  return;
                }
                // Wait until aborted or [delay] before doing it again!
                await aborted.future.timeout(delay, onTimeout: () => null);
              }
            }, abort: aborted);
          } catch (e, st) {
            // Log this as very bad, and then move on. Nothing good can come
            // from straight up stopping.
            _log.shout(
              'task loop $name failed (will retry when lock becomes free)',
              e,
              st,
            );
            // Sleep 5 minutes to reduce risk of degenerate behavior
            await Future.delayed(Duration(minutes: 5));
          }
        }
      } catch (e, st) {
        _log.severe('task loop $name crashed', e, st);
      } finally {
        _log.info('task loop $name stopped');
      }
    });
  }

  /// Stop any background process that may be running.
  ///
  /// Calling this method is always safe.
  Future<void> stop() async {
    final aborted = _aborted;
    if (aborted == null) {
      return;
    }
    if (!aborted.isCompleted) {
      aborted.complete();
    }
    await _stopped!.future;
    _aborted = null;
    _stopped = null;
  }

  /// Track all package versions.
  ///
  /// This will synchronize any changes from [Package] and [PackageVersion]
  /// entities to [Task] entities.
  ///
  /// This is intended to run as a background tasks that is called once per
  /// day or so.
  Future<void> backfillTrackingState() async {
    // Store package name, so we can skip looking at these when scanning for
    // [Task] rows that shouldn't exist.
    final packageNames = await packageBackend.allPackageNames().toSet();

    // Allow a little concurrency
    final pool = Pool(10);
    // Track error / stackTrace, so we can re-throw the first error, when this
    // backfill task is done. We want to bubble up so that background task is
    // not registered as having completed successfully.
    Object? error;
    StackTrace? stackTrace;

    // For each package we should ensure state is tracked
    for (final p in packageNames) {
      unawaited(
        pool.withResource(() async {
          try {
            await trackPackage(p, updateDependents: false);
          } catch (e, st) {
            _log.severe('failed to track state for "$p"', e, st);
            if (error == null) {
              error = e; // save [e] for later, if this is the first failure
              stackTrace = st;
            }
          }
        }),
      );
    }
    // Wait for all ongoing microtasks started above to complete.
    await pool.close();
    await pool.done;

    // Check that all [Task] rows have a matching [Package] entity.
    final candidates = <String>{};
    await for (final package in _allTrackedPackages()) {
      if (!packageNames.contains(package)) {
        candidates.add(package);
      }
    }
    final packagesToDelete = <String>{};
    for (final package in candidates) {
      if (await packageBackend.packageExists(package) ||
          await packageBackend.lookupPackage(package) != null) {
        continue;
      }
      packagesToDelete.add(package);
    }
    for (final package in packagesToDelete) {
      try {
        await _database.withRetry((db) => db.taskDelete(package));
      } catch (e, st) {
        _log.severe('failed to untrack "$package"', e, st);
        if (error == null) {
          error = e; // save [e] for later, if this is the first failure
          stackTrace = st;
        }
      }
    }

    // If we had any error, we rethrow to ensure that any background task
    // calling this method won't register completion as successful.
    if (error != null) {
      Error.throwWithStackTrace(error!, stackTrace!);
    }
  }

  @visibleForTesting
  Future<Duration> runOneScanPackagesUpdate(bool Function() isAbortedFn) async {
    Stream<({String name, DateTime updated})> stream() async* {
      final since = _scanPackagesUpdatedState.since;
      // list packages with updated >= since
      yield* packageBackend.listPackagesUpdatedSince(since);
      // list tasks with dependency updated >= since
      final list = await _database.withRetry(
        (db) => db.tasks
            .where(
              (t) =>
                  t.runtimeVersion.equalsValue(runtimeVersion) &
                  (t.lastDependencyChanged >= since.asExpr),
            )
            .select((t) => (t.package, t.lastDependencyChanged))
            .stream()
            .map((e) => (name: e.$1, updated: e.$2))
            .toList(),
      );
      for (final item in list) {
        yield item;
      }
    }

    final next = await runOneScanPackagesUpdatedCycle(
      _scanPackagesUpdatedState,
      stream(),
      isAbortedFn,
    );
    _scanPackagesUpdatedState = next.state;

    for (final p in next.packages) {
      if (isAbortedFn()) {
        return Duration(minutes: 10);
      }
      // Check the package
      await trackPackage(p, updateDependents: true);
    }

    return Duration(minutes: 10); // TODO: consider if we scan more frequently.
  }

  @visibleForTesting
  Future<Duration> runOneInstanceDeletion(bool Function() isAbortedFn) async {
    _deleteInstancesState = await runOneDeleteInstancesCycle(
      _deleteInstancesState,
      taskWorkerCloudCompute,
      isAbortedFn,
      maxTaskRunHours: activeConfiguration.maxTaskRunHours,
    );
    return Duration(minutes: 10); // TODO: consider if this should be dynamic
  }

  @visibleForTesting
  Future<Duration> runOneInstanceCreation(bool Function() isAbortedFn) async {
    final result = await runOneCreateInstancesCycle(
      taskWorkerCloudCompute,
      _database,
      state: _createInstanesState,
    );
    _createInstanesState = result.$1;
    return result.$2;
  }

  @visibleForTesting
  Future<void> runOneLoopCycle() async {
    bool isAbortedFn() => false;
    await runOneScanPackagesUpdate(isAbortedFn);
    await runOneInstanceDeletion(isAbortedFn);
    await runOneInstanceCreation(isAbortedFn);
  }

  Future<void> trackPackage(
    String packageName, {
    bool updateDependents = false,
    bool refreshVersionsCache = false,
  }) async {
    var lastVersionCreated = initialTimestamp;
    String? latestVersion;
    late package_api.PackageData data;
    try {
      data = await packageBackend.listVersionsCached(
        packageName,
        refreshVersionsCache: refreshVersionsCache,
      );
    } on NotFoundException catch (_) {
      // If package is not visible, we should remove it!
      final deletedVersions = <String>{};
      for (final rv in acceptedRuntimeVersions) {
        await _database.withRetry((db) async {
          deletedVersions.addAll(
            (await db.lookupVersions(packageName, runtimeVersion: rv)).keys,
          );
          await db.tasks.delete(rv, packageName).execute();
        });
      }
      await _purgeCache(packageName, versions: deletedVersions);
      return;
    }
    final versions = _versionsToTrack(
      data,
    ).map((v) => v.canonicalizedVersion).toList();
    var deselectedVersions = <String>[];
    final changed = await _database.transactWithRetry((db) async {
      deselectedVersions = <String>[];
      final task = await db.lookupTaskMetadata(packageName);
      latestVersion = data.latest.version;

      // Update the timestamp for when the last version was published.
      // This is used if we need to update dependents.
      lastVersionCreated = data.versions.map((pv) => pv.published!).max;

      // Ensure we have a Task row
      if (task == null) {
        // Create [Task] row to track the package
        _log.info('Started state tracking for $packageName');
        final versionsMap = {
          for (final version in versions)
            version: PackageVersionStateInfo(
              scheduled: initialTimestamp,
              attempts: 0,
            ),
        };
        await db.tasks
            .insert(
              runtimeVersion: runtimeVersion.asExpr,
              package: packageName.asExpr,
              lastDependencyChanged: initialTimestamp.asExpr,
              finished: initialTimestamp.asExpr,
              pendingAt: derivePendingAt(
                versions: versionsMap,
                lastDependencyChanged: initialTimestamp,
              ).asExpr,
            )
            .execute();
        await db.updateTaskVersions(packageName, versions: versionsMap);
        return true; // no more work for this package, state is synced
      }

      // List versions that not tracked, but should be
      final oldVersions = await db.lookupVersions(packageName);

      final untrackedVersions = [...versions.whereNot(oldVersions.containsKey)];

      // List of versions that are tracked, but don't exist. These have
      // probably been deselected by _versionsToTrack.
      deselectedVersions = [...oldVersions.keys.whereNot(versions.contains)];

      // There should never be an overlap between versions untracked and
      // versions that tracked by now deselected.
      assert(
        untrackedVersions
            .toSet()
            .intersection(deselectedVersions.toSet())
            .isEmpty,
      );

      // Stop transaction, if there is no changes to be made!
      if (untrackedVersions.isEmpty &&
          deselectedVersions.isEmpty &&
          !task.lastDependencyChanged.isAfter(task.finished)) {
        return false;
      }

      final oldAbortedTokens = await db.listAbortedTokens(packageName);
      final newAbortedTokens = [
        ...oldVersions.entries
            .where((e) => deselectedVersions.contains(e.key))
            .map((e) => e.value)
            .where((vs) => vs.secretToken != null)
            .map(
              (vs) => AbortedTokenInfo(
                token: vs.secretToken!,
                expires: vs.scheduled.add(maxTaskExecutionTime),
              ),
            ),
        ...oldAbortedTokens,
      ].where((t) => t.isNotExpired).take(50).toList();
      final newVersions = {
        // Remove versions that have been deselected
        ...oldVersions.whereKey((key) => !deselectedVersions.contains(key)),
        // Add versions we should be tracking
        for (final v in untrackedVersions)
          v: PackageVersionStateInfo(scheduled: initialTimestamp, attempts: 0),
      };

      _log.info('Update state tracking for $packageName');
      await db.updateTaskVersionsAndPendingAt(
        packageName,
        versions: newVersions,
        oldVersions: oldVersions,
        lastDependencyChanged: task.lastDependencyChanged,
      );
      await db.updateTaskAbortedTokens(
        packageName,
        abortedTokens: newAbortedTokens,
        oldAbortedTokens: oldAbortedTokens,
      );
      return true;
    });

    if (changed) {
      await _purgeCache(
        packageName,
        versions: {?latestVersion, ...deselectedVersions},
      );
    }

    if (updateDependents &&
        !lastVersionCreated.isAtSameMomentAs(initialTimestamp)) {
      // Update all tasks' `lastDependencyChanged` column.
      await _database.withRetry(
        (db) => db.tasks
            .where(
              (task) =>
                  task.dependencies
                      .where(
                        (deps) => deps.dependency.equals(packageName.asExpr),
                      )
                      .exists() &
                  task.lastDependencyChanged.isBeforeValue(lastVersionCreated),
            )
            .update(
              (task, set) =>
                  set(lastDependencyChanged: lastVersionCreated.asExpr),
            )
            .execute(),
      );
    }
  }

  /// Garbage collect [Task] and results from old runtimeVersions.
  Future<void> garbageCollect() async {
    await _database.withRetry((db) => db.taskDeleteBeforeGcRuntime());

    // Limit to 50 concurrent deletion requests
    final pool = Pool(50);

    // Objects in the bucket are stored under the following pattern:
    //   `<runtimeVersion>/<package>/<version>/...`
    // Thus, we list with `/` as delimiter and get a list of runtimeVersions
    await _bucket.listWithRetry(prefix: '', delimiter: '/', (d) async {
      if (!d.isDirectory) {
        _log.warning('bucket should not contain any top-level object');
        return;
      }

      // Remove trailing slash from object prefix, to get a runtimeVersion
      assert(d.name.endsWith('/'));
      final rtVersion = d.name.substring(0, d.name.length - 1);

      // Check if the runtimeVersion should be GC'ed
      if (shouldGCVersion(rtVersion)) {
        // List all objects under the `<rtVersion>/`
        await _bucket.listWithRetry(prefix: d.name, delimiter: '', (obj) async {
          // Limit concurrency
          final r = await pool.request();

          // Schedule a microtask, that always ends by releasing the resource.
          // Any issues deleting are logged as a warning, we'll probably try
          // again later, so this is not really an issue.
          scheduleMicrotask(() async {
            try {
              await _bucket.delete(obj.name);
            } catch (e, st) {
              _log.warning('Failed to garbage collect: ${d.name}', e, st);
            } finally {
              r.release(); // always release to avoid deadlock
            }
          });
        });
      }
    });

    // Close the pool, and wait for all pending deletion request to complete.
    await pool.close();
    await pool.done;
  }

  // Handles POST `/api/tasks/$package/$version/upload`
  Future<api.UploadTaskResultResponse> handleUploadResult(
    shelf.Request request,
    String package,
    String version,
  ) async {
    InvalidInputException.checkPackageName(package);
    version = InvalidInputException.checkSemanticVersion(version);

    final token = _extractBearerToken(request);
    if (token == null) {
      throw AuthenticationException.authenticationRequired();
    }

    final (task, abortedTokens, versionStateRow) = await _database.withRetry(
      (db) async => (
        await db.lookupTaskMetadata(package),
        await db.listAbortedTokens(package),
        await db.lookupVersionState(package, version),
      ),
    );
    if (task == null) {
      throw NotFoundException.resource('Task($runtimeVersion/$package)');
    }
    final versionState = _authorizeWorkerCallback(
      package,
      version,
      versionStateRow,
      abortedTokens,
      token,
    );

    // Set expiration of signed URLs to remaining execution time + 5 min to
    // allow for clock skew.
    final expiration =
        maxTaskExecutionTime -
        (clock.now().difference(versionState.scheduled)) +
        Duration(minutes: 5);

    // Use sha256 truncated to 32 bytes as identifier
    final blobId = hex
        .encode(sha256.convert(utf8.encode(versionState.instance!)).bytes)
        .substring(0, 32);

    final [blobUploadInfo, indexUploadInfo] = await Future.wait([
      uploadSigner.buildUpload(
        _bucket.bucketName,
        '$runtimeVersion/$package/$version/$blobId.blob',
        expiration,
        // Allow up to 300 MB, keep in mind that 1.6GB dartdoc compressed to 92MB.
        maxUploadSize: 300 * 1024 * 1024,
      ),
      uploadSigner.buildUpload(
        _bucket.bucketName,
        '$runtimeVersion/$package/$version/blob.index',
        expiration,
        // Allow up to 64 MB just a sanity limit!
        maxUploadSize: 64 * 1024 * 1024,
      ),
    ]);

    return api.UploadTaskResultResponse(
      blobId: '$runtimeVersion/$package/$version/$blobId.blob',
      blob: blobUploadInfo,
      index: indexUploadInfo,
    );
  }

  // Handles POST `/api/tasks/$package/$version/finished`
  Future<shelf.Response> handleUploadFinished(
    shelf.Request request,
    String package,
    String version,
  ) async {
    ArgumentError.checkNotNull(request, 'request');
    InvalidInputException.checkPackageName(package);
    version = InvalidInputException.checkSemanticVersion(version);

    final token = _extractBearerToken(request);
    if (token == null) {
      throw AuthenticationException.authenticationRequired();
    }

    String? zone, instance;
    bool isInstanceDone = false;
    final hashIndex = await _loadTaskResultHashIndex(
      package: package,
      version: version,
      runtimeVersion: runtimeVersion,
    );
    final index = hashIndex == null
        ? BlobIndexReader.empty()
        : _blobIndexReader(hashIndex);
    final summary = _panaSummaryFromGzippedBytes(
      package,
      version,
      await _gzippedTaskResult(index, 'summary.json'),
    );
    final hasDocIndexHtml = (await index.fetch('doc/index.html')) != null;

    // Update dependencies, if pana summary has dependencies
    final panaDependencies = (summary?.allDependencies ?? const <String>[]);
    if (panaDependencies.isNotEmpty) {
      await _database.transactWithRetry((db) async {
        // Note: We limit both the fetching of the existing entries and the insertion of the new entries.
        //       The dependency-based reanalysis is best-effort and we should not exhaust resources with it.
        final existingDependencyList = await db.taskDependencies
            .where(
              (dep) =>
                  dep.runtimeVersion.equalsValue(runtimeVersion) &
                  dep.package.equalsValue(package),
            )
            .limit(1000)
            .select((dep) => (dep.dependency,))
            .fetch();
        final existingDependencySet = existingDependencyList.toSet();
        final newDependencies = panaDependencies
            .where((d) => !existingDependencySet.contains(d))
            .where((d) {
              bool isValid = false;
              try {
                // TODO: These sanity checks should probably split out, into a general
                //       extension method on [Summary]. The idea here is to protect
                //       against invalid data from the sandbox. We should consider all
                //       the output we get from the sandbox as suspect :D
                InvalidInputException.checkPackageName(d);
                isValid = true;
              } on ResponseException {
                _log.shout(
                  'pub_worker responses with summary.allDependencies containing "$d"'
                  ' in package "$package" version "$version"',
                );
              }
              return isValid;
            })
            .take(10)
            .toList();
        if (newDependencies.isEmpty) {
          return;
        }
        await db.taskDependencies
            .insertValuesMapped(
              newDependencies,
              runtimeVersion: (_) => runtimeVersion,
              package: (_) => package,
              dependency: (d) => d,
            )
            .onConflict(.primaryKey)
            .doNothing()
            .execute();
      });
    }

    await _database.transactWithRetry((db) async {
      final task = await db.lookupTaskMetadata(package);
      if (task == null) {
        throw NotFoundException.resource('Task($runtimeVersion/$package)');
      }
      final oldVersions = await db.lookupVersions(package);
      final oldAbortedTokens = await db.listAbortedTokens(package);

      final versionState = _authorizeWorkerCallback(
        package,
        version,
        oldVersions[version],
        oldAbortedTokens,
        token,
      );

      zone = versionState.zone!;
      instance = versionState.instance!;

      // Remove instanceName, zone, secretToken, and set attempts = 0
      final newVersions = {
        ...oldVersions,
        version: versionState.complete(
          docs: hasDocIndexHtml,
          pana: summary != null,
        ),
      };

      // Determine if something else was running on the instance
      isInstanceDone = newVersions.values.none((v) => v.instance == instance);

      // Ensure that we update [state.pendingAt], otherwise it might be
      // re-scheduled way too soon.
      await db.updateTaskVersionsAndPendingAt(
        package,
        versions: newVersions,
        oldVersions: oldVersions,
        lastDependencyChanged: task.lastDependencyChanged,
        finished: clock.now().toUtc(),
      );
    });

    // Clearing the state cache after the update.
    await _purgeCache(package, versions: [version]);
    await apiExporter.synchronizePackage(package);

    // If nothing else is running on the instance, delete it!
    // We do this in a microtask after returning, so that it doesn't slow down
    // worker response. We avoid doing it in the transaction because we wish to
    // avoid doing this operation again if the transaction fails.
    if (isInstanceDone) {
      assert(zone != null && instance != null);
      _log.info('instance $instance is done, calling APIs to terminate it!');
      scheduleMicrotask(() async {
        try {
          await taskWorkerCloudCompute.delete(zone!, instance!);
        } catch (e, st) {
          _log.severe(
            'failed to delete task-worker w. zone/instance: $zone/$instance',
            e,
            st,
          );
        }
      });
    }

    return shelf.Response.ok('');
  }

  BlobIndexReader _blobIndexReader(HashIndex hashIndex) {
    final blobId = hashIndex.blobId;
    return BlobIndexReader.from(
      hashIndex,
      _blobSliceReader(blobId),
      readSubindex: (subindex, start, end) =>
          _taskResultSubindex(blobId, subindex, start, end),
    );
  }

  BlobSliceReader _blobSliceReader(String path) {
    return (int start, int end) async {
      return await _readFromBucket(path, offset: start, length: end - start);
    };
  }

  Future<Uint8List?> _readFromBucket(
    String path, {
    int? offset,
    int? length,
    int? maxSize,
  }) async {
    try {
      return await _bucket.readAsBytes(
        path,
        offset: offset,
        length: length,
        maxSize: maxSize ?? blobContentSizeLimit, // sanity limit
      );
    } on DetailedApiRequestError catch (e) {
      if (e.status == 404) {
        return null;
      }
      rethrow;
    } on MaximumSizeExceeded catch (e, st) {
      _log.shout('max size exceeded path: $path', e, st);
      return null;
    }
  }

  /// Purge cache entries used to serve [gzippedTaskResult] for given
  /// [package] and [versions].
  Future<void> _purgeCache(
    String package, {
    Iterable<String> versions = const [],
  }) async {
    _hashIndexCache.removePackage(package);
    await Future.wait([
      cache.taskPackageStatus(package).purge(),
      cache.latestFinishedVersion(package).purge(),
      cache.finishedTaskVersions(package).purge(),
      for (final version in versions) ...[
        cache.taskResultIndex(package, version).purge(),
        purgeScorecardData(package, version, isLatest: true),
      ],
    ]);
  }

  /// Fetch and cache `blob.index` for [package] and [version].
  ///
  /// The returned [BlobIndexReader] will carry a [BlobIndexReader.blobId] that is the
  /// path for the blob being reference, this path will include runtime-version,
  /// package name, version and randomized blobId.
  Future<BlobIndexReader?> _taskResultIndex(
    String package,
    String version,
  ) async {
    final cacheKey = 'index:$package/$version';
    var hashIndex = _hashIndexCache.lookup(cacheKey);
    if (hashIndex == null) {
      hashIndex = await cache.taskResultIndex(package, version).get(() async {
        // Don't try to load index if we don't consider the version for analysis.
        final status = await packageStatus(package);
        if (!status.versions.containsKey(version)) {
          return HashIndex.empty();
        }
        final versionStatus = status.versions[version]!.status;
        // if analysis has failed, don't try to load results
        if (versionStatus == PackageVersionStatus.failed) {
          return HashIndex.empty();
        }
        final index = await _loadTaskResultHashIndex(
          package: package,
          version: version,
          runtimeVersion: status.runtimeVersion,
        );
        return index ?? HashIndex.empty();
      });
      if (hashIndex != null && hashIndex.blobId.isNotEmpty) {
        _hashIndexCache.put(
          cacheKey,
          hashIndex,
          ttl: _mainHashIndexIsolateCacheTtl,
        );
      }
    }
    return hashIndex == null ? null : _blobIndexReader(hashIndex);
  }

  /// Fetches and caches secondary index block [subindex] spanning
  /// `[start, end)` in [blobId].
  ///
  /// Returns `null` if the blob slice is missing or its header `blobId` does
  /// not match [blobId].
  Future<HashIndex?> _taskResultSubindex(
    String blobId,
    int subindex,
    int start,
    int end,
  ) async {
    final cacheKey = 'subindex:$blobId/$subindex';
    if (_hashIndexCache.lookup(cacheKey) case final cached?) {
      return cached;
    }
    final loaded = await cache.taskResultSubindex(blobId, subindex).get(() async {
      final bytes = await _readFromBucket(
        blobId,
        offset: start,
        length: end - start,
        maxSize: blobIndexSizeLimit,
      );
      if (bytes == null) {
        return null;
      }
      final subHashIndex = HashIndex(bytes);
      if (subHashIndex.blobId != blobId) {
        _log.warning(
          'invalid blobId: "${subHashIndex.blobId}" in subindex $subindex of "$blobId"',
        );
        return null;
      }
      return subHashIndex;
    });
    if (loaded != null) {
      _hashIndexCache.put(cacheKey, loaded);
    }
    return loaded;
  }

  /// Loads and verifies a hash index.
  ///
  /// Returns null if the index file is missing or the blobId in it does not match the expected prefix.
  Future<HashIndex?> _loadTaskResultHashIndex({
    required String package,
    required String version,
    required String runtimeVersion,
  }) async {
    final pathPrefix = '$runtimeVersion/$package/$version';
    final path = '$pathPrefix/blob.index';
    final bytes = await _readFromBucket(path, maxSize: blobIndexSizeLimit);
    if (bytes == null) {
      return null;
    }
    if (bytes.length > 1024 * 1024) {
      _log.info(
        '[pub-task-large-index] index size over 1 MB: $package $version ${bytes.length}',
      );
    }

    final index = HashIndex(bytes);
    // We must check that the blobId points to a file under:
    //  `$runtimeVersion/$package/$version/`
    // Technically, the blob index is produced by the sandbox and we cannot
    // trust it to not be malformed.
    final blobId = index.blobId;
    if (!_blobIdPattern.hasMatch(blobId) ||
        !blobId.startsWith('$pathPrefix/')) {
      _log.warning('invalid blobId: "$blobId" in index in "$path"');
      return null;
    }
    return index;
  }

  /// Return gzipped result from task for the given [package]/[version] or
  /// `null`.
  Future<List<int>?> gzippedTaskResult(
    String package,
    String version,
    String path,
  ) async {
    version = canonicalizeVersion(version)!;
    final index = await _taskResultIndex(package, version);
    if (index == null) {
      return null;
    }
    return await _gzippedTaskResult(index, path);
  }

  /// Return gzipped result of [path] from an [index] or `null` if it does not exists.
  Future<List<int>?> _gzippedTaskResult(
    BlobIndexReader index,
    String path,
  ) async {
    // Normalize // and remove initial slash
    if (path.startsWith('/') || path.contains('//')) {
      path = path.split('/').where((s) => s.isNotEmpty).join('/');
    }

    // Notice that by using the [range.blobId] in the cache key we ensure that
    // if we purge `taskResultIndex` for the given [package]/[version] then
    // we'll not need to purge the cache for `gzippedTaskResult`, and we get the
    // new files.
    // Keep in mind that the [IndexBlob] return from [_taskResultIndex] has a
    // blobId that is the path to the blob within the task-result bucket.
    final cacheEntry = cache.gzippedTaskResult(index.blobId, path);

    final cachedBytes = await cacheEntry.get();
    if (cachedBytes != null) {
      return cachedBytes;
    }

    final bytes = await index.fetch(path);
    if (bytes == null) {
      return null;
    }

    if (bytes.length < _gzippedTaskResultCacheSizeThreshold) {
      await cacheEntry.set(bytes);
    }
    return bytes;
  }

  /// Return gzipped contents of file generated by dartdoc or `null`.
  Future<List<int>?> dartdocFile(
    String package,
    String version,
    String path,
  ) async {
    return await gzippedTaskResult(package, version, 'doc/$path');
  }

  /// Return [Summary] from pana or `null` if not available.
  ///
  /// The summary can be unavailable for a number of reasons:
  ///  * package is not tracked for analysis,
  ///  * package/version is not tracked for analysis,
  ///  * analysis is pending/running/failed
  ///  * time allocated for analysis was exhausted.
  ///
  /// Even, if the [Summary] from pana is missing, it's possible that the
  /// [taskLog] is present. This happens if the analysis failed gracefully or
  /// allocated time was exhausted before the worker completed all versions.
  Future<Summary?> panaSummary(String package, String version) async {
    final data = await gzippedTaskResult(package, version, 'summary.json');
    return _panaSummaryFromGzippedBytes(package, version, data);
  }

  Summary? _panaSummaryFromGzippedBytes(
    String package,
    String version,
    List<int>? data,
  ) {
    if (data == null) {
      return null;
    }
    try {
      return Summary.fromJson(
        gzippedUtf8JsonCodec.decode(data) as Map<String, dynamic>,
      );
    } on FormatException catch (e, st) {
      _log.shout('Summary for $package/$version is malformed', e, st);
      return null;
    }
  }

  /// Get log from task run of [package] and [version].
  ///
  /// If log is unavailable, it returns some information about the internal state.
  ///
  /// If log is unavailable it's usually because:
  ///  * package is not tracked for analysis,
  ///  * package/version is not tracked for analysis,
  ///  * analysis is pending/running, or,
  ///  * worker/analysis failed non-gracefully.
  ///
  /// Generally, the worker will upload a log with error messages if analysis
  /// fails or timeout are reached.
  Future<String?> taskLog(String package, String version) async {
    final data = await gzippedTaskResult(package, version, 'log.txt');
    if (data == null) {
      final status = await packageStatus(package);
      final v = status.versions[version];
      if (v == null) {
        return 'no log - version is not tracked';
      }
      return 'no log - current version status: ${v.status}';
    }
    try {
      return utf8.decode(gzip.decode(data), allowMalformed: true);
    } on FormatException catch (e, st) {
      _log.shout('Task log for $package/$version is malformed', e, st);
      return 'no log - `log.txt` contains malformed characters';
    }
  }

  /// Get the most up-to-date status information for a package that has already been analyzed.
  Future<PackageStateInfo> packageStatus(String package) async {
    final status = await cache.taskPackageStatus(package).get(() async {
      for (final rt in acceptedRuntimeVersions) {
        final rtStatus = await _database.withRetry((db) async {
          final task = await db.lookupTaskMetadata(package, runtimeVersion: rt);
          // skip states where the entry was created, but no analysis has not finished yet
          if (task == null || task.finished == initialTimestamp) {
            return null;
          }
          return PackageStateInfo(
            runtimeVersion: task.runtimeVersion,
            package: package,
            versions: await db.lookupVersions(package, runtimeVersion: rt),
          );
        });
        if (rtStatus != null) {
          return rtStatus;
        }
      }
      return PackageStateInfo.empty(package: package);
    });
    return status ?? PackageStateInfo.empty(package: package);
  }

  /// Create a URL for getting a resource created in pana.
  ///
  /// This is used for screenshot images.
  ///
  /// This is handled by [handleTaskResource].
  String resourceUrl(String package, String version, String path) =>
      '/packages/$package/versions/$version/gen-res/$path';

  /// Backfills the tracking state and then processes in all packages with
  /// calling [processPayload].
  // TODO: rework the callback method into
  //   Future<TaskResult> Function(String package, String version);
  //   to handle the upload boilerplate inside this method.
  Future<void> backfillAndProcessAllPackages(
    Future<void> Function(Payload payload) processPayload,
  ) async {
    await backfillTrackingState();
    // Note: the pages are fetched with short-lived DB access, so processing
    // the payloads does not hold a connection or get re-run on a retry.
    await for (final package in _allTrackedPackages()) {
      final zone = taskWorkerCloudCompute.zones.first;
      final payload = await updatePackageStateWithPendingVersions(
        _database,
        package,
        zone,
        taskWorkerCloudCompute.generateInstanceName(),
      );
      if (payload == null) continue;
      await processPayload(payload);
    }
  }

  /// Lists the names of all packages with a [Task] row in the current runtime.
  Stream<String> _allTrackedPackages() {
    return fetchAllPaginated<String, String>(
      initialCursor: '',
      batchSize: 1000,
      fetchPage: (db, after, batchSize) => db.tasks
          .where(
            (t) =>
                t.runtimeVersion.equalsValue(runtimeVersion) &
                t.package.greaterThanValue(after),
          )
          .orderBy((t) => [(t.package, Order.ascending)])
          .limit(batchSize)
          .select((t) => (t.package,))
          .fetch(),
      cursorOf: (package) => package,
    );
  }

  /// Trigger an immediate analysis scheduling or priority bump for [packageName].
  ///
  /// Resets the version(s) state so that they are guaranteed to be considered
  /// pending, sets `pendingAt` to [initialTimestamp], and immediately attempts
  /// to create a worker instance if quota is available.
  ///
  /// If instance quota is reached or instance creation fails, the task remains
  /// enqueued with highest priority and will be picked up on the next scheduler loop.
  ///
  /// It is an error if [packageName] is empty.
  ///
  /// Throws [InvalidInputException] if [packageName] is not tracked.
  Future<Map<String, dynamic>> adminBumpPriority(String packageName) async {
    // Ensure we're up-to-date.
    await trackPackage(packageName, refreshVersionsCache: true);

    // 1. Reset version state so it's guaranteed to be pending.
    await _database.transactWithRetry((db) async {
      final task = await db.lookupTaskMetadata(packageName);
      if (task == null) {
        throw InvalidInputException('No task found for "$packageName".');
      }
      final oldAbortedTokens = await db.listAbortedTokens(packageName);

      // Tokens of the versions that are currently running; after the reset
      // their in-flight workers must be rejected.
      final abortedTokens = await db._listAbortedTokenInfos(packageName);
      final newAbortedTokens = [
        ...abortedTokens,
        ...oldAbortedTokens,
      ].where((t) => t.isNotExpired).take(50).toList();

      // Reset every version to pending with a single bulk UPDATE instead of
      // reading all rows and writing them back one-by-one.
      await db.bumpPriority(packageName);
      await db.updateTaskAbortedTokens(
        packageName,
        abortedTokens: newAbortedTokens,
        oldAbortedTokens: oldAbortedTokens,
      );
    });

    // 2. Check quota and pick zone.
    final compute = taskWorkerCloudCompute;
    final instances = await compute.listInstances().toList();
    if (instances.length >= activeConfiguration.maxTaskInstances) {
      return {
        'status': 'enqueued',
        'message':
            'Instance limit reached. Analysis task is enqueued with highest priority.',
        'package': packageName,
      };
    }

    if (compute.zones.isEmpty) {
      return {
        'status': 'enqueued',
        'message':
            'No compute zones configured. Analysis task is enqueued with highest priority.',
        'package': packageName,
      };
    }

    final zone = compute.zones.first;
    final res = await schedulePackageInstance(
      database: _database,
      compute: compute,
      package: packageName,
      zone: zone,
    );

    if (res == null) {
      return {
        'status': 'enqueued',
        'message':
            'Failed to start instance immediately or no versions pending. Task remains enqueued with highest priority.',
        'package': packageName,
      };
    }

    return {
      'status': 'started',
      'message': 'Instance created for analysis.',
      'package': packageName,
      'instance': res.instanceName,
      'zone': res.zone,
      'versions': res.payload.versions.map((v) => v.version).toList(),
    };
  }

  /// Returns the (cached) finished versions of the [package].
  Future<FinishedTaskVersions?> _finishedTaskVersions(String package) {
    return cache
        .finishedTaskVersions(package)
        .get(
          () => _database.withRetry((db) => db._listFinishedVersions(package)),
        );
  }

  /// Returns the latest version of the [package] which has a finished analysis.
  ///
  /// Returns `null` if no such version exists.
  Future<String?> latestFinishedVersion(String package) async {
    final cachedValue = await cache.latestFinishedVersion(package).get(
      () async {
        final finished = await _finishedTaskVersions(package);
        final bestVersion = finished?.versions
            .map((e) => Version.parse(e.version))
            .latestVersion;
        if (bestVersion != null) {
          // sanity check: the version is not deleted
          final pv = await packageBackend.lookupPackageVersion(
            package,
            bestVersion.toString(),
          );
          if (pv != null) {
            return bestVersion.toString();
          }
        }
        return '';
      },
    );
    return (cachedValue == null || cachedValue.isEmpty) ? null : cachedValue;
  }

  /// Returns the closest version of the [package] which has a finished analysis.
  ///
  /// If [version] or newer exists with finished analysis, it will be preferred, otherwise
  /// older versions may be considered too.
  ///
  /// When [preferDocsCompleted] is set, a successfully completed but potentially older
  /// version is preferred over a completed version without documentation.
  ///
  /// Returns `null` if no such version exists.
  Future<String?> closestFinishedVersion(
    String package,
    String version, {
    bool preferDocsCompleted = false,
  }) async {
    final cached = await _finishedTaskVersions(package);
    final finishedVersions = cached?.versions;
    if (finishedVersions == null || finishedVersions.isEmpty) {
      return null;
    }
    final semanticVersion = Version.parse(version);
    List<Version>? candidates;
    if (preferDocsCompleted) {
      final finishedDocCandidates = finishedVersions
          .where((e) => e.hasDocs)
          .map((e) => Version.parse(e.version))
          .toList();
      if (finishedDocCandidates.isNotEmpty) {
        candidates = finishedDocCandidates;
      }
    }

    candidates ??= finishedVersions
        .map((e) => Version.parse(e.version))
        .toList();
    if (candidates.contains(semanticVersion)) {
      return version;
    }
    final newerCandidates = candidates
        .where((e) => isNewer(semanticVersion, e))
        .toList();
    if (newerCandidates.isNotEmpty) {
      // Return the earliest finished that is newer than [version].
      return newerCandidates.reduce((a, b) => isNewer(a, b) ? a : b).toString();
    }
    return candidates.latestVersion!.toString();
  }

  Future<List<({String package, DateTime finished})>> listFinishedSince(
    DateTime since,
  ) async {
    return await _database.withRetry(
      (db) => db.taskListFinishedSince(since).toList(),
    );
  }
}

final _blobIdPattern = RegExp(r'^[^/]+/[^/]+/[^/]+/[0-9a-fA-F]+\.blob$');

/// Extract `<token>` from `Authorization: Bearer <token>`.
String? _extractBearerToken(shelf.Request request) {
  final authorization = request.headers['authorization'];
  if (authorization == null || authorization.isEmpty) {
    return null;
  }

  final parts = authorization.split(' ');
  if (parts.length != 2 || parts.first.trim().toLowerCase() != 'bearer') {
    return null;
  }
  return parts.last.trim();
}

/// Authorize a worker callback for [package] / [version].
///
/// Returns the [PackageVersionStateInfo] that the worker is authenticated for.
/// Or throw [ResponseException] if authorization is not possible.
PackageVersionStateInfo _authorizeWorkerCallback(
  String package,
  String version,
  PackageVersionStateInfo? versionState,
  List<AbortedTokenInfo> abortedTokens,
  String token,
) {
  // fixed-time verification of aborted tokens
  final isKnownAbortedToken = abortedTokens
      .map((t) => t.isAuthorized(token))
      .fold<bool>(false, (a, b) => a || b);
  if (isKnownAbortedToken) {
    throw TaskAbortedException('$package/$version has been aborted.');
  }

  if (versionState == null) {
    throw TaskAbortedException('The provided token is invalid or expired.');
  }
  // Check the secret token
  if (!versionState.isAuthorized(token)) {
    throw TaskAbortedException('The provided token is invalid or expired.');
  }
  assert(versionState.scheduled != initialTimestamp);
  assert(versionState.instance != null);
  assert(versionState.zone != null);
  return versionState;
}

/// Given a list of versions return the list of versions that should be
/// tracked for analysis.
///
/// We don't analyze all versions, instead we aim to only analyze:
///  * Latest two stable releases (or latest release if it is not yet stable);
///  * Latest preview release (if newer than latest stable release);
///  * Latest prerelease (if newer than latest preview release);
///  * 5 latest major versions (if any).
List<Version> _versionsToTrack(package_api.PackageData data) {
  final visibleVersions = data.versions
      // Ignore retracted versions
      .where((pv) => !(pv.retracted ?? false))
      .map((pv) => Version.parse(pv.version))
      .toSet();
  final visibleStableVersions =
      visibleVersions
          // Ignore prerelease versions
          .where((v) => !v.isPreRelease)
          .toList()
        ..sort((a, b) => -a.compareTo(b));

  final latestVersion = Version.parse(data.latest.version);

  // consider preview version if it is newer than current latest release
  final stableAfterLatest = visibleStableVersions
      .where((a) => latestVersion.compareTo(a) < 0)
      .toList();
  final latestPreview = stableAfterLatest.isEmpty
      ? null
      : stableAfterLatest.reduce((a, b) => a.compareTo(b) < 0 ? b : a);

  // consider prerelease version if it is newer than current latest release
  final prereleaseAfterLatest = visibleVersions
      .where((a) => a.isPreRelease)
      .where((a) => latestVersion.compareTo(a) < 0)
      .toList();
  final latestPrerelease = prereleaseAfterLatest.isEmpty
      ? null
      : prereleaseAfterLatest.reduce((a, b) => a.compareTo(b) < 0 ? b : a);
  return {
    // Always analyze latest version (may be non-stable if package has only prerelease versions).
    latestVersion,

    // Consider latest two older stable versions to keep previously analyzed results on new package publishing.
    ...visibleStableVersions
        .where((a) => a.compareTo(latestVersion) <= 0)
        .take(2),

    // Consider the latest prerelease and preview version.
    if (latestPrerelease != null) latestPrerelease,
    if (latestPreview != null) latestPreview,

    // Consider 5 latest major versions, if any:
    ...visibleStableVersions
        // Create a map from major version to latest version in series.
        .groupFoldBy<int, Version>(
          (v) => v.major,
          (a, b) => a == null || a < b ? b : a,
        )
        // Just take the latest version for each major version, sort and take 5
        .values
        .sorted(Comparable.compare)
        .reversed
        .take(5),
  }.nonNulls.where(visibleVersions.contains).toList();
}

/// Whether [a] and [b] map to identical `taskVersions` columns.
///
/// Keep in sync with [TaskDatabaseExt.updateTaskVersions].
bool _sameVersionRow(PackageVersionStateInfo a, PackageVersionStateInfo b) =>
    a.scheduled == b.scheduled &&
    a.attempts == b.attempts &&
    a.zone == b.zone &&
    a.instance == b.instance &&
    a.secretToken == b.secretToken &&
    a.docs == b.docs &&
    a.pana == b.pana &&
    a.finished == b.finished;

/// Low-level, narrowly typed data access methods for [Task] entity.
extension TaskDatabaseExt on Database<PrimarySchema> {
  /// Returns the [Task] row metadata of [package], or `null` if missing.
  Future<
    ({
      String runtimeVersion,
      DateTime lastDependencyChanged,
      DateTime finished,
    })?
  >
  lookupTaskMetadata(String package, {String? runtimeVersion}) async {
    final row = await tasks
        .byKey(runtimeVersion ?? shared_versions.runtimeVersion, package)
        .select((t) => (t.runtimeVersion, t.lastDependencyChanged, t.finished))
        .fetch();
    if (row == null) {
      return null;
    }
    return (
      runtimeVersion: row.$1,
      lastDependencyChanged: row.$2,
      finished: row.$3,
    );
  }

  /// Returns the scheduling state of every version of [package].
  Future<Map<String, PackageVersionStateInfo>> lookupVersions(
    String package, {
    String? runtimeVersion,
  }) async {
    final rv = runtimeVersion ?? shared_versions.runtimeVersion;
    final rows = await taskVersions
        .where(
          (tv) =>
              tv.runtimeVersion.equalsValue(rv) &
              tv.package.equalsValue(package),
        )
        .fetch();
    return {for (final row in rows) row.version: row.asPackageVersionStateInfo};
  }

  /// Returns the finished versions of [package] from the first accepted
  /// runtime version that has any, using a single query.
  Future<FinishedTaskVersions> _listFinishedVersions(String package) async {
    final runtimeVersions = acceptedRuntimeVersions;
    final rows = await taskVersions
        .where(
          (tv) =>
              runtimeVersions
                  .map((rv) => tv.runtimeVersion.equalsValue(rv))
                  .reduce((a, b) => a | b) &
              tv.package.equalsValue(package) &
              tv.isFinished,
        )
        .select((tv) => (tv.runtimeVersion, tv.version, tv.hasDocs))
        .fetch();
    for (final rv in runtimeVersions) {
      final versions = [
        for (final row in rows)
          if (row.$1 == rv)
            FinishedTaskVersion(version: row.$2, hasDocs: row.$3),
      ];
      if (versions.isNotEmpty) {
        return FinishedTaskVersions(versions: versions);
      }
    }
    return FinishedTaskVersions(versions: []);
  }

  /// Returns an [AbortedTokenInfo] for each running version of [package]
  /// (one holding a worker token).
  Future<List<AbortedTokenInfo>> _listAbortedTokenInfos(String package) async {
    final rows = await taskVersions
        .where(
          (v) =>
              v.runtimeVersion.equalsValue(runtimeVersion) &
              v.package.equalsValue(package) &
              v.workerToken.isNotNull(),
        )
        .select((v) => (v.workerToken, v.scheduledAt))
        .fetch();
    return [
      for (final row in rows)
        AbortedTokenInfo(
          token: row.$1!,
          expires: row.$2.add(maxTaskExecutionTime),
        ),
    ];
  }

  /// Marks every version of [package] as pending, clearing worker assignment
  /// but keeping reported results, and makes the package immediately pending.
  Future<void> bumpPriority(String package) async {
    await taskVersions
        .where(
          (v) =>
              v.runtimeVersion.equalsValue(runtimeVersion) &
              v.package.equalsValue(package),
        )
        .update(
          (v, set) => set(
            scheduledAt: initialTimestamp.asExpr,
            attempts: toExpr(0),
            workerZone: toExpr(null),
            workerInstance: toExpr(null),
            workerToken: toExpr(null),
          ),
        )
        .execute();
    await tasks
        .byKey(runtimeVersion, package)
        .update((_, set) => set(pendingAt: initialTimestamp.asExpr))
        .execute();
  }

  /// Returns the scheduling state of [package] [version], or `null` if missing.
  Future<PackageVersionStateInfo?> lookupVersionState(
    String package,
    String version, {
    String? runtimeVersion,
  }) async {
    final row = await taskVersions
        .byKey(
          runtimeVersion ?? shared_versions.runtimeVersion,
          package,
          version,
        )
        .fetch();
    return row?.asPackageVersionStateInfo;
  }

  /// Returns the aborted tokens of [package], the latest expiring first.
  Future<List<AbortedTokenInfo>> listAbortedTokens(
    String package, {
    String? runtimeVersion,
  }) async {
    final rv = runtimeVersion ?? shared_versions.runtimeVersion;
    final rows = await taskAbortedTokens
        .where(
          (t) =>
              t.runtimeVersion.equalsValue(rv) & t.package.equalsValue(package),
        )
        .orderBy((t) => [(t.expiresAt, Order.descending)])
        .fetch();
    return [
      for (final row in rows)
        AbortedTokenInfo(token: row.workerToken, expires: row.expiresAt),
    ];
  }

  Future<void> taskDelete(String package) async {
    await tasks.byKey(runtimeVersion, package).delete().execute();
  }

  // GC the old [Task] entities
  Future<void> taskDeleteBeforeGcRuntime() async {
    await tasks
        .where((task) => task.runtimeVersion < gcBeforeRuntimeVersion.asExpr)
        .delete()
        .execute();
  }

  Stream<({String package, DateTime finished})> taskListFinishedSince(
    DateTime since,
  ) {
    return tasks
        .where(
          (task) =>
              task.runtimeVersion.equalsValue(runtimeVersion) &
              (task.finished >= since.asExpr),
        )
        .orderBy((task) => [(task.finished, Order.descending)])
        .select((task) => (task.package, task.finished))
        .stream()
        .map((e) => (package: e.$1, finished: e.$2));
  }

  Stream<({String package})> taskSelectSomePending(int limit) async* {
    final query = tasks
        .where(
          (task) =>
              task.runtimeVersion.equalsValue(runtimeVersion) &
              task.pendingAt.isBeforeValue(clock.now()),
        )
        .orderBy((task) => [(task.pendingAt, Order.ascending)])
        .select((task) => (task.package,))
        .limit(limit);
    await for (final row in query.stream()) {
      yield (package: row);
    }
  }

  /// Stores [versions] of [package].
  ///
  /// Using [oldVersions] (the currently stored values), it skips unchanged rows
  /// and deletes the ones no longer present. Omit it for a package without
  /// prior state.
  @visibleForTesting
  Future<void> updateTaskVersions(
    String package, {
    required Map<String, PackageVersionStateInfo> versions,
    Map<String, PackageVersionStateInfo> oldVersions = const {},
  }) async {
    for (final entry in versions.entries) {
      final v = entry.value;
      // Skip versions whose stored columns are unchanged: most updates only
      // touch a single version (e.g. a worker completing), while the rest of
      // the map is carried over unchanged from [oldVersions].
      final old = oldVersions[entry.key];
      if (old != null && _sameVersionRow(old, v)) {
        continue;
      }
      await taskVersions
          .upsertValue(
            runtimeVersion: runtimeVersion,
            package: package,
            version: entry.key,
            scheduledAt: v.scheduled,
            attempts: v.attempts,
            workerZone: v.zone,
            workerInstance: v.instance,
            workerToken: v.secretToken,
            hasDocs: v.docs,
            hasPana: v.pana,
            isFinished: v.finished,
          )
          .execute();
    }

    final removedVersions = oldVersions.keys.whereNot(versions.containsKey);
    for (final version in removedVersions) {
      await taskVersions
          .byKey(runtimeVersion, package, version)
          .delete()
          .execute();
    }
  }

  /// Stores [versions] of [package] (see [updateTaskVersions]) and updates the
  /// derived `pendingAt` of its [Task] row, so that the two never go out of sync.
  ///
  /// If [finished] is given, it is stored in the [Task] row too.
  Future<void> updateTaskVersionsAndPendingAt(
    String package, {
    required Map<String, PackageVersionStateInfo> versions,
    required Map<String, PackageVersionStateInfo> oldVersions,
    required DateTime lastDependencyChanged,
    DateTime? finished,
  }) async {
    final pendingAt = derivePendingAt(
      versions: versions,
      lastDependencyChanged: lastDependencyChanged,
    );
    await tasks
        .byKey(runtimeVersion, package)
        .update(
          (task, set) => finished == null
              ? set(pendingAt: pendingAt.asExpr)
              : set(pendingAt: pendingAt.asExpr, finished: finished.asExpr),
        )
        .execute();
    await updateTaskVersions(
      package,
      versions: versions,
      oldVersions: oldVersions,
    );
  }

  /// Stores [abortedTokens] of [package], skipping those unchanged from
  /// [oldAbortedTokens] and deleting the ones no longer present.
  Future<void> updateTaskAbortedTokens(
    String package, {
    required List<AbortedTokenInfo> abortedTokens,
    List<AbortedTokenInfo> oldAbortedTokens = const [],
  }) async {
    final oldExpiryByToken = {
      for (final t in oldAbortedTokens) t.token: t.expires,
    };
    for (final token in abortedTokens) {
      if (oldExpiryByToken[token.token] == token.expires) {
        continue;
      }
      await taskAbortedTokens
          .upsertValue(
            runtimeVersion: runtimeVersion,
            package: package,
            workerToken: token.token,
            expiresAt: token.expires,
          )
          .execute();
    }

    final currentTokens = abortedTokens.map((t) => t.token).toSet();
    final removedTokens = oldAbortedTokens
        .map((t) => t.token)
        .whereNot(currentTokens.contains);
    for (final token in removedTokens) {
      await taskAbortedTokens
          .byKey(runtimeVersion, package, token)
          .delete()
          .execute();
    }
  }
}

final class _CachedHashIndex {
  final HashIndex index;
  final int byteLength;
  final DateTime? expiresAt;

  _CachedHashIndex({
    required this.index,
    required this.byteLength,
    this.expiresAt,
  });
}

/// Byte-bounded per-isolate LRU cache of parsed [HashIndex] blocks.
@visibleForTesting
final class HashIndexLruCache {
  final int _maxBytes;
  final _entries = <String, _CachedHashIndex>{};
  var _currentBytes = 0;

  /// Creates an LRU cache bounded to [maxBytes] total index bytes.
  ///
  /// The [maxBytes] must be non-negative.
  HashIndexLruCache({required int maxBytes})
    : _maxBytes = RangeError.checkNotNegative(maxBytes, 'maxBytes');

  /// Total byte length of all entries currently stored in this cache.
  int get currentBytes => _currentBytes;

  /// Cached entry keys in least-recently-used to most-recently-used order.
  Iterable<String> get keys => _entries.keys;

  /// Looks up [key], promoting it to most-recently-used when present and
  /// unexpired, or returning `null` on a miss or expired entry.
  HashIndex? lookup(String key) {
    final entry = _entries.remove(key);
    if (entry == null) return null;
    if (entry.expiresAt case final expiresAt?
        when !clock.now().isBefore(expiresAt)) {
      _currentBytes -= entry.byteLength;
      return null;
    }
    // Re-insert at the tail to mark as most-recently used.
    _entries[key] = entry;
    return entry.index;
  }

  /// Stores [index] under [key] with an optional [ttl], evicting
  /// least-recently-used entries until [currentBytes] is at most `maxBytes`.
  void put(String key, HashIndex index, {Duration? ttl}) {
    if (_entries.remove(key) case final previous?) {
      _currentBytes -= previous.byteLength;
    }
    final byteLength = index.asBytes().length;
    if (byteLength > _maxBytes) return;
    final expiresAt = ttl == null ? null : clock.now().add(ttl);
    _entries[key] = _CachedHashIndex(
      index: index,
      byteLength: byteLength,
      expiresAt: expiresAt,
    );
    _currentBytes += byteLength;
    while (_currentBytes > _maxBytes && _entries.isNotEmpty) {
      final oldestKey = _entries.keys.first;
      final evicted = _entries.remove(oldestKey)!;
      _currentBytes -= evicted.byteLength;
    }
  }

  /// Removes [key] from the cache if present.
  void remove(String key) {
    if (_entries.remove(key) case final removed?) {
      _currentBytes -= removed.byteLength;
    }
  }

  /// Removes all main-index entries (`index:<package>/*`) for [package].
  void removePackage(String package) {
    final prefix = 'index:$package/';
    final keysToRemove = _entries.keys
        .where((k) => k.startsWith(prefix))
        .toList();
    for (final key in keysToRemove) {
      remove(key);
    }
  }
}
