// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;
import 'package:postgres/postgres.dart';
import 'package:pub_dev/database/migration.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/service/secret/backend.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/env_config.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:retry/retry.dart';
// ignore: implementation_imports
import 'package:typed_sql/src/adapter/adapter.dart' show Executor, QueryResult;
import 'package:typed_sql/typed_sql.dart';

final _logger = Logger('database');
final _random = Random.secure();

/// Sets the primary database service.
void registerPrimaryDatabase(PrimaryDatabase database) =>
    ss.register(#_primaryDatabase, database);

/// The active primary database service.
PrimaryDatabase get primaryDatabase => _lookupPrimaryDatabase()!;

PrimaryDatabase? _lookupPrimaryDatabase() =>
    ss.lookup(#_primaryDatabase) as PrimaryDatabase?;

/// Access to the primary database connection and object mapping.
class PrimaryDatabase {
  final Pool _pg;
  final Future<void> Function()? _closeFn;

  PrimaryDatabase._(this._pg, this._closeFn);

  late final _adapter = DatabaseAdapter.postgres(_pg);
  late final _serializableAdapter = _IsolationAdapter(_adapter, always: true);
  late final _zoneAdapter = _IsolationAdapter(_adapter, always: false);
  late final _dialect = SqlDialect.postgres();
  late final _db = Database<PrimarySchema>(_zoneAdapter, _dialect);

  /// The underlying database adapter for testing.
  @visibleForTesting
  DatabaseAdapter get adapterForTesting => _adapter;

  /// The adapter that opens transactions with SERIALIZABLE isolation level,
  /// for testing.
  @visibleForTesting
  DatabaseAdapter get serializableAdapterForTesting => _serializableAdapter;

  /// Gets the connection string either from the environment variable or from
  /// the secret backend, connects to it and registers the primary database
  /// service in the current scope.
  static Future<void> tryRegisterInScope() async {
    try {
      if (_lookupPrimaryDatabase() != null) {
        // Already initialized, must be in a local test environment.
        assert(activeConfiguration.isFakeOrTest);
        return;
      }
      final connectionString =
          envConfig.pubPostgresUrl ??
          (await secretBackend.lookup(SecretKey.databaseConnectionString));
      final database = await createAndInit(url: connectionString);
      registerPrimaryDatabase(database);
      ss.registerScopeExitCallback(database.close);
    } on PgException catch (e, st) {
      if (envConfig.isRunningInCloud) {
        // ignore setup issues for now
        _logger.warning('Could not connect to Postgresql database.', e, st);
      } else {
        rethrow;
      }
    } on DatabaseException catch (e, st) {
      if (envConfig.isRunningInCloud) {
        // ignore setup issues for now
        _logger.warning('Could not initialize typed_sql.', e, st);
      } else {
        rethrow;
      }
    }
  }

  /// Creates and initializes a [PrimaryDatabase] instance.
  ///
  /// When [url] is not provided, it falls back to `PUB_POSTGRES_URL` if set, or
  /// starts a new local postgresql instance (or connects to an existing one).
  ///
  /// When NOT running in the AppEngine environment (e.g. testing or local fake),
  /// the initilization will create a new database, which will be dropped when the
  /// [close] method is called.
  static Future<PrimaryDatabase> createAndInit({String? url}) async {
    url ??= envConfig.pubPostgresUrl;
    // The scope-specific custom database. We are creating a custom database for
    // each test run, in order to provide full isolation, however, this must not
    // be used in Appengine.
    String? customDb;
    if (url == null) {
      (url, customDb) = await _startOrUseLocalPostgresInDocker();
    }
    if (customDb == null && !envConfig.isRunningInCloud) {
      customDb = await _createCustomDatabase(url);
    }

    final originalUrl = url;
    if (customDb != null) {
      if (envConfig.isRunningInCloud) {
        throw StateError('Should not use custom database inside AppEngine.');
      }

      url = Uri.parse(url).replace(path: customDb).toString();
    }

    Future<void> closeFn() async {
      if (customDb != null) {
        await _dropCustomDatabase(originalUrl, customDb);
      }
    }

    url = _expandConnectionUrl(url);
    final db = PrimaryDatabase._(Pool.withUrl(url), closeFn);

    await retry(
      () async {
        await db._migrateSchema();
      },
      maxAttempts: 3,
      retryIf: (e) => e is DatabaseException,
    );
    return db;
  }

  Future<void> close() async {
    await _adapter.close();
    await _pg.close();
    if (_closeFn != null) {
      await _closeFn();
    }
  }

  Future<void> _migrateSchema() async {
    final migrationDb = Database<SchemaMigrationSchema>(
      _serializableAdapter,
      SqlDialect.postgres(),
    );

    // create migration_schema table (if not exists)
    // TODO(https://github.com/google/dart-neats/issues/348): use the output as-is after typed_sql supports it
    final createSql = createSchemaMigrationSchemaTables(
      _dialect,
    ).replaceFirst('CREATE TABLE "', 'CREATE TABLE IF NOT EXISTS "');
    await _pg.execute(createSql);

    // Read SQL migration files
    final files = Directory('migrations')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.sql'))
        .toList();
    files.sort((a, b) => a.path.compareTo(b.path));
    final scripts = files
        .map((f) => (name: p.basename(f.path), content: f.readAsStringSync()))
        .toList();

    await migrateScripts(
      target: _serializableAdapter,
      table: migrationDb.schemaMigrations,
      schemaName: 'pub-dev-primary',
      scripts: scripts,
    );
  }

  @visibleForTesting
  Future<String> verifyConnection() async {
    final rs = await _pg.execute('SELECT current_database();');
    if (rs.length != 1) {
      throw StateError('Connection is not returning expected rows.');
    }
    return rs.single.single as String;
  }

  Future<List<String>> _listTables() async {
    final rs = await _pg.execute(
      'SELECT table_name FROM information_schema.tables '
      "WHERE table_schema = 'public' AND table_type = 'BASE TABLE' "
      'ORDER BY table_name;',
    );
    return rs.map((r) => r[0] as String).toList();
  }

  Future<Set<String>> _listJsonColumns(String table) async {
    final rs = await _pg.execute(
      'SELECT column_name FROM information_schema.columns '
      "WHERE table_schema = 'public' AND table_name = \$1 "
      "AND data_type IN ('json', 'jsonb');",
      parameters: [table],
    );
    return rs.map((r) => r[0] as String).toSet();
  }

  /// Exports all rows from the database as JSON lines.
  ///
  /// Each line is a JSON object with `table` and `row` keys.
  Future<void> exportRows(StringSink sink) async {
    final tables = await _listTables();
    for (final table in tables) {
      final rs = await _pg.execute(
        'SELECT row_to_json(t)::text FROM "$table" t;',
      );
      for (final row in rs) {
        sink.writeln(json.encode({'table': table, 'row': row[0] as String}));
      }
    }
  }

  /// Imports rows from JSON lines previously exported by [exportRows].
  ///
  /// Foreign key triggers are disabled during import so that row order
  /// does not matter.
  Future<void> importRows(Iterable<String> lines) async {
    if (lines.isEmpty) return;
    final tables = await _listTables();
    for (final table in tables) {
      await _pg.execute('ALTER TABLE "$table" DISABLE TRIGGER ALL;');
    }
    final jsonColumns = <String, Set<String>>{};
    try {
      for (final line in lines) {
        if (line.isEmpty) continue;
        final map = json.decode(line) as Map<String, dynamic>;
        final table = map['table'] as String;
        final row = json.decode(map['row'] as String) as Map<String, dynamic>;
        final jsonCols = jsonColumns[table] ??= await _listJsonColumns(table);
        final cols = row.keys.map((c) => '"$c"').join(', ');
        final placeholders = row.keys.indexed
            .map(
              (e) => jsonCols.contains(e.$2)
                  ? '\$${e.$1 + 1}::text::jsonb'
                  : '\$${e.$1 + 1}',
            )
            .join(', ');
        await _pg.execute(
          'INSERT INTO "$table" ($cols) VALUES ($placeholders) '
          'ON CONFLICT DO NOTHING;',
          parameters: row.entries
              .map(
                (e) => jsonCols.contains(e.key) && e.value != null
                    ? json.encode(e.value)
                    : e.value,
              )
              .toList(),
        );
      }
    } finally {
      for (final table in tables) {
        await _pg.execute('ALTER TABLE "$table" ENABLE TRIGGER ALL;');
      }
    }
  }

  // TODO: remove this debug once we have deployed this feature.
  Future<Map> debug() async {
    try {
      final migrationDb = Database<SchemaMigrationSchema>(
        _adapter,
        SqlDialect.postgres(),
      );
      return {
        'schema_migrations': (await migrationDb.schemaMigrations.fetch())
            .map(
              (e) => [
                e.schemaName,
                e.scriptName,
                e.scriptSha256,
                e.executedAt.toIso8601String(),
              ],
            )
            .toList(),
      };
    } catch (e, st) {
      return {'error': e.toString(), 'st': st.toString()};
    }
  }
}

/// Opens SERIALIZABLE transactions, leaving everything else at the default level.
///
/// With `always` each transaction is serializable. Otherwise only the ones
/// opened inside a zone marked by [_serializableTxKey] (see
/// `PrimaryDatabaseExt.transactWithRetry`).
///
/// Nested transactions (savepoints) are opened on the [Executor] and do not
/// reach this adapter, as `SET TRANSACTION` is only valid as the first
/// statement of a transaction.
final class _IsolationAdapter extends DatabaseAdapter {
  final DatabaseAdapter _inner;
  final bool _always;
  _IsolationAdapter(this._inner, {required bool always}) : _always = always;

  @override
  Future<T> transact<T>(Future<T> Function(Executor tx) fn) async {
    final serializable = _always || Zone.current[_serializableTxKey] == true;
    return _inner.transact((tx) async {
      if (serializable) {
        await tx.script('SET TRANSACTION ISOLATION LEVEL SERIALIZABLE');
      }
      return fn(tx);
    });
  }

  @override
  Future<void> close({bool force = false}) async {
    return await _inner.close(force: force);
  }

  @override
  Future<QueryResult> execute(String sql, List<Object?> params) async {
    return await _inner.execute(sql, params);
  }

  @override
  Stream<RowReader> query(String sql, List<Object?> params) {
    return _inner.query(sql, params);
  }

  @override
  Stream<RowReader> queryMany(String sql, Iterable<List<Object?>> paramsList) {
    return _inner.queryMany(sql, paramsList);
  }

  @override
  Future<void> script(String sql) async {
    return await _inner.script(sql);
  }
}

/// Streams all rows of a table (or complex query) using keyset ("seek") pagination,
/// limiting the lock time the database connection (and the table access) is being
/// used, and also limiting the amount of entries read in a single batch.
///
/// Repeatedly calls [fetchPage] with the running cursor value (starting at
/// [initialCursor]) inside [PrimaryDatabaseExt.withRetry], strictly greater
/// than the given cursor, ordered ascending by that same column.
/// [cursorOf] extracts the cursor value from a row to advance to the next page.
/// Iteration stops the first time [fetchPage] returns an empty list.
///
/// Unlike `OFFSET`-based pagination, this stays correct if rows are
/// inserted/updated/deleted elsewhere in the table while iterating, and it
/// never holds more than one page in memory.
Stream<R> fetchAllPaginated<R, C>({
  required C initialCursor,
  required Future<List<R>> Function(
    Database<PrimarySchema> db,
    C after,
    int batchSize,
  )
  fetchPage,
  required C Function(R row) cursorOf,
  int batchSize = 100,
}) async* {
  var cursor = initialCursor;
  for (;;) {
    final rows = await primaryDatabase.withRetry(
      (db) => fetchPage(db, cursor, batchSize),
    );
    if (rows.isEmpty) {
      return;
    }
    yield* Stream.fromIterable(rows);
    cursor = cursorOf(rows.last);
  }
}

/// Expand the connection URL to override default parameters, unless specified in the provided URL.
String _expandConnectionUrl(String url) {
  final uri = Uri.parse(url.trim());
  return uri
      .replace(
        queryParameters: {
          // replace connections after an hour (value is in seconds)
          'max_connection_age': '3600',
          'max_connection_count': '8',
          ...uri.queryParameters.map(
            (k, v) => MapEntry(k, v.toString().trim()),
          ),
        },
      )
      .toString();
}

Future<(String, String?)> _startOrUseLocalPostgresInDocker() async {
  // sanity check
  if (envConfig.isRunningInCloud) {
    throw StateError('Missing connection URL in Appengine environment.');
  }

  // the default connection URL for local server
  final url = Uri(
    scheme: 'postgresql',
    path: 'postgres',
    userInfo: 'postgres:postgres',
    queryParameters: {
      'host': '.dart_tool/postgresql/run/.s.PGSQL.5432',
      'sslmode': 'disable',
    },
  ).toString();

  try {
    // try opening the connection
    final customDb = await _createCustomDatabase(url);
    return (url, customDb);
  } catch (_) {
    // on failure start the local server
    final pr = await Process.run('tool/start-local-postgres.sh', []);
    if (pr.exitCode != 0) {
      throw StateError(
        'Unexpect exit code from tool/start-local-postgres.sh\n${pr.stderr}',
      );
    }
    // The socket file may be present sooner than the server is accepting connections.
    // This arbitrary wait is probably enough to have a working server at this point.
    await Future.delayed(Duration(seconds: 2));
  }
  return (url, null);
}

int _customDbCount = 0;

Future<String> _createCustomDatabase(String url) async {
  _customDbCount++;
  final dbName =
      'fake_pub_${pid.toRadixString(36)}'
      '${_customDbCount.toRadixString(36)}'
      '${clock.now().millisecondsSinceEpoch.toRadixString(36)}'
      '${_random.nextInt(1 << 32).toRadixString(36)}';
  final conn = Pool.withUrl(url);
  await conn.execute('CREATE DATABASE "$dbName";');
  await conn.close(force: true);
  return dbName;
}

Future<void> _dropCustomDatabase(String url, String dbName) async {
  final conn = Pool.withUrl(url);
  await conn.execute('DROP DATABASE "$dbName";');
  await conn.close(force: true);
}

final _retryKey = #dbRetryKey;

/// Marks the zone of an open transaction: `true` if it is serializable.
final _serializableTxKey = #dbSerializableTx;

extension PrimaryDatabaseExt on PrimaryDatabase {
  /// Runs [fn] in a retry block (without wrapping it in a transaction).
  ///
  /// The retry block is tracked with a [Zone], and if multiple retries are embeded
  /// (with or without transaction), only the outermost block will be retried.
  ///
  /// The call is retried on [DatabaseException] (such as a broken connection,
  /// deadlock, constraint, or query-related error), except for
  /// [DatabaseConnectionTimeoutException] (including when wrapped as
  /// [TransactionAbortedException.reason]), because a timed-out attempt has
  /// already waited for the full connection or query timeout and retrying
  /// amplifies pool contention.
  ///
  /// If an [Error] or [ResponseException] is thrown inside a transaction, it is
  /// rethrown without retrying [fn].
  Future<K> withRetry<K>(
    Future<K> Function(Database<PrimarySchema> db) fn,
  ) async {
    return await _withRetryZone(fn);
  }

  /// Runs [fn] in a transaction with retry block.
  ///
  /// The retry block is tracked with a [Zone], and if multiple retries are embeded
  /// (with or without transaction), only the outermost block will be retried.
  ///
  /// The call is retried on [DatabaseException] (such as a broken connection,
  /// deadlock, constraint, or query-related error), except for
  /// [DatabaseConnectionTimeoutException] (including when wrapped as
  /// [TransactionAbortedException.reason]), because a timed-out attempt has
  /// already waited for the full connection or query timeout and retrying
  /// amplifies pool contention.
  ///
  /// If an [Error] or [ResponseException] is thrown inside a transaction, it is
  /// rethrown without retrying [fn].
  ///
  /// The transaction uses the default isolation level, unless [serializable] is
  /// set. Use it for transactions that create or change significant user,
  /// package or publisher data.
  ///
  /// Nested calls share the outermost transaction (and its isolation level), so
  /// a [serializable] call inside a non-serializable transaction throws a
  /// [StateError] instead of silently running at the lower level.
  Future<K> transactWithRetry<K>(
    Future<K> Function(Database<PrimarySchema> db) fn, {
    bool serializable = false,
  }) async {
    // The zone value is only set inside a transaction, and it is kept
    // unchanged by nested calls.
    final outer = Zone.current[_serializableTxKey] as bool?;
    if (serializable && outer == false) {
      throw StateError(
        'Serializable transaction requested inside a non-serializable one.',
      );
    }
    return await _withRetryZone(
      (db) => runZoned(
        () => db.transact(() => fn(db)),
        zoneValues: {_serializableTxKey: outer ?? serializable},
      ),
    );
  }

  /// Executes the DDL [sql] in a transaction that is **always** rolled back.
  ///
  /// Returns `null` if the script ran without errors, otherwise the error
  /// message. Nothing is persisted either way.
  ///
  /// Locks are held until the rollback, hence the short `lock_timeout`: if the
  /// affected tables are busy, the script fails fast instead of blocking
  /// other queries.
  Future<String?> migrateDryRun(String sql) async {
    try {
      await _adapter.transact<void>((tx) async {
        await tx.script(
          "SET LOCAL lock_timeout = '3s';\n"
          "SET LOCAL statement_timeout = '30s';\n"
          '$sql',
        );
        throw _DryRunRollback();
      });
    } on TransactionAbortedException catch (e) {
      if (e.reason is _DryRunRollback) {
        return null;
      }
      return e.reason.toString();
    } on DatabaseException catch (e) {
      return e.toString();
    }
    // Unreachable: the transaction body always throws.
    throw StateError('Dry-run transaction was not rolled back.');
  }

  Future<K> _withRetryZone<K>(
    Future<K> Function(Database<PrimarySchema> db) fn,
  ) async {
    if (Zone.current[_retryKey] == null) {
      return await Zone.current.fork(zoneValues: {_retryKey: true}).run(
        () async {
          return await retry(
            () async {
              try {
                return await fn(_db);
              } on TransactionAbortedException catch (e, st) {
                final inner = e.reason;
                if (inner is Error || inner is ResponseException) {
                  Error.throwWithStackTrace(inner, st);
                }
                rethrow;
              }
            },
            maxAttempts: 3,
            retryIf: _shouldRetryDatabaseException,
          );
        },
      );
    } else {
      return await fn(_db);
    }
  }
}

/// Returns whether [PrimaryDatabaseExt._withRetryZone] should retry after [e].
bool _shouldRetryDatabaseException(Exception e) {
  if (e is! DatabaseException) return false;
  Exception inner = e;
  while (inner is TransactionAbortedException) {
    inner = inner.reason;
  }
  return inner is! DatabaseConnectionTimeoutException;
}

/// Thrown to roll back the transaction in [PrimaryDatabaseExt.migrateDryRun].
final class _DryRunRollback implements Exception {}
