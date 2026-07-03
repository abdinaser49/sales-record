import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';




/// Model representing a payment method used for an invoice.
class PaymentMethod {
  final String name;
  final double amount;
  final IconData icon;
  const PaymentMethod({required this.name, required this.amount, required this.icon});
}

/// A premium, iOS‑style modal that displays the financial summary and the
/// list of payment methods for a single invoice.
class PaymentDetailsScreen extends ConsumerWidget {
  /// Total amount of the invoice (e.g. 100.00).
  final double totalBill;

  /// List of payment methods that have been applied to the invoice.
  final List<PaymentMethod> methods;

  /// Total profit for the invoice – this could be calculated elsewhere and
  /// passed in. For demonstration we default to 0.
  final double totalProfit;

  const PaymentDetailsScreen({
    super.key,
    required this.totalBill,
    required this.methods,
    this.totalProfit = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paidAmount = methods.fold<double>(0, (s, m) => s + m.amount);
    final remaining = (totalBill - paidAmount).clamp(0, double.infinity);
    final isPaid = remaining <= 0;

    return Scaffold(
      // Dark blurred background behind the modal.
      backgroundColor: Colors.black.withValues(alpha: 0.45),
      body: Stack(
        children: [
          // Blur the whole screen.
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: const SizedBox.expand(),
          ),
          // Centered white card.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 12,
                shadowColor: Colors.black.withValues(alpha: 0.15),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Payment Details',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black87,
                                ),
                          ),
                          // Paid status badge
                          if (isPaid)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'PAID',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),
                      const SizedBox(height: 24),
                      // Financial summary
                       _SummaryItem(label: 'Total Bill', value: '\$${totalBill.toStringAsFixed(2)}'),
                       _SummaryItem(label: 'Paid Amount', value: '\$${paidAmount.toStringAsFixed(2)}'),
                       _SummaryItem(label: 'Remaining Debt', value: '\$${remaining.toStringAsFixed(2)}'),
                       _SummaryItem(label: 'Total Profit', value: '\$${totalProfit.toStringAsFixed(2)}'),
                      const Divider(height: 32, thickness: 1),
                      // Payment methods list
                      Text(
                        'Payment Methods',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ).animate().fadeIn(duration: 300.ms),
                      const SizedBox(height: 12),
                      ...methods.map((m) => _MethodItem(method: m)),
                      const SizedBox(height: 12),
                      // Total paid badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Paid', style: TextStyle(fontWeight: FontWeight.w600)),
                            Text('\$${paidAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ).animate().fadeIn(duration: 300.ms),
                      const SizedBox(height: 24),
                      // Edit button – purple gradient
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: () {
                            // open edit flow
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.edit, color: Colors.white, size: 20),
                                SizedBox(width: 8),
                                Text('Edit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ).animate().fadeIn(duration: 300.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small widget for the summary rows.
class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Widget that displays a single payment method.
class _MethodItem extends StatelessWidget {
  final PaymentMethod method;
  const _MethodItem({required this.method});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(method.icon, size: 28, color: AppColors.primaryStart),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              method.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            '\$${method.amount.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// Example usage (remove when integrating into real flow).
// List<PaymentMethod> exampleMethods = [
//   PaymentMethod(name: 'EVC Plus', amount: 50, icon: LucideIcons.creditCard),
//   PaymentMethod(name: 'eDahab', amount: 50, icon: LucideIcons.banknote),
// ];
// Navigator.of(context).push(MaterialPageRoute(
//   builder: (_) => PaymentDetailsScreen(totalBill: 100, methods: exampleMethods, totalProfit: 20),
// ));
