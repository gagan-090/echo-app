import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 8 / 100), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();

    // Simulating the 1.8 seconds wait and redirect
    Timer(const Duration(milliseconds: 1800), () {
      // In a real implementation we would check the auth token
      context.go('/login');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.waves, color: Colors.white, size: 40), // Placeholder for logo
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // Wordmark
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                // Delay wordmark slightly
                final wordmarkOpacity = (_controller.value - 0.33).clamp(0.0, 1.0) / 0.67;
                return Opacity(
                  opacity: wordmarkOpacity,
                  child: Transform.translate(
                    offset: Offset(0, 8 * (1 - wordmarkOpacity)),
                    child: const Text('Echo', style: AppTypography.displayLarge),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            // Tagline
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                // Delay tagline further
                final taglineOpacity = (_controller.value - 0.66).clamp(0.0, 1.0) / 0.34;
                return Opacity(
                  opacity: taglineOpacity,
                  child: Text(
                    'Clear conversations.',
                    style: AppTypography.emptyState.copyWith(color: AppColors.textMuted),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
