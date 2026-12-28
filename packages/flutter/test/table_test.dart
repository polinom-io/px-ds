import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _columns = [PxDsTableColumn('Día'), PxDsTableColumn('Zona'), PxDsTableColumn('Máximo', numeric: true)];
const _rows = [
  ['Lunes', 'Rodilla izquierda', '6,25'],
  ['Martes', 'Espalda baja', '4,00'],
];

Widget _page({
  double width = 600,
  double textScale = 1,
  bool rowHeaders = false,
  List<PxDsTableColumn> columns = _columns,
  List<List<String>> rows = _rows,
  PxDsBrand brand = PxDsBrand.px,
  Brightness brightness = Brightness.light,
}) =>
    themed(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: SingleChildScrollView(child: PxDsTable(caption: 'Registros de la semana', columns: columns, rows: rows, rowHeaders: rowHeaders))),
        ),
      ),
      brand: brand,
      brightness: brightness,
    );

ScrollableState _sideways(WidgetTester tester) => tester.state<ScrollableState>(find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.right));
Finder get _ring => find.byKey(const Key('px-table-focus'));

void main() {
  setUpAll(loadBundledFonts);

  testWidgets('shows the caption, the headers and the cells', (tester) async {
    await tester.pumpWidget(_page());
    for (final text in ['Registros de la semana', 'Día', 'Zona', 'Máximo', 'Lunes', 'Espalda baja', '6,25']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('all text is 16 pt or more', (tester) async {
    await tester.pumpWidget(_page(rowHeaders: true));
    for (final text in tester.widgetList<Text>(find.descendant(of: find.byType(PxDsTable), matching: find.byType(Text)))) {
      expect(text.style!.fontSize, greaterThanOrEqualTo(16), reason: text.data);
    }
  });

  testWidgets('fills the width when it fits, and is not a Tab stop', (tester) async {
    await tester.pumpWidget(_page());
    expect(tester.getSize(find.byType(Table)).width, greaterThan(590));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_ring, findsNothing);
  });

  testWidgets('the keyboard stop of a scrolling table is named by the caption', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_page(width: 240, textScale: 2));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus!;
    expect(tester.getSemantics(find.byElementPredicate((e) => e == focus.context)).label, 'Registros de la semana');
    handle.dispose();
  });

  testWidgets('a wide table scrolls inside its frame, from the keyboard too', (tester) async {
    await tester.pumpWidget(_page(width: 240, textScale: 2));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PxDsTable)).width, 240);
    final position = _sideways(tester).position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_ring, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(position.pixels, greaterThan(0));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(position.pixels, 0);
  });

  testWidgets('long text wraps at 240 dp and nothing is cut', (tester) async {
    const long = 'Dolor en la parte baja de la espalda después de estar mucho rato de pie en el trabajo';
    await tester.pumpWidget(_page(columns: const [PxDsTableColumn('Nota')], rows: const [[long]], width: 800));
    await tester.pumpWidget(_page(columns: const [PxDsTableColumn('Nota'), PxDsTableColumn('Día')], rows: const [[long, 'Lunes']], width: 300));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text(long)).width, lessThanOrEqualTo(240));
    expect(tester.getSize(find.text(long)).height, greaterThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('numbers align to the end', (tester) async {
    await tester.pumpWidget(_page());
    expect(tester.widget<Text>(find.text('6,25')).textAlign, TextAlign.end);
    expect(tester.widget<Text>(find.text('Máximo')).textAlign, TextAlign.end);
    expect(tester.widget<Text>(find.text('Lunes')).textAlign, TextAlign.start);
  });

  testWidgets('each cell is read with its column header', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_page());
    expect(find.bySemanticsLabel('Zona: Rodilla izquierda'), findsOneWidget);
    expect(find.bySemanticsLabel('Máximo: 4,00'), findsOneWidget);
    expect(tester.getSemantics(find.bySemanticsLabel('Zona')).getSemanticsData().role, SemanticsRole.columnHeader);
    handle.dispose();
  });

  testWidgets('with row headers, a cell is read with its row header too', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_page(rowHeaders: true));
    expect(find.bySemanticsLabel('Lunes, Zona: Rodilla izquierda'), findsOneWidget);
    expect(find.bySemanticsLabel('Lunes'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('meets text contrast in every theme', (tester) async {
    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(_page(rowHeaders: true, brand: brand, brightness: brightness));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline), reason: '$brand $brightness');
      }
    }
  });

  test('every row needs one value per column', () {
    expect(() => PxDsTable(caption: 'x', columns: _columns, rows: const [['a']]), throwsAssertionError);
  });
}
