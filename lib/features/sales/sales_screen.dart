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

                    _buildDetailGroup('Financial Summary', [
                      _DetailItem(LucideIcons.dollarSign, 'Total Bill', '\$${totalAmount.toStringAsFixed(2)}'),
                      _DetailItem(LucideIcons.trendingUp, 'Total Profit', '\$${totalProfit.toStringAsFixed(2)}', valueColor: AppColors.success),
                      _DetailItem(LucideIcons.checkCircle2, 'Paid Amount', '\$${totalPaid.toStringAsFixed(2)}', valueColor: AppColors.info),
                      _DetailItem(LucideIcons.alertCircle, 'Remaining Debt', '\$${(totalAmount - totalPaid).toStringAsFixed(2)}', 
                        valueColor: (totalAmount - totalPaid) > 0 ? Colors.orange : AppColors.textPrimary),
                    ]),
                    
                    _buildDetailGroup('Payment Details', [
                      _DetailItem(LucideIcons.creditCard, 'Method', firstItem.paymentMethod ?? 'Not specified'),
                      _DetailItem(LucideIcons.info, 'Status', firstItem.paymentStatus ?? 'Paid'),
                    ]),
                    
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.label, style: TextStyle(color: Colors.grey.shade400, fontSize: 11, fontWeight: FontWeight.w500)),
                  Text(item.value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: item.valueColor ?? Theme.of(context).textTheme.bodyLarge?.color)),
                ],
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
    final List<String> methods = ['Cash', 'EVC Plus', 'eDahab', 'Jeep', 'Card'];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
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
                    color: AppColors.primaryStart.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(LucideIcons.edit3, color: AppColors.primaryStart, size: 20),
                ),
                const SizedBox(width: 14),
                Text(
                  'Edit Transaction Info',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  _buildDialogTextField(nameController, 'Customer Name', LucideIcons.user),
                  const SizedBox(height: 16),
                  _buildDialogTextField(phoneController, 'Phone Number', LucideIcons.phone, keyboardType: TextInputType.phone),
                  
                  if (remainingDebt > 0.01) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Remaining Debt:',
                            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            '\$${remainingDebt.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDialogTextField(paymentController, 'Pay Now (Amount)', LucideIcons.dollarSign, keyboardType: TextInputType.number),
                  ],

                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedMethod,
                    dropdownColor: isDark ? const Color(0xFF0C0C0E) : Colors.white,
                    icon: Icon(LucideIcons.chevronDown, size: 18, color: isDark ? Colors.white.withValues(alpha: 0.5) : AppColors.textSecondary),
                    decoration: InputDecoration(
                      labelText: 'Payment Method',
                      labelStyle: TextStyle(color: isDark ? Colors.white60 : AppColors.textSecondary, fontSize: 13),
                      prefixIcon: Icon(LucideIcons.creditCard, size: 20, color: isDark ? Colors.white.withValues(alpha: 0.5) : AppColors.textSecondary),
                      filled: true,
                      fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.grey.shade50,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200)),
                      focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: AppColors.primaryStart, width: 1.5)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontSize: 15),
                    items: methods.map((m) => DropdownMenuItem(value: m, child: Text(m, style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedMethod = val);
                    },
                  ),
                ],
              ),
            ),
            actionsPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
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

                      final updates = {
                        'customer_name': nameController.text.trim(),
                        'customer_phone': phoneController.text.trim(),
                        'paid_amount': itemPaid,
                        'payment_method': selectedMethod,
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
                  backgroundColor: AppColors.primaryStart,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Update',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildDialogTextField(TextEditingController controller, String label, IconData icon, {TextInputType? keyboardType}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isDark ? Colors.white60 : AppColors.textSecondary, fontSize: 13),
        prefixIcon: Icon(icon, size: 20, color: isDark ? Colors.white.withValues(alpha: 0.5) : AppColors.textSecondary),
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200)),
        focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: AppColors.primaryStart, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
}

class _DetailItem {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  _DetailItem(this.icon, this.label, this.value, {this.valueColor});
}

