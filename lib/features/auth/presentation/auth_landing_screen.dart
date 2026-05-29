import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';

class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      body: Stack(
        children: [
          // Background Elements
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: size.width * 0.8,
              height: size.width * 0.8,
              decoration: BoxDecoration(
                color: AppColors.accentLight.withAlpha(80),
                shape: BoxShape.circle,
              ),
            ).animate(onPlay: (controller) => controller.repeat()).effect(
              duration: 10.seconds,
              curve: Curves.easeInOutSine,
            ).custom(builder: (context, val, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (val - 0.5)),
                child: child,
              );
            }),
          ),
          Positioned(
            bottom: -50,
            right: -100,
            child: Container(
              width: size.width * 0.9,
              height: size.width * 0.9,
              decoration: BoxDecoration(
                color: AppColors.accentLight.withAlpha(100),
                shape: BoxShape.circle,
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true)).effect(
              duration: 8.seconds,
              curve: Curves.easeInOutSine,
            ).custom(builder: (context, val, child) {
              return Transform.translate(
                offset: Offset(30 * (val - 0.5), 0),
                child: child,
              );
            }),
          ),
          
          // Blur Layer for Glassmorphism
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: const SizedBox(),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                
                // Logo & Header
                Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withAlpha(60),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.waves_rounded, color: Colors.white, size: 48),
                    ).animate().fadeIn(duration: 800.ms, curve: Curves.easeOut).slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutCubic),
                    
                    const SizedBox(height: 24),
                    
                    const Text('Echo', style: AppTypography.displayLarge)
                        .animate().fadeIn(delay: 200.ms, duration: 800.ms).slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutCubic),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      'Clear conversations.',
                      style: AppTypography.emptyState.copyWith(color: AppColors.textMuted),
                    ).animate().fadeIn(delay: 300.ms, duration: 800.ms).slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutCubic),
                  ],
                ),
                
                const Spacer(flex: 3),
                
                // Bottom Card Container
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(220),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 40, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text('Get Started', style: AppTypography.titleLarge.copyWith(color: Colors.black87)),
                      const SizedBox(height: 32),
                      
                      // Phone Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        onPressed: () => context.push('/auth/phone'),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.phone_rounded, size: 22),
                            const SizedBox(width: 12),
                            Text('Continue with Phone', style: AppTypography.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
                      
                      const SizedBox(height: 16),
                      
                      // Email Button
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.accent,
                          side: const BorderSide(color: AppColors.accent, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () => context.push('/auth/email'),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.email_outlined, size: 22),
                            const SizedBox(width: 12),
                            Text('Continue with Email', style: AppTypography.bodyLarge.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ).animate().fadeIn(delay: 500.ms, duration: 600.ms).slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
                      
                      const SizedBox(height: 24),
                      
                      // Footer
                      Text(
                        'By continuing, you agree to our',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                      ).animate().fadeIn(delay: 600.ms),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                            child: Text('Terms of Service', style: AppTypography.bodySmall.copyWith(color: AppColors.accent, fontWeight: FontWeight.w600)),
                          ),
                          Text(' & ', style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                          TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                            child: Text('Privacy Policy', style: AppTypography.bodySmall.copyWith(color: AppColors.accent, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ).animate().fadeIn(delay: 650.ms),
                    ],
                  ),
                ).animate().fadeIn(delay: 350.ms, duration: 800.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
