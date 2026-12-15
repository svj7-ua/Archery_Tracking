import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/analysis/arrow_ranking.dart';
import '../../domain/analysis/geometry.dart';
import '../../widgets/target_painter.dart';

const _palette = <Color>[
  Color(0xFFD81B60),
  Color(0xFF00897B),
  Color(0xFF3949AB),
  Color(0xFFF4511E),
  Color(0xFF7CB342),
  Color(0xFF8E24AA),
  Color(0xFF00ACC1),
  Color(0xFF6D4C41),
];

Color arrowColorFor(int number) => _palette[number % _palette.length];

String _cm(double mrad, int distanceM) =>
    '${mradToCm(mrad, distanceM).toStringAsFixed(1)} cm';

/// Ranking de flechas: Top 6 / Top 3, tabla con la métrica y cuántos datos
/// hay detrás de cada flecha, y la agrupación individual sobre la diana.
class ArrowRankingView extends StatefulWidget {
  const ArrowRankingView({super.key, required this.ranking});
  final ArrowRanking ranking;

  @override
  State<ArrowRankingView> createState() => _ArrowRankingViewState();
}

class _ArrowRankingViewState extends State<ArrowRankingView> {
  Set<int>? _shown;

  Set<int> get _selected =>
      _shown ?? {for (final e in widget.ranking.top3) e.number};

  void _toggle(int n) => setState(() {
    final s = {..._selected};
    s.contains(n) ? s.remove(n) : s.add(n);
    _shown = s;
  });

  @override
  Widget build(BuildContext context) {
    final r = widget.ranking;
    final t = Theme.of(context).textTheme;
    final warning = r.warning;
    String nums(List<ArrowRank> l) =>
        l.isEmpty ? '—' : l.map((e) => e.number).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Ranking de flechas', style: t.titleMedium)),
            IconButton(
              tooltip: 'Cómo se calcula',
              icon: const Icon(Icons.info_outline),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const _MethodDialog(),
              ),
            ),
          ],
        ),
        if (warning != null)
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber),
                  const SizedBox(width: 8),
                  Expanded(child: Text(warning)),
                ],
              ),
            ),
          ),
        if (r.eligible.isNotEmpty) ...[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Top 6 · clasificación', style: t.labelLarge),
                  Text(nums(r.top6), style: t.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Top 3 · eliminatorias', style: t.labelLarge),
                  Text(nums(r.top3), style: t.headlineSmall),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        if (r.face != null) _GroupMap(ranking: r, shown: _selected),
        const SizedBox(height: 8),
        Text(
          'Agrupación a ${r.refDistanceM} m, sin la puntería de cada tanda. '
          'Marca las flechas que quieras ver.',
          style: t.bodySmall,
        ),
        for (final e in r.entries)
          _Row(
            entry: e,
            distanceM: r.refDistanceM,
            checked: _selected.contains(e.number),
            onToggle: () => _toggle(e.number),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.entry,
    required this.distanceM,
    required this.checked,
    required this.onToggle,
  });

  final ArrowRank entry;
  final int distanceM;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final status = !e.eligible
        ? 'Datos insuficientes (${e.shots}/$rankMinShots impactos)'
        : e.reliable
        ? 'σ ${_cm(e.shrunkMrad!, distanceM)} · radio medio '
              '${_cm(e.meanRadiusMrad, distanceM)}'
        : 'Provisional (1 sesión) · σ ${_cm(e.shrunkMrad!, distanceM)}';
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: arrowColorFor(e.number),
        child: Text(
          '${e.number}',
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
      title: Text(
        e.rank == null
            ? 'Flecha ${e.number}'
            : '#${e.rank} · Flecha ${e.number}',
      ),
      subtitle: Text(
        '$status\n${e.shots} impactos · ${e.sessions} '
        'sesión${e.sessions == 1 ? '' : 'es'}'
        '${e.eligible ? ' · desvío del conjunto ${_cm(e.offsetMrad, distanceM)}' : ''}',
      ),
      isThreeLine: true,
      trailing: Checkbox(value: checked, onChanged: (_) => onToggle()),
      onTap: onToggle,
    );
  }
}

class _GroupMap extends StatelessWidget {
  const _GroupMap({required this.ranking, required this.shown});
  final ArrowRanking ranking;
  final Set<int> shown;

  @override
  Widget build(BuildContext context) {
    final face = ranking.face!;
    final marks = <ImpactMark>[];
    var maxR = 3.0;
    for (final e in ranking.entries) {
      if (!shown.contains(e.number)) continue;
      for (final p in e.points) {
        marks.add(ImpactMark(p.x, p.y, arrowColorFor(e.number)));
        maxR = math.max(maxR, math.sqrt(p.x * p.x + p.y * p.y));
      }
    }
    // Se ajusta el zoom a los impactos (la diana completa los dejaría
    // minúsculos), sin pasar de la diana entera.
    final viewR = math.min(maxR * 1.25, face.scoringRadiusCm * 1.1);
    const size = 300.0;
    return Center(
      child: Semantics(
        label: 'Agrupación de las flechas seleccionadas sobre la diana',
        child: SizedBox(
          width: size,
          height: size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomPaint(
              painter: TargetPainter(
                face: face,
                pxPerCm: (size / 2) / viewR,
                marks: marks,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodDialog extends StatelessWidget {
  const _MethodDialog();

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Cómo se elige'),
    content: const SingleChildScrollView(
      child: Text(
        '• Se usan solo las sesiones de selección de flechas de este perfil '
        '(misma revisión).\n'
        '• Cada impacto se pasa a mrad para poder juntar distancias distintas, '
        'y se resta la puntería de cada tanda: se compara la flecha, no el '
        'día.\n'
        '• Para cada flecha se mide su dispersión σ alrededor de su propio '
        'centro: σ = √(Σd² / (2(n−1))). No importa cuánto se desvíe del '
        'centro de la diana.\n'
        '• Con pocos impactos una σ pequeña puede ser suerte, así que se '
        'acerca a la σ media del perfil (más cuanto menos impactos): una '
        'flecha con 2 impactos no supera a otra con 10.\n'
        '• Solo entran en el ranking flechas con $rankMinShots o más impactos. '
        'Si hay datos de una sola sesión, el resultado es provisional.\n'
        '• «Desvío del conjunto» indica si una flecha, aun agrupada, impacta '
        'en otro sitio que el resto.',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Entendido'),
      ),
    ],
  );
}
