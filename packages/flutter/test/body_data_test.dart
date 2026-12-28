// package:px_ds/body_regions.dart: the region data for code that must not depend on Flutter (#141).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds/body_regions.dart' as data;
import 'package:px_ds/px_ds.dart';

void main() {
  test('the data agrees with PxDsBodyRegion on every region, in the same order', () {
    expect(data.pxDsBodyRegionData.map((r) => r.id), PxDsBodyRegion.values.map((r) => r.id));
    for (final (i, r) in data.pxDsBodyRegionData.indexed) {
      final widget = PxDsBodyRegion.values[i];
      expect((r.face, r.side, r.area, r.englishLabel, r.spanishLabel), (widget.face, widget.side, widget.area, widget.englishLabel, widget.spanishLabel), reason: r.id);
    }
  });

  test('a region is found by its stored id', () {
    expect(data.PxDsBodyRegionData.fromId('knee-left-front')?.side, data.PxDsBodySide.left);
    expect(data.PxDsBodyRegionData.fromId('no-such-region'), isNull);
  });

  test('the library and what it exports import neither Flutter nor dart:ui', () {
    final seen = <String>{};
    void check(Uri file) {
      if (!seen.add(file.path)) return;
      for (final m in RegExp(r"^(?:import|export|part)\s+'([^']+)'", multiLine: true).allMatches(File.fromUri(file).readAsStringSync())) {
        final target = m[1]!;
        expect(target, isNot(anyOf(startsWith('package:'), startsWith('dart:ui'))), reason: file.path);
        if (!target.startsWith('dart:')) check(file.resolve(target));
      }
    }

    check(Directory.current.uri.resolve('lib/body_regions.dart'));
    expect(seen, hasLength(2));
  });
}
