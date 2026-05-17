import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/models.dart';
import '../../core/services/product_service.dart';
import '../../core/services/sale_service.dart';
import '../auth/providers/auth_provider.dart';
import '../inventory/providers/inventory_provider.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'providers/sales_provider.dart';

class AddSaleScreen extends ConsumerStatefulWidget {
  const AddSaleScreen({super.key});

  @override
  ConsumerState<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends ConsumerState<AddSaleScreen> {
  final _quantityController = TextEditingController(text: '1');
  final _customerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _paidAmountController = TextEditingController();
  
  Product? _selectedProduct;
  double _currentSelectionTotal = 0.0;
  double _currentSelectionProfit = 0.0;
  bool _isLoading = false;
  List<Product> _availableProducts = [];
  
  String _selectedPaymentMethod = 'Cash';
  String _selectedPaymentStatus = 'Paid';
  
  final List<String> _paymentMethods = ['Cash', 'EVC Plus', 'eDahab', 'Jeep', 'Card'];
  final List<String> _paymentStatuses = ['Paid', 'Debt', 'Partial'];
  
  final List<CartItem> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await ProductService().getProducts();
      setState(() => _availableProducts = products);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading products: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _calculate() {
    if (_selectedProduct == null) return;
    final qty = int.tryParse(_quantityController.text) ?? 0;
    setState(() {
      _currentSelectionTotal = _selectedProduct!.sellingPrice * qty;
      _currentSelectionProfit = (_selectedProduct!.sellingPrice - _selectedProduct!.purchasePrice) * qty;
    });
  }

  void _addToCart() {
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product')),
      );
      return;
    }

    final qty = int.tryParse(_quantityController.text) ?? 0;
    if (qty <= 0) return;

    int alreadyInCart = 0;
    for (var item in _cartItems) {
      if (item.product.id == _selectedProduct!.id) {
        alreadyInCart += item.quantity;
      }
    }

