import 'package:material_ui/material_ui.dart';

import '../../domain/analysis/samples.dart';
import '../../domain/session_models.dart';
import '../../domain/target_faces.dart';

String fmtDay(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Opciones disponibles para los filtros, sacadas de las sesiones guardadas.
class FilterOptions {
  FilterOptions(List<ArcherySession> sessions) {
    for (final s in sessions) {
      final b = s.bowProfile;
      if (b != null) bows[b.id] = b.name;
      final a = s.arrowProfile;
      if (a != null) arrows[a.id] = a.name;
      for (final r in s.rounds) {
        distances.add(r.spec.distanceM);
        faces.add(r.spec.face.id);
      }
    }
    // Los nombres más recientes (las sesiones vienen de la más nueva).
    for (final s in sessions.reversed) {
      if (s.bowProfile != null) bows[s.bowProfile!.id] = s.bowProfile!.name;
      if (s.arrowProfile != null) {
        arrows[s.arrowProfile!.id] = s.arrowProfile!.name;
      }
    }
    this.sessions = sessions;
    hasBowless = sessions.any((s) => s.bowProfile == null);
    hasArrowless = sessions.any((s) => s.arrowProfile == null);
  }

  final bows = <String, String>{};
  final arrows = <String, String>{};
  final distances = <int>{};
  final faces = <String>{};
  late final List<ArcherySession> sessions;
  late final bool hasBowless;
  late final bool hasArrowless;
}

/// Hoja de filtros: todas las selecciones son múltiples y se combinan (Y
/// entre criterios, O dentro de cada criterio).
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial, required this.options});
  final StatsFilter initial;
  final FilterOptions options;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late StatsFilter _f = widget.initial;

  Set<T> _flip<T>(Set<T> s, T v) =>
      s.contains(v) ? ({...s}..remove(v)) : {...s, v};

  Widget _section(String title, List<Widget> chips) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Wrap(spacing: 6, runSpacing: 0, children: chips),
      ],
    ),
  );

  Future<void> _pick(bool from) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: (from ? _f.from : _f.to) ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
    );
    if (d == null) return;
    setState(() => _f = from ? _f.copyWith(from: d) : _f.copyWith(to: d));
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.options;
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scroll) => Column(
          children: [
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                children: [
                  Text(
                    'Filtros',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  _section('Fechas', [
                    ActionChip(
                      avatar: const Icon(Icons.event, size: 16),
                      label: Text(_f.from == null ? 'Desde' : fmtDay(_f.from!)),
                      onPressed: () => _pick(true),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.event, size: 16),
                      label: Text(_f.to == null ? 'Hasta' : fmtDay(_f.to!)),
                      onPressed: () => _pick(false),
                    ),
                    if (_f.from != null || _f.to != null)
                      TextButton(
                        onPressed: () => setState(
                          () => _f = _f.copyWith(from: null, to: null),
                        ),
                        child: const Text('Quitar fechas'),
                      ),
                  ]),
                  _section('Modo', [
                    for (final m in ShootingMode.values)
                      FilterChip(
                        label: Text(m.label),
                        selected: _f.modes.contains(m),
                        onSelected: (_) => setState(
                          () => _f = _f.copyWith(modes: _flip(_f.modes, m)),
                        ),
                      ),
                  ]),
                  _section('Tipo de arco', [
                    for (final b in BowType.values)
                      FilterChip(
                        label: Text(b.label),
                        selected: _f.bowTypes.contains(b),
                        onSelected: (_) => setState(
                          () =>
                              _f = _f.copyWith(bowTypes: _flip(_f.bowTypes, b)),
                        ),
                      ),
                  ]),
                  if (o.bows.isNotEmpty || o.hasBowless && o.bows.isNotEmpty)
                    _section('Perfil de arco', [
                      for (final e in o.bows.entries)
                        FilterChip(
                          label: Text(e.value),
                          selected: _f.bowIds.contains(e.key),
                          onSelected: (_) => setState(
                            () => _f = _f.copyWith(
                              bowIds: _flip(_f.bowIds, e.key),
                            ),
                          ),
                        ),
                      if (o.hasBowless)
                        FilterChip(
                          label: const Text('Sin perfil'),
                          selected: _f.bowIds.contains(StatsFilter.noProfile),
                          onSelected: (_) => setState(
                            () => _f = _f.copyWith(
                              bowIds: _flip(_f.bowIds, StatsFilter.noProfile),
                            ),
                          ),
                        ),
                    ]),
                  if (o.arrows.isNotEmpty)
                    _section('Perfil de flechas', [
                      for (final e in o.arrows.entries)
                        FilterChip(
                          label: Text(e.value),
                          selected: _f.arrowIds.contains(e.key),
                          onSelected: (_) => setState(
                            () => _f = _f.copyWith(
                              arrowIds: _flip(_f.arrowIds, e.key),
                            ),
                          ),
                        ),
                      if (o.hasArrowless)
                        FilterChip(
                          label: const Text('Sin perfil'),
                          selected: _f.arrowIds.contains(StatsFilter.noProfile),
                          onSelected: (_) => setState(
                            () => _f = _f.copyWith(
                              arrowIds: _flip(
                                _f.arrowIds,
                                StatsFilter.noProfile,
                              ),
                            ),
                          ),
                        ),
                    ]),
                  _section('Distancia', [
                    for (final d
                        in (o.distances.toList()
                          ..sort((a, b) => b.compareTo(a))))
                      FilterChip(
                        label: Text('$d m'),
                        selected: _f.distances.contains(d),
                        onSelected: (_) => setState(
                          () => _f = _f.copyWith(
                            distances: _flip(_f.distances, d),
                          ),
                        ),
                      ),
                  ]),
                  _section('Diana', [
                    for (final face in allFaces)
                      if (o.faces.contains(face.id))
                        FilterChip(
                          label: Text(face.name),
                          selected: _f.faceIds.contains(face.id),
                          onSelected: (_) => setState(
                            () => _f = _f.copyWith(
                              faceIds: _flip(_f.faceIds, face.id),
                            ),
                          ),
                        ),
                  ]),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Sesiones concretas${_f.sessionIds.isEmpty ? '' : ' (${_f.sessionIds.length})'}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  for (final s in o.sessions)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: _f.sessionIds.contains(s.id),
                      title: Text(
                        '${fmtDay(s.date)} · ${s.name ?? s.bow.label}',
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${s.mode.label} · ${s.rounds.map((r) => '${r.spec.distanceM} m').toSet().join(' / ')}',
                      ),
                      onChanged: (_) => setState(
                        () => _f = _f.copyWith(
                          sessionIds: _flip(_f.sessionIds, s.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => setState(() => _f = StatsFilter.none),
                    child: const Text('Restablecer'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, _f),
                    child: const Text('Aplicar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
