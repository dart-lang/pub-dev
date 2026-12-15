// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:clock/clock.dart';
import 'package:pub_dev/admin/actions/actions.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/shared/versions.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../shared/test_services.dart';

void main() {
  group('Retry zone - without transaction', () {
    testWithProfile(
      'retry returns value',
      fn: () async {
        int count = 0;
        final rs = await primaryDatabase.withRetry((db) async {
          count++;
          return 2;
        });
        expect(count, 1);
        expect(rs, 2);
      },
    );

    testWithProfile(
      'ResponseException is not retried',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.withRetry((db) async {
            count++;
            throw NotFoundException('');
          }),
          throwsA(isA<NotFoundException>()),
        );
        expect(count, 1);
      },
    );

    testWithProfile(
      'DatabaseConnectionTimeoutException is not retried',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.withRetry((db) async {
            count++;
            throw _FakeConnectionTimeoutException();
          }),
          throwsA(isA<DatabaseConnectionTimeoutException>()),
        );
        expect(count, 1);
      },
    );

    testWithProfile(
      'DatabaseConnectionBrokenException is retried 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.withRetry((db) async {
            count++;
            throw _FakeConnectionBrokenException();
          }),
          throwsA(isA<DatabaseConnectionBrokenException>()),
        );
        expect(count, 3);
      },
    );

    testWithProfile(
      'retried 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.withRetry((db) async {
            count++;
            await db.insertBadData();
          }),
          throwsA(isA<DatabaseException>()),
        );
        expect(count, 3);
      },
    );

    testWithProfile(
      'embedded exception is retried only 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.withRetry((db) async {
            await primaryDatabase.withRetry((db) async {
              count++;
              await db.insertBadData();
            });
          }),
          throwsA(isA<DatabaseException>()),
        );
        expect(count, 3);
      },
    );

    testWithProfile(
      'embedded transaction is retried only 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.withRetry((db) async {
            await primaryDatabase.transactWithRetry((db) async {
              count++;
              await db.insertBadData();
            });
          }),
          throwsA(isA<DatabaseException>()),
        );
        expect(count, 3);
      },
    );
  });

  group('Retry zone - with transaction', () {
    testWithProfile(
      'transactWithRetry returns value',
      fn: () async {
        int count = 0;
        final rs = await primaryDatabase.transactWithRetry((db) async {
          count++;
          return 2;
        });
        expect(count, 1);
        expect(rs, 2);
      },
    );

    testWithProfile(
      'ResponseException is not retried',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            count++;
            throw NotFoundException('');
          }),
          throwsA(isA<NotFoundException>()),
        );
        expect(count, 1);
      },
    );

    testWithProfile(
      'DatabaseConnectionTimeoutException is not retried',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            count++;
            throw _FakeConnectionTimeoutException();
          }),
          throwsA(
            isA<TransactionAbortedException>().having(
              (e) => e.reason,
              'reason',
              isA<DatabaseConnectionTimeoutException>(),
            ),
          ),
        );
        expect(count, 1);
      },
    );

    testWithProfile(
      'nested DatabaseConnectionTimeoutException is not retried',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            await primaryDatabase.transactWithRetry((db) async {
              count++;
              throw _FakeConnectionTimeoutException();
            });
          }),
          throwsA(isA<TransactionAbortedException>()),
        );
        expect(count, 1);
      },
    );

    testWithProfile(
      'DatabaseConnectionBrokenException is retried 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            count++;
            throw _FakeConnectionBrokenException();
          }),
          throwsA(
            isA<TransactionAbortedException>().having(
              (e) => e.reason,
              'reason',
              isA<DatabaseConnectionBrokenException>(),
            ),
          ),
        );
        expect(count, 3);
      },
    );

    testWithProfile(
      'retried 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            count++;
            await db.insertBadData();
          }),
          throwsA(isA<DatabaseException>()),
        );
        expect(count, 3);
      },
    );

    testWithProfile(
      'embedded exception is retried only 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            await primaryDatabase.transactWithRetry((db) async {
              count++;
              await db.insertBadData();
            });
          }),
          throwsA(isA<DatabaseException>()),
        );
        expect(count, 3);
      },
    );

    testWithProfile(
      'embedded non-transaction is retried only 3 times',
      fn: () async {
        int count = 0;

        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            await primaryDatabase.withRetry((db) async {
              count++;
              await db.insertBadData();
            });
          }),
          throwsA(isA<DatabaseException>()),
        );
        expect(count, 3);
      },
    );
  });

  group('Retry zone - transaction isolation level', () {
    Future<String> isolationLevel(DatabaseAdapter adapter) async {
      return await adapter.transact((tx) async {
        final rows = await tx
            .query('SHOW transaction_isolation', [])
            .map((r) => r.readString()!)
            .toList();
        return rows.single;
      });
    }

    testWithProfile(
      'default adapter uses the default isolation level',
      fn: () async {
        expect(
          await isolationLevel(primaryDatabase.adapterForTesting),
          'read committed',
        );
      },
    );

    testWithProfile(
      'serializable adapter uses serializable isolation level',
      fn: () async {
        expect(
          await isolationLevel(primaryDatabase.serializableAdapterForTesting),
          'serializable',
        );
      },
    );

    testWithProfile(
      'transactWithRetry is serializable only when opted in',
      fn: () async {
        // the marker read by the isolation adapter when opening the transaction
        Object? marker() => Zone.current[#dbSerializableTx];
        expect(marker(), isNull);
        expect(
          await primaryDatabase.transactWithRetry((db) async => marker()),
          false,
        );
        expect(
          await primaryDatabase.transactWithRetry(
            serializable: true,
            (db) async => marker(),
          ),
          true,
        );
        expect(marker(), isNull);
      },
    );

    testWithProfile(
      'nested transactWithRetry keeps the outer isolation level',
      fn: () async {
        expect(
          await primaryDatabase.transactWithRetry(
            serializable: true,
            (db) => primaryDatabase.transactWithRetry((db) async {
              return Zone.current[#dbSerializableTx];
            }),
          ),
          true,
        );
        await expectLater(
          primaryDatabase.transactWithRetry(
            (db) => primaryDatabase.transactWithRetry(
              serializable: true,
              (db) async {},
            ),
          ),
          throwsA(isA<StateError>()),
        );
      },
    );

    testWithProfile(
      'transactions of the same connection pool remain independent',
      fn: () async {
        // a serializable transaction must not leak its level to the next one
        await isolationLevel(primaryDatabase.serializableAdapterForTesting);
        expect(
          await isolationLevel(primaryDatabase.adapterForTesting),
          'read committed',
        );
      },
    );
  });

  group('Retry zone - embedded calls share the transaction', () {
    Future<void> insertTask(Database<PrimarySchema> db, String package) => db
        .tasks
        .insert(
          runtimeVersion: runtimeVersion.asExpr,
          package: package.asExpr,
          pendingAt: clock.now().asExpr,
          lastDependencyChanged: clock.now().asExpr,
          finished: clock.now().asExpr,
        )
        .execute();

    Future<int> countTasks(Database<PrimarySchema> db, String package) async {
      final rows = await db.tasks
          .where((t) => t.package.equalsValue(package))
          .select((t) => (t.package,))
          .fetch();
      return rows.length;
    }

    testWithProfile(
      'withRetry inside transactWithRetry sees uncommitted writes',
      fn: () async {
        await primaryDatabase.transactWithRetry((db) async {
          await insertTask(db, 'foo');
          final count = await primaryDatabase.withRetry(
            (db2) => countTasks(db2, 'foo'),
          );
          expect(count, 1);
        });
        expect(
          await primaryDatabase.withRetry((db) => countTasks(db, 'foo')),
          1,
        );
      },
    );

    testWithProfile(
      'transactWithRetry inside transactWithRetry sees uncommitted writes',
      fn: () async {
        await primaryDatabase.transactWithRetry((db) async {
          await insertTask(db, 'foo');
          final count = await primaryDatabase.transactWithRetry(
            (db2) => countTasks(db2, 'foo'),
          );
          expect(count, 1);
        });
      },
    );

    testWithProfile(
      'write in embedded withRetry is rolled back with the outer transaction',
      fn: () async {
        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            await primaryDatabase.withRetry((db2) => insertTask(db2, 'foo'));
            throw NotFoundException('rollback');
          }),
          throwsA(isA<NotFoundException>()),
        );
        expect(
          await primaryDatabase.withRetry((db) => countTasks(db, 'foo')),
          0,
        );
      },
    );

    testWithProfile(
      'write in embedded transactWithRetry is rolled back with the outer one',
      fn: () async {
        await expectLater(
          () async => await primaryDatabase.transactWithRetry((db) async {
            await primaryDatabase.transactWithRetry(
              (db2) => insertTask(db2, 'foo'),
            );
            throw NotFoundException('rollback');
          }),
          throwsA(isA<NotFoundException>()),
        );
        expect(
          await primaryDatabase.withRetry((db) => countTasks(db, 'foo')),
          0,
        );
      },
    );
  });
}

final class _FakeConnectionTimeoutException
    extends DatabaseConnectionTimeoutException {}

final class _FakeConnectionBrokenException
    extends DatabaseConnectionBrokenException {}

extension on Database<PrimarySchema> {
  Future<void> insertBadData() => taskDependencies
      .insert(
        runtimeVersion: 'x'.asExpr,
        package: 'pkg'.asExpr,
        dependency: 'dep'.asExpr,
      )
      .execute();
}
