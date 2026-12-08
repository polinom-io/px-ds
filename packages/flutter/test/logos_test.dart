import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the horizontal logo is bundled with its C2PA metadata intact', () async {
    final svg = await rootBundle.loadString('assets/logos/polinom/polinom-logo-horizontal-light.svg');
    expect(svg, contains('<metadata'));
    expect(svg.toLowerCase(), contains('c2pa'));
  });

  test('the PNG profile images and the trademark notice are bundled', () async {
    final png = await rootBundle.load('assets/logos/polinom/png/polinom-profile-512.png');
    expect(png.lengthInBytes, greaterThan(0));
    final notice = utf8.decode((await rootBundle.load('assets/logos/NOTICE.txt')).buffer.asUint8List());
    expect(notice, contains('NOT covered by the'));
  });
}
