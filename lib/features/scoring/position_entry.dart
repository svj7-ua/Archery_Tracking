import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/keypad.dart';
import '../../domain/scoring.dart';
import '../../domain/session_models.dart';
import '../../domain/target_faces.dart';
import '../../providers.dart';
import '../../ui/arrow_colors.dart';
import '../../widgets/target_painter.dart';

/// Anotación por posición: se toca (o arrastra) sobre la diana; una lupa
/// desplazada sobre el dedo permite colocar la flecha con precisión. Al
/// soltar queda una marca provisional que se puede mover; la puntuación se
/// calcula sola y se puede corregir antes de confirmar.
class PositionEntry extends ConsumerStatefulWidget {
  const PositionEntry({super.key, required this.session, required this.round});

  final ArcherySession session;
  final SessionRound round;

  @override
  ConsumerState<PositionEntry> createState() => _PositionEntryState();
}

class _PositionEntryState extends ConsumerState<PositionEntry> {
  static const _zoom = 4.0;

  Offset? _pointCm; // marca provisional (cm, y hacia arriba)
  Offset? _fingerPx; // posición del dedo mientras se arrastra
  Arrow? _override; // corrección manual del valor
  int? _spot; // spot elegido (null = automático)

  int get _autoSpot {
    final face = widget.round.spec.face;
    if (face.spots <= 1) return 0;
    final ends = widget.round.ends;
    final inEnd = ends.isEmpty || ends.last.arrows.length >= widget.round.spec.arrowsPerEnd
        ? 0
        : ends.last.arrows.length;
    return inEnd % face.spots;
  }

  int get _currentSpot => _spot ?? _autoSpot;

  Arrow? _computed() {
    final p = _pointCm;
    if (p == null) return null;
    return scoreArrow(
      widget.round.spec.face,
      p.dx,
      p.dy,
      compoundInnerTen: widget.session.compoundInnerTen,
      spot: _currentSpot,
    );
  }

  Arrow? _final() {
    final c = _computed();
    if (c == null) return null;
    final o = _override;
    if (o == null) return c;
    // Se conserva la posición y se cambia solo el valor.
    return Arrow(
      o.value,
      isX: o.isX,
      xCm: c.xCm,
      yCm: c.yCm,
      spot: c.spot,
    );
  }

  Offset _toCm(Offset px, Size size, double pxPerCm) =>
      Offset((px.dx - size.width / 2) / pxPerCm, -(px.dy - size.height / 2) / pxPerCm);

  Future<void> _confirm() async {
    final a = _final();
    if (a == null) return;
    setState(() {
      _pointCm = null;
      _override = null;
      _spot = null;
    });
    await ref.read(activeSessionProvider.notifier).addArrow(a);
  }

  @override
  Widget build(BuildContext context) {
    final face = widget.round.spec.face;
    final spot = _currentSpot;
    final placed = [
      for (final a in widget.round.arrows)
        if (a.hasPosition && a.spot == spot) a,
    ];
    final computed = _computed();
    final result = _final();
    final keys = keypadArrows(face, compoundInnerTen: widget.session.compoundInnerTen);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (face.spots > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (var i = 0; i < face.spots; i++)
                      ButtonSegment(value: i, label: Text('Spot ${i + 1}')),
                  ],
                  selected: {spot},
                  onSelectionChanged: (s) => setState(() {
                    _spot = s.first;
                    _pointCm = null;
                    _override = null;
                  }),
                ),
              ),
            LayoutBuilder(
              builder: (context, c) {
                final side = c.maxWidth.clamp(0.0, 300.0);
                final size = Size(side, side);
                final pxPerCm = (side / 2) / (face.scoringRadiusCm * 1.1);
                return SizedBox(
                  width: side,
                  height: side,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          onPanStart: (d) => setState(() {
                            _fingerPx = d.localPosition;
                            _pointCm = _toCm(d.localPosition, size, pxPerCm);
                            _override = null;
                          }),
                          onPanUpdate: (d) => setState(() {
                            _fingerPx = d.localPosition;
                            _pointCm = _toCm(d.localPosition, size, pxPerCm);
                          }),
                          onPanEnd: (_) => setState(() => _fingerPx = null),
                          onTapDown: (d) => setState(() {
                            _fingerPx = d.localPosition;
                            _pointCm = _toCm(d.localPosition, size, pxPerCm);
                            _override = null;
                          }),
                          onTapUp: (_) => setState(() => _fingerPx = null),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CustomPaint(
                              painter: TargetPainter(
                                face: face,
                                pxPerCm: pxPerCm,
                                arrows: placed,
                                markerCm: _pointCm,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_fingerPx != null && _pointCm != null)
                        _magnifier(face, size, pxPerCm, placed),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            if (result == null)
              const Text('Toca la diana donde se clavó la flecha')
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ValueBadge(arrow: result),
                  const SizedBox(width: 8),
                  Text(
                    _override == null ? 'Calculado' : 'Corregido (calculado: ${computed!.label})',
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _confirm,
                    icon: const Icon(Icons.check),
                    label: const Text('Confirmar'),
                  ),
                ],
              ),
            if (result != null)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final k in keys)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ChoiceChip(
                          label: Text(k.label),
                          selected: result.label == k.label,
                          onSelected: (_) => setState(() => _override = k),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _magnifier(TargetFace face, Size size, double pxPerCm, List<Arrow> placed) {
    const d = 110.0;
    final f = _fingerPx!;
    final above = f.dy > d + 30;
    final left = (f.dx - d / 2).clamp(0.0, size.width - d);
    final top = above ? f.dy - d - 30 : f.dy + 30;
    return Positioned(
      left: left,
      top: top,
      width: d,
      height: d,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black87, width: 2),
            boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black38)],
          ),
          child: ClipOval(
            child: CustomPaint(
              painter: TargetPainter(
                face: face,
                pxPerCm: pxPerCm * _zoom,
                viewCenterCm: _pointCm!,
                arrows: placed,
                crosshair: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ValueBadge extends StatelessWidget {
  const _ValueBadge({required this.arrow});
  final Arrow arrow;

  @override
  Widget build(BuildContext context) {
    final c = arrowColor(arrow);
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black26),
      ),
      child: Text(
        arrow.label,
        style: TextStyle(
          color: onColor(c),
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}
