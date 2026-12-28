import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

final _figures = find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_FigurePainter');

Future<void> _pump(
  WidgetTester tester, {
  required double height,
  double width = 800,
  bool scroll = false,
  PxDsBodySize? size,
  PxDsBodyLayout layout = PxDsBodyLayout.switcher,
  Set<PxDsBodyRegion> selected = const {},
  ValueChanged<Set<PxDsBodyRegion>>? onChanged,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final outline = PxDsBodyOutline(label: 'Where does it hurt?', size: size, layout: layout, selected: selected, onChanged: onChanged ?? (_) {});
  await tester.pumpWidget(themed(scroll ? SingleChildScrollView(child: outline) : outline));
}

void main() {
  testWidgets('large fills the height it is given, keeping the proportions', (tester) async {
    await _pump(tester, height: 1000);
    final figure = tester.getSize(_figures);
    expect(figure.height, greaterThan(700));
    expect(figure.width / figure.height, closeTo(pxDsBodyViewBox.width / pxDsBodyViewBox.height, 0.001));
    final button = find.byType(PxDsButton).last;
    expect(tester.getBottomLeft(button).dy, lessThanOrEqualTo(1000));
    expect(tester.getBottomLeft(button).dy, greaterThan(980));
    expect(tester.takeException(), isNull);
  });

  testWidgets('taps land on the right region on a figure that grew', (tester) async {
    var selected = <PxDsBodyRegion>{};
    await _pump(tester, height: 1000, onChanged: (s) => selected = s);
    final box = tester.getRect(_figures);
    const r = PxDsBodyRegion.kneeLeftFront;
    await tester.tapAt(box.topLeft + r.labelPoint * (box.height / pxDsBodyViewBox.height));
    expect(selected, {r});
  });

  testWidgets('440 is the minimum in a short parent', (tester) async {
    await _pump(tester, height: 480);
    expect(tester.getSize(_figures).height, 440);
  });

  testWidgets('an unbounded parent gets 440', (tester) async {
    await _pump(tester, height: 1000, scroll: true);
    expect(tester.getSize(_figures).height, 440);
  });

  testWidgets('a narrow parent limits the height, not the proportions', (tester) async {
    await _pump(tester, height: 1600, width: 320);
    final figure = tester.getSize(_figures);
    final width = tester.getSize(find.byType(PxDsBodyOutline)).width;
    expect(figure.width, closeTo(width, 0.001));
    expect(figure.height, closeTo(width * pxDsBodyViewBox.height / pxDsBodyViewBox.width, 0.001));
  });

  testWidgets('side by side fills too', (tester) async {
    await _pump(tester, height: 1000, layout: PxDsBodyLayout.sideBySide);
    expect(_figures, findsNWidgets(2));
    expect(tester.getSize(_figures.first).height, greaterThan(700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('medium keeps its fixed height', (tester) async {
    await tester.pumpWidget(themed(const PxDsBodyOutline(label: 'Recorded')));
    expect(tester.getSize(_figures).height, 320);
  });
}
