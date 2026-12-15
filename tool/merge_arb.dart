// Junta los fragmentos de traducción `lib/l10n/src/<grupo>_<idioma>.json` en
// `lib/l10n/app_<idioma>.arb` (lo que lee `flutter gen-l10n`).
//
// Uso: dart run tool/merge_arb.dart && flutter gen-l10n
//
// Falla si una clave se repite entre fragmentos o si falta en algún idioma.
import 'dart:convert';
import 'dart:io';

const languages = ['en', 'es'];
const template = 'en';

void main() {
  final src = Directory('lib/l10n/src');
  final merged = <String, Map<String, dynamic>>{};
  final origin = <String, Map<String, String>>{};
  final errors = <String>[];

  for (final lang in languages) {
    final out = <String, dynamic>{'@@locale': lang};
    final from = <String, String>{};
    final files =
        src
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('_$lang.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final name = f.uri.pathSegments.last;
      final Map<String, dynamic> data;
      try {
        data = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      } catch (e) {
        errors.add('$name: JSON inválido ($e)');
        continue;
      }
      for (final e in data.entries) {
        if (e.key == '@@locale') continue;
        if (out.containsKey(e.key)) {
          errors.add('$lang: "${e.key}" repetida en $name y ${from[e.key]}');
          continue;
        }
        out[e.key] = e.value;
        from[e.key] = name;
      }
    }
    merged[lang] = out;
    origin[lang] = from;
  }

  Set<String> keys(String lang) =>
      merged[lang]!.keys.where((k) => !k.startsWith('@')).toSet();
  final base = keys(template);
  for (final lang in languages.where((l) => l != template)) {
    final other = keys(lang);
    for (final k in base.difference(other)) {
      errors.add('$lang: falta "$k" (${origin[template]![k]})');
    }
    for (final k in other.difference(base)) {
      errors.add('$lang: "$k" no está en $template (${origin[lang]![k]})');
    }
  }

  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exitCode = 1;
    return;
  }
  const encoder = JsonEncoder.withIndent('  ');
  for (final lang in languages) {
    File('lib/l10n/app_$lang.arb')
        .writeAsStringSync('${encoder.convert(merged[lang])}\n');
  }
  stdout.writeln('ARB: ${base.length} claves x ${languages.length} idiomas');
}
