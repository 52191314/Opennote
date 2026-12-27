/// Generated with GPT-6 Codex.
/// Compiles the existing Opennote monogram into the iOS asset catalog.
library;

import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

const _artwork = 'assets/icon';
const _catalog = 'ios/Runner/Assets.xcassets';

void _write(String path, img.Image icon) {
  File(path).writeAsBytesSync(img.encodePng(icon));
}

img.Image _resize(img.Image source, int pixels) => img.copyResize(
  source,
  width: pixels,
  height: pixels,
  interpolation: img.Interpolation.average,
);

void main() {
  final master = img.decodePng(
    File('$_artwork/icon_opaque.png').readAsBytesSync(),
  )!;
  if (master.width != 1024 ||
      master.height != 1024 ||
      master.numChannels != 3) {
    throw StateError('Expected a 1024 x 1024 RGB Opennote master.');
  }
  final dark = img.Image(width: 1024, height: 1024, numChannels: 4);
  final tinted = img.Image(width: 1024, height: 1024, numChannels: 3);
  for (final pixel in master) {
    final value = switch (pixel.luminance.round()) {
      < 12 => 0,
      > 243 => 255,
      final channel => channel,
    };
    dark.setPixelRgba(pixel.x, pixel.y, 255, 255, 255, value);
    tinted.setPixelRgb(pixel.x, pixel.y, value, value, value);
  }
  _write('$_artwork/icon_ios_dark.png', dark);
  _write('$_artwork/icon_ios_tintable.png', tinted);
  const icons = '$_catalog/AppIcon.appiconset';
  final contents = jsonDecode(File('$icons/Contents.json').readAsStringSync());
  for (final item in contents['images']) {
    final side = double.parse(item['size'].split('x').first);
    final scale = int.parse(item['scale'].split('x').first);
    final pixels = (side * scale).round();
    final source = switch (item['appearances']?.first['value']) {
      'dark' => dark,
      'tinted' => tinted,
      null => master,
      final value => throw UnsupportedError('Icon appearance $value'),
    };
    _write('$icons/${item['filename']}', _resize(source, pixels));
  }
  for (final size in [20, 29, 40, 76]) {
    _write('$icons/Icon-App-${size}x$size@1x.png', _resize(master, size));
  }
  for (final scale in [1, 2, 3]) {
    final suffix = scale == 1 ? '' : '@${scale}x';
    final tile = _resize(master, 88 * scale).convert(numChannels: 4);
    _write(
      '$_catalog/LaunchImage.imageset/LaunchImage$suffix.png',
      img.copyCrop(
        tile,
        x: 0,
        y: 0,
        width: tile.width,
        height: tile.height,
        radius: 20 * scale,
      ),
    );
  }
}
