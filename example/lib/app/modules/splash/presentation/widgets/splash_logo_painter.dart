import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../../../../core/theme/brand_theme.dart';
import 'brand_logo_paths.dart';

/// Paints the brand logo at one moment of the splash animation.
///
/// At [progress] 0 it is the same picture as the native splash, so the
/// switch from the native splash to Flutter does not show. Then:
///
/// 1. four keys are pressed, like a PIN;
/// 2. the screen lights up and contactless waves leave the terminal.
class SplashLogoPainter extends CustomPainter {
  /// Creates the painter for [progress], from 0 to 1.
  const SplashLogoPainter(this.progress);

  /// Animation progress, from 0 to 1.
  final double progress;

  /// Keys pressed in order (indexes in [BrandLogoPaths.keys]) and when.
  static const _presses = [(0, 0.06), (4, 0.14), (8, 0.22), (6, 0.30)];
  static const _pressLength = 0.10;

  /// When the screen lights up.
  static const _screenLight = Interval(0.38, 0.50, curve: Curves.easeOut);

  /// Start of each wave, and how long it lasts.
  static const _waves = [0.40, 0.50, 0.60];
  static const _waveLength = 0.32;

  /// Centre of the waves, above the terminal.
  static const _waveCentre = Offset(54, 22);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / BrandLogoPaths.viewport);

    _paintWaves(canvas);
    canvas.drawPath(BrandLogoPaths.body(), Paint()..color = BrandColors.mint);

    final light = _screenLight.transform(progress);
    canvas.drawPath(
      BrandLogoPaths.screen(),
      Paint()
        ..color = Color.lerp(BrandColors.night, BrandColors.violet, light)!,
    );

    for (var i = 0; i < BrandLogoPaths.keys.length; i++) {
      final press = _pressOf(i);
      canvas.drawCircle(
        BrandLogoPaths.keys[i],
        BrandLogoPaths.keyRadius,
        Paint()
          ..color =
              Color.lerp(BrandColors.night, const Color(0xFFFFFFFF), press)!,
      );
    }

    _paintText(canvas);
    canvas.restore();
  }

  /// 0 when the key is up, 1 at the bottom of its press.
  double _pressOf(int key) {
    for (final (index, start) in _presses) {
      if (index != key) continue;
      final t = (progress - start) / _pressLength;
      if (t > 0 && t < 1) return math.sin(math.pi * t);
    }
    return 0;
  }

  void _paintText(Canvas canvas) {
    canvas.save();
    canvas.translate(
      BrandLogoPaths.textOffset.dx,
      BrandLogoPaths.textOffset.dy,
    );
    canvas.scale(BrandLogoPaths.textScale);
    canvas.drawPath(
      BrandLogoPaths.text(),
      Paint()
        ..color = BrandColors.mint
        ..style = PaintingStyle.stroke
        ..strokeWidth = BrandLogoPaths.textStroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      BrandLogoPaths.textDots(),
      Paint()..color = BrandColors.mint,
    );
    canvas.restore();
  }

  void _paintWaves(Canvas canvas) {
    for (final start in _waves) {
      final t = (progress - start) / _waveLength;
      if (t <= 0 || t >= 1) continue;
      final eased = Curves.easeOut.transform(t);
      final radius = 6 + 18 * eased;
      canvas.drawArc(
        Rect.fromCircle(center: _waveCentre, radius: radius),
        -5 * math.pi / 6,
        2 * math.pi / 3,
        false,
        Paint()
          ..color = BrandColors.mint.withValues(alpha: 1 - t)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(SplashLogoPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
