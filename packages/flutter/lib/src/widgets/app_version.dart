import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.g.dart';
import 'destination.dart';
import 'theme_access.dart';

/// The app's version, at the foot of its side menu (PAT-10).
///
/// [label] is the whole text, translated by the app ("Version 1.2.3"). In a Flutter build the number
/// is `String.fromEnvironment('FLUTTER_BUILD_NAME')`.
class PxDsAppVersion extends StatelessWidget {
  const PxDsAppVersion({super.key, required this.label, this.side = PxDsSide.start});

  final String label;

  /// The side its menu is on; the text is aligned to it.
  final PxDsSide side;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space3, vertical: PxDsTokens.space2),
      child: Text(label, textAlign: side == PxDsSide.end ? TextAlign.end : TextAlign.start, style: ds.type.textBodyMd.copyWith(color: ds.colors.colorTextMuted)),
    );
  }
}
