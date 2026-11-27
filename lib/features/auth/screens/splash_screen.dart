import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/brand_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;
  bool _ready = false;
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _timer = Timer(const Duration(milliseconds: 1100), () {
      _ready = true;
      _navigate();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _navigate() {
    if (!_ready || _navigating || !mounted) return;
    final auth = ref.read(authStateProvider);
    if (auth.isLoading) return;
    _navigating = true;
    final user = auth.valueOrNull;
    final destination = user == null
        ? '/login'
        : user.onboardingComplete
        ? '/home'
        : '/onboarding';
    unawaited(_go(destination));
  }

  Future<void> _go(String destination) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    context.go(destination);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      if (previous?.isLoading == true && !next.isLoading) _navigate();
    });

    final scale = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: scale,
            child: FadeTransition(
              opacity: _controller,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  BrandLogo(showTagline: true),
                  SizedBox(height: AppSpacing.xxxl),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
