import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'payment_details_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  final String planTitle;
  final String planPrice;

  const PaymentMethodScreen({
    super.key,
    required this.planTitle,
    required this.planPrice,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String selectedMethod = 'evc';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Payment Method',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              'Select Your Preferred Method',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 32),
            
            _buildMethodCard(
              id: 'evc',
              title: 'EVC Plus',
              icon: 'EVC',
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            _buildMethodCard(
              id: 'zaad',
              title: 'Zaad',
              icon: 'ZAAD',
              color: Colors.green.shade700,
            ),
            const SizedBox(height: 16),
            _buildMethodCard(
              id: 'bank',
              title: 'Bank Transfer',
              icon: LucideIcons.landmark,
              color: Colors.blue.shade900,
              isIcon: true,
            ),
            const SizedBox(height: 16),
            _buildMethodCard(
              id: 'card',
              title: 'Credit / Debit Card',
              icon: LucideIcons.creditCard,
              color: Colors.grey.shade800,
              isIcon: true,
            ),
            const SizedBox(height: 16),
            _buildMethodCard(
              id: 'wallet',
              title: 'Other Wallet',
              icon: LucideIcons.wallet,
              color: Colors.purple,
              isIcon: true,
            ),
            
            const SizedBox(height: 60),
            
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentDetailsScreen(
                      planTitle: widget.planTitle,
                      planPrice: widget.planPrice,
                      methodTitle: _getMethodTitle(),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 64),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                'Continue',
                style: GoogleFonts.inter(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _getMethodTitle() {
    switch (selectedMethod) {
      case 'evc': return 'EVC Plus';
      case 'zaad': return 'Zaad';
      case 'bank': return 'Bank Transfer';
      case 'card': return 'Credit Card';
      case 'wallet': return 'Other Wallet';
      default: return '';
    }
  }

  Widget _buildMethodCard({
    required String id,
    required String title,
    required dynamic icon,
    required Color color,
    bool isIcon = false,
  }) {
    bool isSelected = selectedMethod == id;
    
    return GestureDetector(
      onTap: () => setState(() => selectedMethod = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade100,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: isIcon ? color.withValues(alpha: 0.1) : color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: isIcon 
                  ? Icon(icon as IconData, color: color, size: 24)
                  : Text(
                      icon as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.grey.shade300,
                  width: isSelected ? 7 : 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
