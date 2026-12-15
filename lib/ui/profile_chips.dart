import 'package:material_ui/material_ui.dart';

import '../domain/session_models.dart';
import '../l10n/l10n.dart';
import 'app_icons.dart';
import 'equipment_text.dart';
import 'theme/tokens.dart';

/// Chips con el modo y el equipo usado en una sesión (instantánea guardada en
/// la propia sesión, no el perfil actual).
class ProfileChips extends StatelessWidget {
  const ProfileChips({super.key, required this.session});
  final ArcherySession session;

  @override
  Widget build(BuildContext context) {
    final bow = session.bowProfile;
    final arrow = session.arrowProfile;
    return Wrap(
      spacing: 6,
      runSpacing: Gap.xs,
      children: [
        Chip(
          avatar: Icon(AppIcons.mode(session.mode), size: IconSizes.sm),
          label: Text(context.l10n.mode(session.mode)),
          visualDensity: VisualDensity.compact,
        ),
        if (bow != null)
          Chip(
            avatar: const BowGlyph(size: 16),
            label: Text(context.bowLabel(bow)),
            visualDensity: VisualDensity.compact,
          ),
        if (arrow != null)
          Chip(
            avatar: const ArrowGlyph(size: 16),
            label: Text(context.arrowLabel(arrow)),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
