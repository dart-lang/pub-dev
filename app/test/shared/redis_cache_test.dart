// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:logging/logging.dart';
import 'package:neat_cache/cache_provider.dart';
import 'package:pub_dev/shared/redis_cache.dart';
import 'package:test/test.dart';

void main() {
  group('ConnectionRefreshingCacheProvider read timeout logging', () {
    late List<LogRecord> records;
    late StreamSubscription<LogRecord> subscription;

    setUp(() {
      records = [];
      subscription = Logger.root.onRecord
          .where((r) => r.loggerName == 'rediscache')
          .listen(records.add);
    });

    tearDown(() => subscription.cancel());

    ConnectionRefreshingCacheProvider<String> connect(
      FakeAsync async,
      Future<String?> Function(String key) onGet,
    ) {
      late ConnectionRefreshingCacheProvider<String> provider;
      unawaited(
        ConnectionRefreshingCacheProvider.connect<String>(
          () async => _FakeCacheProvider(onGet),
        ).then((p) => provider = p),
      );
      async.flushMicrotasks();
      return provider;
    }

    test('fast reads return values without logging', () {
      fakeAsync((async) {
        final provider = connect(
          async,
          (key) => Future<String?>.value('value:$key'),
        );

        String? result;
        unawaited(
          provider
              .get('rv-2026.12.14/package-visible/http')
              .then((v) => result = v),
        );
        async.elapse(Duration(seconds: 20));
        expect(records, isEmpty);
        expect(result, 'value:rv-2026.12.14/package-visible/http');

        unawaited(provider.close());
        async.flushMicrotasks();
        expect(records, isEmpty);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('aggregates read timeouts per window without logging keys', () {
      fakeAsync((async) {
        final pending = <Completer<String?>>[];
        final provider = connect(async, (_) {
          final c = Completer<String?>();
          pending.add(c);
          return c.future;
        });

        final results = <String?>[];
        for (final key in [
          'rv-2026.12.14/package-visible/http',
          'rv-2026.12.14/account-usersession/secret-session-token',
          'rv-2026.12.14/user-uploader-of-packages/alice@example.com',
        ]) {
          unawaited(provider.get(key).then(results.add));
        }

        async.elapse(Duration(milliseconds: 300));
        expect(results, [null, null, null]);
        expect(records, isEmpty);

        // Settle the late underlying reads (including an error) so in-flight
        // tracking decrements without unhandled errors.
        pending.first.completeError(StateError('late failure'));
        for (final c in pending.skip(1)) {
          c.complete('late');
        }
        async.flushMicrotasks();

        async.elapse(Duration(seconds: 10));
        expect(records, hasLength(1));
        expect(records.single.level, Level.WARNING);
        expect(
          records.single.message,
          'Redis read timeouts: count=3, timeoutMs=300, maxElapsedMs=300, '
          'maxInFlight=3, firstAt=2026-12-14T12:00:00.300Z',
        );

        // A later timeout delayed by a blocked event loop starts a fresh window
        // with maxInFlight reset to 1 and maxElapsedMs reflecting the delay.
        unawaited(provider.get('rv-2026.12.14/task-result/blob/doc.html'));
        async.elapseBlocking(Duration(milliseconds: 450));
        async.elapse(Duration(seconds: 10));
        expect(records, hasLength(2));
        expect(
          records.last.message,
          'Redis read timeouts: count=1, timeoutMs=300, maxElapsedMs=450, '
          'maxInFlight=1, firstAt=2026-12-14T12:00:10.750Z',
        );

        unawaited(provider.close());
        async.flushMicrotasks();
        expect(async.pendingTimers, isEmpty);
      }, initialTime: DateTime.utc(2026, 12, 14, 12));
    });

    test('flushes summary in the provider creation zone, not request zone', () {
      fakeAsync((async) {
        final provider = connect(async, (_) => Completer<String?>().future);

        runZoned(
          () => unawaited(provider.get('rv-2026.12.14/package-visible/http')),
          zoneValues: {#requestTrace: 'trace-123'},
        );
        async.elapse(Duration(seconds: 11));

        expect(records, hasLength(1));
        expect(records.single.zone?[#requestTrace], isNull);

        unawaited(provider.close());
        async.flushMicrotasks();
      });
    });

    test('close flushes buffered timeouts and ignores later expirations', () {
      fakeAsync((async) {
        final provider = connect(async, (_) => Completer<String?>().future);

        unawaited(provider.get('rv-2026.12.14/package-visible/http'));
        async.elapse(Duration(milliseconds: 300));
        expect(records, isEmpty);

        unawaited(provider.get('rv-2026.12.14/package-visible/retry'));
        unawaited(provider.close());
        async.flushMicrotasks();
        expect(records, hasLength(1));
        expect(records.single.message, contains('count=1'));

        async.elapse(Duration(seconds: 20));
        expect(records, hasLength(1));
        expect(async.pendingTimers, isEmpty);
      });
    });
  });
}

final class _FakeCacheProvider implements CacheProvider<String> {
  final Future<String?> Function(String key) _onGet;

  _FakeCacheProvider(this._onGet);

  @override
  Future<String?> get(String key) => _onGet(key);

  @override
  Future<void> set(String key, String value, [Duration? ttl]) async {}

  @override
  Future<void> purge(String key) async {}

  @override
  Future<void> close() async {}
}
