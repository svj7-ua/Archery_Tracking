import 'package:material_ui/material_ui.dart';

import '../domain/session_models.dart';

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
      runSpacing: 4,
      children: [
        Chip(
          avatar: Icon(
            session.mode.scored ? Icons.emoji_events_outlined : Icons.adjust,
            size: 16,
          ),
          label: Text(session.mode.label),
          visualDensity: VisualDensity.compact,
        ),
        if (bow != null)
          Chip(
            avatar: const Icon(Icons.architecture, size: 16),
            label: Text(
              bow.summary.isEmpty ? bow.name : '${bow.name} · ${bow.summary}',
            ),
            visualDensity: VisualDensity.compact,
          ),
        if (arrow != null)
          Chip(
            avatar: const Icon(Icons.arrow_right_alt, size: 16),
            label: Text('${arrow.name} · ${arrow.summary}'),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
