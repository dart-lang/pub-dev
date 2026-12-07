// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:http/http.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/fake/backend/fake_pub_worker.dart';
import 'package:pub_dev/fake/server/fake_analyzer_service.dart';
import 'package:pub_dev/fake/server/fake_default_service.dart';
import 'package:pub_dev/fake/server/fake_search_service.dart';
import 'package:pub_dev/fake/server/fake_storage_server.dart';
import 'package:pub_dev/fake/server/local_server_state.dart';
import 'package:pub_dev/frontend/static_files.dart';
import 'package:pub_dev/package/api_export/api_exporter.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/handlers.dart';
import 'package:pub_dev/shared/logging.dart';
import 'package:pub_dev/task/cloudcompute/fakecloudcompute.dart';
import 'package:pub_dev/tool/test_profile/importer.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart';

/// Entry point for fake server.
class FakeServerCommand extends Command {
  @override
  String get description => 'Fake server implementation.';

  @override
  String get name => 'run';

  FakeServerCommand() {
    argParser
      ..addOption(
        'port',
        defaultsTo: '8080',
        help: 'The HTTP port of the fake pub server (0 for an ephemeral port).',
      )
      ..addOption(
        'storage-port',
        defaultsTo: '8081',
        help:
            'The HTTP port for the fake storage server (0 for an ephemeral port).',
      )
      ..addOption(
        'search-port',
        defaultsTo: '8082',
        help:
            'The HTTP port for the fake search service (0 for an ephemeral port).',
      )
      ..addOption(
        'analyzer-port',
        defaultsTo: '8083',
        help:
            'The HTTP port for the fake analyzer service (0 for an ephemeral port).',
      )
      ..addOption(
        'data-file',
        help: 'The file to read and also to store the local state.',
      )
      ..addFlag(
        'watch',
        help: 'Monitor changes of local files and reload them.',
      )
      ..addFlag(
        'read-only',
        help: 'Only read the data from the data-file, do not store it.',
      );
  }