    if (qty + alreadyInCart > _selectedProduct!.stockQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient stock')),
      );
      return;
    }

    setState(() {
      _cartItems.add(CartItem(
        product: _selectedProduct!,
        quantity: qty,
        totalPrice: _currentSelectionTotal,
        profit: _currentSelectionProfit,
      ));
      _selectedProduct = null;
      _quantityController.text = '1';
      _currentSelectionTotal = 0.0;
      _currentSelectionProfit = 0.0;
    });
  }

  double get _totalAmount => _cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  Future<void> _saveSale() async {
    if (_cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add items first')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = ref.read(authProvider).user;
      if (user == null) throw Exception('Login required');

      final transactionTime = DateTime.now();
      double remainingPaidAmount = double.tryParse(_paidAmountController.text) ?? 0;
      final sales = _cartItems.map((item) {
        double itemPaid = 0;
        if (_selectedPaymentStatus == 'Paid') {
          itemPaid = item.totalPrice;
        } else if (_selectedPaymentStatus == 'Partial') {
          if (remainingPaidAmount >= item.totalPrice) {
            itemPaid = item.totalPrice;
            remainingPaidAmount -= item.totalPrice;
          } else {
            itemPaid = remainingPaidAmount;
            remainingPaidAmount = 0;
          }
        } else {
          itemPaid = 0;
        }

        return Sale(
          id: '',
          productId: item.product.id,
          productName: item.product.name,
          quantity: item.quantity,
          totalPrice: item.totalPrice,
          profit: item.profit,
          paidAmount: itemPaid,
          userId: user.id,
          customerName: _customerController.text.isEmpty ? 'Direct Sale' : _customerController.text.trim(),
          customerPhone: _phoneController.text.trim(),
          paymentMethod: _selectedPaymentMethod,
          paymentStatus: _selectedPaymentStatus,
          createdAt: transactionTime,
        );
      }).toList();

      await SaleService().recordMultipleSales(sales);
      ref.invalidate(salesStreamProvider);
      ref.invalidate(productsStreamProvider);
      ref.invalidate(dashboardStatsProvider); 

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sale Recorded!'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: Theme.of(context).textTheme.bodyLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('New Sale', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. Customer Section
            _buildSection(
              title: 'Customer Details',
              icon: LucideIcons.user,
              child: Column(
                children: [
                  _buildModernField(
                    controller: _customerController,
                    hint: 'Full Name',
                    icon: LucideIcons.user,
                  ),
                  const SizedBox(height: 12),
                  _buildModernField(
                    controller: _phoneController,
                    hint: 'Phone Number',
                    icon: LucideIcons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. Payment Section
            _buildSection(
              title: 'Payment',
              icon: LucideIcons.creditCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _paymentMethods.map((m) => _buildChip(m, _selectedPaymentMethod == m, (v) => setState(() => _selectedPaymentMethod = m))).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: _paymentStatuses.map((s) => _buildChip(s, _selectedPaymentStatus == s, (v) => setState(() => _selectedPaymentStatus = s), color: s == 'Debt' ? Colors.red : (s == 'Partial' ? Colors.orange : AppColors.success))).toList(),
                  ),
                  if (_selectedPaymentStatus == 'Partial') ...[
                    const SizedBox(height: 16),
                    _buildModernField(
                      controller: _paidAmountController,
                      hint: 'Paid Amount',
                      icon: LucideIcons.dollarSign,
                      keyboardType: TextInputType.number,
                      onChanged: (v) => setState(() {}),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. Product Selector
            _buildSection(
              title: 'Add Items',
              icon: LucideIcons.plusCircle,
              child: Column(
                children: [
                  _buildProductDropdown(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildModernField(
                          controller: _quantityController,
                          hint: 'Qty',
                          icon: LucideIcons.hash,
                          keyboardType: TextInputType.number,
                          onChanged: (v) => _calculate(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _addToCart,
                          icon: const Icon(LucideIcons.plus, size: 18),
                          label: const Text('Add to Cart'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryStart,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 52),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. Cart List
            if (_cartItems.isNotEmpty) ...[
              _buildSection(
                title: 'Cart (${_cartItems.length})',
                icon: LucideIcons.shoppingCart,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _cartItems.length,
                  separatorBuilder: (_, __) => const Divider(height: 24),
                  itemBuilder: (context, index) {
                    final item = _cartItems[index];
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('${item.quantity} x \$${item.product.sellingPrice}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                        Text('\$${item.totalPrice}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryStart)),
                        IconButton(icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red), onPressed: () => setState(() => _cartItems.removeAt(index))),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 100), // Space for bottom button
            ],
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('\$ ${_totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primaryStart)),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveSale,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryStart,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Complete Sale', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primaryStart),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildModernField({required TextEditingController controller, required String hint, required IconData icon, TextInputType? keyboardType, Function(String)? onChanged}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
        fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : AppColors.background,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildChip(String label, bool isSelected, Function(bool) onSelected, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: onSelected,
        selectedColor: (color ?? AppColors.primaryStart).withValues(alpha: 0.2),
        checkmarkColor: color ?? AppColors.primaryStart,
        labelStyle: TextStyle(color: isSelected ? (color ?? AppColors.primaryStart) : AppColors.textSecondary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: isSelected ? (color ?? AppColors.primaryStart) : Colors.transparent)),
      ),
    );
  }

  Widget _buildProductDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : AppColors.background, 
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Product>(
          value: _selectedProduct,
          hint: const Text('Select Product'),
          isExpanded: true,
          items: _availableProducts.map((p) => DropdownMenuItem(value: p, child: Text('${p.name} (\$${p.sellingPrice})'))).toList(),
          onChanged: (val) => setState(() { _selectedProduct = val; _calculate(); }),
        ),
      ),
    );
  }
}

class CartItem {
  final Product product;
  final int quantity;
  final double totalPrice;
  final double profit;
  CartItem({required this.product, required this.quantity, required this.totalPrice, required this.profit});
}
