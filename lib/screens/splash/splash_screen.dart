import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../onboarding/onboarding_screen.dart';

/// Écran de démarrage : animation Lottie, puis redirection selon l'état
/// (première ouverture, connecté ou non).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final AuthProvider _auth;
  Timer? _timer;
  bool _minimumElapsed = false;
  bool _showTagline = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>()..addListener(_maybeNavigate);
    Timer(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _showTagline = true);
    });
    _timer = Timer(const Duration(milliseconds: 2200), () {
      _minimumElapsed = true;
      _maybeNavigate();
    });
  }

  void _maybeNavigate() {
    if (!mounted || !_minimumElapsed || _navigated) return;
    if (_auth.status == AuthStatus.unknown) return;
    _navigated = true;
    final onboardingSeen =
        context.read<SharedPreferences>().getBool(OnboardingScreen.seenKey) ??
        false;
    final route = !onboardingSeen
        ? Routes.onboarding
        : _auth.status == AuthStatus.signedIn
        ? Routes.home
        : Routes.login;
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _auth.removeListener(_maybeNavigate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SahraLottie('splash', size: 190, repeat: false),
            const SizedBox(height: 8),
            const Hero(
              tag: 'sahra-logo',
              child: Material(
                type: MaterialType.transparency,
                child: SahraLogo(size: 46),
              ),
            ),
            const SizedBox(height: 14),
            AnimatedOpacity(
              opacity: _showTagline ? 1 : 0,
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              child: Text(
                l10n.appTagline,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
