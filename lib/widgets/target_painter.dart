import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/scoring.dart';
import '../domain/stats.dart';
import '../domain/target_faces.dart';

/// Colores de los anillos según el valor (WA): blanco 1-2, negro 3-4,
/// azul 5-6, rojo 7-8, amarillo 9-10.
Color ringColor(int value) {
  if (value >= 9) return const Color(0xFFFFD500);
  if (value >= 7) return const Color(0xFFE53935);
  if (value >= 5) return const Color(0xFF1E88E5);
  if (value >= 3) return const Color(0xFF212121);
  return const Color(0xFFFFFFFF);
}

/// Dibuja un spot de diana. Las coordenadas del dominio están en cm respecto
/// al centro (x a la derecha, y hacia arriba); aquí se pasan a píxeles con
/// [pxPerCm] y se centra la vista en [viewCenterCm].
class TargetPainter extends CustomPainter {
  TargetPainter({
    required this.face,
    required this.pxPerCm,
    this.viewCenterCm = Offset.zero,
    this.arrows = const [],
    this.markerCm,
    this.group,
    this.crosshair = false,
    this.marks = const [],
  });

  final TargetFace face;
  final double pxPerCm;
  final Offset viewCenterCm;

  /// Flechas ya clavadas (solo las que tienen posición).
  final List<Arrow> arrows;

  /// Flecha en preparación (aún sin confirmar).
  final Offset? markerCm;

  /// Si se indica, dibuja el centro del grupo y su dispersión media.
  final GroupStats? group;

  /// Cruz en el centro de la vista (para la lupa).
  final bool crosshair;

  /// Impactos con color propio (flechas de un ranking, atípicos huecos...).
  final List<ImpactMark> marks;

  Offset _px(Size size, double xCm, double yCm) => Offset(
    size.width / 2 + (xCm - viewCenterCm.dx) * pxPerCm,
    size.height / 2 - (yCm - viewCenterCm.dy) * pxPerCm,
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFECEFF1),
    );
    final c = _px(size, 0, 0);

    for (var v = face.minValue; v <= 10; v++) {
      final r = face.ringOuterRadius(v) * pxPerCm;
      canvas.drawCircle(c, r, Paint()..color = ringColor(v));
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = ringColor(v).computeLuminance() > 0.3
              ? Colors.black54
              : Colors.white70,
      );
    }
    canvas.drawCircle(
      c,
      face.xRadiusCm * pxPerCm,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black54,
    );

    final dot = Paint()..color = Colors.black;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white;
    for (final a in arrows) {
      if (!a.hasPosition) continue;
      final p = _px(size, a.xCm!, a.yCm!);
      canvas.drawCircle(p, 4, dot);
      canvas.drawCircle(p, 4, ring);
    }

    for (final m in marks) {
      final p = _px(size, m.xCm, m.yCm);
      if (m.hollow) {
        canvas.drawCircle(
          p,
          5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = m.color,
        );
      } else {
        canvas.drawCircle(p, 4.5, Paint()..color = m.color);
        canvas.drawCircle(p, 4.5, ring);
      }
    }

    final g = group;
    if (g != null) {
      final p = _px(size, g.centerXCm, g.centerYCm);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFD500F9);
      canvas.drawCircle(p, math.max(g.meanRadiusCm * pxPerCm, 3), paint);
      canvas.drawLine(p.translate(-8, 0), p.translate(8, 0), paint);
      canvas.drawLine(p.translate(0, -8), p.translate(0, 8), paint);
    }

    final m = markerCm;
    if (m != null) {
      final p = _px(size, m.dx, m.dy);
      final mark = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.greenAccent.shade700;
      canvas.drawCircle(p, 7, mark);
      canvas.drawCircle(p, 1.5, Paint()..color = Colors.greenAccent.shade700);
    }

    if (crosshair) {
      final cross = Paint()
        ..strokeWidth = 1
        ..color = Colors.black87;
      final mid = size.center(Offset.zero);
      canvas.drawLine(mid.translate(-12, 0), mid.translate(12, 0), cross);
      canvas.drawLine(mid.translate(0, -12), mid.translate(0, 12), cross);
    }
  }

  @override
  bool shouldRepaint(TargetPainter old) =>
      old.face != face ||
      old.pxPerCm != pxPerCm ||
      old.viewCenterCm != viewCenterCm ||
      old.markerCm != markerCm ||
      old.crosshair != crosshair ||
      old.group != group ||
      !identical(old.marks, marks) ||
      old.arrows.length != arrows.length ||
      !_sameArrows(old.arrows, arrows);

  static bool _sameArrows(List<Arrow> a, List<Arrow> b) {
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Mapa de impactos de solo lectura: flechas con posición y, si hay, centro
/// y dispersión del grupo.
class ImpactMap extends StatelessWidget {
  const ImpactMap({
    super.key,
    required this.face,
    required this.arrows,
    this.spot,
    this.size = 280,
    this.marks = const [],
  });

  final TargetFace face;
  final List<Arrow> arrows;

  /// Spot a mostrar en dianas triples (null = todos juntos).
  final int? spot;
  final double size;

  /// Marcas extra (p. ej. atípicos como anillos huecos).
  final List<ImpactMark> marks;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final a in arrows)
        if (a.hasPosition && (spot == null || a.spot == spot)) a,
    ];
    final pxPerCm = (size / 2) / (face.scoringRadiusCm * 1.1);
    final g = computeGroup(shown);
    return Semantics(
      label: g == null
          ? 'Mapa de impactos sin flechas con posición'
          : 'Mapa de impactos: ${g.n} flechas, dispersión media '
                '${g.meanRadiusCm.toStringAsFixed(1)} centímetros',
      child: SizedBox(
        width: size,
        height: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CustomPaint(
            painter: TargetPainter(
              face: face,
              pxPerCm: pxPerCm,
              arrows: shown,
              group: g,
              marks: marks,
            ),
          ),
        ),
      ),
    );
  }
}

/// Impacto dibujado con un color propio. [hollow] = excluido (atípico): se
/// sigue viendo, pero como anillo vacío.
class ImpactMark {
  const ImpactMark(this.xCm, this.yCm, this.color, {this.hollow = false});
  final double xCm;
  final double yCm;
  final Color color;
  final bool hollow;
}
