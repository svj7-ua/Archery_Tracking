import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart' show detailPath;
import '../../domain/analysis/arrow_ranking.dart';
import '../../domain/analysis/competition_stats.dart';
import '../../domain/analysis/dispersion_stats.dart';
import '../../domain/analysis/geometry.dart';
import '../../domain/analysis/samples.dart';
import '../../domain/progress.dart';
import '../../domain/session_models.dart';
import '../../providers.dart';
import '../equipment/arrow_ranking_view.dart';
import 'filter_sheet.dart';

/// Estadísticas con filtros combinables. Todas las cifras se calculan solo
/// con las tandas que cumplen los filtros activos. Las puntuaciones usan
/// únicamente Competición; la agrupación puede usar todos los modos con
/// impactos registrados, y la exclusión de atípicos solo actúa sobre
/// Entrenamiento.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    final filter = ref.watch(statsFilterProvider);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => context.go('/')),
          title: const Text('Estadísticas'),
          actions: [
            Badge(
              isLabelVisible: filter.isActive,
              label: Text('${filter.activeCount}'),
              child: IconButton(
                tooltip: 'Filtros',
                icon: const Icon(Icons.filter_list),
                onPressed: () =>
                    _openFilters(context, ref, sessions.value ?? []),
              ),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'General'),
              Tab(text: 'Equipo'),
              Tab(text: 'Entrenamiento'),
              Tab(text: 'Competición'),
            ],
          ),
        ),
        body: sessions.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (list) {
            final samples = filter.apply(list);
            final matching = {for (final s in samples) s.sessionId}.length;
            return Column(
              children: [
                _ActiveFilters(
                  filter: filter,
                  options: FilterOptions(list),
                  sessions: matching,
                  total: list.length,
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _GeneralTab(samples: samples),
                      _EquipmentTab(samples: samples),
                      _TrainingTab(samples: samples),
                      _CompetitionTab(samples: samples),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openFilters(
    BuildContext context,
    WidgetRef ref,
    List<ArcherySession> list,
  ) async {
    final result = await showModalBottomSheet<StatsFilter>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterSheet(
        initial: ref.read(statsFilterProvider),
        options: FilterOptions(list),
      ),
    );
    if (result != null) ref.read(statsFilterProvider.notifier).set(result);
  }
}

/// Resumen de los filtros activos, con botón para restablecerlos.
class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters({
    required this.filter,
    required this.options,
    required this.sessions,
    required this.total,
  });

  final StatsFilter filter;
  final FilterOptions options;
  final int sessions;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = <String>[
      if (filter.from != null || filter.to != null)
        '${filter.from == null ? '…' : fmtDay(filter.from!)} – '
            '${filter.to == null ? '…' : fmtDay(filter.to!)}',
      for (final m in filter.modes) m.label,
      for (final b in filter.bowTypes) b.label,
      for (final id in filter.bowIds)
        'Arco: ${id == StatsFilter.noProfile ? 'sin perfil' : options.bows[id] ?? '?'}',
      for (final id in filter.arrowIds)
        'Flechas: ${id == StatsFilter.noProfile ? 'sin perfil' : options.arrows[id] ?? '?'}',
      for (final d in filter.distances) '$d m',
      if (filter.faceIds.isNotEmpty) '${filter.faceIds.length} diana(s)',
      if (filter.sessionIds.isNotEmpty)
        '${filter.sessionIds.length} sesión(es)',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              labels.isEmpty
                  ? 'Sin filtros · $total sesiones'
                  : '$sessions de $total sesiones · ${labels.join(' · ')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (filter.isActive)
            TextButton(
              onPressed: () => ref.read(statsFilterProvider.notifier).reset(),
              child: const Text('Restablecer'),
            ),
        ],
      ),
    );
  }
}

String _mrad(double? v) => v == null ? '—' : '${v.toStringAsFixed(2)} mrad';

