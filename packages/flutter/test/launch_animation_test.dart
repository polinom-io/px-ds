import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _layer = Key('px-launch');
const _circle = Key('px-launch-circle');
const _icon = Key('px-launch-icon');

Widget _app({bool animate = true, bool reduceMotion = false, Object? replay}) => themed(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: PxDsLaunch(
            label: 'Sample app',
            icon: const SizedBox(width: 96, height: 96),
            animate: animate,
            replay: replay,
            wordmark: const Text('Sample'),
            child: const Center(child: _Counter()),
          ),
        ),
      ),
    );

class _Counter extends StatefulWidget {
  const _Counter();

  static var builds = 0;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  void initState() {
    super.initState();
    _Counter.builds++;
  }

  @override
  Widget build(BuildContext context) => TextButton(onPressed: () {}, child: const Text('Home'));
}

double _scale(WidgetTester tester, Key key) => tester.widget<Transform>(find.byKey(key)).transform.entry(0, 0);

void main() {
  setUp(() => _Counter.builds = 0);

  testWidgets('shows the icon over the app, then leaves; the app is built once, from the start', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.byKey(_layer), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(_layer), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(_layer), findsNothing);
    expect(_Counter.builds, 1);
  });

  testWidgets('a pause, then the circle grows, the icon grows and the wordmark comes in below it', (tester) async {
    await tester.pumpWidget(_app());
    double wordmark() => tester.widget<Opacity>(find.byKey(const Key('px-launch-wordmark'))).opacity;
    Future<void> at(int ms) async {
      await tester.pump(Duration(milliseconds: ms));
      await tester.pump();
    }

    await at(200);
    expect(_scale(tester, _circle), closeTo(0, 0.01));
    await at(280);
    expect(_scale(tester, _circle), closeTo(1, 0.01));
    expect(_scale(tester, _icon), closeTo(0.5, 0.01));
    expect(wordmark(), 0);
    await at(280);
    expect(_scale(tester, _icon), closeTo(1, 0.01));
    expect(wordmark(), closeTo(0, 0.01));
    await at(280);
    expect(wordmark(), closeTo(1, 0.01));
    expect(tester.getTopLeft(find.text('Sample')).dy, greaterThan(tester.getBottomLeft(find.byKey(_icon)).dy));
    await at(820);
    expect(find.byKey(_layer), findsNothing);
  });

  testWidgets('a new replay value runs it again and keeps the state of the app', (tester) async {
    await tester.pumpWidget(_app(replay: 0));
    await tester.pumpAndSettle();
    expect(find.byKey(_layer), findsNothing);
    await tester.pumpWidget(_app(replay: 1));
    expect(find.byKey(_layer), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(_layer), findsNothing);
    expect(_Counter.builds, 1);
  });

  testWidgets('the circle takes the colour the app gives, for a logo with its own ground', (tester) async {
    await tester.pumpWidget(themed(const PxDsLaunch(label: 'Sample app', icon: SizedBox(), color: Color(0xFF002B36), child: SizedBox())));
    final circle = tester.widget<DecoratedBox>(find.descendant(of: find.byKey(_circle), matching: find.byType(DecoratedBox)));
    expect((circle.decoration as BoxDecoration).color, const Color(0xFF002B36));
    await tester.pumpAndSettle();
  });

  testWidgets('with animate false the app shows at once', (tester) async {
    await tester.pumpWidget(_app(animate: false));
    expect(find.byKey(_layer), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('with reduced motion nothing moves or scales, and the icon still fades', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    expect(_scale(tester, _circle), 1);
    expect(_scale(tester, _icon), 1);
    double opacity() => tester.widget<Opacity>(find.ancestor(of: find.byKey(_icon), matching: find.byType(Opacity)).first).opacity;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(), inExclusiveRange(0, 1));
    expect(_scale(tester, _icon), 1);
    await tester.pumpAndSettle();
    expect(find.byKey(_layer), findsNothing);
  });

  testWidgets('a tap skips to the app', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(_layer));
    await tester.pump();
    expect(find.byKey(_layer), findsNothing);
  });

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.escape]) {
    testWidgets('${key.keyLabel} skips to the app', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pump();
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(find.byKey(_layer), findsNothing);
    });
  }

  testWidgets('a screen reader hears the app name only, then the app', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    expect(find.semantics.byLabel('Sample app'), findsOne);
    expect(find.semantics.byLabel('Home'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Sample app'), findsNothing);
    expect(find.semantics.byLabel('Home'), findsOne);
    handle.dispose();
  });

  testWidgets('the app behind takes no keyboard focus until the end', (tester) async {
    await tester.pumpWidget(_app());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    bool homeFocused() => Focus.of(tester.element(find.text('Home'))).hasPrimaryFocus;
    expect(homeFocused(), isFalse);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(homeFocused(), isTrue);
  });
}
