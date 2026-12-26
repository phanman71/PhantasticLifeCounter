// Draws the app icon and writes it at every size the platforms need. Run:
//
//   flutter test tool/make_icons.dart
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/theme/colors.dart';

const _background = Color(0xFF17151C);
const _edge = Color(0xFF241C36);

/// Draws the icon in a square one unit across: a d20 on four playmats.
/// [scale] shrinks the artwork towards the middle, leaving the background full.
void _drawIcon(Canvas canvas, double scale) {
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()..color = _background,
  );
  canvas.translate(0.5, 0.5);
  canvas.scale(scale);
  canvas.translate(-0.5, -0.5);

  // The playmats, in the first four player colours.
  const margin = 0.07, gap = 0.035, mat = (1 - 2 * margin - gap) / 2;
  for (var i = 0; i < 4; i++) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          margin + (i % 2) * (mat + gap),
          margin + (i ~/ 2) * (mat + gap),
          mat,
          mat,
        ),
        const Radius.circular(0.09),
      ),
      Paint()..color = playerColors[i].color,
    );
  }

  Offset at(double degrees, double radius) => Offset(
    0.5 + cos(degrees * pi / 180) * radius,
    0.5 + sin(degrees * pi / 180) * radius,
  );
  final rim = [for (var i = 0; i < 6; i++) at(-90 + i * 60, 0.34)];
  final front = [for (var i = 0; i < 3; i++) at(-90 + i * 120, 0.19)];
  final outline = Path()..addPolygon(rim, true);

  canvas.drawShadow(outline, const Color(0xFF000000), 0.04, false);

  void face(List<Offset> corners, int shade) {
    final path = Path()..addPolygon(corners, true);
    canvas.drawPath(path, Paint()..color = Color(shade));
    canvas.drawPath(
      path,
      Paint()
        ..color = _edge
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 0.014,
    );
  }

  // Lit from the upper left.
  const shades = [
    (0xFFEDE9F6, 0xFFD9D3E8, 0xFFC4BCD8), // Top.
    (0xFF9C93B5, 0xFF8A81A4, 0xFF7C7396), // Lower right.
    (0xFFC9C1DD, 0xFFE4DFF0, 0xFFA9A0C0), // Lower left.
  ];
  for (var i = 0; i < 3; i++) {
    final corner = i * 2;
    final (before, after, between) = shades[i];
    face([front[i], rim[(corner + 5) % 6], rim[corner]], before);
    face([front[i], rim[corner], rim[corner + 1]], after);
    face([front[i], front[(i + 1) % 3], rim[corner + 1]], between);
  }
  face(front, 0xFFFFFFFF);
  canvas.drawPath(
    outline,
    Paint()
      ..color = _edge
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 0.022,
  );
}

Future<void> _write(String path, int pixels, {double scale = 1}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(pixels.toDouble());
  _drawIcon(canvas, scale);
  final image = await recorder.endRecording().toImage(pixels, pixels);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  testWidgets('write the app icons', (tester) async {
    await tester.runAsync(() async {
      await _write('web/favicon.png', 32);
      for (final size in [192, 512]) {
        await _write('web/icons/Icon-$size.png', size);
        // Maskable icons get cropped to a circle or squircle.
        await _write('web/icons/Icon-maskable-$size.png', size, scale: 0.78);
      }

      const android = {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
      };
      for (final MapEntry(:key, :value) in android.entries) {
        await _write(
          'android/app/src/main/res/mipmap-$key/ic_launcher.png',
          value,
        );
      }

      // The 1024 pixel one must have no transparency channel to be accepted by
      // the App Store; strip it before submitting.
      // iOS file names give the size: Icon-App-20x20@2x.png is 40 pixels.
      final ios = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
      final name = RegExp(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png$');
      for (final file in ios.listSync()) {
        final match = name.firstMatch(file.path);
        if (match == null) continue;
        final pixels = double.parse(match[1]!) * int.parse(match[2]!);
        await _write(file.path, pixels.round());
      }
    });
  });
}
