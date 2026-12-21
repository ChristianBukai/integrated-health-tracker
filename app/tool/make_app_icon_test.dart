// Draws the app icon ("day window", DESIGN §4.1) and writes every PNG listed
// in ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json, each drawn
// directly at its pixel size (size x scale).
//
// Run by hand, from app/:  flutter test tool/make_app_icon_test.dart
// It is not part of `flutter test` because it lives outside test/.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/app_colors.dart';

const _iconSet = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

/// Draws the icon on a 100 x 100 square scaled to [px] pixels.
ui.Picture _drawIcon(int px, ColorScheme scheme) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.scale(px / 100.0);

  // Background: the full square, no transparency.
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    Paint()..color = scheme.primary,
  );

  // Day ring.
  canvas.drawCircle(
    const Offset(50, 50),
    34,
    Paint()
      ..color = scheme.tertiaryContainer
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..isAntiAlias = true,
  );

  // Everything from here on is clipped to the sky circle.
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 28)),
    doAntiAlias: true,
  );

  // Sky.
  canvas.drawCircle(
    const Offset(50, 50),
    28,
    Paint()
      ..color = scheme.primaryContainer
      ..isAntiAlias = true,
  );

  // The curve (top edge of the hills).
  final curve = Path()
    ..moveTo(18, 58)
    ..cubicTo(30, 44, 40, 44, 50, 54)
    ..cubicTo(60, 64, 70, 66, 82, 50);

  // Hills: the area below the curve.
  final hills = Path.from(curve)
    ..lineTo(82, 82)
    ..lineTo(18, 82)
    ..close();
  canvas.drawPath(
    hills,
    Paint()
      ..color = scheme.tertiary
      ..isAntiAlias = true,
  );

  // Curve line.
  canvas.drawPath(
    curve,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true,
  );

  // Entry dots.
  final dot = Paint()
    ..color = Colors.white
    ..isAntiAlias = true;
  for (final centre in const [
    Offset(34.8, 47),
    Offset(50, 54),
    Offset(65.3, 61.8),
  ]) {
    canvas.drawCircle(centre, 3.8, dot);
  }

  canvas.restore();
  return recorder.endRecording();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('draw the app icon PNGs', () async {
    final scheme = ColorScheme.fromSeed(seedColor: appSeedColor);
    final contents =
        jsonDecode(File('$_iconSet/Contents.json').readAsStringSync())
            as Map<String, dynamic>;
    final images = (contents['images'] as List).cast<Map<String, dynamic>>();
    expect(images, isNotEmpty);

    // Several entries can share a file; draw each file once.
    final written = <String>{};
    for (final entry in images) {
      final filename = entry['filename'] as String;
      if (!written.add(filename)) continue;

      final size = double.parse((entry['size'] as String).split('x').first);
      final scale = int.parse((entry['scale'] as String).replaceAll('x', ''));
      final px = (size * scale).round();

      final picture = _drawIcon(px, scheme);
      final image = await picture.toImage(px, px);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      picture.dispose();

      File('$_iconSet/$filename').writeAsBytesSync(data!.buffer.asUint8List());
      // ignore: avoid_print
      print('wrote $filename (${px}x$px)');
    }
  });
}
