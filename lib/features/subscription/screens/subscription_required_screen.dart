import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../auth/providers/auth_provider.dart';
import 'choose_plan_screen.dart';

class SubscriptionRequiredScreen extends ConsumerWidget {
  final String? expiredDate;

  const SubscriptionRequiredScreen({
    super.key,
    this.expiredDate = "May 20, 2024",
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A), // Deep dark background
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const Spacer(flex: 2),
              
              // Lock Icon with Glow
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF1F212A),
                      ),
                      child: const Icon(
                        LucideIcons.lock,
                        color: Color(0xFFEF4444),
                        size: 40,
                      ),
                    ),
                  ),
                ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
              ),

              const SizedBox(height: 40),

              Text(
                'Subscription Expired',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ).animate().fadeIn(delay: 200.ms),
              
              const SizedBox(height: 12),
              
              Text(
                'Your subscription has expired on $expiredDate. Renew now to continue using the app without interruption.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: Colors.white60,
                  height: 1.6,
                ),
              ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 48),

              // Features List
              _buildFeatureItem(LucideIcons.checkCircle2, 'Unlimited access'),
              _buildFeatureItem(LucideIcons.checkCircle2, 'All premium features'),
              _buildFeatureItem(LucideIcons.checkCircle2, 'Priority support'),
              _buildFeatureItem(LucideIcons.checkCircle2, 'Regular updates'),

              const Spacer(flex: 3),

              // Action Buttons
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChoosePlanScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6), // Premium Purple
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 64),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Renew Subscription',
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ).animate().slideY(begin: 0.2, delay: 400.ms),
              
              const SizedBox(height: 16),
              
              OutlinedButton(
                onPressed: () async {
                  await ref.read(authProvider.notifier).signOut();
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 64),
                  side: const BorderSide(color: Colors.white10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'Logout',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ).animate().slideY(begin: 0.2, delay: 500.ms),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 350.ms).slideX(begin: -0.1);
  }
}
