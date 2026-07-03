import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../core/widgets/main_navigation.dart';
import '../sales/add_sale_screen.dart';
import '../sales/providers/sales_provider.dart';
import 'providers/dashboard_provider.dart';
import '../auth/providers/auth_provider.dart';
import '../inventory/providers/inventory_provider.dart';
import '../../core/models/models.dart';
import '../expenses/expense_screen.dart';
import '../auth/login_screen.dart';
import '../../core/utils/string_utils.dart';
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final salesAsync = ref.watch(salesStreamProvider);
    final user = ref.watch(authProvider).user;

    String displayName = user?.userMetadata?['business_name']?.toString() ?? '';
    if (displayName.isEmpty) {
      displayName = user?.userMetadata?['username']?.toString() ?? '';
    }
    if (displayName.isEmpty) {
      displayName = user?.email?.split('@')[0] ?? 'User';
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background decorative elements
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryStart.withValues(alpha: 0.05),
              ),
            ),
          ).animate().fadeIn(duration: 1000.ms).scale(begin: const Offset(0.5, 0.5)),
          
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(context, displayName, ref),
                      const SizedBox(height: 32),
                      _buildMainStats(stats.totalRevenue),
                      const SizedBox(height: 32),
                      _buildOverviewGrid(context, stats, ref),
                      const SizedBox(height: 32),
                      _buildRecentTransactionsHeader(context),
                      const SizedBox(height: 16),
                      salesAsync.when(
                        data: (sales) => _buildRecentTransactionsList(context, sales.take(5).toList(), ref),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (err, stack) => Text('Error: $err'),
                      ),
                      const SizedBox(height: 100), // Space for FAB
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddSaleScreen()),
          );
        },
        backgroundColor: AppColors.primaryStart,
        elevation: 10,
        label: const Text('New Sale', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(LucideIcons.plus, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ).animate().scale(delay: 500.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildHeader(BuildContext context, String name, WidgetRef ref) {
    final avatarUrl = ref.watch(authProvider).user?.userMetadata?['avatar_url'] as String?;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryStart.withValues(alpha: 0.1),
                backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null 
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: AppColors.primaryStart,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    )
                  : null,
              ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Good Morning,',
                      style: TextStyle(
                        fontSize: 14, 
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.w500
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$name ✨',
                      style: const TextStyle(
                        fontSize: 24, 
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Row(
          children: [
            _buildIconButton(context, LucideIcons.bell, onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }),
            const SizedBox(width: 12),
            _buildIconButton(context, LucideIcons.logOut, onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        // Capture navigator before async gap
                        final navigator = Navigator.of(context, rootNavigator: true);
                        await ref.read(authProvider.notifier).signOut();
                        navigator.pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Log Out', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildIconButton(BuildContext context, IconData icon, {VoidCallback? onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
          border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.white, width: 1.5),
        ),
        child: Icon(icon, size: 20, color: Theme.of(context).textTheme.bodyLarge?.color),
      ),
    );
  }

  Widget _buildMainStats(double revenue) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: AppColors.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryStart.withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              right: -20,
              top: -20,
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              left: 100,
              bottom: -30,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(LucideIcons.wallet, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Current Revenue",
                      style: TextStyle(
                        color: Colors.white70, 
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  StringUtils.formatPrice(revenue),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(LucideIcons.checkCircle2, color: Colors.white70, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      "Updated just now",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7), 
                        fontSize: 12,
                        fontWeight: FontWeight.w500
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1);
  }

  Widget _buildOverviewGrid(BuildContext context, DashboardStats stats, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Analytics Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            TextButton(
              onPressed: () {
                final isAdmin = ref.read(authProvider).isAdmin;
                // Analytics is index 2 (non-admin) or 3 (admin)
                final analyticsIndex = isAdmin ? 3 : 2;
                ref.read(navigationIndexProvider.notifier).state = analyticsIndex;
              },
              child: const Text('View All', style: TextStyle(color: AppColors.primaryStart, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          childAspectRatio: 1.1,
          children: [
            AnimatedStatCard(
              title: 'Total Profit', 
              value: StringUtils.formatPrice(stats.totalProfit), 
              icon: LucideIcons.trendingUp, 
              color: AppColors.success,
              trend: '+12.5%',
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ExpenseScreen()),
                );
              },
              child: AnimatedStatCard(
                title: 'Expenses', 
                value: StringUtils.formatPrice(stats.totalExpenses), 
                icon: LucideIcons.creditCard, 
                color: Colors.orange,
                trend: '-5.2%',
              ),
            ),
            AnimatedStatCard(
              title: 'Total Sales', 
              value: stats.totalSalesCount.toString(), 
              icon: LucideIcons.shoppingBag, 
              color: Colors.blue,
            ),
            AnimatedStatCard(
              title: 'Net Balance', 
              value: StringUtils.formatPrice(stats.totalProfit - stats.totalExpenses), 
              icon: LucideIcons.landmark, 
              color: Colors.indigo,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentTransactionsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Recent Transactions',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(LucideIcons.slidersHorizontal, size: 20, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildRecentTransactionsList(BuildContext context, List<Sale> sales, WidgetRef ref) {
    if (sales.isEmpty) {
      return const GlassCard(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Column(
            children: [
              Icon(LucideIcons.inbox, size: 48, color: AppColors.textPlaceholder),
              SizedBox(height: 16),
              Text('No transactions recorded yet', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }
    return Column(
      children: List.generate(sales.length, (index) {
        final sale = sales[index];
        final productsAsync = ref.watch(productsStreamProvider);
        final productName = productsAsync.maybeWhen(
          data: (products) => products.where((p) => p.id == sale.productId).firstOrNull?.name,
          orElse: () => null,
        ) ?? sale.productName ?? 'Product';

        return _buildTransactionItem(
          context,
          productName, 
          StringUtils.formatPrice(sale.totalPrice), 
          LucideIcons.shoppingCart, 
          Colors.blue,
          index,
        );
      }),
    );
  }

  Widget _buildTransactionItem(BuildContext context, String title, String amount, IconData icon, Color color, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(24),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title, 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: -0.3)
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Success • Just now', 
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: TextStyle(
                fontWeight: FontWeight.w900, 
                fontSize: 17, 
                color: Theme.of(context).textTheme.bodyLarge?.color,
                letterSpacing: -0.5
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms, duration: 500.ms).slideX(begin: 0.1);
  }
}