/// Si todas las tandas son de la misma distancia, equivalencia en cm.
String _cmNote(List<RoundSample> samples, double? mrad) {
  final d = {for (final s in samples) s.distanceM};
  if (mrad == null || d.length != 1) return '';
  return ' (≈ ${mradToCm(mrad, d.first).toStringAsFixed(1)} cm a ${d.first} m)';
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

class _Info extends StatelessWidget {
  const _Info(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

// ───────────────────────── General ─────────────────────────

class _GeneralTab extends StatelessWidget {
  const _GeneralTab({required this.samples});
  final List<RoundSample> samples;

  @override
  Widget build(BuildContext context) {
    if (samples.isEmpty) {
      return const _Empty('No hay sesiones con estos filtros.');
    }
    final t = Theme.of(context).textTheme;
    final sum = summarizeDispersion(samples);
    final comp = summarizeCompetition(samples);
    final series = dispersionSeries(samples, adjusted: false);
    final consistency = consistencyOf(series);
    final sessions = {for (final s in samples) s.sessionId}.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$sessions sesiones · ${sum.shots} impactos con posición',
                  style: t.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  comp.arrowCount == 0
                      ? 'Media de puntos: sin sesiones de competición.'
                      : 'Media de puntos (solo competición): '
                            '${comp.averagePerArrow.toStringAsFixed(2)} por flecha',
                ),
                const SizedBox(height: 4),
                Text(
                  'Dispersión σ: ${_mrad(sum.raw.sigma)}'
                  '${_cmNote(samples, sum.raw.sigma)}',
                ),
                if (sum.excluded > 0)
                  Text(
                    'Ajustada (entrenamiento sin atípicos): '
                    '${_mrad(sum.adjusted.sigma)}',
                  ),
                if (consistency != null)
                  Text(
                    'Consistencia entre sesiones: ±${consistency.toStringAsFixed(2)} mrad',
                  ),
              ],
            ),
          ),
        ),
        const _Info(
          'σ = dispersión radial de los impactos alrededor del centro de '
          'cada grupo; menor es mejor. 1 mrad = 1 cm a 10 m.',
        ),
        const SizedBox(height: 8),
        Text('Evolución de la dispersión', style: t.titleMedium),
        const SizedBox(height: 12),
        if (series.length < 2)
          const _Info('Hacen falta al menos dos sesiones con impactos.')
        else
          SizedBox(
            height: 220,
            child: _LineChartBox(
              dates: [for (final p in series) p.date],
              lines: [
                _Line([for (final p in series) p.sigmaMrad], null),
              ],
              unit: 2,
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── Equipo ─────────────────────────

class _EquipmentTab extends StatefulWidget {
  const _EquipmentTab({required this.samples});
  final List<RoundSample> samples;

  @override
  State<_EquipmentTab> createState() => _EquipmentTabState();
}

class _EquipmentTabState extends State<_EquipmentTab> {
  String? _rankKey;

  @override
  Widget build(BuildContext context) {
    final samples = widget.samples;
    final t = Theme.of(context).textTheme;
    final bows = compareBows(samples, adjusted: false);
    final arrows = compareArrows(samples, adjusted: false);
    final keys = <String, String>{};
    for (final s in samples) {
      final p = s.arrowProfile;
      if (s.mode == ShootingMode.arrowSelection && p != null) {
        keys[p.key] = p.rev > 1 ? '${p.name} (r${p.rev})' : p.name;
      }
    }
    final rankKey = keys.containsKey(_rankKey)
        ? _rankKey
        : keys.keys.firstOrNull;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Info(
          'Se compara la agrupación (σ en mrad, menor = mejor), no la '
          'puntuación. Cada barra lleva su intervalo al 80 %; con menos de '
          '${ConfigStats.minShots} impactos o ${ConfigStats.minSessions} '
          'sesiones no hay datos suficientes para sacar conclusiones.',
        ),
        Text('Perfiles de arco', style: t.titleMedium),
        _ConfigList(items: bows, empty: 'Ninguna sesión con perfil de arco.'),
        const SizedBox(height: 16),
        Text('Perfiles de flechas', style: t.titleMedium),
        _ConfigList(
          items: arrows,
          empty: 'Ninguna sesión con perfil de flechas.',
        ),
        const SizedBox(height: 24),
        if (keys.isEmpty)
          const _Info(
            'Para elegir tus mejores flechas crea una sesión de «Selección '
            'de flechas».',
          )
        else ...[
          if (keys.length > 1)
            DropdownButtonFormField<String>(
              key: ValueKey(rankKey),
              initialValue: rankKey,
              decoration: const InputDecoration(
                labelText: 'Flechas a clasificar',
              ),
              items: [
                for (final e in keys.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _rankKey = v),
            ),
          const SizedBox(height: 8),
          ArrowRankingView(
            key: ValueKey(rankKey),
            ranking: rankArrows(samples, rankKey!),
          ),
        ],
      ],
    );
  }
}

class _ConfigList extends StatelessWidget {
  const _ConfigList({required this.items, required this.empty});
  final List<ConfigStats> items;
  final String empty;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return _Info(empty);
    final maxS = items
        .map((c) => c.interval?.$2 ?? c.sigmaMrad ?? 0)
        .fold(0.0, (a, b) => a > b ? a : b);
    final best = items.first.sufficient ? items.first : null;
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final c in items)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.label,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (identical(c, best))
                        Chip(
                          label: const Text('Más agrupada'),
                          visualDensity: VisualDensity.compact,
                          backgroundColor: cs.primaryContainer,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (c.sigmaMrad != null && maxS > 0)
                    _RangeBar(
                      sigma: c.sigmaMrad!,
                      lo: c.interval!.$1,
                      hi: c.interval!.$2,
                      max: maxS,
                      muted: !c.sufficient,
                    ),
                  Text(
                    'σ ${_mrad(c.sigmaMrad)}'
                    '${c.interval == null ? '' : ' (${c.interval!.$1.toStringAsFixed(2)}–${c.interval!.$2.toStringAsFixed(2)})'}'
                    '${c.distances.length == 1 ? ' ≈ ${c.sigmaCmAt(c.distances.first)?.toStringAsFixed(1)} cm a ${c.distances.first} m' : ''}',
                  ),
                  Text(
                    '${c.shots} impactos · ${c.sessions} '
                    'sesion${c.sessions == 1 ? '' : 'es'}'
                    '${c.excluded > 0 ? ' · ${c.excluded} atípicos excluidos' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (!c.sufficient)
                    Text(
                      'Datos insuficientes para comparar (mínimo '
                      '${ConfigStats.minShots} impactos en '
                      '${ConfigStats.minSessions} sesiones).',
                      style: TextStyle(color: cs.error, fontSize: 12),
                    ),
                  if (c.distances.length > 1)
                    Text(
                      'Mezcla distancias (${c.distances.join(', ')} m); '
                      'se compara en mrad.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        if (items.length >= 2 && items[0].sufficient && items[1].sufficient)
          _Info(
            clearlyDifferent(items[0], items[1])
                ? 'La diferencia entre «${items[0].label}» y «${items[1].label}» '
                      'es clara (los intervalos no se solapan).'
                : 'Sin diferencia clara entre «${items[0].label}» y '
                      '«${items[1].label}»: los intervalos se solapan.',
          ),
      ],
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar({
    required this.sigma,
    required this.lo,
    required this.hi,
    required this.max,
    required this.muted,
  });

  final double sigma;
  final double lo;
  final double hi;
  final double max;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = muted ? cs.outline : cs.primary;
    return SizedBox(
      height: 18,
      child: CustomPaint(
        size: const Size(double.infinity, 18),
        painter: _RangePainter(sigma / max, lo / max, hi / max, color),
      ),
    );
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.s, this.lo, this.hi, this.color);
  final double s;
  final double lo;
  final double hi;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final mid = size.height / 2;
    canvas.drawRect(
      Rect.fromLTWH(0, mid - 5, s * w, 10),
      Paint()..color = color.withValues(alpha: 0.35),
    );
    final line = Paint()
      ..color = color
      ..strokeWidth = 2;
    canvas.drawLine(Offset(lo * w, mid), Offset(hi * w, mid), line);
    canvas.drawLine(Offset(lo * w, mid - 5), Offset(lo * w, mid + 5), line);
    canvas.drawLine(Offset(hi * w, mid - 5), Offset(hi * w, mid + 5), line);
    canvas.drawCircle(Offset(s * w, mid), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RangePainter o) =>
      o.s != s || o.lo != lo || o.hi != hi || o.color != color;
}

// ───────────────────────── Entrenamiento ─────────────────────────

class _TrainingTab extends StatelessWidget {
  const _TrainingTab({required this.samples});
  final List<RoundSample> samples;

  @override
  Widget build(BuildContext context) {
    final train = [
      for (final s in samples)
        if (s.mode == ShootingMode.training) s,
    ];
    if (train.isEmpty) {
      return const _Empty(
        'No hay sesiones de entrenamiento con estos filtros.',
      );
    }
    final t = Theme.of(context).textTheme;
    final sum = summarizeDispersion(train);
    final rawAll = dispersionSeries(train, adjusted: false);
    final adjAll = dispersionSeries(train);
    final both = {for (final p in adjAll) p.sessionId}
        .intersection({for (final p in rawAll) p.sessionId});
    final raw = [
      for (final p in rawAll)
        if (both.contains(p.sessionId)) p,
    ];
    final adj = [
      for (final p in adjAll)
        if (both.contains(p.sessionId)) p,
    ];
    final consRaw = consistencyOf(raw);
    final consAdj = consistencyOf(adj);
    final sessions = {for (final s in train) s.sessionId}.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$sessions sesiones · ${sum.trainingShots} impactos',
                  style: t.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Agrupación bruta: ${_mrad(sum.raw.sigma)}'
                  '${_cmNote(train, sum.raw.sigma)}',
                ),
                Text(
                  'Agrupación ajustada: ${_mrad(sum.adjusted.sigma)}'
                  '${_cmNote(train, sum.adjusted.sigma)}',
                ),
                Text(
                  'Atípicos excluidos: ${sum.excluded} de '
                  '${sum.trainingShots} (${sum.excludedPct.toStringAsFixed(1)} %)',
                ),
                if (consRaw != null && consAdj != null)
                  Text(
                    'Consistencia entre sesiones: bruta ±${consRaw.toStringAsFixed(2)} · '
                    'ajustada ±${consAdj.toStringAsFixed(2)} mrad',
                  ),
              ],
            ),
          ),
        ),
        const _Info(
          'Atípicos: impactos inusualmente lejos del centro de su propio '
          'grupo (MAD, z > 3,5; solo con 8 o más impactos). Nunca se borran: '
          'los datos originales siguen disponibles y los atípicos se ven '
          'huecos en cada sesión.',
        ),
        const SizedBox(height: 8),
        Text('Bruta frente a ajustada por sesión', style: t.titleMedium),
        const SizedBox(height: 12),
        if (adj.length < 2)
          const _Info('Hacen falta al menos dos sesiones.')
        else
          SizedBox(
            height: 220,
            child: _LineChartBox(
              dates: [for (final p in adj) p.date],
              lines: [
                _Line(
                  [for (final p in raw) p.sigmaMrad],
                  'Bruta',
                  dashed: true,
                ),
                _Line([for (final p in adj) p.sigmaMrad], 'Ajustada'),
              ],
              unit: 2,
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── Competición ─────────────────────────

class _CompetitionTab extends StatelessWidget {
  const _CompetitionTab({required this.samples});
  final List<RoundSample> samples;

  @override
  Widget build(BuildContext context) {
    final sum = summarizeCompetition(samples);
    if (sum.arrowCount == 0) {
      return const _Empty('No hay sesiones de competición con estos filtros.');
    }
    final t = Theme.of(context).textTheme;
    final done = [
      for (final s in sum.sessions)
        if (s.complete) s,
    ];
    final points = [
      for (final s in sum.sessions)
        ProgressPoint(
          date: s.date,
          average: s.average,
          total: s.total,
          arrowCount: s.arrows,
          sessionId: s.sessionId,
        ),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${sum.sessions.length} sesiones · ${sum.arrowCount} flechas',
                  style: t.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Media por flecha: ${sum.averagePerArrow.toStringAsFixed(2)}',
                ),
                Text(
                  'Media por tirada: ${sum.averagePerEnd.toStringAsFixed(1)}',
                ),
                if (sum.bestTotal != null)
                  Text(
                    'Mejor total: ${sum.bestTotal} · total medio: '
                    '${sum.averageTotal!.toStringAsFixed(1)} '
                    '(${done.length} completas)',
                  ),
              ],
            ),
          ),
        ),
        const _Info(
          'Solo sesiones de competición. Los totales comparan únicamente '
          'sesiones terminadas; los atípicos nunca se excluyen aquí.',
        ),
        if (points.length >= 2) ...[
          const SizedBox(height: 8),
          Text('Media por flecha', style: t.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: _LineChartBox(
              dates: [for (final p in points) p.date],
              lines: [
                _Line([for (final p in points) p.average], null),
              ],
              unit: 2,
              maxCap: 10,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text('Historial', style: t.titleMedium),
        for (final s in sum.sessions.reversed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(fmtDay(s.date)),
            subtitle: Text(
              '${s.arrows} flechas · media ${s.average.toStringAsFixed(2)}'
              '${s.complete ? '' : ' · incompleta'}',
            ),
            trailing: Text('${s.total}', style: t.titleMedium),
            onTap: () => context.go(detailPath(s.sessionId)),
          ),
      ],
    );
  }
}

