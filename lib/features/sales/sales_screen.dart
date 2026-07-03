import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/models.dart';
import '../../core/services/sale_service.dart';
import 'add_sale_screen.dart';
import 'providers/sales_provider.dart';
import '../../core/widgets/custom_widgets.dart';

class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  String _searchQuery = '';
  bool _isSearching = false;
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salesAsync = ref.watch(salesStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: _buildAppBar(),
      ),
      body: Stack(
        children: [
          // Ambient backgrounds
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
          ).animate().fadeIn(duration: 1000.ms).scale(),
          
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                _buildFilterChips(),
                Expanded(
                  child: salesAsync.when(
                    data: (sales) {
                      final filteredSales = sales.where((s) {
                        final matchesSearch = (s.productName ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                            (s.customerName ?? '').toLowerCase().contains(_searchQuery.toLowerCase());
                        if (_selectedFilter == 'Today') {
                          final now = DateTime.now();
                          return matchesSearch && s.createdAt.year == now.year && s.createdAt.month == now.month && s.createdAt.day == now.day;
                        }
                        if (_selectedFilter == 'This Month') {
                          final now = DateTime.now();
                          return matchesSearch && s.createdAt.year == now.year && s.createdAt.month == now.month;
                        }
                        return matchesSearch;
                      }).toList();
                      return filteredSales.isEmpty ? _buildEmptyState() : _buildSalesList(filteredSales);
                    },
                    loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryStart)),
                    error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.error))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSaleScreen())),
        backgroundColor: AppColors.primaryStart,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(LucideIcons.plus, color: Colors.white, size: 28),
      ).animate().scale(delay: 400.ms, duration: 500.ms, curve: Curves.easeOutBack).shimmer(delay: 2.seconds, duration: 1.5.seconds),
    );
  }

  Widget _buildAppBar() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.8),
          elevation: 0,
          centerTitle: false,
          title: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  decoration: const InputDecoration(
                    hintText: 'Search product or customer...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: AppColors.textPlaceholder),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                )
              : Text(
                  'Sales History',
                  style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -0.5),
                ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade200),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: IconButton(
                icon: Icon(_isSearching ? LucideIcons.x : LucideIcons.search, color: Theme.of(context).textTheme.bodyLarge?.color, size: 20),
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchQuery = '';
                      _searchController.clear();
                    }
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _buildFilterChip('All', LucideIcons.layoutGrid),
          const SizedBox(width: 10),
          _buildFilterChip('Today', LucideIcons.calendar),
          const SizedBox(width: 10),
          _buildFilterChip('This Month', LucideIcons.calendarDays),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: AnimatedContainer(
        duration: 300.ms,
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryStart : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? AppColors.primaryStart : (Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade200)),
          boxShadow: isSelected ? [BoxShadow(color: AppColors.primaryStart.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))] : [],
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.textSecondary),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesList(List<Sale> sales) {
    // Group sales by Customer and Timestamp
    final groupedSales = <String, List<Sale>>{};
    for (final sale in sales) {
      final key = '${sale.customerName}_${sale.createdAt.toIso8601String()}';
      if (!groupedSales.containsKey(key)) {
        groupedSales[key] = [];
      }
      groupedSales[key]!.add(sale);
    }

    final groupedList = groupedSales.values.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      itemCount: groupedList.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final group = groupedList[index];
        return _buildGroupedSaleCard(group).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1, curve: Curves.easeOutQuad);
      },
    );
  }

  Widget _buildGroupedSaleCard(List<Sale> items) {
    final firstItem = items.first;
    final totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    final totalProfit = items.fold(0.0, (sum, item) => sum + item.profit);
    final totalPaid = items.fold(0.0, (sum, item) => sum + item.paidAmount);
    final dateStr = DateFormat('MMM dd, yyyy').format(firstItem.createdAt);
    final timeStr = DateFormat('hh:mm a').format(firstItem.createdAt);
    
    final bool hasDebt = (totalAmount - totalPaid) > 0.01;
    final Color statusColor = hasDebt ? Colors.orange : AppColors.primaryStart;
    final Color statusBgColor = hasDebt ? Colors.orange.withValues(alpha: 0.15) : AppColors.primaryStart.withValues(alpha: 0.15);
    final Color statusLightBgColor = hasDebt ? Colors.orange.withValues(alpha: 0.05) : AppColors.primaryStart.withValues(alpha: 0.05);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.softShadow,
        border: Border.all(color: hasDebt ? Colors.orange.withValues(alpha: 0.3) : (Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade100), width: hasDebt ? 1.5 : 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showGroupedSaleDetails(items),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icon Section
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          statusBgColor,
                          statusLightBgColor,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(LucideIcons.user, color: statusColor, size: 26),
                  ),
                  const SizedBox(width: 16),
                  
                  // Info Section
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          firstItem.customerName ?? 'Direct Sale',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${items.length} ${items.length == 1 ? 'Item' : 'Items'}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            Container(
                              width: 4,
                              height: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.textPlaceholder),
                            ),
                            Expanded(
                              child: Text(
                                items.map((e) => e.productName).join(', '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$dateStr • $timeStr',
                          style: TextStyle(color: Colors.grey.shade400, fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  
                  // Price Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasDebt)
                            Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                              child: Text('Debt \$${(totalAmount - totalPaid).toStringAsFixed(0)}', style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          Text(
                            '\$${totalAmount.toStringAsFixed(2)}',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Theme.of(context).textTheme.bodyLarge?.color),
                          ),
                          const SizedBox(width: 4),
                          _buildGroupActionsMenu(items),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '+\$${totalProfit.toStringAsFixed(2)}',
                          style: const TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupActionsMenu(List<Sale> items) {
    return PopupMenuButton<String>(
      icon: Icon(LucideIcons.moreVertical, size: 18, color: Colors.grey.shade400),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) {
        if (value == 'edit') {
          _showEditDialog(items);
        } else if (value == 'delete') {
          _confirmDeleteGroup(items);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: AppColors.primaryStart.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(LucideIcons.edit3, size: 14, color: AppColors.primaryStart),
              ),
              const SizedBox(width: 12),
              const Text('Edit Info', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(LucideIcons.trash2, size: 14, color: Colors.red),
              ),
              const SizedBox(width: 12),
              const Text('Delete All', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }

  void _showGroupedSaleDetails(List<Sale> items) {
    final firstItem = items.first;
    final totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    final totalProfit = items.fold(0.0, (sum, item) => sum + item.profit);
    final totalPaid = items.fold(0.0, (sum, item) => sum + item.paidAmount);    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Theme.of(context).brightness == Brightness.dark ? Colors.white24 : Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Transaction Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: AppColors.primaryStart.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                          child: Text(DateFormat('hh:mm a').format(firstItem.createdAt), style: const TextStyle(color: AppColors.primaryStart, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Customer Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                            child: const Icon(LucideIcons.user, color: AppColors.primaryStart),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(firstItem.customerName ?? 'Direct Sale', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text(firstItem.customerPhone ?? 'No phone provided', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
 
                    const Text('Items Purchased', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    const SizedBox(height: 16),
                    ...items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(LucideIcons.package, size: 16, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.productName ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text('Qty: ${item.quantity}', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                              ],
                            ),
                          ),
                          Text('\$${item.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    )),

                    const Divider(height: 32),

                    // ── Financial Summary ────────────────────────────────────
                    _buildDetailGroup('Financial Summary', [
                      _DetailItem(LucideIcons.dollarSign, 'Total Bill', '\$${totalAmount.toStringAsFixed(2)}'),
                      _DetailItem(LucideIcons.trendingUp, 'Total Profit', '\$${totalProfit.toStringAsFixed(2)}', valueColor: AppColors.success),
                      _DetailItem(LucideIcons.checkCircle2, 'Paid Amount', '\$${totalPaid.toStringAsFixed(2)}', valueColor: AppColors.info),
                      _DetailItem(LucideIcons.alertCircle, 'Remaining Debt',
                          '\$${(totalAmount - totalPaid).toStringAsFixed(2)}',
                          valueColor: (totalAmount - totalPaid) > 0 ? Colors.orange : AppColors.textPrimary),
                    ]),

                    // ── Payment Details ──────────────────────────────────────
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text(
                          'PAYMENT DETAILS',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const Spacer(),
                        Builder(builder: (_) {
                          int count = 1;
                          if (firstItem.paymentMethod != null && firstItem.paymentMethod!.startsWith('Split (')) {
                            count = _parseSplitPaymentMethod(firstItem.paymentMethod!).length;
                          }
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryStart.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$count Method${count > 1 ? 's' : ''}',
                              style: const TextStyle(
                                color: AppColors.primaryStart,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (firstItem.paymentMethod != null &&
                        firstItem.paymentMethod!.startsWith('Split ('))
                      // ── Premium Split-Payment Visual Card ────────────────
                      Builder(builder: (context) {
                        final splitItems =
                            _parseSplitPaymentMethod(firstItem.paymentMethod!);
                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white12
                                  : Colors.grey.shade100,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header row
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryStart.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(LucideIcons.splitSquareHorizontal, size: 16, color: AppColors.primaryStart),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Split Payment Breakdown',
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.primaryStart, letterSpacing: -0.3),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppColors.primaryStart, AppColors.primaryEnd],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(color: AppColors.primaryStart.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2)),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(LucideIcons.layers, size: 12, color: Colors.white),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${splitItems.length} Methods',
                                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              // Grid of method badges
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: splitItems.map((item) {
                                  final color = item.valueColor ?? AppColors.primaryStart;
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.pop(context);
                                      _showEditPaymentDialog(items, oldMethodString: firstItem.paymentMethod!, targetMethodToEdit: item.label, targetAmountToEdit: double.tryParse(item.value.replaceAll('\$', '').trim()) ?? 0.0);
                                    },
                                    child: Container(
                                      width: (MediaQuery.of(context).size.width - 110) / 2, // 2 equal width columns roughly
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isDark ? color.withValues(alpha: 0.05) : Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: color.withValues(alpha: 0.2)),
                                      boxShadow: isDark ? [] : [
                                        BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          padding: item.imageAsset != null ? EdgeInsets.zero : const EdgeInsets.all(6),
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                            color: color.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: item.imageAsset != null
                                              ? Image.asset(item.imageAsset!, fit: BoxFit.cover)
                                              : Icon(item.icon, size: 18, color: color),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.label,
                                                style: TextStyle(
                                                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                item.value,
                                                style: TextStyle(
                                                  color: color,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: -0.5,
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
                                );
                                }).toList(),
                              ),
                              const Divider(height: 24),
                              // Total paid row — sum of actual split amounts
                              Builder(builder: (ctx) {
                                // Re-parse to compute the true split total
                                final splitItems = _parseSplitPaymentMethod(firstItem.paymentMethod!);
                                double splitTotal = 0;
                                for (final si in splitItems) {
                                  final parsed = double.tryParse(si.value.replaceAll('\$', '').trim());
                                  if (parsed != null) splitTotal += parsed;
                                }
                                return Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                                            child: const Icon(LucideIcons.checkCircle2, color: AppColors.success, size: 16),
                                          ),
                                          const SizedBox(width: 10),
                                          const Text(
                                            'Total Split Paid',
                                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.success),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '\$${splitTotal.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 18,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ).animate().fadeIn(duration: 400.ms);
                      })
                    else
                      // ── Single payment method row ─────────────────────────
                      Builder(builder: (context) {
                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        final meta = _methodMeta(
                            firstItem.paymentMethod ?? 'Cash');
                        final color = meta.$2;
                        return GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            _showEditPaymentDialog(items, oldMethodString: firstItem.paymentMethod ?? 'Cash', targetMethodToEdit: firstItem.paymentMethod ?? 'Cash', targetAmountToEdit: totalPaid);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: color.withValues(alpha: 0.25)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                padding: meta.$3 != null ? EdgeInsets.zero : const EdgeInsets.all(8),
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: meta.$3 != null
                                    ? Image.asset(meta.$3!, fit: BoxFit.cover)
                                    : Icon(meta.$1, size: 18, color: color),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  firstItem.paymentMethod ?? 'Not specified',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.textPrimary),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  firstItem.paymentStatus ?? 'Paid',
                                  style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        );
                      }),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: GlowButton(
                            text: 'Edit Info',
                            onPressed: () {
                              Navigator.pop(context);
                              _showEditDialog(items);
                            },
                            icon: LucideIcons.edit3,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          height: 56,
                          width: 56,
                          decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
                          child: IconButton(
                            icon: const Icon(LucideIcons.trash2, color: Colors.red),
                            onPressed: () {
                              Navigator.pop(context);
                              _confirmDeleteGroup(items);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailGroup(String title, List<_DetailItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 16),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, size: 20, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.label, style: TextStyle(color: Colors.grey.shade400, fontSize: 11, fontWeight: FontWeight.w500)),
                    Text(item.value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: item.valueColor ?? Theme.of(context).textTheme.bodyLarge?.color)),
                  ],
                ),
              ),
            ],
          ),
        )),
        const Divider(height: 10),
        const SizedBox(height: 16),
      ],
    );
  }

  void _showEditDialog(List<Sale> items) {
    final firstItem = items.first;
    final totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    final currentTotalPaid = items.fold(0.0, (sum, item) => sum + item.paidAmount);
    final remainingDebt = totalAmount - currentTotalPaid;

    final nameController = TextEditingController(text: firstItem.customerName);
    final phoneController = TextEditingController(text: firstItem.customerPhone);
    final paymentController = TextEditingController(); 
    String selectedMethod = firstItem.paymentMethod ?? 'Cash';
    final List<String> methods = ['Cash', 'EVC Plus', 'eDahab', 'Jeep', 'Card', 'Split'];
    if (!methods.contains(selectedMethod)) {
      methods.add(selectedMethod);
    }

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF121215) : Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black54 : AppColors.primaryStart.withValues(alpha: 0.15),
                    blurRadius: 40,
                    offset: const Offset(0, 15),
                  ),
                ],
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                  width: 1.5,
                ),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primaryStart.withValues(alpha: 0.2),
                                    AppColors.primaryEnd.withValues(alpha: 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.primaryStart.withValues(alpha: 0.3)),
                              ),
                              child: const Icon(LucideIcons.edit3, color: AppColors.primaryStart, size: 22),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit Transaction',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 20,
                                    letterSpacing: -0.5,
                                    color: isDark ? Colors.white : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Update details below',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          style: IconButton.styleFrom(
                            backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade50,
                            padding: const EdgeInsets.all(8),
                          ),
                          icon: Icon(LucideIcons.x, size: 20, color: isDark ? Colors.white70 : AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    
                    // Form Fields
                    _buildDialogTextField(nameController, 'Customer Name', LucideIcons.user),
                    const SizedBox(height: 16),
                    _buildDialogTextField(phoneController, 'Phone Number', LucideIcons.phone, keyboardType: TextInputType.phone),
                    
                    if (remainingDebt > 0.01) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.withValues(alpha: 0.15),
                              Colors.orange.withValues(alpha: 0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(LucideIcons.alertCircle, color: Colors.orange, size: 18),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Remaining Debt',
                                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ],
                            ),
                            Text(
                              '\$${remainingDebt.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 20),
                            ),
                          ],
                        ),
                      ).animate().shimmer(duration: 1500.ms, color: Colors.orange.withValues(alpha: 0.2)),
                      const SizedBox(height: 20),
                      _buildDialogTextField(paymentController, 'Pay Now (Amount)', LucideIcons.dollarSign, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                    ],

                    const SizedBox(height: 16),
                    Builder(
                      builder: (context) {
                        final methodsMeta = [
                          const _PaymentMeta(
                            id: 'EVC Plus',
                            label: 'EVC Plus',
                            subtitle: 'Mobile Money',
                            bgColor: Color(0xFF00A651),
                            textColor: Colors.white,
                            icon: LucideIcons.smartphone,
                            badge: 'EVC',
                            badgeColor: Color(0xFF007A3D),
                            imageAsset: 'assets/images/evc_plus.jpg',
                          ),
                          const _PaymentMeta(
                            id: 'eDahab',
                            label: 'eDahab',
                            subtitle: 'Mobile Wallet',
                            bgColor: Color(0xFFFFC107),
                            textColor: Color(0xFF1A1A1A),
                            icon: LucideIcons.zap,
                            badge: 'e₿',
                            badgeColor: Color(0xFFE65100),
                            imageAsset: 'assets/images/edahab.png',
                          ),
                          const _PaymentMeta(
                            id: 'Jeep',
                            label: 'Jeeb',
                            subtitle: 'Digital Pay',
                            bgColor: Color(0xFF0099D6),
                            textColor: Colors.white,
                            icon: LucideIcons.wallet,
                            badge: 'J',
                            badgeColor: Color(0xFF006FA6),
                            imageAsset: 'assets/images/jeeb.png',
                          ),
                          const _PaymentMeta(
                            id: 'Bank',
                            label: 'Bank',
                            subtitle: 'Wire Transfer',
                            bgColor: Color(0xFF1E293B),
                            textColor: Colors.white,
                            icon: LucideIcons.landmark,
                            badge: '\$',
                            badgeColor: Color(0xFF0F172A),
                          ),
                          const _PaymentMeta(
                            id: 'Cash',
                            label: 'Cash',
                            subtitle: 'Hand to Hand',
                            bgColor: Color(0xFF059669),
                            textColor: Colors.white,
                            icon: LucideIcons.banknote,
                            badge: '\$\$',
                            badgeColor: Color(0xFF047857),
                          ),
                        ];

                        // Keep the original method (especially if it was Split) in the list
                        final originalMethod = firstItem.paymentMethod ?? 'Cash';
                        if (!methodsMeta.any((m) => m.id == originalMethod)) {
                          methodsMeta.add(_PaymentMeta(
                            id: originalMethod,
                            label: originalMethod.startsWith('Split (') ? 'Split' : originalMethod,
                            subtitle: 'Existing Method',
                            bgColor: Colors.grey.shade600,
                            textColor: Colors.white,
                            icon: LucideIcons.creditCard,
                            badge: '?',
                            badgeColor: Colors.grey.shade800,
                          ));
                        }

                        // Also ensure the currently selected method is shown if it's different and not in defaults
                        if (selectedMethod != originalMethod && !methodsMeta.any((m) => m.id == selectedMethod)) {
                          methodsMeta.add(_PaymentMeta(
                            id: selectedMethod,
                            label: selectedMethod.startsWith('Split (') ? 'Split' : selectedMethod,
                            subtitle: 'Selected Method',
                            bgColor: Colors.grey.shade600,
                            textColor: Colors.white,
                            icon: LucideIcons.creditCard,
                            badge: '*',
                            badgeColor: Colors.grey.shade800,
                          ));
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textSecondary)),
                            const SizedBox(height: 12),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: 2.2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              children: methodsMeta.map((m) {
                                final isSelected = selectedMethod == m.id;
                                final isDark = Theme.of(context).brightness == Brightness.dark;

                                return GestureDetector(
                                  onTap: () => setState(() => selectedMethod = m.id),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeInOut,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? m.bgColor : (isDark ? m.bgColor.withValues(alpha: 0.1) : Colors.white),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isSelected ? m.bgColor : (isDark ? Colors.white10 : Colors.grey.shade200),
                                        width: isSelected ? 2 : 1,
                                      ),
                                      boxShadow: isSelected
                                          ? [BoxShadow(color: m.bgColor.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]
                                          : [if (!isDark) BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          padding: m.imageAsset != null ? EdgeInsets.zero : const EdgeInsets.all(6),
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                            color: isSelected ? Colors.white.withValues(alpha: 0.2) : m.bgColor.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: m.imageAsset != null
                                              ? Image.asset(m.imageAsset!, fit: BoxFit.cover)
                                              : Icon(m.icon, size: 16, color: isSelected ? Colors.white : m.bgColor),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                m.label,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13,
                                                  letterSpacing: -0.3,
                                                  color: isSelected ? Colors.white : (isDark ? Colors.white : AppColors.textPrimary),
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                m.subtitle,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: isSelected ? Colors.white.withValues(alpha: 0.8) : (isDark ? Colors.white54 : AppColors.textSecondary),
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          Container(
                                            margin: const EdgeInsets.only(left: 4),
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                            child: Icon(Icons.check, size: 12, color: m.bgColor),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        );
                      }
                    ),
                    const SizedBox(height: 32),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: isDark ? Colors.white60 : AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primaryStart, AppColors.primaryEnd],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryStart.withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                )
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () async {
                                try {
                                  double addedPayment = double.tryParse(paymentController.text) ?? 0.0;
                                  double newTotalPaid = currentTotalPaid + addedPayment;
                                  
                                  for (final item in items) {
                                    double itemPaid = 0;
                                    if (newTotalPaid >= item.totalPrice) {
                                      itemPaid = item.totalPrice;
                                      newTotalPaid -= item.totalPrice;
                                    } else {
                                      itemPaid = newTotalPaid;
                                      newTotalPaid = 0;
                                    }

                                    String newPaymentStatus = 'Partial';
                                    if (itemPaid >= item.totalPrice - 0.01) {
                                      newPaymentStatus = 'Paid';
                                    } else if (itemPaid <= 0.01) {
                                      newPaymentStatus = 'Debt';
                                    }

                                    String updatedMethod = item.paymentMethod ?? 'Cash';
                                    if (addedPayment > 0) {
                                      double amountAddedToThisItem = itemPaid - item.paidAmount;
                                      if (amountAddedToThisItem > 0) {
                                        if (!updatedMethod.startsWith('Split (')) {
                                          if (item.paidAmount > 0) {
                                            updatedMethod = 'Split ($updatedMethod: \$${item.paidAmount.toStringAsFixed(2)}, $selectedMethod: \$${amountAddedToThisItem.toStringAsFixed(2)})';
                                          } else {
                                            updatedMethod = selectedMethod;
                                          }
                                        } else {
                                          updatedMethod = updatedMethod.replaceAll(')', ', $selectedMethod: \$${amountAddedToThisItem.toStringAsFixed(2)})');
                                        }
                                      }
                                    } else {
                                      updatedMethod = selectedMethod;
                                    }

                                    final updates = {
                                      'customer_name': nameController.text.trim(),
                                      'customer_phone': phoneController.text.trim(),
                                      'paid_amount': itemPaid,
                                      'payment_method': updatedMethod,
                                      'payment_status': newPaymentStatus,
                                    };
                                    await SaleService().updateSale(item.id, updates);
                                  }
                                  
                                  ref.invalidate(salesStreamProvider);
                                  
                                  if (context.mounted) Navigator.pop(context);
                                } catch (e) {
                                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text(
                                'Save Changes',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ).animate().scale(curve: Curves.easeOutBack, duration: 500.ms, begin: const Offset(0.8, 0.8)).fadeIn(duration: 400.ms);
        }
      ),
    );
  }

  void _showEditPaymentDialog(List<Sale> items, {required String oldMethodString, required String targetMethodToEdit, required double targetAmountToEdit}) {
    String selectedMethod = targetMethodToEdit.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
    final amountController = TextEditingController(text: targetAmountToEdit.toStringAsFixed(2));
    final receivedController = TextEditingController(text: targetAmountToEdit.toStringAsFixed(2));

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          
          double amount = double.tryParse(amountController.text) ?? 0.0;
          double received = double.tryParse(receivedController.text) ?? 0.0;
          double change = received - amount;
          if (change < 0) change = 0;

          final methodsMeta = [
            const _PaymentMeta(id: 'EVC Plus', label: 'EVC Plus', subtitle: 'Mobile Money', bgColor: Color(0xFF00A651), textColor: Colors.white, icon: LucideIcons.smartphone, badge: 'EVC', badgeColor: Color(0xFF007A3D), imageAsset: 'assets/images/evc_plus.jpg'),
            const _PaymentMeta(id: 'eDahab', label: 'eDahab', subtitle: 'Mobile Wallet', bgColor: Color(0xFFFFC107), textColor: Color(0xFF1A1A1A), icon: LucideIcons.zap, badge: 'e₿', badgeColor: Color(0xFFE65100), imageAsset: 'assets/images/edahab.png'),
            const _PaymentMeta(id: 'Jeep', label: 'Jeeb', subtitle: 'Digital Pay', bgColor: Color(0xFF0099D6), textColor: Colors.white, icon: LucideIcons.wallet, badge: 'J', badgeColor: Color(0xFF006FA6), imageAsset: 'assets/images/jeeb.png'),
            const _PaymentMeta(id: 'Bank', label: 'Bank', subtitle: 'Wire Transfer', bgColor: Color(0xFF1E293B), textColor: Colors.white, icon: LucideIcons.landmark, badge: '\$', badgeColor: Color(0xFF0F172A)),
            const _PaymentMeta(id: 'Cash', label: 'Cash', subtitle: 'Hand to Hand', bgColor: Color(0xFF059669), textColor: Colors.white, icon: LucideIcons.banknote, badge: '\$\$', badgeColor: Color(0xFF047857)),
          ];

          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF121215) : Colors.white,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100, width: 1.5),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primaryStart.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(LucideIcons.creditCard, color: AppColors.primaryStart, size: 22),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Edit Payment', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: isDark ? Colors.white : AppColors.textPrimary)),
                                Text('Update payment method', style: TextStyle(fontSize: 13, color: isDark ? Colors.white60 : AppColors.textSecondary)),
                              ],
                            ),
                          ],
                        ),
                        IconButton(onPressed: () => Navigator.pop(context), icon: Icon(LucideIcons.x, color: isDark ? Colors.white70 : AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Payment Amount (\$)',
                        prefixIcon: const Icon(LucideIcons.dollarSign),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: receivedController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Received Amount (\$)',
                        prefixIcon: const Icon(LucideIcons.download),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    if (change > 0) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Change to Return:', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                            Text('\$${change.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w900, fontSize: 18)),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    const Align(alignment: Alignment.centerLeft, child: Text('Select Method', style: TextStyle(fontWeight: FontWeight.bold))),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 2.2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: methodsMeta.map((m) {
                        final isSelected = selectedMethod == m.id;
                        return GestureDetector(
                          onTap: () => setState(() => selectedMethod = m.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? m.bgColor : (isDark ? m.bgColor.withValues(alpha: 0.1) : Colors.white),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isSelected ? m.bgColor : (isDark ? Colors.white10 : Colors.grey.shade200), width: isSelected ? 2 : 1),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32, height: 32,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                                  child: m.imageAsset != null ? Image.asset(m.imageAsset!, fit: BoxFit.cover) : Icon(m.icon, color: isSelected ? Colors.white : m.bgColor),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(m.label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isSelected ? Colors.white : (isDark ? Colors.white : AppColors.textPrimary)))),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () async {
                              try {
                                double finalAmount = double.tryParse(amountController.text) ?? targetAmountToEdit;
                                String finalMethodText = selectedMethod;
                                if (change > 0) {
                                  finalMethodText = '$selectedMethod (Change: \$${change.toStringAsFixed(2)})';
                                }

                                String newMethodString = oldMethodString;
                                if (oldMethodString.startsWith('Split (')) {
                                  // Find the target to replace, we know the exact label from targetMethodToEdit
                                  // Wait, if targetMethodToEdit already had change text, we replace that exactly.
                                  // Better: construct regex or string replace. Let's just find targetMethodToEdit: targetAmount
                                  String targetPart = '$targetMethodToEdit: \$${targetAmountToEdit.toStringAsFixed(2)}';
                                  String newPart = '$finalMethodText: \$${finalAmount.toStringAsFixed(2)}';
                                  if (newMethodString.contains(targetPart)) {
                                    newMethodString = newMethodString.replaceFirst(targetPart, newPart);
                                  } else {
                                    // fallback if strict formatting wasn't matched
                                    newMethodString = newMethodString.replaceFirst(targetMethodToEdit, finalMethodText);
                                  }
                                } else {
                                  newMethodString = finalMethodText;
                                }

                                double newTotalPaid = 0;
                                if (newMethodString.startsWith('Split (')) {
                                  final splitItems = _parseSplitPaymentMethod(newMethodString);
                                  for (final si in splitItems) {
                                    newTotalPaid += double.tryParse(si.value.replaceAll('\$', '').trim()) ?? 0.0;
                                  }
                                } else {
                                  newTotalPaid = finalAmount;
                                }

                                double remainingPaid = newTotalPaid;
                                for (final item in items) {
                                  double itemPaid = 0;
                                  if (remainingPaid >= item.totalPrice) {
                                    itemPaid = item.totalPrice;
                                    remainingPaid -= item.totalPrice;
                                  } else {
                                    itemPaid = remainingPaid;
                                    remainingPaid = 0;
                                  }
                                  
                                  String newPaymentStatus = 'Partial';
                                  if (itemPaid >= item.totalPrice - 0.01) {
                                    newPaymentStatus = 'Paid';
                                  } else if (itemPaid <= 0.01) {
                                    newPaymentStatus = 'Debt';
                                  }
                                  
                                  await SaleService().updateSale(item.id, {
                                    'paid_amount': itemPaid,
                                    'payment_method': newMethodString,
                                    'payment_status': newPaymentStatus,
                                  });
                                }
                                ref.invalidate(salesStreamProvider);
                                if (context.mounted) Navigator.pop(context);
                              } catch (e) {
                                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                              }
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryStart, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                            child: const Text('Update Payment', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ).animate().scale(curve: Curves.easeOutBack, duration: 400.ms).fadeIn();
        }
      ),
    );
  }

  Widget _buildDialogTextField(TextEditingController controller, String label, IconData icon, {TextInputType? keyboardType}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isDark ? Colors.white60 : AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, size: 20, color: isDark ? Colors.white.withValues(alpha: 0.5) : AppColors.textSecondary),
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200)),
        focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: AppColors.primaryStart, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }

  Future<void> _confirmDeleteGroup(List<Sale> items) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF0C0C0E) : Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.transparent),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.alertTriangle, color: Colors.red, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                'Delete Transaction?',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          content: Text(
            'This will permanently remove this transaction containing ${items.length} items. This action cannot be undone.',
            style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary, fontSize: 14),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.white60 : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                'Delete All',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ],
        );
      },
    );
    
    if (confirm == true) {
      try {
        for (final item in items) {
          await SaleService().deleteSale(item.id);
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: AppColors.primaryStart.withValues(alpha: 0.05), shape: BoxShape.circle),
            child: const Icon(LucideIcons.shoppingCart, size: 64, color: AppColors.primaryStart),
          ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack).shake(hz: 2, rotation: 0.02),
          const SizedBox(height: 24),
          const Text('No sales found', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('Your sales history will appear here\nonce you start making sales.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }

  /// Parses a stored Split string into rich _DetailItems with per-method accent colors.
  /// Input example: "Split (EVC Plus: $44.00, eDahab: $44.00, Cash: $44.00)"
  List<_DetailItem> _parseSplitPaymentMethod(String splitString) {
    try {
      final content = splitString
          .replaceFirst('Split (', '')
          .replaceAll(RegExp(r'\)$'), '');
      final parts = content.split(', ');
      return parts.map((part) {
        final colonIdx = part.indexOf(': ');
        if (colonIdx == -1) {
          return _DetailItem(LucideIcons.creditCard, 'Split Method', part);
        }
        final methodName = part.substring(0, colonIdx);
        final amount = part.substring(colonIdx + 2);
        final meta = _methodMeta(methodName);
        return _DetailItem(meta.$1, methodName, amount, valueColor: meta.$2, imageAsset: meta.$3);
      }).toList();
    } catch (_) {
      return [_DetailItem(LucideIcons.creditCard, 'Method', splitString)];
    }
  }

  /// Returns (icon, accentColor, imageAsset) for a known payment method name.
  (IconData, Color, String?) _methodMeta(String name) {
    switch (name.trim()) {
      case 'EVC Plus':
        return (LucideIcons.smartphone, const Color(0xFF10B981), 'assets/images/evc_plus.jpg');
      case 'eDahab':
        return (LucideIcons.zap, const Color(0xFFF59E0B), 'assets/images/edahab.png');
      case 'Jeep':
        return (LucideIcons.truck, const Color(0xFF8B5CF6), 'assets/images/jeeb.png');
      case 'Cash':
        return (LucideIcons.banknote, const Color(0xFF3B82F6), null);
      case 'Bank':
        return (LucideIcons.landmark, const Color(0xFFEC4899), null);
      default:
        return (LucideIcons.creditCard, AppColors.primaryStart, null);
    }
  }
}

class _DetailItem {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final String? imageAsset;

  _DetailItem(this.icon, this.label, this.value, {this.valueColor, this.imageAsset});
}

class _PaymentMeta {
  final String id;
  final String label;
  final String subtitle;
  final Color bgColor;
  final Color textColor;
  final IconData icon;
  final String badge;
  final Color badgeColor;
  final String? imageAsset;

  const _PaymentMeta({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.bgColor,
    required this.textColor,
    required this.icon,
    required this.badge,
    required this.badgeColor,
    this.imageAsset,
  });
}
