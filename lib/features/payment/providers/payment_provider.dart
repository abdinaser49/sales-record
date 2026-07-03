import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─── Model ────────────────────────────────────────────────────────────────────

/// Represents a fully split payment across up to 5 methods.
class PaymentInfo {
  final double evcAmount;
  final double edahabAmount;
  final double jeepAmount;
  final double cashAmount;
  final double bankAmount;

  const PaymentInfo({
    this.evcAmount = 0,
    this.edahabAmount = 0,
    this.jeepAmount = 0,
    this.cashAmount = 0,
    this.bankAmount = 0,
  });

  /// Sum of all method amounts.
  double get total => evcAmount + edahabAmount + jeepAmount + cashAmount + bankAmount;

  /// Returns a map of only the methods that have a non-zero amount.
  Map<String, double> get activeMethods {
    final map = <String, double>{};
    if (evcAmount > 0) map['EVC Plus'] = evcAmount;
    if (edahabAmount > 0) map['eDahab'] = edahabAmount;
    if (jeepAmount > 0) map['Jeep'] = jeepAmount;
    if (cashAmount > 0) map['Cash'] = cashAmount;
    if (bankAmount > 0) map['Bank'] = bankAmount;
    return map;
  }

  /// Returns a formatted split string for storage, e.g.:
  /// "Split (EVC Plus: $44.00, eDahab: $44.00, Cash: $44.00)"
  String toSplitMethodString() {
    final parts = activeMethods.entries
        .map((e) => '${e.key}: \$${e.value.toStringAsFixed(2)}')
        .join(', ');
    return 'Split ($parts)';
  }

  PaymentInfo copyWith({
    double? evcAmount,
    double? edahabAmount,
    double? jeepAmount,
    double? cashAmount,
    double? bankAmount,
  }) {
    return PaymentInfo(
      evcAmount: evcAmount ?? this.evcAmount,
      edahabAmount: edahabAmount ?? this.edahabAmount,
      jeepAmount: jeepAmount ?? this.jeepAmount,
      cashAmount: cashAmount ?? this.cashAmount,
      bankAmount: bankAmount ?? this.bankAmount,
    );
  }
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

/// StateNotifier to hold and update the 5-way split payment amounts.
class PaymentNotifier extends StateNotifier<PaymentInfo> {
  PaymentNotifier() : super(const PaymentInfo());

  void setEvc(double value) => state = state.copyWith(evcAmount: value);
  void setEdahab(double value) => state = state.copyWith(edahabAmount: value);
  void setJeep(double value) => state = state.copyWith(jeepAmount: value);
  void setCash(double value) => state = state.copyWith(cashAmount: value);
  void setBank(double value) => state = state.copyWith(bankAmount: value);

  /// Reset all fields to zero.
  void reset() => state = const PaymentInfo();

  /// Distribute a total amount equally across all 5 payment methods.
  /// Used for quick-fill: e.g. if total is $220 → each method gets $44.
  void distributeEqually(double totalAmount, {int methodCount = 5}) {
    final each = totalAmount / methodCount;
    state = PaymentInfo(
      evcAmount: each,
      edahabAmount: each,
      jeepAmount: each,
      cashAmount: each,
      bankAmount: each,
    );
  }

  /// Placeholder for real payment processing (call Supabase function, etc.)
  Future<void> processPayment() async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint(
      'Processing payment: '
      'evc=\${state.evcAmount}, '
      'edahab=\${state.edahabAmount}, '
      'jeep=\${state.jeepAmount}, '
      'cash=\${state.cashAmount}, '
      'bank=\${state.bankAmount}',
    );
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

/// Global provider exposing the 5-way payment notifier.
final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentInfo>((ref) => PaymentNotifier());