  @override
  Future<void> run() async {
    final requestedPort = int.parse(argResults!['port'] as String);
    final requestedStoragePort = int.parse(
      argResults!['storage-port'] as String,
    );
    final requestedSearchPort = int.parse(argResults!['search-port'] as String);
    final requestedAnalyzerPort = int.parse(
      argResults!['analyzer-port'] as String,
    );
    final readOnly = argResults!['read-only'] == true;
    final dataFile = argResults!['data-file'] as String?;
    final watch = argResults!['watch'] == true;

    setupDebugEnvBasedLogging();
    await updateLocalBuiltFilesIfNeeded();

    final cloudCompute = FakeCloudCompute();
    final database = await PrimaryDatabase.createAndInit();
    FakeStorageServer? storageServer;
    IOServer? pubHttpServer;
    IOServer? searchHttpServer;
    IOServer? analyzerHttpServer;

    try {
      final state = LocalServerState(database: database);
      if (dataFile != null) {
        await state.loadIfExists(dataFile);
      }

      final storage = state.storage;
      final datastore = state.datastore;

      storageServer = FakeStorageServer(storage);
      await storageServer.start(port: requestedStoragePort);
      pubHttpServer = await IOServer.bind(
        InternetAddress.loopbackIPv4,
        requestedPort,
      );
      searchHttpServer = await IOServer.bind(
        InternetAddress.loopbackIPv4,
        requestedSearchPort,
      );
      analyzerHttpServer = await IOServer.bind(
        InternetAddress.loopbackIPv4,
        requestedAnalyzerPort,
      );

      final boundPort = pubHttpServer.server.port;
      final boundStoragePort = storageServer.port!;
      final boundSearchPort = searchHttpServer.server.port;
      final boundAnalyzerPort = analyzerHttpServer.server.port;

      final pubServer = FakePubServer(
        datastore,
        database,
        storage,
        cloudCompute,
        watch: watch,
      );
      final searchService = FakeSearchService(
        datastore,
        database,
        storage,
        cloudCompute,
      );
      final analyzerService = FakeAnalyzerService(
        datastore,
        database,
        storage,
        cloudCompute,
      );

      final configuration = Configuration.fakePubServer(
        frontendPort: boundPort,
        storageBaseUrl: 'http://localhost:$boundStoragePort',
        searchPort: boundSearchPort,
      );

      Future<shelf.Response> _updateUpstream(int port) async {
        final rs = await post(
          Uri.parse('http://localhost:$port/fake-update-all'),
        );
        if (rs.statusCode == 200) {
          return shelf.Response.ok('OK');
        } else {
          return shelf.Response(
            503,
            body: 'Upstream service ($port) returned ${rs.statusCode}.',
          );
        }
      }

      Future<shelf.Response> forwardUpdatesHandler(shelf.Request rq) async {
        if (rq.method.toUpperCase() == 'POST' &&
            rq.requestedUri.path == '/fake-test-profile') {
          return await _chainHandlers([
            () => _testProfile(rq),
            () => _updateUpstream(boundSearchPort),
          ]);
        }
        if (rq.requestedUri.path == '/fake-update-all') {
          return await _chainHandlers([
            () => _updateUpstream(boundAnalyzerPort),
            () => _updateUpstream(boundSearchPort),
          ]);
        }
        if (rq.requestedUri.path == '/fake-update-analyzer') {
          return await _updateUpstream(boundAnalyzerPort);
        }
        if (rq.requestedUri.path == '/fake-update-search') {
          return await _updateUpstream(boundSearchPort);
        }
        if (rq.requestedUri.path == '/fake-gcp-token') {
          final email = rq.requestedUri.queryParameters['email'];
          final audience = rq.requestedUri.queryParameters['audience'];
          return jsonResponse({
            // ignore: invalid_use_of_visible_for_testing_member
            'token': createFakeServiceAccountToken(
              email: email!,
              audience: audience,
            ),
          });
        }
        return shelf.Response.notFound('Not Found.');
      }

      final pubReady = Completer<void>();
      final searchReady = Completer<void>();
      final analyzerReady = Completer<void>();
      unawaited(
        Future.wait([
          pubReady.future,
          searchReady.future,
          analyzerReady.future,
        ]).then((_) {
          print(
            'running on port $boundPort '
            '(storage: $boundStoragePort, '
            'search: $boundSearchPort, '
            'analyzer: $boundAnalyzerPort)',
          );
        }),
      );

      await Future.wait([
        pubServer.run(
          server: pubHttpServer,
          configuration: configuration,
          extraHandler: forwardUpdatesHandler,
          onReady: pubReady.complete,
        ),
        searchService.run(
          server: searchHttpServer,
          configuration: configuration,
          onReady: searchReady.complete,
        ),
        analyzerService.run(
          server: analyzerHttpServer,
          configuration: configuration,
          onReady: analyzerReady.complete,
        ),
      ], eagerError: true);

      if (!readOnly && dataFile != null) {
        print('Storing state in $dataFile...');
        await state.save(dataFile);
      }
    } finally {
      await Future.wait([
        if (pubHttpServer != null) pubHttpServer.close(),
        if (searchHttpServer != null) searchHttpServer.close(),
        if (analyzerHttpServer != null) analyzerHttpServer.close(),
        if (storageServer != null) storageServer.close(),
      ]);
      await database.close();
    }
    print('Server processes completed.');
  }
}

Future<shelf.Response> _testProfile(shelf.Request rq) async {
  final map = json.decode(await rq.readAsString()) as Map<String, dynamic>;
  final profile = TestProfile.fromJson(
    map['testProfile'] as Map<String, dynamic>,
  );
  // ignore: invalid_use_of_visible_for_testing_member
  await importProfile(profile: profile);
  final analysis = (map['analysis'] as String?) ?? 'fake';
  await apiExporter.synchronizeExportedApi();
  await processTaskFakeLocalOrWorker(analysis);
  return shelf.Response.ok('{}');
}

typedef RequestHandler = Future<shelf.Response> Function();

Future<shelf.Response> _chainHandlers(List<RequestHandler> handlers) async {
  late shelf.Response last;
  for (final h in handlers) {
    last = await h();
    if (last.statusCode != 200) return last;
  }
  return last;
}
