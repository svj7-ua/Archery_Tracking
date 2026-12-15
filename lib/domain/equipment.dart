/// Perfiles de equipo. Son valores inmutables: cada sesión guarda una copia
/// (instantánea) del perfil que usó, de modo que editar un perfil después no
/// altera el historial. Al editar se incrementa [rev]; la pareja `id#rev`
/// identifica una configuración concreta.
library;

double? _d(Object? v) => (v as num?)?.toDouble();

/// Valores extra de un perfil (futuros parámetros sin cambiar el modelo).
Map<String, Object> _extra(Object? raw) => {
  if (raw is Map)
    for (final e in raw.entries)
      if (e.value is num || e.value is String) e.key.toString(): e.value!,
};

/// Perfil de arco: configuración de equipo para comparar agrupaciones.
class BowProfile {
  const BowProfile({
    required this.id,
    required this.name,
    this.rev = 1,
    this.drawWeightLbs,
    this.braceHeightCm,
    this.extra = const {},
  });

  final String id;
  final int rev;
  final String name;

  /// Fuerza de las palas (lb).
  final double? drawWeightLbs;

  /// Fistmele / brace height (cm).
  final double? braceHeightCm;

  /// Parámetros adicionales (p. ej. 'tiller': 1.5).
  final Map<String, Object> extra;

  String get key => '$id#$rev';

  /// Versión editada: mismo id, revisión siguiente.
  BowProfile revised({
    String? name,
    double? drawWeightLbs,
    double? braceHeightCm,
    Map<String, Object>? extra,
  }) => BowProfile(
    id: id,
    rev: rev + 1,
    name: name ?? this.name,
    drawWeightLbs: drawWeightLbs,
    braceHeightCm: braceHeightCm,
    extra: extra ?? this.extra,
  );

  BowProfile duplicate(String newId, String newName) => BowProfile(
    id: newId,
    name: newName,
    drawWeightLbs: drawWeightLbs,
    braceHeightCm: braceHeightCm,
    extra: extra,
  );

  /// Mismos parámetros técnicos (el nombre no cuenta): si no cambian, editar
  /// el perfil no crea una revisión nueva.
  bool sameSpecAs(BowProfile o) =>
      drawWeightLbs == o.drawWeightLbs &&
      braceHeightCm == o.braceHeightCm &&
      _mapEq(extra, o.extra);

  BowProfile renamed(String newName) => BowProfile(
    id: id,
    rev: rev,
    name: newName,
    drawWeightLbs: drawWeightLbs,
    braceHeightCm: braceHeightCm,
    extra: extra,
  );

  /// Resumen corto para chips y listas.
  String get summary => [
    if (drawWeightLbs != null) '${_fmt(drawWeightLbs!)} lb',
    if (braceHeightCm != null) '${_fmt(braceHeightCm!)} cm',
  ].join(' · ');

  Map<String, dynamic> toJson() => {
    'id': id,
    'rev': rev,
    'name': name,
    if (drawWeightLbs != null) 'lbs': drawWeightLbs,
    if (braceHeightCm != null) 'brace': braceHeightCm,
    if (extra.isNotEmpty) 'extra': extra,
  };

  factory BowProfile.fromJson(Map<String, dynamic> j) => BowProfile(
    id: j['id'] as String,
    rev: (j['rev'] as int?) ?? 1,
    name: j['name'] as String,
    drawWeightLbs: _d(j['lbs']),
    braceHeightCm: _d(j['brace']),
    extra: _extra(j['extra']),
  );
}

/// Perfil de flechas: especificaciones y numeración 1..[count].
class ArrowProfile {
  const ArrowProfile({
    required this.id,
    required this.name,
    this.rev = 1,
    this.count = 12,
    this.maker,
    this.model,
    this.spine,
    this.diameterMm,
    this.shaftWeightGr,
    this.pointWeightGr,
    this.extra = const {},
  });

  final String id;
  final int rev;
  final String name;

  /// Nº de flechas físicas del perfil (numeradas de 1 a [count]).
  final int count;
  final String? maker;
  final String? model;

  /// Spine (texto: «500», «2.0»...).
  final String? spine;
  final double? diameterMm;

  /// Peso del asta (gr).
  final double? shaftWeightGr;

  /// Peso de la punta (gr).
  final double? pointWeightGr;
  final Map<String, Object> extra;

  String get key => '$id#$rev';
  List<int> get numbers => [for (var i = 1; i <= count; i++) i];

  ArrowProfile revised({
    required String name,
    required int count,
    String? maker,
    String? model,
    String? spine,
    double? diameterMm,
    double? shaftWeightGr,
    double? pointWeightGr,
    Map<String, Object>? extra,
  }) => ArrowProfile(
    id: id,
    rev: rev + 1,
    name: name,
    count: count,
    maker: maker,
    model: model,
    spine: spine,
    diameterMm: diameterMm,
    shaftWeightGr: shaftWeightGr,
    pointWeightGr: pointWeightGr,
    extra: extra ?? this.extra,
  );

  ArrowProfile duplicate(String newId, String newName) => ArrowProfile(
    id: newId,
    name: newName,
    count: count,
    maker: maker,
    model: model,
    spine: spine,
    diameterMm: diameterMm,
    shaftWeightGr: shaftWeightGr,
    pointWeightGr: pointWeightGr,
    extra: extra,
  );

  bool sameSpecAs(ArrowProfile o) =>
      count == o.count &&
      maker == o.maker &&
      model == o.model &&
      spine == o.spine &&
      diameterMm == o.diameterMm &&
      shaftWeightGr == o.shaftWeightGr &&
      pointWeightGr == o.pointWeightGr &&
      _mapEq(extra, o.extra);

  ArrowProfile renamed(String newName) => ArrowProfile(
    id: id,
    rev: rev,
    name: newName,
    count: count,
    maker: maker,
    model: model,
    spine: spine,
    diameterMm: diameterMm,
    shaftWeightGr: shaftWeightGr,
    pointWeightGr: pointWeightGr,
    extra: extra,
  );
  String get summary => [
    if (spine != null && spine!.isNotEmpty) 'spine $spine',
    if (pointWeightGr != null) 'punta ${_fmt(pointWeightGr!)} gr',
    '$count flechas',
  ].join(' · ');

  Map<String, dynamic> toJson() => {
    'id': id,
    'rev': rev,
    'name': name,
    'count': count,
    if (maker != null) 'maker': maker,
    if (model != null) 'model': model,
    if (spine != null) 'spine': spine,
    if (diameterMm != null) 'dia': diameterMm,
    if (shaftWeightGr != null) 'shaft': shaftWeightGr,
    if (pointWeightGr != null) 'point': pointWeightGr,
    if (extra.isNotEmpty) 'extra': extra,
  };

  factory ArrowProfile.fromJson(Map<String, dynamic> j) => ArrowProfile(
    id: j['id'] as String,
    rev: (j['rev'] as int?) ?? 1,
    name: j['name'] as String,
    count: (j['count'] as int?) ?? 12,
    maker: j['maker'] as String?,
    model: j['model'] as String?,
    spine: j['spine'] as String?,
    diameterMm: _d(j['dia']),
    shaftWeightGr: _d(j['shaft']),
    pointWeightGr: _d(j['point']),
    extra: _extra(j['extra']),
  );
}

String _fmt(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

bool _mapEq(Map<String, Object> a, Map<String, Object> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
