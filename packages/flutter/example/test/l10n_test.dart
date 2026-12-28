// Every string the app shows comes from the .arb files (UX-65), and numbers and dates follow the
// chosen language (UX-66).
import 'dart:io';

import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds_example/main.dart';

import 'example_test.dart' show go, phone, tap, window;

/// Names of brands and languages, which are the same in every language.
const _names = {'TreatMint', 'Polinom.io', 'Español', 'English', 'px_ds example'};

/// A text argument or a Text widget with a word written in the code.
final _literal = RegExp(r"""(?:\b(?:label|title|body|text|message|caption|description|helper|placeholder|subtitle|meta|excerpt|source|semanticLabel|\w+Label)\s*:\s*|\bText\(\s*|\bPxDsProse\w+\(\s*|\bPxDsTableColumn\(\s*)'([^'$]*[a-záéíóúñ]{2}[^'$]*)'""");

void main() {
  test('no user-visible text is written in the code', () {
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') || file.path.startsWith('lib/l10n/')) continue;
      final code = file.readAsStringSync();
      if (code.contains('.tr(') || code.contains('isSpanish')) found.add('${file.path}: translates in code');
      for (final m in _literal.allMatches(code)) {
        if (!_names.contains(m[1])) found.add('${file.path}: ${m[1]}');
      }
    }
    expect(found, isEmpty);
  });

  testWidgets('numbers and dates follow the language', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    await go(tester, 'display', 'data');
    expect(find.text('6,25'), findsWidgets);
    expect(find.textContaining('25 dic 2026'), findsOneWidget);
    await go(tester, 'settings');
    await tap(tester, find.text('English'));
    await tap(tester, find.byKey(const Key('nav-display')));
    expect(find.text('6.25'), findsWidgets);
    expect(find.textContaining('Dec 25, 2026'), findsOneWidget);
  });
}
