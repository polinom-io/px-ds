import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

/// Draws [flag] at 3 px per dp and returns a reader of its pixels, in dp.
Future<Color Function(double x, double y)> _pixels(WidgetTester tester, Widget flag, {PxDsBrand brand = PxDsBrand.px, Brightness brightness = Brightness.light}) async {
  final key = GlobalKey();
  await tester.pumpWidget(themed(Center(child: RepaintBoundary(key: key, child: flag)), brand: brand, brightness: brightness));
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  late ui.Image image;
  late ByteData bytes;
  await tester.runAsync(() async {
    image = await boundary.toImage(pixelRatio: 3);
    bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  });
  final width = image.width;
  image.dispose();
  return (double x, double y) {
    final i = ((y * 3).floor() * width + (x * 3).floor()) * 4;
    return Color.fromARGB(bytes.getUint8(i + 3), bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
  };
}

void main() {
  testWidgets('is 3:2, 16 high by default', (tester) async {
    await tester.pumpWidget(themed(const Center(child: PxDsFlag(PxDsFlags.cl))));
    expect(tester.getSize(find.byType(PxDsFlag)), const Size(24, 16));
    await tester.pumpWidget(themed(const Center(child: PxDsFlag(PxDsFlags.gb, size: 24))));
    expect(tester.getSize(find.byType(PxDsFlag)), const Size(36, 24));
  });

  testWidgets('keeps its size and does not overflow at 200% text', (tester) async {
    await tester.pumpWidget(themed(const MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(2)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [PxDsFlag(PxDsFlags.cl), Text('ES')]),
    )));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PxDsFlag)), const Size(24, 16));
  });

  testWidgets('is hidden from screen readers unless it gets a label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(const Row(children: [PxDsFlag(PxDsFlags.cl), Text('ES')])));
    expect(find.semantics.byFlag(ui.SemanticsFlag.isImage), findsNothing);
    expect(find.bySemanticsLabel('ES'), findsOneWidget);
    await tester.pumpWidget(themed(const PxDsFlag(PxDsFlags.cl, semanticLabel: 'Chile')));
    expect(tester.getSemantics(find.bySemanticsLabel('Chile')), matchesSemantics(label: 'Chile', isImage: true));
    handle.dispose();
  });

  testWidgets('draws Chile: blue and white over red, with the white star', (tester) async {
    final at = await _pixels(tester, const PxDsFlag(PxDsFlags.cl, size: 48));
    expect(at(4, 4), const Color(0xFF0037A1));
    expect(at(13.75, 14), const Color(0xFFFFFFFF));
    expect(at(50, 12), const Color(0xFFFFFFFF));
    expect(at(36, 36), const Color(0xFFD80027));
  });

  testWidgets('draws the United Kingdom: red cross, white edges, blue field', (tester) async {
    final at = await _pixels(tester, const PxDsFlag(PxDsFlags.gb, size: 48));
    expect(at(36, 24), const Color(0xFFC8102E));
    expect(at(29.8, 5), const Color(0xFFFFFFFF));
    expect(at(22, 4), const Color(0xFF012169));
  });

  for (final brand in PxDsBrand.values) {
    for (final brightness in Brightness.values) {
      for (final size in [16.0, 24.0]) {
        testWidgets('has a neutral edge on all four sides: ${brand.name} ${brightness.name} $size', (tester) async {
          final at = await _pixels(tester, PxDsFlag(PxDsFlags.cl, size: size), brand: brand, brightness: brightness);
          final edge = PxDsTheme.colors(brand, brightness).colorBorderControl;
          final w = size * 1.5;
          for (final (x, y) in [(w / 2, 0.5), (w / 2, size - 0.5), (0.5, size / 2), (w - 0.5, size / 2)]) {
            expect(at(x, y), edge, reason: 'at $x, $y');
          }
        });
      }
    }
  }

  testWidgets('does not mirror right to left', (tester) async {
    final at = await _pixels(tester, const Directionality(textDirection: TextDirection.rtl, child: PxDsFlag(PxDsFlags.cl, size: 48)));
    expect(at(4, 4), const Color(0xFF0037A1));
  });

  testWidgets('passes its key through', (tester) async {
    await tester.pumpWidget(themed(const PxDsFlag(PxDsFlags.cl, key: Key('flag'))));
    expect(find.byKey(const Key('flag')), findsOneWidget);
  });
}
