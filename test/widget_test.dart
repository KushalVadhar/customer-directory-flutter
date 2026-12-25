import 'dart:async';
import 'package:customer_directory/main.dart';
import 'package:customer_directory/providers/preferences.dart';
import 'package:customer_directory/models/customer.dart';
import 'package:customer_directory/providers/directory.dart';
import 'package:customer_directory/services/customer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeSource implements CustomerSource {
  FakeSource(this.handler);
  final Future<CustomerPage> Function(String, int) handler;
  @override
  Future<CustomerPage> fetch(String query, int offset) =>
      handler(query, offset);
}

const person = Customer(
  1,
  'Emily Johnson',
  'emily@example.com',
  '',
  '123',
  'Phoenix',
  'Dooley',
  'Sales Manager',
);
const first = CustomerPage([person], 2);
const end = CustomerPage([], 0);

class MemoryStorage extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  @override
  Future<void> setString(String key, String text) async {
    values[key] = text;
  }

  @override
  Future<String?> getString(String key) async => values[key];
}

void main() {
  testWidgets(
    'reconnecting replaces stale avatar widgets and restores pagination',
    (tester) async {
      var online = false;
      await tester.pumpWidget(
        DirectoryApp(
          FakeSource(
            (_, _) async =>
                online ? first : const CustomerPage([person], 2, cached: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 of 1'), findsOneWidget);
      final before = tester.element(find.byType(CircleAvatar));
      online = true;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 2'), findsOneWidget);
      expect(find.text('Load more'), findsOneWidget);
      expect(tester.element(find.byType(CircleAvatar)), isNot(same(before)));
    },
  );

  test('favorites and appearance survive restart and rapid changes', () async {
    final store = MemoryStorage();
    final p = Preferences(store);
    await Future.wait([
      p.toggle(person),
      p.toggle(person),
      p.toggle(person),
      p.setMode(ThemeMode.dark),
    ]);
    final restored = Preferences(store);
    await restored.restore();
    expect(restored.mode, ThemeMode.dark);
    expect(restored.matching(' DOOL ').single.address, 'Phoenix');
    expect(restored.matching('emily').single.title, 'Sales Manager');
    await restored.toggle(person);
    final reopened = Preferences(store);
    await reopened.restore();
    expect(reopened.contains(person.id), isFalse);
  });

  testWidgets('search favorites offline and remove from the profile', (
    tester,
  ) async {
    final prefs = Preferences();
    await prefs.toggle(person);
    await tester.pumpWidget(
      DirectoryApp(
        FakeSource((_, _) async => throw Exception()),
        preferences: prefs,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('No matching favorites'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'doo');
    await tester.pumpAndSettle();
    await tester.tap(find.text(person.name));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('No matching favorites'), findsOneWidget);
  });

  testWidgets('switching theme preserves search results', (tester) async {
    final queries = <String>[];
    await tester.pumpWidget(
      DirectoryApp(
        FakeSource((q, _) async {
          queries.add(q);
          return first;
        }),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Emily');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ThemeMode>, 'Dark'),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text(person.name))).brightness,
      Brightness.dark,
    );
    expect(queries, ['', 'Emily']);
  });
  testWidgets('scrolling fetches page two and pulling refreshes page one', (
    tester,
  ) async {
    final offsets = <int>[];
    await tester.pumpWidget(
      DirectoryApp(
        FakeSource((query, start) async {
          offsets.add(start);
          return CustomerPage(
            List.generate(
              20,
              (i) => Customer(start + i, 'Name $i', '', '', '', '', '', ''),
            ),
            40,
          );
        }),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -1900),
      3000,
    );
    await tester.pumpAndSettle();
    expect(offsets, [0, 20]);
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 4500),
      4000,
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 450));
    await tester.pumpAndSettle();
    expect(offsets, [0, 20, 0]);
  });
  test('offline fallback is limited to the unfiltered first page', () async {
    var online = true;
    final source = CustomerService(
      MockClient(
        (_) async => online
            ? http.Response('{"users":[{"id":1}],"total":1}', 200)
            : http.Response('', 503),
      ),
      MemoryStorage(),
    );
    expect((await source.fetch('', 0)).cached, isFalse);
    online = false;
    expect((await source.fetch('', 0)).cached, isTrue);
    await expectLater(
      source.fetch('Jane', 0),
      throwsA(isA<http.ClientException>()),
    );
    await expectLater(
      source.fetch('', 20),
      throwsA(isA<http.ClientException>()),
    );
  });
  test(
    'search uses encoded query, limit and skip and maps nested fields',
    () async {
      final service = CustomerService(
        MockClient((request) async {
          expect(request.url.path, '/users/search');
          expect(request.url.queryParameters, containsPair('q', 'A & B'));
          expect(request.url.queryParameters['limit'], '20');
          expect(request.url.queryParameters['skip'], '20');
          return http.Response(
            '{"total":21,"users":[{"id":2,"firstName":"Jane","company":{"title":"Lead"},"address":{"city":"Pune"}}]}',
            200,
          );
        }),
        MemoryStorage(),
      );
      final result = await service.fetch('A & B', 20);
      expect(result.items.single.title, 'Lead');
      expect(result.items.single.address, 'Pune');
    },
  );

  test(
    'a failed page retains existing rows and retries the same offset',
    () async {
      final offsets = <int>[];
      final directory = Directory(
        FakeSource((_, offset) async {
          offsets.add(offset);
          if (offsets.length == 2) throw Exception();
          return offset == 0
              ? first
              : const CustomerPage([
                  Customer(2, 'Jane', '', '', '', '', '', ''),
                ], 2);
        }),
      );
      addTearDown(directory.dispose);
      await directory.refresh();
      await directory.next();
      expect(directory.error, isNotNull);
      expect(directory.items, [person]);
      await directory.retry();
      await directory.next();
      expect(offsets, [0, 1, 1]);
      expect(directory.items.length, 2);
      expect(directory.hasMore, isFalse);
    },
  );

  test('a late old response cannot overwrite refreshed results', () async {
    final pending = Completer<CustomerPage>();
    var calls = 0;
    final directory = Directory(
      FakeSource((_, _) => calls++ == 0 ? pending.future : Future.value(first)),
    );
    addTearDown(directory.dispose);
    final old = directory.refresh();
    await directory.refresh();
    pending.complete(end);
    await old;
    expect(directory.items, [person]);
  });

  testWidgets('refresh failure keeps the list and offers retry above it', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      DirectoryApp(
        FakeSource((_, _) async {
          if (++calls == 2) throw Exception();
          return first;
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Retry')).dy,
      lessThan(tester.getTopLeft(find.text(person.name)).dy),
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsNothing);
    expect(calls, 3);
  });

  testWidgets(
    'retry recovers and opens the selected customer on a small screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var calls = 0;
      await tester.pumpWidget(
        DirectoryApp(
          FakeSource((_, _) async {
            if (calls++ == 0) throw Exception();
            return first;
          }),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(person.name));
      await tester.pumpAndSettle();
      expect(find.text('Sales Manager'), findsNWidgets(2));
      expect(find.byTooltip('Copy Phone'), findsOneWidget);
      expect(find.text('Phoenix'), findsOneWidget);
      expect(find.text('123'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Customers'), findsOneWidget);
    },
  );

  testWidgets('only the final query runs after debounce and can be cleared', (
    tester,
  ) async {
    final queries = <String>[];
    await tester.pumpWidget(
      DirectoryApp(
        FakeSource((query, _) async {
          queries.add(query);
          return query.isEmpty ? first : end;
        }),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Z');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'Zo');
    await tester.pump(const Duration(milliseconds: 349));
    expect(queries, ['']);
    await tester.pumpAndSettle();
    expect(queries, ['', 'Zo']);
    expect(find.text('No customers found'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text(person.name), findsOneWidget);
  });
}
