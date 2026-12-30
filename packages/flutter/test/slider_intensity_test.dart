import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

void main() {
  setUpAll(loadBundledFonts);

  Widget slider({double? value = 6, bool colours = true, Brightness mode = Brightness.light}) => themed(
        PxDsSlider(value: value, onChanged: (_) {}, intensityColors: colours, divisions: 10, max: 10, label: 'Pain', minLabel: 'No pain', maxLabel: 'Worst pain', semanticFormatter: (v) => '$v', decreaseLabel: 'Less', increaseLabel: 'More'),
        brand: PxDsBrand.treatmint,
        brightness: mode,
      );

  testWidgets('intensity colours: the handle takes color-scale-control; off by default', (tester) async {
    Color handle() => (tester.widget<Container>(find.byKey(const Key('px-slider-handle'))).decoration! as BoxDecoration).color!;
    await tester.pumpWidget(slider());
    final c = PxDsThemeData.of(tester.element(find.byType(PxDsSlider))).colors;
    expect(handle(), c.colorScaleControl);
    await tester.pumpWidget(slider(colours: false));
    expect(handle(), c.colorControlFill);
  });

  // Measured on the drawn pixels: text boxes can be centred while the digits are not.
  testWidgets('the selected step number sits level with the others', (tester) async {
    const ratio = 8.0;
    await tester.pumpWidget(RepaintBoundary(key: const Key('cap'), child: slider()));
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('cap')));
    final rects = [for (var i = 0; i <= 10; i++) tester.getRect(find.text('$i'))];
    late ByteData data;
    late int width;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: ratio);
      width = image.width;
      data = (await image.toByteData())!;
    });
    double middle(Rect r) {
      final left = (r.left * ratio).floor(), right = (r.right * ratio).ceil();
      final background = data.getUint32((r.top * ratio).floor() * width * 4 + left * 4);
      final rows = [
        for (var y = (r.top * ratio).floor(); y < (r.bottom * ratio).ceil(); y++)
          if ([for (var x = left; x < right; x++) x].any((x) => data.getUint32((y * width + x) * 4) != background)) y,
      ];
      return (rows.first + rows.last) / 2 / ratio;
    }

    expect(middle(rects[6]), moreOrLessEquals(middle(rects[0]), epsilon: 0.2));
  });
}
