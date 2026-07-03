import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/supabase/supabase_config.dart';
import '../subscription/providers/subscription_provider.dart';
import '../../core/widgets/main_navigation.dart';
import '../auth/login_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/subscription_required_screen.dart';

class HubaalSplashScreen extends ConsumerStatefulWidget {
  const HubaalSplashScreen({super.key});

  @override
  ConsumerState<HubaalSplashScreen> createState() => _HubaalSplashScreenState();
}

class _HubaalSplashScreenState extends ConsumerState<HubaalSplashScreen>
    with SingleTickerProviderStateMixin {
  String _statusText = '';
  bool _showStatus = false;

  @override
  void initState() {
    super.initState();
    _runFullCheck();
  }

  Future<void> _runFullCheck() async {
    // Wait for splash animation
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    // Step 1: Check if user has an existing session
    setState(() {
      _showStatus = true;
      _statusText = 'Checking session...';
    });
    await Future.delayed(const Duration(milliseconds: 400));

    final session = SupabaseConfig.client.auth.currentSession;
    final currentUser = SupabaseConfig.client.auth.currentUser;

    if (session == null || currentUser == null) {
      // No session → go to login
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (_, __, ___) => const LoginScreen(),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
      return;
    }

    // Step 2: Check if user is banned/blocked
    setState(() => _statusText = 'Verifying account...');
    await Future.delayed(const Duration(milliseconds: 300));

    final isBanned = await ref.read(banCheckProvider.notifier).checkIfBanned();

    if (isBanned) {
      final banState = ref.read(banCheckProvider);
      // User is banned → sign out and show lock screen
      await SupabaseConfig.client.auth.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (_, __, ___) => LockScreen(
              reason: banState.reason ?? "Violation of terms and conditions",
              blockedAt: banState.banDate ?? "Recently",
            ),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
      return;
    }

    // Step 3: Check subscription status
    setState(() => _statusText = 'Checking subscription...');
    await Future.delayed(const Duration(milliseconds: 300));

    final hasSubscription =
        await ref.read(subscriptionProvider.notifier).checkSubscription();

    if (!hasSubscription) {
      // No active subscription → show subscription screen
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (_, __, ___) => const SubscriptionRequiredScreen(),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
      return;
    }

    // All checks passed → go to main app
    setState(() => _statusText = 'Welcome back!');
    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const MainNavigationScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // Animated gradient orb - top
          Positioned(
            top: MediaQuery.of(context).size.height * 0.15,
            left: -60,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF6366F1).withValues(alpha: 0.15),
                    const Color(0xFF6366F1).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(duration: 1200.ms),

          // Animated gradient orb - bottom
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.1,
            right: -80,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFA855F7).withValues(alpha: 0.12),
                    const Color(0xFFA855F7).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(delay: 400.ms, duration: 1200.ms),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Premium shield + H logo
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Shield icon behind
                        Icon(
                          Icons.shield_rounded,
                          size: 80,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        // H Letter
                        const Text(
                          'H',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -2,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 800.ms)
                    .scale(
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1.0, 1.0),
                      duration: 800.ms,
                      curve: Curves.easeOutBack,
                    )
                    .then()
                    .shimmer(
                      duration: 1500.ms,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),

                const SizedBox(height: 32),

                // App Name
                const Text(
                  'HUBAAL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 600.ms)
                    .slideY(begin: 0.3, duration: 600.ms)
                    .then()
                    .shimmer(
                      delay: 600.ms,
                      duration: 1500.ms,
                      color: const Color(0xFF6366F1).withValues(alpha: 0.5),
                    ),

                const SizedBox(height: 10),

                Text(
                  'Subscription Management',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 500.ms, duration: 600.ms),

                const SizedBox(height: 60),

                // Status text with loading
                if (_showStatus)
                  Column(
                    children: [
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: const Color(0xFF6366F1).withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _statusText,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 400.ms),
              ],
            ),
          ),

          // Bottom loading bar
          if (!_showStatus)
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 50,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: const LinearProgressIndicator(
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF6366F1),
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 800.ms),
        ],
      ),
    );
  }
}
