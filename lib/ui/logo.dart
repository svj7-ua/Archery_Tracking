import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';

/// Marca de Archery Tracker: diana de anillos finos con una flecha clavada
/// en el centro. Se dibuja sobre el fondo que ponga quien la use (también
/// genera el icono de la app: tool/generate_icons_test.dart).
class AppLogoPainter extends CustomPainter {
  AppLogoPainter(this.foreground, this.accent);

  final Color foreground;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = foreground
      ..strokeWidth = s * 0.055;
    // Tres anillos y el centro en el color de acento.
    for (final r in [0.36, 0.25, 0.14]) {
      canvas.drawCircle(c, s * r, ring);
    }
    canvas.drawCircle(c, s * 0.06, Paint()..color = accent);

    // Flecha: entra desde arriba a la derecha y se clava en el centro.
    const angle = -math.pi / 4; // dirección hacia arriba-derecha
    final dir = Offset(math.cos(angle), math.sin(angle));
    final tail = c + dir * (s * 0.47);
    final shaft = Paint()
      ..color = accent
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c + dir * (s * 0.05), tail, shaft);
    // Plumas: dos pares en V hacia atrás.
    final normal = Offset(-dir.dy, dir.dx);
    final fletch = Paint()
      ..color = accent
      ..strokeWidth = s * 0.035
      ..strokeCap = StrokeCap.round;
    for (final t in [0.35, 0.41]) {
      final p = c + dir * (s * t);
      final back = dir * (s * 0.06);
      canvas.drawLine(p, p + back + normal * (s * 0.055), fletch);
      canvas.drawLine(p, p + back - normal * (s * 0.055), fletch);
    }
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.foreground != foreground || old.accent != accent;
}

/// Logo con su fondo de marca (esquinas redondeadas). [size] en píxeles
/// lógicos.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: cs.primary,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: CustomPaint(painter: AppLogoPainter(cs.onPrimary, cs.tertiary)),
      ),
    );
  }
}

/// Colores fijos del icono de la app (no dependen del tema).
const logoBackground = brandSeed;
const logoForeground = Color(0xFFFFFFFF);
const logoAccent = brandAccent;
