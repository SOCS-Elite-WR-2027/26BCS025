import 'package:flutter/material.dart';

import '../state/campus_place_controller.dart';
import 'onboarding_screen.dart';
import 'shell_screen.dart';

/// Brief branded launch screen that routes to onboarding or the main shell.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _navigate());
  }

  Future<void> _navigate() async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    var waited = 0;
    while (widget.controller.isLoading && waited < 8000) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      waited += 100;
    }
    if (!mounted) return;
    final destination = widget.controller.onboardingComplete
        ? ShellScreen(controller: widget.controller)
        : OnboardingScreen(controller: widget.controller);
    final navigator = Navigator.of(context);
    await navigator.pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primary,
              scheme.primaryContainer,
              scheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(scale: 0.85 + value * 0.15, child: child),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: scheme.shadow.withOpacity(0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    size: 72,
                    color: scheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'CampusPlace',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Text(
                  'Placement drives, eligibility and preparation — all in one offline companion.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 120,
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Preparing your local workspace…',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
