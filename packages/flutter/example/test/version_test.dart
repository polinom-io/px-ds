import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds_example/catalog/side_menu.dart';

void main() {
  test('the version label adds the build number and commit when the build has them', () {
    expect(versionLabel('1.2.3', number: '3680300', sha: 'abc1234'), '1.2.3 (3680300) abc1234');
    expect(versionLabel('1.2.3', number: '3680300', sha: ''), '1.2.3 (3680300)');
    expect(versionLabel('1.2.3', number: '', sha: ''), '1.2.3');
  });
}
