// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:fake_gcloud/mem_datastore.dart';
import 'package:fake_gcloud/mem_storage.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/fake/backend/fake_download_counts.dart';
import 'package:pub_dev/search/handlers.dart';
import 'package:pub_dev/search/models.dart';
import 'package:pub_dev/search/sdk_mem_index.dart';
import 'package:pub_dev/search/updater.dart';
import 'package:pub_dev/service/services.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/handler_helpers.dart';
import 'package:pub_dev/shared/handlers.dart';
import 'package:pub_dev/task/cloudcompute/fakecloudcompute.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart';

final _logger = Logger('fake_search_service');

class FakeSearchService {
  final MemDatastore _datastore;
  final PrimaryDatabase _database;
  final MemStorage _storage;
  final FakeCloudCompute _cloudCompute;

  FakeSearchService(
    this._datastore,
    this._database,
    this._storage,
    this._cloudCompute,
  );

  Future<void> run({
    required IOServer server,
    required Configuration configuration,
    void Function()? onReady,
  }) async {
    await withFakeServices(
      configuration: configuration,
      datastore: _datastore,
      storage: _storage,
      cloudCompute: _cloudCompute,
      primaryDatabase: _database,
      fn: () async {
        registerSdkIndex(await createSdkMemIndex());
        final handler = wrapHandler(_logger, searchServiceHandler);
        serveRequests(server.server, (request) async {
          return (await ss.fork(() async {
                if (request.requestedUri.path == '/fake-update-all') {
                  _logger.info('Triggered update all...');
                  // ignore: invalid_use_of_visible_for_testing_member
                  await indexUpdater.updateAllPackages();
                  _logger.info('Completed update all...');
                  return shelf.Response.ok('');
                }
                return await handler(request);
              })
              as shelf.Response?)!;
        });
        _logger.info('running on port ${server.server.port}');

        await generateFakeDownloadCounts();
        // ignore: invalid_use_of_visible_for_testing_member
        await indexUpdater.updateAllPackages();
        onReady?.call();

        await ProcessSignal.sigint.watch().first;

        _logger.info('shutting down');
        await server.close();
        _logger.info('closing');
      },
    );
    _logger.info('closed');
  }
}

@visibleForTesting
Future<IOServer> setupLocalSnapshotServer() async {
  final snapshotServer = await IOServer.bind(InternetAddress.loopbackIPv4, 0);
  serveRequests(snapshotServer.server, (request) async {
    await generateFakeDownloadCounts();
    final snapshot = SearchSnapshot.fromDocuments(
      // ignore: invalid_use_of_visible_for_testing_member
      await indexUpdater.loadAllPackageDocuments(),
    );
    return jsonResponse(snapshot.toJson());
  });
  return snapshotServer;
}
