// Genera los iconos de la app (Android, iOS, Windows) a partir del logo
// dibujado en lib/ui/logo.dart. No forma parte de la batería de tests.
//
// Uso: flutter test tool/generate_icons_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archery_tracking/ui/logo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// [inset] = margen relativo alrededor del logo; [radius] relativo (0 =
/// cuadrado, para iOS, que aplica su propia máscara); [background] null =
/// transparente (primer plano de los iconos adaptativos de Android).
Future<Uint8List> render(
  int px, {
  double inset = 0.1,
  double radius = 0.22,
  bool background = true,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = px.toDouble();
  if (background) {
    final rect = Offset.zero & Size(size, size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size * radius)),
      Paint()..color = logoBackground,
    );
  }
  final m = size * inset;
  canvas.translate(m, m);
  AppLogoPainter(
    logoForeground,
    logoAccent,
  ).paint(canvas, Size(size - 2 * m, size - 2 * m));
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void write(String path, List<int> bytes) {
  final f = File(path);
  f.parent.createSync(recursive: true);
  f.writeAsBytesSync(bytes);
}

/// ICO con imágenes PNG embebidas (válido desde Windows Vista).
Uint8List ico(List<(int, Uint8List)> images) {
  final header = BytesBuilder()
    ..add(_u16(0))
    ..add(_u16(1))
    ..add(_u16(images.length));
  var offset = 6 + 16 * images.length;
  final dir = BytesBuilder();
  for (final (px, png) in images) {
    dir
      ..addByte(px >= 256 ? 0 : px)
      ..addByte(px >= 256 ? 0 : px)
      ..addByte(0)
      ..addByte(0)
      ..add(_u16(1))
      ..add(_u16(32))
      ..add(_u32(png.length))
      ..add(_u32(offset));
    offset += png.length;
  }
  final out = BytesBuilder()
    ..add(header.toBytes())
    ..add(dir.toBytes());
  for (final (_, png) in images) {
    out.add(png);
  }
  return out.toBytes();
}

List<int> _u16(int v) => [v & 0xFF, (v >> 8) & 0xFF];
List<int> _u32(int v) => [
  v & 0xFF,
  (v >> 8) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 24) & 0xFF,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generar iconos', () async {
    // Android: icono clásico + adaptativo (primer plano en la zona segura de
    // 66/108 dp y fondo de color).
    const res = 'android/app/src/main/res';
    const densities = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };
    for (final e in densities.entries) {
      write(
        '$res/mipmap-${e.key}/ic_launcher.png',
        await render((48 * e.value).round(), inset: 0.12),
      );
      write(
        '$res/mipmap-${e.key}/ic_launcher_foreground.png',
        await render((108 * e.value).round(), inset: 0.27, background: false),
      );
    }
    write(
      '$res/mipmap-anydpi-v26/ic_launcher.xml',
      '''
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
'''
          .codeUnits,
    );
    final hex = logoBackground.toARGB32().toRadixString(16).substring(2);
    write(
      '$res/values/ic_launcher_background.xml',
      '''
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#${hex.toUpperCase()}</color>
</resources>
'''
          .codeUnits,
    );

    // iOS: cuadrado sin transparencia; el sistema pone la máscara.
    final ios = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    final pattern = RegExp(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png$');
    for (final f in ios.listSync().whereType<File>()) {
      final m = pattern.firstMatch(f.path);
      if (m == null) continue;
      final px = (double.parse(m[1]!) * int.parse(m[2]!)).round();
      f.writeAsBytesSync(await render(px, inset: 0.12, radius: 0));
    }

    // Windows.
    write(
      'windows/runner/resources/app_icon.ico',
      ico([
        for (final px in [16, 24, 32, 48, 64, 128, 256])
          (px, await render(px, inset: px <= 24 ? 0.02 : 0.08)),
      ]),
    );
  });
}
