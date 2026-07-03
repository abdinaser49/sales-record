import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_widgets.dart';
import 'providers/payment_provider.dart';

class PaymentScreen extends ConsumerWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentInfo = ref.watch(paymentProvider);
    final notifier = ref.read(paymentProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Ambient background blobs for premium feel
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryStart.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryEnd.withValues(alpha: 0.1),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 80),
                  // Header
                  Center(
                    child: Text(
                      'Split Your Payment',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.w900,
                      ),
                    ).animate().fadeIn(duration: 300.ms),
                  ),
                  const SizedBox(height: 36),
                  // EVC Card
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('EVC Plus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          controller: TextEditingController(text: paymentInfo.evcAmount.toStringAsFixed(2)),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(LucideIcons.creditCard, size: 20),
                            border: OutlineInputBorder(borderSide: BorderSide.none),
                          ),
                          onSubmitted: (value) {
                            final parsed = double.tryParse(value) ?? paymentInfo.evcAmount;
                            notifier.setEvc(parsed);
                          },
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms),
                  const SizedBox(height: 20),
                  // Edahab Card
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Edahab', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          controller: TextEditingController(text: paymentInfo.edahabAmount.toStringAsFixed(2)),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(LucideIcons.creditCard, size: 20),
                            border: OutlineInputBorder(borderSide: BorderSide.none),
                          ),
                          onSubmitted: (value) {
                            final parsed = double.tryParse(value) ?? paymentInfo.edahabAmount;
                            notifier.setEdahab(parsed);
                          },
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 500.ms),
                  const SizedBox(height: 28),
                  // Total display
                  GlassCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          Text('\$${paymentInfo.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.success)),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 600.ms),
                  const SizedBox(height: 32),
                  // Pay button
                  Center(
                    child: GlowButton(
                      text: 'Proceed to Pay',
                      icon: LucideIcons.creditCard,
                      onPressed: () async {
                        await notifier.processPayment();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Payment processed (mock)')),
                          );
                        }
                      },
                    ),
                  ).animate().fadeIn(duration: 700.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
