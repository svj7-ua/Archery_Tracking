import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/keypad.dart';
import '../../domain/scoring.dart';
import '../../domain/session_models.dart';
import '../../domain/target_faces.dart';
import '../../providers.dart';
import '../../l10n/l10n.dart';
import '../../ui/app_icons.dart';
import '../../ui/arrow_colors.dart';
import '../../ui/theme/tokens.dart';
import '../../widgets/target_painter.dart';

/// Radio del asta (cm): una flecha cuyo borde toca la línea vale el valor
/// superior, aunque su centro caiga justo fuera.
const shaftRadiusCm = 0.275;

/// Alto fijo de la zona de resultado y chips (evita que la lista de tiradas
/// «salte» al colocar la marca).
const _resultAreaHeight = 92.0;

/// Anotación por posición: se toca (o arrastra) sobre la diana; una lupa
/// desplazada sobre el dedo permite colocar la flecha con precisión. Al
/// soltar queda una marca provisional que se puede mover; la puntuación se
/// calcula sola y se puede corregir antes de confirmar.
class PositionEntry extends ConsumerStatefulWidget {
  const PositionEntry({
    super.key,
    required this.session,
    required this.round,
    this.maxSide = 300,
    this.unscored = false,
    this.arrowNumber,
    this.requireNumber = false,
    this.onConfirmed,
  });

  final ArcherySession session;
  final SessionRound round;

  /// Lado máximo de la diana según el alto disponible en pantalla.
  final double maxSide;

  /// Entrenamiento / selección de flechas: solo se registra la posición, sin
  /// mostrar ni pedir puntuación.
  final bool unscored;

  /// Número de la flecha que se va a registrar (selección de flechas).
  final int? arrowNumber;
  final bool requireNumber;
  final VoidCallback? onConfirmed;

  @override
  ConsumerState<PositionEntry> createState() => _PositionEntryState();
}

class _PositionEntryState extends ConsumerState<PositionEntry> {
  static const _zoom = 4.0;
  static const _magnifier = 110.0;

  Offset? _pointCm; // marca provisional (cm, y hacia arriba)
  Offset? _fingerPx; // posición del dedo mientras se arrastra
  Arrow? _override; // corrección manual del valor
  int? _spot; // spot elegido (null = automático)

  @override
  void didUpdateWidget(PositionEntry old) {
    super.didUpdateWidget(old);
    // Si cambia la sesión de fondo (deshacer, otra flecha, otra tanda), la
    // marca provisional ya no es válida.
    if (old.round.arrowCount != widget.round.arrowCount ||
        old.round.spec.face != widget.round.spec.face) {
      _pointCm = null;
      _fingerPx = null;
      _override = null;
      _spot = null;
    }
  }

  TargetFace get _face => widget.round.spec.face;

  int get _autoSpot {
    if (_face.spots <= 1) return 0;
    final ends = widget.round.ends;
    final inEnd =
        ends.isEmpty ||
            ends.last.arrows.length >= widget.round.spec.arrowsPerEnd
        ? 0
        : ends.last.arrows.length;
    return inEnd % _face.spots;
  }

  int get _currentSpot => _spot ?? _autoSpot;

  Arrow? _computed() {
    final p = _pointCm;
    if (p == null) return null;
    return scoreArrow(
      _face,
      p.dx,
      p.dy,
      compoundInnerTen: widget.session.compoundInnerTen,
      arrowRadiusCm: shaftRadiusCm,
      spot: _currentSpot,
      n: widget.arrowNumber,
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
      n: c.n,
    );
  }

  Offset _toCm(Offset px, Size size, double pxPerCm) => Offset(
    (px.dx - size.width / 2) / pxPerCm,
    -(px.dy - size.height / 2) / pxPerCm,
  );

  void _place(
    Offset local,
    Size size,
    double pxPerCm, {
    bool resetOverride = true,
  }) {
    setState(() {
      _fingerPx = local;
      _pointCm = _toCm(local, size, pxPerCm);
      if (resetOverride) _override = null;
    });
  }

  void _release() => setState(() => _fingerPx = null);

