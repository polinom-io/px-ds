import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

void main() {
  testWidgets('a leading icon sits before the label and is not read', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(themed(PxDsButton(label: 'Back', icon: PxDsIcons.caretLeft, onPressed: () => taps++)));
    expect(tester.getCenter(find.byType(PxDsIcon)).dx, lessThan(tester.getCenter(find.text('Back')).dx));
    expect(tester.getSemantics(find.byType(PxDsButton)).label, 'Back');
    await tester.tap(find.byType(PxDsIcon));
    expect(taps, 1);
    handle.dispose();
  });
}
