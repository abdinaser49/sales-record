import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_widgets.dart';
import '../sales/providers/sales_provider.dart';
import '../../core/utils/string_utils.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesStreamProvider);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: salesAsync.when(
                data: (sales) => sales.isEmpty ? _buildEmptyState() : _buildContent(context, sales),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Analytics', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                SizedBox(height: 4),
                Text('Business performance overview', style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.primaryStart.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 6))],
            ),
            child: const Icon(LucideIcons.barChart3, color: Colors.white, size: 22),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _buildContent(BuildContext context, List<dynamic> sales) {
    double totalRevenue = 0;
    double totalProfit = 0;
    final Map<String, int> productSales = {};

    for (var sale in sales) {
      totalRevenue += (sale.totalPrice as num).toDouble();
      totalProfit += (sale.profit as num).toDouble();
      final name = (sale.productName as String?) ?? 'Unknown';
      productSales[name] = (productSales[name] ?? 0) + (sale.quantity as int);
    }

    final sorted = productSales.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxQty = sorted.isEmpty ? 1 : sorted.first.value;
    final margin = totalRevenue > 0 ? totalProfit / totalRevenue * 100 : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          // KPI Row
          Row(
            children: [
              Expanded(child: _kpiCard('Revenue', StringUtils.formatFullPrice(totalRevenue), LucideIcons.dollarSign, AppColors.primaryStart, 0)),
              const SizedBox(width: 14),
              Expanded(child: _kpiCard('Profit', StringUtils.formatFullPrice(totalProfit), LucideIcons.trendingUp, AppColors.success, 1)),
              const SizedBox(width: 14),
              Expanded(child: _kpiCard('Margin', '${margin.toStringAsFixed(1)}%', LucideIcons.percent, AppColors.warning, 2)),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Top Products', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
          const SizedBox(height: 16),
          ...List.generate(
            sorted.take(5).length,
            (i) => _productBar(sorted[i].key, sorted[i].value, maxQty, i),
          ),
          const SizedBox(height: 32),
          GlassCard(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(child: _revenueItem('Gross', StringUtils.formatFullPrice(totalRevenue), AppColors.primaryStart)),
                Container(height: 40, width: 1, color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.withValues(alpha: 0.2)),
                Expanded(child: _revenueItem('Net', StringUtils.formatFullPrice(totalProfit), AppColors.success)),
                Container(height: 40, width: 1, color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.withValues(alpha: 0.2)),
                Expanded(child: _revenueItem('Orders', sales.length.toString(), AppColors.info)),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color, int idx) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    ).animate().fadeIn(delay: (idx * 100).ms).slideY(begin: 0.2, curve: Curves.easeOutQuad);
  }

  Widget _productBar(String name, int qty, int maxQty, int i) {
    final ratio = maxQty > 0 ? qty / maxQty : 0.0;
    final colors = [AppColors.primaryStart, AppColors.primaryEnd, AppColors.success, AppColors.warning, AppColors.info];
    final color = colors[i % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14), overflow: TextOverflow.ellipsis)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text('$qty units', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: ratio),
                duration: Duration(milliseconds: 700 + i * 100),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => LinearProgressIndicator(
                  value: v,
                  backgroundColor: color.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (i * 80).ms).slideX(begin: 0.1);
  }

  Widget _revenueItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color, letterSpacing: -0.5), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(color: AppColors.primaryStart.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: const Icon(LucideIcons.barChart3, size: 52, color: AppColors.primaryStart),
          ),
          const SizedBox(height: 24),
          const Text('No Data Yet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Start recording sales to see\nyour analytics here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.8, 0.8));
  }
}