// ───────────────────────── Gráfica ─────────────────────────

class _Line {
  const _Line(this.ys, this.label, {this.dashed = false});
  final List<double> ys;
  final String? label;
  final bool dashed;
}

class _LineChartBox extends StatelessWidget {
  const _LineChartBox({
    required this.dates,
    required this.lines,
    this.unit = 1,
    this.maxCap,
  });

  final List<DateTime> dates;
  final List<_Line> lines;
  final int unit;
  final double? maxCap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final all = [for (final l in lines) ...l.ys];
    var minY = all.reduce((a, b) => a < b ? a : b);
    var maxY = all.reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY) * 0.15 + 0.05;
    minY = (minY - pad).clamp(0.0, double.infinity);
    maxY = maxY + pad;
    if (maxCap != null && maxY > maxCap!) maxY = maxCap!;
    final colors = [cs.primary, cs.tertiary];
    String date(double x) {
      final i = x.round().clamp(0, dates.length - 1);
      final d = dates[i];
      return '${d.day}/${d.month}';
    }

    return Column(
      children: [
        if (lines.length > 1)
          Wrap(
            spacing: 16,
            children: [
              for (var i = 0; i < lines.length; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 10, color: colors[i % 2]),
                    const SizedBox(width: 4),
                    Text(
                      lines[i].label ?? '',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
        Expanded(
          child: LineChart(
            LineChartData(
              minY: minY,
              maxY: maxY,
              gridData: const FlGridData(drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (v, meta) => Text(
                      v.toStringAsFixed(unit),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: dates.length > 6
                        ? (dates.length / 6).ceilToDouble()
                        : 1,
                    getTitlesWidget: (v, meta) => v == v.roundToDouble()
                        ? Text(date(v), style: const TextStyle(fontSize: 11))
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              lineBarsData: [
                for (var i = 0; i < lines.length; i++)
                  LineChartBarData(
                    spots: [
                      for (var j = 0; j < lines[i].ys.length; j++)
                        FlSpot(j.toDouble(), lines[i].ys[j]),
                    ],
                    color: colors[i % 2],
                    barWidth: 3,
                    dashArray: lines[i].dashed ? [6, 4] : null,
                    dotData: const FlDotData(show: true),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