  Future<void> _confirm() async {
    final a = _final();
    if (a == null) return;
    setState(() {
      _pointCm = null;
      _override = null;
      _spot = null;
    });
    await ref.read(activeSessionProvider.notifier).addArrow(a);
    widget.onConfirmed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final face = _face;
    final spot = _currentSpot;
    final placed = [
      for (final a in widget.round.arrows)
        if (a.hasPosition && a.spot == spot) a,
    ];
    final computed = _computed();
    final result = _final();
    final keys = keypadArrows(
      face,
      compoundInnerTen: widget.session.compoundInnerTen,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.xs, Gap.sm, Gap.sm),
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
                      ButtonSegment(
                        value: i,
                        label: Text(context.l10n.targetSpot(i + 1)),
                      ),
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
                final side = math.max(
                  120.0,
                  math.min(c.maxWidth, widget.maxSide),
                );
                final size = Size(side, side);
                final pxPerCm = (side / 2) / (face.scoringRadiusCm * 1.1);
                return Semantics(
                  label: context.l10n.targetSemantics(context.l10n.face(face)),
                  child: SizedBox(
                    width: side,
                    height: side,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: GestureDetector(
                            onPanStart: (d) =>
                                _place(d.localPosition, size, pxPerCm),
                            onPanUpdate: (d) => _place(
                              d.localPosition,
                              size,
                              pxPerCm,
                              resetOverride: false,
                            ),
                            onPanEnd: (_) => _release(),
                            onPanCancel: _release,
                            onTapDown: (d) =>
                                _place(d.localPosition, size, pxPerCm),
                            onTapUp: (_) => _release(),
                            onTapCancel: _release,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(Radii.sm),
                              child: CustomPaint(
                                painter: TargetPainter(
                                  face: face,
                                  pxPerCm: pxPerCm,
                                  arrows: placed,
                                  markerCm: _pointCm,
                                  palette: context.appColors,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_fingerPx != null && _pointCm != null)
                          _magnifierWidget(face, size, pxPerCm, placed),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: _resultAreaHeight,
              child: widget.unscored
                  ? _unscoredResult(result)
                  : result == null
                  ? Center(child: Text(context.l10n.entryTapPrompt))
                  : Column(
                      children: [
                        Row(
                          children: [
                            _ValueBadge(arrow: result),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _override == null
                                    ? context.l10n.entryComputed
                                    : context.l10n.entryCorrected(
                                        computed!.label,
                                      ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              onPressed: _confirm,
                              icon: const Icon(AppIcons.check),
                              label: Text(context.l10n.entryConfirm),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 40,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (final k in keys)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: Semantics(
                                    label: k.isMiss
                                        ? context.l10n.keypadMiss
                                        : (k.isX
                                              ? (widget.session.compoundInnerTen
                                                    ? context
                                                          .l10n
                                                          .keypadInnerTen
                                                    : 'X')
                                              : '${k.value}'),
                                    excludeSemantics: true,
                                    child: ChoiceChip(
                                      label: Text(k.label),
                                      selected: result.label == k.label,
                                      onSelected: (_) => setState(
                                        // Elegir el valor calculado quita la corrección.
                                        () => _override =
                                            k.label == computed!.label
                                            ? null
                                            : k,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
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

  /// Zona de resultado sin puntuación: solo confirmar el impacto marcado.
  Widget _unscoredResult(Arrow? result) {
    final needsNumber = widget.requireNumber && widget.arrowNumber == null;
    if (result == null) {
      return Center(
        child: Text(
          needsNumber
              ? context.l10n.entryPickArrowNumber
              : context.l10n.entryTapPrompt,
        ),
      );
    }
    return Center(
      child: FilledButton.icon(
        onPressed: needsNumber ? null : _confirm,
        icon: const Icon(AppIcons.check),
        label: Text(
          widget.arrowNumber == null
              ? context.l10n.entryConfirmImpact
              : context.l10n.entryConfirmArrow(widget.arrowNumber!),
        ),
      ),
    );
  }

  Widget _magnifierWidget(
    TargetFace face,
    Size size,
    double pxPerCm,
    List<Arrow> placed,
  ) {
    const d = _magnifier;
    final f = _fingerPx!;
    final above = f.dy > d + 30;
    final maxLeft = math.max(0.0, size.width - d);
    final left = (f.dx - d / 2).clamp(0.0, maxLeft);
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
            border: Border.all(color: context.colors.onSurface, width: 2),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                color: context.colors.shadow.withValues(alpha: 0.38),
              ),
            ],
          ),
          child: ClipOval(
            child: CustomPaint(
              painter: TargetPainter(
                face: face,
                pxPerCm: pxPerCm * _zoom,
                viewCenterCm: _pointCm!,
                arrows: placed,
                crosshair: true,
                palette: context.appColors,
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
        border: Border.all(color: context.appColors.chipBorder),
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
