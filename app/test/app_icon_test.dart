import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/app_colors.dart';

const _iconSet = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

/// The width and height stored in a PNG file's header.
(int, int) _pngSize(List<int> bytes) {
  int u32(int at) =>
      (bytes[at] << 24) | (bytes[at + 1] << 16) | (bytes[at + 2] << 8) | bytes[at + 3];
  return (u32(16), u32(20));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final contents =
      jsonDecode(File('$_iconSet/Contents.json').readAsStringSync())
          as Map<String, dynamic>;
  final images = (contents['images'] as List).cast<Map<String, dynamic>>();

  test('NFR-14 every listed icon file exists at its pixel size', () {
    expect(images, isNotEmpty);
    for (final entry in images) {
      final filename = entry['filename'] as String;
      final size = double.parse((entry['size'] as String).split('x').first);
      final scale = int.parse((entry['scale'] as String).replaceAll('x', ''));
      final px = (size * scale).round();

      final file = File('$_iconSet/$filename');
      expect(file.existsSync(), isTrue, reason: '$filename is missing');
      expect(_pngSize(file.readAsBytesSync()), (px, px), reason: filename);
    }
  });

  test('NFR-14 the 1024 icon is fully opaque and uses the theme colours',
      () async {
    final scheme = ColorScheme.fromSeed(seedColor: appSeedColor);
    final bytes = File('$_iconSet/Icon-App-1024x1024@1x.png').readAsBytesSync();
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    expect((image.width, image.height), (1024, 1024));
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;

    int argbAt(int x, int y) {
      final i = (y * 1024 + x) * 4;
      return (data.getUint8(i + 3) << 24) |
          (data.getUint8(i) << 16) |
          (data.getUint8(i + 1) << 8) |
          data.getUint8(i + 2);
    }

    // No transparency anywhere.
    for (var i = 3; i < data.lengthInBytes; i += 4) {
      if (data.getUint8(i) != 255) {
        fail('pixel ${(i - 3) ~/ 4} is not fully opaque');
      }
    }

    // Background corner: primary. Sky (on the 100-square: (50, 30)): primaryContainer.
    expect(argbAt(2, 2), scheme.primary.toARGB32());
    expect(argbAt(512, 307), scheme.primaryContainer.toARGB32());
    // Hills (50, 75): tertiary.
    expect(argbAt(512, 768), scheme.tertiary.toARGB32());
    // Day ring (50, 17): tertiaryContainer.
    expect(argbAt(512, 174), scheme.tertiaryContainer.toARGB32());

    image.dispose();
    codec.dispose();
  });
}
