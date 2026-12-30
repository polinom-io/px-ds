import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

void main() {
  late List<Completer<void>> calls;
  late List<String> announced;

  Widget list({Key? key, bool reduceMotion = false}) => themed(Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion, supportsAnnounce: true),
          child: PxDsRefresh(
            key: key,
            label: 'Refreshing',
            doneLabel: 'List updated',
            onRefresh: () {
              calls.add(Completer<void>());
              return calls.last.future;
            },
            child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [Text('Row 1')]),
          ),
        ),
      ));

  setUp(() {
    calls = [];
    announced = [];
  });

  void listen(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (message) async {
      final map = message! as Map<Object?, Object?>;
      if (map['type'] == 'announce') announced.add((map['data']! as Map<Object?, Object?>)['message']! as String);
      return null;
    });
  }

  Future<void> pull(WidgetTester tester, [double distance = 400]) async {
    await tester.fling(find.text('Row 1'), Offset(0, distance), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  final indicator = find.byKey(const ValueKey('px-ds-refresh-indicator'));

  testWidgets('a pull refreshes, keeps the content and says when it starts and ends', (tester) async {
    listen(tester);
    await tester.pumpWidget(list());
    expect(indicator, findsNothing);

    await pull(tester);
    expect(calls, hasLength(1));
    expect(indicator, findsOneWidget);
    expect(find.text('Row 1'), findsOneWidget);
    expect(announced, ['Refreshing']);

    calls.single.complete();
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
    expect(announced, ['Refreshing', 'List updated']);
  });

  testWidgets('a short pull does nothing', (tester) async {
    await tester.pumpWidget(list());
    await tester.drag(find.text('Row 1'), const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    expect(indicator, findsNothing);
  });

  testWidgets('a second pull while refreshing does nothing', (tester) async {
    await tester.pumpWidget(list());
    await pull(tester);
    await pull(tester);
    expect(calls, hasLength(1));
    calls.single.complete();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('show() refreshes for the alternative to the gesture', (tester) async {
    final key = GlobalKey<PxDsRefreshState>();
    await tester.pumpWidget(list(key: key));
    unawaited(key.currentState!.show());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(calls, hasLength(1));
    expect(indicator, findsOneWidget);
    calls.single.complete();
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
  });

  testWidgets('with reduced motion the indicator does not move', (tester) async {
    await tester.pumpWidget(list(reduceMotion: true));
    await pull(tester);
    expect(indicator, findsOneWidget);
    expect(find.descendant(of: indicator, matching: find.byType(RotationTransition)), findsNothing);
    final before = tester.getTopLeft(indicator);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(indicator), before);
    calls.single.complete();
    await tester.pumpAndSettle();
  });
}
