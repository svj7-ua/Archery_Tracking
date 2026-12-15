import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart' show statsDetailPath;
import '../../domain/analysis/arrow_ranking.dart';
import '../../domain/analysis/competition_stats.dart';
import '../../domain/analysis/dispersion_stats.dart';
import '../../domain/analysis/geometry.dart';
import '../../domain/analysis/samples.dart';
import '../../domain/progress.dart';
import '../../domain/session_models.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../ui/app_icons.dart';
import '../../ui/format.dart';
import '../../ui/theme/tokens.dart';
import '../../ui/widgets.dart';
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
    final l = context.l10n;
    final sessions = ref.watch(sessionsProvider);
    final filter = ref.watch(statsFilterProvider);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.statsTitle),
          actions: [
            Badge(
              isLabelVisible: filter.isActive,
              label: Text(context.fmt.number(filter.activeCount)),
              child: IconButton(
                tooltip: l.statsFilters,
                icon: const Icon(AppIcons.filters),
                onPressed: () =>
                    _openFilters(context, ref, sessions.value ?? []),
              ),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l.statsTabGeneral),
              Tab(text: l.statsTabEquipment),
              Tab(text: l.statsTabTraining),
              Tab(text: l.statsTabCompetition),
            ],
          ),
        ),
        body: sessions.when(
          loading: () => const LoadingView(),
          error: (e, _) =>
              LoadErrorView(onRetry: () => ref.invalidate(sessionsProvider)),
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
    final l = context.l10n;
    final fmt = context.fmt;
    String profile(Map<String, String> names, String id) =>
        id == StatsFilter.noProfile ? l.statsFilterNoProfile : names[id] ?? '?';
    final labels = <String>[
      if (filter.from != null || filter.to != null)
        l.filterRange(
          filter.from == null ? '…' : fmt.date(filter.from!),
          filter.to == null ? '…' : fmt.date(filter.to!),
        ),
      for (final m in filter.modes) l.mode(m),
      for (final b in filter.bowTypes) l.bowType(b),
      for (final id in filter.bowIds)
        l.statsFilterBow(profile(options.bows, id)),
      for (final id in filter.arrowIds)
        l.statsFilterArrows(profile(options.arrows, id)),
      for (final d in filter.distances) l.commonMeters('$d'),
      if (filter.faceIds.isNotEmpty) l.statsFilterFaces(filter.faceIds.length),
      if (filter.sessionIds.isNotEmpty)
        l.commonSessions(filter.sessionIds.length),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.sm, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              labels.isEmpty
                  ? l.statsNoFilters(l.commonSessions(total))
                  : l.statsFilteredSummary(sessions, total, labels.join(' · ')),
              style: context.text.bodySmall,
            ),
          ),
          if (filter.isActive)
            TextButton(
              onPressed: () => ref.read(statsFilterProvider.notifier).reset(),
              child: Text(l.commonReset),
            ),
        ],
      ),
    );
  }
}

String _mrad(BuildContext context, double? v) =>
    v == null ? context.l10n.commonDash : '${context.fmt.number(v, 2)} mrad';

/// Si todas las tandas son de la misma distancia, equivalencia en cm.
String _cmNote(BuildContext context, List<RoundSample> samples, double? mrad) {
  final d = {for (final s in samples) s.distanceM};
  if (mrad == null || d.length != 1) return '';
  final l = context.l10n;
  final cm = context.fmt.number(mradToCm(mrad, d.first), 1);
  return ' (${l.statsApproxCm(cm, l.commonMeters('${d.first}'))})';
}

