import 'package:material_ui/material_ui.dart';

import '../domain/session_models.dart';

/// Un único sitio para los iconos de la app: misma familia (Material,
/// variante outlined) y un concepto = un icono en todas las pantallas.
abstract final class AppIcons {
  // Navegación.
  static const home = Icons.space_dashboard_outlined;
  static const homeSelected = Icons.space_dashboard;
  static const stats = Icons.insights_outlined;
  static const statsSelected = Icons.insights;
  static const settings = Icons.settings_outlined;
  static const settingsSelected = Icons.settings;

  // Modos y actividades.
  static const competition = Icons.emoji_events_outlined;
  static const training = Icons.fitness_center;
  static const arrowSelection = Icons.military_tech_outlined;
  static const elimination = Icons.sports_score;
  static const target = Icons.track_changes;
  static const resume = Icons.play_circle_outline;
  static const ranking = Icons.leaderboard_outlined;

  // Acciones.
  static const add = Icons.add;
  static const edit = Icons.edit_outlined;
  static const delete = Icons.delete_outline;
  static const duplicate = Icons.content_copy_outlined;
  static const share = Icons.share_outlined;
  static const filters = Icons.tune;
  static const compare = Icons.compare_arrows;
  static const calendar = Icons.calendar_today_outlined;
  static const undo = Icons.undo;
  static const info = Icons.info_outline;
  static const warning = Icons.warning_amber_rounded;
  static const error = Icons.error_outline;
  static const check = Icons.check;
  static const reset = Icons.restart_alt;
  static const keypad = Icons.dialpad;
  static const tapTarget = Icons.gps_fixed;
  static const chart = Icons.show_chart;
  static const histogram = Icons.bar_chart;

  // Ajustes.
  static const language = Icons.translate;
  static const lightMode = Icons.light_mode_outlined;
  static const darkMode = Icons.dark_mode_outlined;
  static const systemMode = Icons.brightness_auto_outlined;
  static const exportData = Icons.upload_file_outlined;
  static const importData = Icons.download_outlined;
  static const about = Icons.info_outline;

  static IconData mode(ShootingMode m) => switch (m) {
    ShootingMode.competition => competition,
    ShootingMode.training => training,
    ShootingMode.arrowSelection => arrowSelection,
  };
}

/// Icono de arco recurvo dibujado (Material no tiene uno). Respeta
/// [IconTheme] como un [Icon].
class BowGlyph extends StatelessWidget {
  const BowGlyph({super.key, this.size, this.color, this.semanticLabel});
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) =>
      _Glyph(size, color, semanticLabel, _BowPainter.new);
}

/// Icono de flecha dibujado, con el mismo trazo que [BowGlyph].
class ArrowGlyph extends StatelessWidget {
  const ArrowGlyph({super.key, this.size, this.color, this.semanticLabel});
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) =>
      _Glyph(size, color, semanticLabel, _ArrowPainter.new);
}

class _Glyph extends StatelessWidget {
  const _Glyph(this.size, this.color, this.semanticLabel, this.painter);
  final double? size;
  final Color? color;
  final String? semanticLabel;
  final CustomPainter Function(Color) painter;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    final glyph = SizedBox.square(
      dimension: s,
      child: CustomPaint(painter: painter(c)),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: glyph)
        : Semantics(label: semanticLabel, child: glyph);
  }
}

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _BowPainter extends CustomPainter {
  _BowPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 24;
    // Palas: arco hacia la izquierda con las puntas recurvadas hacia fuera.
    final limb = Path()
      ..moveTo(17.5 * u, 2.2 * u)
      ..quadraticBezierTo(15.2 * u, 2.6 * u, 13.6 * u, 4.4 * u)
      ..quadraticBezierTo(4.2 * u, 12 * u, 13.6 * u, 19.6 * u)
      ..quadraticBezierTo(15.2 * u, 21.4 * u, 17.5 * u, 21.8 * u);
    canvas.drawPath(limb, _stroke(color, 2.2 * u));
    // Cuerda.
    canvas.drawLine(
      Offset(15 * u, 3.6 * u),
      Offset(15 * u, 20.4 * u),
      _stroke(color, 1.3 * u),
    );
    // Flecha cruzando el arco, punta a la izquierda.
    canvas.drawLine(
      Offset(4.5 * u, 12 * u),
      Offset(20.5 * u, 12 * u),
      _stroke(color, 1.5 * u),
    );
    final head = Path()
      ..moveTo(1.8 * u, 12 * u)
      ..lineTo(5.6 * u, 9.6 * u)
      ..lineTo(5.6 * u, 14.4 * u)
      ..close();
    canvas.drawPath(head, Paint()..color = color);
    final f = _stroke(color, 1.3 * u);
    canvas.drawLine(Offset(19 * u, 12 * u), Offset(21.8 * u, 9.6 * u), f);
    canvas.drawLine(Offset(19 * u, 12 * u), Offset(21.8 * u, 14.4 * u), f);
  }

  @override
  bool shouldRepaint(_BowPainter old) => old.color != color;
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 24;
    final line = _stroke(color, 2 * u);
    // Astil diagonal (abajo-izquierda → arriba-derecha).
    canvas.drawLine(Offset(4 * u, 20 * u), Offset(19 * u, 5 * u), line);
    // Punta.
    final head = Path()
      ..moveTo(21 * u, 3 * u)
      ..lineTo(14.5 * u, 5.2 * u)
      ..lineTo(18.8 * u, 9.5 * u)
      ..close();
    canvas.drawPath(head, Paint()..color = color);
    // Plumas.
    final f = _stroke(color, 1.6 * u);
    for (final d in [0.0, 2.6]) {
      canvas.drawLine(
        Offset((5.5 + d) * u, (18.5 - d) * u),
        Offset((2.5 + d) * u, (15.5 - d) * u),
        f,
      );
      canvas.drawLine(
        Offset((5.5 + d) * u, (18.5 - d) * u),
        Offset((8.5 + d) * u, (21.5 - d) * u),
        f,
      );
    }
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}
