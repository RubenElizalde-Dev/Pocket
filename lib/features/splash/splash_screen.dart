import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/security/app_lock.dart';
import '../../core/storage/app_preferences.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/widgets/pocket_logo.dart';
import '../home/home_screen.dart';
import '../privacy/privacy_intro_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.preferences});

  static const displayDuration = Duration(milliseconds: 2200);

  final AppPreferences preferences;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  late final Animation<double> _logoOpacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.6, curve: Curves.easeOut),
  );

  late final Animation<double> _logoScale = Tween<double>(begin: 0.85, end: 1)
      .animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0, 0.7, curve: Curves.easeOutBack),
        ),
      );

  late final Animation<double> _nameOpacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.4, 1, curve: Curves.easeOut),
  );

  late final Animation<Offset> _nameOffset = Tween<Offset>(
    begin: const Offset(0, 0.4),
    end: Offset.zero,
  ).animate(_nameOpacity);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.displayDuration, _continue);
  }

  void _continue() {
    if (!mounted) return;
    final preferences = widget.preferences;
    if (preferences.privacyIntroSeen) AppLockScope.maybeOf(context)?.arm();
    final Widget next = preferences.privacyIntroSeen
        ? const HomeScreen()
        : PrivacyIntroScreen(preferences: preferences);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => next,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colors.systemOverlay,
      child: Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _logoOpacity,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: const PocketLogo(size: 140),
                ),
              ),
              const SizedBox(height: 28),
              FadeTransition(
                opacity: _nameOpacity,
                child: SlideTransition(
                  position: _nameOffset,
                  child: Text(
                    'Pocket',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