class _Info extends StatelessWidget {
  const _Info(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Gap.sm),
    child: Text(
      text,
      style: context.text.bodySmall?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}

// ───────────────────────── General ─────────────────────────

class _GeneralTab extends StatelessWidget {
  const _GeneralTab({required this.samples});
  final List<RoundSample> samples;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    if (samples.isEmpty) {
      return EmptyState(
        icon: const Icon(AppIcons.stats),
        title: l.statsEmptyFiltered,
      );
    }
    final t = context.text;
    final sum = summarizeDispersion(samples);
    final comp = summarizeCompetition(samples);
    final series = dispersionSeries(samples, adjusted: false);
    final consistency = consistencyOf(series);
    final sessions = {for (final s in samples) s.sessionId}.length;
    return ListView(
      padding: const EdgeInsets.all(Gap.lg),
      children: [
        SectionCard(
          title: l.statsGeneralHeadline(
            l.commonSessions(sessions),
            l.commonImpacts(sum.shots),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                comp.arrowCount == 0
                    ? l.statsAvgNone
                    : l.statsAvgCompetition(
                        fmt.number(comp.averagePerArrow, 2),
                      ),
              ),
              const SizedBox(height: Gap.xs),
              Text(
                l.statsSigma(
                  '${_mrad(context, sum.raw.sigma)}'
                  '${_cmNote(context, samples, sum.raw.sigma)}',
                ),
              ),
              if (sum.excluded > 0)
                Text(l.statsAdjustedSigma(_mrad(context, sum.adjusted.sigma))),
              if (consistency != null)
                Text(l.statsConsistency(fmt.number(consistency, 2))),
            ],
          ),
        ),
        _Info(l.statsSigmaHelp),
        const SizedBox(height: Gap.sm),
        Text(l.statsDispersionTrend, style: t.titleMedium),
        const SizedBox(height: Gap.md),
        if (series.length < 2)
          _Info(l.statsNeedTwoSessionsImpacts)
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
    final l = context.l10n;
    final samples = widget.samples;
    final t = context.text;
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
      padding: const EdgeInsets.all(Gap.lg),
      children: [
        _Info(l.statsEquipHelp(ConfigStats.minShots, ConfigStats.minSessions)),
        Text(l.statsBowProfiles, style: t.titleMedium),
        _ConfigList(items: bows, empty: l.statsNoBowSessions),
        const SizedBox(height: Gap.lg),
        Text(l.statsArrowProfiles, style: t.titleMedium),
        _ConfigList(items: arrows, empty: l.statsNoArrowSessions),
        const SizedBox(height: Gap.xl),
        if (keys.isEmpty)
          _Info(l.statsPickArrowsHint)
        else ...[
          if (keys.length > 1)
            DropdownButtonFormField<String>(
              key: ValueKey(rankKey),
              initialValue: rankKey,
              decoration: InputDecoration(labelText: l.statsArrowsToRank),
              items: [
                for (final e in keys.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _rankKey = v),
            ),
          const SizedBox(height: Gap.sm),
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
    final l = context.l10n;
    final fmt = context.fmt;
    final maxS = items
        .map((c) => c.interval?.$2 ?? c.sigmaMrad ?? 0)
        .fold(0.0, (a, b) => a > b ? a : b);
    final best = items.first.sufficient ? items.first : null;
    final cs = context.colors;
    return Column(
      children: [
        for (final c in items)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(c.label, style: context.text.titleSmall),
                      ),
                      if (identical(c, best))
                        Chip(
                          avatar: const Icon(
                            AppIcons.check,
                            size: IconSizes.sm,
                          ),
                          label: Text(l.statsTightest),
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
                    'σ ${_mrad(context, c.sigmaMrad)}'
                    '${c.interval == null ? '' : ' (${fmt.number(c.interval!.$1, 2)}–${fmt.number(c.interval!.$2, 2)})'}'
                    '${c.distances.length == 1 && c.sigmaCmAt(c.distances.first) != null ? ' ${l.statsApproxCm(fmt.number(c.sigmaCmAt(c.distances.first)!, 1), l.commonMeters('${c.distances.first}'))}' : ''}',
                    style: AppText.numeric(context.text.bodyMedium),
                  ),
                  Text(
                    [
                      l.commonImpacts(c.shots),
                      l.commonSessions(c.sessions),
                      if (c.excluded > 0) l.statsOutliersExcluded(c.excluded),
                    ].join(' · '),
                    style: context.text.bodySmall,
                  ),
                  if (!c.sufficient)
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.xs),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            AppIcons.warning,
                            size: IconSizes.sm,
                            color: cs.error,
                          ),
                          const SizedBox(width: Gap.xs),
                          Expanded(
                            child: Text(
                              l.statsInsufficient(
                                ConfigStats.minShots,
                                ConfigStats.minSessions,
                              ),
                              style: context.text.bodySmall?.copyWith(
                                color: cs.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (c.distances.length > 1)
                    Text(
                      l.statsMixedDistances(c.distances.join(', ')),
                      style: context.text.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        if (items.length >= 2 && items[0].sufficient && items[1].sufficient)
          _Info(
            clearlyDifferent(items[0], items[1])
                ? l.statsClearDifference(items[0].label, items[1].label)
                : l.statsNoClearDifference(items[0].label, items[1].label),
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
    final cs = context.colors;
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
    final l = context.l10n;
    final fmt = context.fmt;
    final train = [
      for (final s in samples)
        if (s.mode == ShootingMode.training) s,
    ];
    if (train.isEmpty) {
      return EmptyState(
        icon: const Icon(AppIcons.training),
        title: l.statsEmptyTraining,
      );
    }
    final t = context.text;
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
      padding: const EdgeInsets.all(Gap.lg),
      children: [
        SectionCard(
          title:
              '${l.commonSessions(sessions)} · ${l.commonImpacts(sum.trainingShots)}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.statsRawGrouping(
                  '${_mrad(context, sum.raw.sigma)}'
                  '${_cmNote(context, train, sum.raw.sigma)}',
                ),
              ),
              Text(
                l.statsAdjustedGrouping(
                  '${_mrad(context, sum.adjusted.sigma)}'
                  '${_cmNote(context, train, sum.adjusted.sigma)}',
                ),
              ),
              Text(
                l.statsOutliersExcludedOf(
                  sum.excluded,
                  sum.trainingShots,
                  fmt.percent(sum.excludedPct / 100, 1),
                ),
              ),
              if (consRaw != null && consAdj != null)
                Text(
                  l.statsConsistencyBoth(
                    fmt.number(consRaw, 2),
                    fmt.number(consAdj, 2),
                  ),
                ),
            ],
          ),
        ),
        _Info(l.statsOutlierHelp),
        const SizedBox(height: Gap.sm),
        Text(l.statsRawVsAdjusted, style: t.titleMedium),
        const SizedBox(height: Gap.md),
        if (adj.length < 2)
          _Info(l.statsNeedTwoSessions)
        else
          SizedBox(
            height: 220,
            child: _LineChartBox(
              dates: [for (final p in adj) p.date],
              lines: [
                _Line(
                  [for (final p in raw) p.sigmaMrad],
                  l.statsSeriesRaw,
                  dashed: true,
                ),
                _Line([
                  for (final p in adj) p.sigmaMrad,
                ], l.statsSeriesAdjusted),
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
    final l = context.l10n;
    final fmt = context.fmt;
    final sum = summarizeCompetition(samples);
    if (sum.arrowCount == 0) {
      return EmptyState(
        icon: const Icon(AppIcons.competition),
        title: l.statsEmptyCompetition,
      );
    }
    final t = context.text;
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
      padding: const EdgeInsets.all(Gap.lg),
      children: [
        SectionCard(
          title:
              '${l.commonSessions(sum.sessions.length)} · ${l.commonArrows(sum.arrowCount)}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.statsAvgPerArrow(fmt.number(sum.averagePerArrow, 2))),
              Text(l.statsAvgPerEnd(fmt.number(sum.averagePerEnd, 1))),
              if (sum.bestTotal != null)
                Text(
                  l.statsBestTotal(
                    sum.bestTotal!,
                    fmt.number(sum.averageTotal!, 1),
                    done.length,
                  ),
                ),
            ],
          ),
        ),
        _Info(l.statsCompHelp),
        if (points.length >= 2) ...[
          const SizedBox(height: Gap.sm),
          Text(l.statsAvgPerArrowTitle, style: t.titleMedium),
          const SizedBox(height: Gap.md),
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
        const SizedBox(height: Gap.lg),
        Text(l.statsHistory, style: t.titleMedium),
        for (final s in sum.sessions.reversed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(fmt.date(s.date)),
            subtitle: Text(
              l.statsHistoryItem(
                    l.commonArrows(s.arrows),
                    fmt.number(s.average, 2),
                  ) +
                  (s.complete ? '' : ' · ${l.statsIncomplete}'),
            ),
            trailing: Text('${s.total}', style: AppText.numeric(t.titleMedium)),
            onTap: () => context.go(statsDetailPath(s.sessionId)),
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
    final cs = context.colors;
    final fmt = context.fmt;
    final ac = context.appColors;
    final all = [for (final l in lines) ...l.ys];
    var minY = all.reduce((a, b) => a < b ? a : b);
    var maxY = all.reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY) * 0.15 + 0.05;
    minY = (minY - pad).clamp(0.0, double.infinity);
    maxY = maxY + pad;
    if (maxCap != null && maxY > maxCap!) maxY = maxCap!;
    final axisStyle = context.text.labelSmall?.copyWith(
      color: cs.onSurfaceVariant,
    );
    String date(double x) {
      final i = x.round().clamp(0, dates.length - 1);
      return fmt.dayMonth(dates[i]);
    }

    return Column(
      children: [
        if (lines.length > 1)
          Wrap(
            spacing: Gap.lg,
            children: [
              for (var i = 0; i < lines.length; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 10, color: ac.series(i)),
                    const SizedBox(width: Gap.xs),
                    Text(
                      lines[i].label ?? '',
                      style: context.text.labelMedium?.copyWith(
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        Expanded(
          // Margen derecho: la última etiqueta del eje X no se corta.
          child: Padding(
            padding: const EdgeInsets.only(right: Gap.xl),
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: cs.outlineVariant, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (v, meta) =>
                          Text(fmt.number(v, unit), style: axisStyle),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: dates.length > 5
                          ? (dates.length / 5).ceilToDouble()
                          : 1,
                      getTitlesWidget: (v, meta) => v == v.roundToDouble()
                          ? Text(date(v), style: axisStyle)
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
                      color: ac.series(i),
                      barWidth: 3,
                      dashArray: lines[i].dashed ? [6, 4] : null,
                      dotData: const FlDotData(show: true),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
