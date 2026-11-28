import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand_theme.dart';
import '../widgets/brand_logo_paths.dart';
import '../widgets/splash_logo_painter.dart';

/// Animated splash, shown once when the app opens.
///
/// It starts with the same picture as the native splash (the logo, 288
/// logical pixels, centred on the deep brand colour), so the switch from
/// Android to Flutter does not show. Then the card "pays"
/// (see [SplashLogoPainter]), moves up, the app name appears below it, and
/// everything fades out before [onFinished].
///
/// With the system's "remove animations" setting on, it shows the final
/// picture for a moment instead.
class SplashPage extends StatefulWidget {
  /// Creates the splash. [onFinished] opens the app.
  const SplashPage({super.key, required this.onFinished});

  /// Called once, when the splash ends.
  final VoidCallback onFinished;

  /// Length of the animation.
  static const duration = Duration(milliseconds: 2600);

  /// How long the final picture stays when animations are off.
  static const reducedMotionDuration = Duration(milliseconds: 900);

  /// Size of the logo: the size of the native splash icon on Android 12+.
  static const logoSize = 288.0;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: SplashPage.duration,
  );
  Timer? _timer;
  var _started = false;

  static const _lift = Interval(0.45, 0.70, curve: Curves.easeOutCubic);
  static const _title = Interval(0.55, 0.75, curve: Curves.easeOut);
  static const _subtitle = Interval(0.62, 0.82, curve: Curves.easeOut);
  static const _fadeOut = Interval(0.90, 1.0, curve: Curves.easeIn);

  /// How far the logo moves up, in logical pixels.
  static const _liftDistance = 44.0;

  /// Distance from the centre of the logo to the bottom of the mark.
  static const _markBottom = BrandLogoPaths.markHalfHeight *
      SplashPage.logoSize /
      BrandLogoPaths.viewport;

  /// Distance from the centre of the logo to the title and the subtitle.
  static const _titleY = _markBottom + 40;
  static const _subtitleY = _titleY + 36;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = _fadeOut.begin;
      _timer = Timer(SplashPage.reducedMotionDuration, widget.onFinished);
    } else {
      _controller.forward().whenComplete(() {
        if (mounted) widget.onFinished();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: BrandColors.deep,
      ),
      child: Scaffold(
        key: const Key('splash'),
        backgroundColor: BrandColors.deep,
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final lift = _liftDistance * _lift.transform(t);
            final title = _title.transform(t);
            final subtitle = _subtitle.transform(t);
            return Opacity(
              opacity: 1 - _fadeOut.transform(t),
              child: Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Transform.translate(
                      offset: Offset(0, -lift),
                      child: CustomPaint(
                        size: const Size.square(SplashPage.logoSize),
                        painter: SplashLogoPainter(t),
                      ),
                    ),
                  ),
                  Center(
                    child: Transform.translate(
                      offset: Offset(0, _titleY - lift + 16 * (1 - title)),
                      child: Opacity(
                        opacity: title,
                        child: Text(
                          context.l10n.appTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            color: BrandColors.mist,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Transform.translate(
                      offset:
                          Offset(0, _subtitleY - lift + 16 * (1 - subtitle)),
                      child: Opacity(
                        opacity: subtitle,
                        child: Text(
                          'nrbedin.github.io',
                          style: textTheme.titleSmall?.copyWith(
                            color: BrandColors.lime,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
