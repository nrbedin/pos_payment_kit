import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../../../../core/theme/brand_theme.dart';
import 'brand_logo_paths.dart';

/// Paints the brand mark at one moment of the splash animation.
///
/// At [progress] 0 it is the same picture as the native splash, so the
/// switch from the native splash to Flutter does not show. Then:
///
/// 1. the card taps the reader: it slides towards the waves, straightens a
///    little and goes back;
/// 2. the waves dim and light up one after the other, from the card out,
///    twice, then stay lit.
class SplashLogoPainter extends CustomPainter {
  /// Creates the painter for [progress], from 0 to 1.
  const SplashLogoPainter(this.progress);

  /// Animation progress, from 0 to 1.
  final double progress;

  /// When the card taps the reader.
  static const _tapStart = 0.04;
  static const _tapLength = 0.24;

  /// How far the card slides (mark units) and straightens (degrees).
  static const _tapDistance = 5.0;
  static const _tapTurn = 6.0;

  /// The waves dim, pulse, then light up again.
  static const _dim = Interval(0.02, 0.10, curve: Curves.easeOut);
  static const _undim = Interval(0.50, 0.60, curve: Curves.easeIn);
  static const _dimOpacity = 0.2;

  /// Start of each sweep of the waves, the delay from one wave to the next,
  /// and how long a wave stays lit.
  static const _sweeps = [0.10, 0.28];
  static const _waveDelay = 0.05;
  static const _pulseLength = 0.12;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / BrandLogoPaths.viewport);
    canvas.translate(
      BrandLogoPaths.markOffset.dx,
      BrandLogoPaths.markOffset.dy,
    );
    canvas.scale(BrandLogoPaths.markScale);
    _paintWaves(canvas);
    _paintCard(canvas);
    canvas.restore();
  }

  /// A bump from 0 up to 1 and back, over [length] from [start].
  double _bump(double start, double length) {
    final t = (progress - start) / length;
    return t > 0 && t < 1 ? math.sin(math.pi * t) : 0;
  }

  void _paintCard(Canvas canvas) {
    final tap = _bump(_tapStart, _tapLength);
    final pivot = BrandLogoPaths.cardPivot;
    final angle = BrandLogoPaths.cardAngle + _tapTurn * tap;
    canvas.save();
    canvas.translate(pivot.dx + _tapDistance * tap, pivot.dy);
    canvas.rotate(angle * math.pi / 180);
    canvas.translate(-pivot.dx, -pivot.dy);
    canvas.drawPath(BrandLogoPaths.card(), Paint()..color = BrandColors.lime);
    canvas.drawPath(
      BrandLogoPaths.chip(),
      Paint()..color = BrandColors.petrol,
    );
    canvas.drawPath(
      BrandLogoPaths.stripe(),
      Paint()
        ..color = BrandColors.petrol.withValues(
          alpha: BrandLogoPaths.stripeOpacity,
        ),
    );
    canvas.restore();
  }

  void _paintWaves(Canvas canvas) {
    final dim = _dim.transform(progress) * (1 - _undim.transform(progress));
    final rest = 1 - dim * (1 - _dimOpacity);
    final waves = BrandLogoPaths.waves();
    for (var i = 0; i < waves.length; i++) {
      var opacity = rest;
      for (final sweep in _sweeps) {
        opacity = math.max(
          opacity,
          _bump(sweep + i * _waveDelay, _pulseLength),
        );
      }
      canvas.drawPath(
        waves[i],
        Paint()
          ..color = BrandColors.lime.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = BrandLogoPaths.waveStroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(SplashLogoPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
