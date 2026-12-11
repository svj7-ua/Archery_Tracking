import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/progress.dart';
import '../../domain/target_faces.dart';
import '../../providers.dart';

/// Evolución de la media por flecha a lo largo del tiempo, filtrable por
/// distancia y tipo de arco.
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int? _distance;
  String? _faceId;
  BowType? _bow;
  bool _onlyComplete = true;

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: const Text('Progreso'),
      ),
      body: sessions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          final distances = distancesIn(list);
          // Si el filtro elegido ya no existe (sesión borrada), se ignora.
          final distance = distances.contains(_distance) ? _distance : null;
          final faces = facesIn(list);
          final faceId = faces.any((f) => f.id == _faceId) ? _faceId : null;
          final points = progressSeries(
            list,
            distanceM: distance,
            faceId: faceId,
            bow: _bow,
            onlyComplete: _onlyComplete,
          );
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      initialValue: distance,
                      decoration: const InputDecoration(labelText: 'Distancia'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Todas'),
                        ),
                        for (final d in distances)
                          DropdownMenuItem(value: d, child: Text('$d m')),
                      ],
                      onChanged: (v) => setState(() => _distance = v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<BowType?>(
                      initialValue: _bow,
                      decoration: const InputDecoration(labelText: 'Arco'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Todos'),
                        ),
                        for (final b in BowType.values)
                          DropdownMenuItem(value: b, child: Text(b.label)),
                      ],
                      onChanged: (v) => setState(() => _bow = v),
                    ),
                  ),
                ],
              ),
              DropdownButtonFormField<String?>(
                initialValue: faceId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Diana'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Todas')),
                  for (final f in faces)
                    DropdownMenuItem(value: f.id, child: Text(f.name)),
                ],
                onChanged: (v) => setState(() => _faceId = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Solo sesiones completas'),
                value: _onlyComplete,
                onChanged: (v) => setState(() => _onlyComplete = v),
              ),
              const SizedBox(height: 16),
              if (points.length < 2)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Necesitas al menos dos sesiones con estos filtros '
                    'para ver la evolución.',
                    textAlign: TextAlign.center,
                  ),
                )
              else ...[
                Text(
                  'Media por flecha',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(height: 260, child: _AverageChart(points: points)),
                const SizedBox(height: 16),
                _Trend(points: points),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AverageChart extends StatelessWidget {
  const _AverageChart({required this.points});
  final List<ProgressPoint> points;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].average),
    ];
    final ys = points.map((p) => p.average);
    final minY = (ys.reduce((a, b) => a < b ? a : b) - 0.5).clamp(0.0, 10.0);
    final maxY = (ys.reduce((a, b) => a > b ? a : b) + 0.5).clamp(0.0, 10.0);
    String date(double x) {
      final i = x.round().clamp(0, points.length - 1);
      final d = points[i].date;
      return '${d.day}/${d.month}';
    }

    return LineChart(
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
                v.toStringAsFixed(1),
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: points.length > 6
                  ? (points.length / 6).ceilToDouble()
                  : 1,
              getTitlesWidget: (v, meta) => v == v.roundToDouble()
                  ? Text(date(v), style: const TextStyle(fontSize: 11))
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: cs.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.points});
  final List<ProgressPoint> points;

  @override
  Widget build(BuildContext context) {
    final first = points.first.average;
    final last = points.last.average;
    final best = points.map((p) => p.average).reduce((a, b) => a > b ? a : b);
    final diff = last - first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${points.length} sesiones'),
            Text('Mejor media: ${best.toStringAsFixed(2)}'),
            Text('Última media: ${last.toStringAsFixed(2)}'),
            Text(
              'Evolución desde la primera: '
              '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(2)} por flecha',
            ),
          ],
        ),
      ),
    );
  }
}
