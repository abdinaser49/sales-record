import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../sales/providers/sales_provider.dart';
import '../../../core/services/expense_service.dart';
import '../../../core/models/models.dart';
import '../../inventory/providers/inventory_provider.dart';

class DashboardStats {
  final double totalRevenue;
  final double totalProfit;
  final double totalExpenses;
  final int totalSalesCount;

  DashboardStats({
    this.totalRevenue = 0.0,
    this.totalProfit = 0.0,
    this.totalExpenses = 0.0,
    this.totalSalesCount = 0,
  });
}

final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  return ExpenseService().expensesStream();
});

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final salesAsync = ref.watch(salesStreamProvider);
  final expensesAsync = ref.watch(expensesStreamProvider);
  final productsAsync = ref.watch(productsStreamProvider);
  
  double revenue = 0;
  double profit = 0;
  double expenses = 0;
  int salesCount = 0;

  final products = productsAsync.maybeWhen(data: (p) => p, orElse: () => <Product>[]);

  salesAsync.maybeWhen(
    data: (salesList) {
      salesCount = salesList.length;
      for (var i = 0; i < salesList.length; i++) {
        final sale = salesList[i];
        // Find product name if missing
        if (sale.productName == null) {
          final product = products.where((p) => p.id == sale.productId).firstOrNull;
          if (product != null) {
            // We can't mutate the sale object if it's final, but we can use it in UI
            // However, the model has a productName field we can use.
          }
        }
        revenue += sale.totalPrice;
        profit += sale.profit;
      }
    },
    orElse: () {},
  );

  expensesAsync.maybeWhen(
    data: (expenseList) {
      for (var exp in expenseList) {
        expenses += exp.amount;
      }
    },
    orElse: () {},
  );

  return DashboardStats(
    totalRevenue: revenue,
    totalProfit: profit,
    totalExpenses: expenses,
    totalSalesCount: salesCount,
  );
});
