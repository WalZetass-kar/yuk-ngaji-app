import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Wait for the animation to finish (around 3 seconds)
    await Future.delayed(const Duration(milliseconds: 3200));
    
    if (mounted) {
      final authService = ref.read(authServiceProvider);
      final session = authService.currentSession;
      if (session != null) {
        context.go('/');
      } else {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background geometric subtle pattern (Simulated with soft gradient and faint icon)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.white,
                    Colors.grey.shade50,
                  ],
                  center: Alignment.center,
                  radius: 1.5,
                ),
              ),
            ),
          ),
          // A subtle faint background icon to simulate pattern
          Positioned.fill(
            child: Center(
              child: Icon(
                Icons.mosque_rounded,
                size: 400,
                color: AppColors.primary.withValues(alpha: 0.03),
              ),
            ),
          ),
          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo with Ripple and Soft Glow
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ripple effect behind logo
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.1),
                      ),
                    ).animate(onPlay: (controller) => controller.repeat())
                     .scale(duration: 2.seconds, begin: const Offset(1, 1), end: const Offset(1.5, 1.5))
                     .fade(duration: 2.seconds, begin: 1.0, end: 0.0),
                     
                    // Main Logo Container
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 5,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        size: 64,
                        color: Colors.white,
                      ),
                    )
                    // Logo Animations: Scale In, Fade In, Soft Glow, Light Sweep
                    .animate()
                    .fadeIn(duration: 800.ms, curve: Curves.easeOut)
                    .scale(duration: 800.ms, curve: Curves.elasticOut, begin: const Offset(0.5, 0.5))
                    .then(delay: 200.ms)
                    .shimmer(duration: 1200.ms, color: Colors.white.withValues(alpha: 0.5), angle: 0.5), // Light sweep
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // App Title
                Text(
                  'YUK NGAJI',
                  style: TextStyle(fontFamily: 'Poppins', 
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 2,
                  ),
                )
                .animate()
                .fadeIn(delay: 500.ms, duration: 800.ms, curve: Curves.easeOut)
                .slideY(begin: 0.5, end: 0, duration: 800.ms, curve: Curves.easeOutQuart),
                
                const SizedBox(height: 12),
                
                // Subtitle
                Text(
                  'Mengaji Bersama Keluarga LP3I Pekanbaru',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Poppins', 
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                )
                .animate()
                .fadeIn(delay: 1200.ms, duration: 800.ms, curve: Curves.easeOut),
              ],
            ),
          ),
          
          // Bottom loading indicator
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary.withValues(alpha: 0.5)),
                ),
              ).animate().fadeIn(delay: 1800.ms, duration: 600.ms),
            ),
          ),
        ],
      ),
    );
  }
}
