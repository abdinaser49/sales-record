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
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import '../../core/widgets/custom_widgets.dart';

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
  final _productSearchController = TextEditingController();
  
  final _evcController = TextEditingController();
  final _edahabController = TextEditingController();
  final _jeepController = TextEditingController();
  final _cashController = TextEditingController();
  final _bankController = TextEditingController();
  final _priceController = TextEditingController();
  
  Product? _selectedProduct;
  double _currentSelectionTotal = 0.0;
  double _currentSelectionProfit = 0.0;
  bool _isLoading = false;
  List<Product> _availableProducts = [];
  
  String _selectedPaymentMethod = 'Cash';
  String _selectedPaymentStatus = 'Paid';
  
  final List<String> _paymentStatuses = ['Paid', 'Debt', 'Partial'];

  // Split-payment field controllers — one per payment method.

  final List<CartItem> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _customerController.dispose();
    _phoneController.dispose();
    _paidAmountController.dispose();
    _productSearchController.dispose();
    _evcController.dispose();
    _edahabController.dispose();
    _jeepController.dispose();
    _cashController.dispose();
    _bankController.dispose();
    _priceController.dispose();
    super.dispose();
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
    final price = double.tryParse(_priceController.text) ?? _selectedProduct!.sellingPrice;
    setState(() {
      _currentSelectionTotal = price * qty;
      _currentSelectionProfit = (price - _selectedProduct!.purchasePrice) * qty;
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

    final enteredPrice = double.tryParse(_priceController.text) ?? _selectedProduct!.sellingPrice;
    setState(() {
      _cartItems.add(CartItem(
        product: _selectedProduct!,
        quantity: qty,
        sellingPrice: enteredPrice,
        totalPrice: _currentSelectionTotal,
        profit: _currentSelectionProfit,
      ));
      _selectedProduct = null;
      _quantityController.text = '1';
      _priceController.clear();
      _productSearchController.clear();
      _currentSelectionTotal = 0.0;
      _currentSelectionProfit = 0.0;
    });
  }

  void _scanBarcode() async {
    String? res = await SimpleBarcodeScanner.scanBarcode(
      context,
      barcodeAppBar: const BarcodeAppBar(
        appBarTitle: 'Scan Barcode',
        centerTitle: false,
        enableBackButton: true,
        backButtonIcon: Icon(Icons.arrow_back),
      ),
      isShowFlashIcon: true,
      delayMillis: 500,
      cameraFace: CameraFace.back,
    );

    if (res != null && res != '-1') {
      // Search for product by barcode (exact match)
      final matchedProduct = _availableProducts.where((p) => 
        (p.barcode != null && p.barcode == res)
      ).firstOrNull;

      if (matchedProduct != null) {
        if (!mounted) return;
        _showScannedProductPreview(matchedProduct);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product not found for barcode: $res'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _showScannedProductPreview(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A20) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              
              // Product Image
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primaryStart.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primaryStart.withValues(alpha: 0.2)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(product.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(LucideIcons.package, size: 40, color: AppColors.primaryStart))
                    : const Icon(LucideIcons.package, size: 40, color: AppColors.primaryStart),
                ),
              ),
              const SizedBox(height: 20),
              
              Text(
                product.name,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -0.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryStart.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  product.category,
                  style: const TextStyle(color: AppColors.primaryStart, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 24),
                           Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                   _buildPreviewStat('Price', '\$${product.sellingPrice}', LucideIcons.dollarSign, AppColors.primaryStart),
                   _buildPreviewStat('Stock', '${product.stockQuantity}', LucideIcons.layers, Colors.orange),
                ],
              ),
              const SizedBox(height: 32),
              
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textSecondary)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _selectedProduct = product;
                          _productSearchController.text = product.name;
                          _priceController.text = product.sellingPrice.toString();
                          _calculate();
                          _addToCart();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryStart,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text('Add to Cart', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreviewStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      ],
    );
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
      double splitTotal = 0;
      String finalPaymentMethod = _selectedPaymentMethod;
      
      if (_selectedPaymentMethod == 'Split') {
        double evc = double.tryParse(_evcController.text) ?? 0;
        double edahab = double.tryParse(_edahabController.text) ?? 0;
        double jeep = double.tryParse(_jeepController.text) ?? 0;
        double cash = double.tryParse(_cashController.text) ?? 0;
        double bank = double.tryParse(_bankController.text) ?? 0;
        
        splitTotal = evc + edahab + jeep + cash + bank;
        
        List<String> parts = [];
        if (evc > 0) parts.add('EVC Plus: \$${evc.toStringAsFixed(2)}');
        if (edahab > 0) parts.add('eDahab: \$${edahab.toStringAsFixed(2)}');
        if (jeep > 0) parts.add('Jeep: \$${jeep.toStringAsFixed(2)}');
        if (cash > 0) parts.add('Cash: \$${cash.toStringAsFixed(2)}');
        if (bank > 0) parts.add('Bank: \$${bank.toStringAsFixed(2)}');
        
        if (parts.isEmpty) throw Exception('Please enter split amounts');
        finalPaymentMethod = 'Split (${parts.join(', ')})';
      }

      final remainingPaidAmount = _selectedPaymentStatus == 'Partial'
          ? (double.tryParse(_paidAmountController.text) ?? 0)
          : (_selectedPaymentMethod == 'Split' ? splitTotal : 0.0);
          
      double paidLeft = remainingPaidAmount;

      final sales = _cartItems.map((item) {
        double itemPaid = 0;
        if (_selectedPaymentMethod == 'Split') {
          if (paidLeft >= item.totalPrice) {
            itemPaid = item.totalPrice;
            paidLeft -= item.totalPrice;
          } else {
            itemPaid = paidLeft;
            paidLeft = 0;
          }
        } else if (_selectedPaymentStatus == 'Paid') {
          itemPaid = item.totalPrice;
        } else if (_selectedPaymentStatus == 'Partial') {
          if (paidLeft >= item.totalPrice) {
            itemPaid = item.totalPrice;
            paidLeft -= item.totalPrice;
          } else {
            itemPaid = paidLeft;
            paidLeft = 0;
          }
        } else {
          itemPaid = 0;
        }
        
        String finalPaymentStatus = _selectedPaymentStatus;
        if (_selectedPaymentMethod == 'Split') {
           if (itemPaid >= item.totalPrice - 0.01) {
             finalPaymentStatus = 'Paid';
           } else if (itemPaid <= 0.01) {
             finalPaymentStatus = 'Debt';
           } else {
             finalPaymentStatus = 'Partial';
           }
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
          paymentMethod: finalPaymentMethod,
          paymentStatus: finalPaymentStatus,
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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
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
            const SizedBox(height: 24),

            // 2. Payment Section
            _buildSection(
              title: 'Payment Method',
              icon: LucideIcons.creditCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPaymentMethodGrid(),
                  
                  if (_selectedPaymentMethod == 'Split') ...[
                    const SizedBox(height: 20),
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      borderRadius: BorderRadius.circular(20),
                      color: AppColors.primaryStart.withValues(alpha: 0.05),
                      border: Border.all(color: AppColors.primaryStart.withValues(alpha: 0.1)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(LucideIcons.splitSquareHorizontal, size: 16, color: AppColors.primaryStart),
                              SizedBox(width: 8),
                              Text('Split Payment Amounts', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryStart, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernField(controller: _evcController, hint: 'EVC Plus', icon: LucideIcons.smartphone, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                              const SizedBox(width: 10),
                              Expanded(child: _buildModernField(controller: _edahabController, hint: 'eDahab', icon: LucideIcons.zap, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: _buildModernField(controller: _jeepController, hint: 'Jeeb', icon: LucideIcons.wallet, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                              const SizedBox(width: 10),
                              Expanded(child: _buildModernField(controller: _cashController, hint: 'Cash', icon: LucideIcons.banknote, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: _buildModernField(controller: _bankController, hint: 'Bank', icon: LucideIcons.landmark, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                              const Spacer(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_selectedPaymentMethod != 'Split') ...[
                    const SizedBox(height: 20),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: _paymentStatuses.map((s) => _buildChip(
                          s,
                          _selectedPaymentStatus == s,
                          (v) => setState(() => _selectedPaymentStatus = s),
                          color: s == 'Debt' ? Colors.red : (s == 'Partial' ? Colors.orange : AppColors.success),
                        )).toList(),
                      ),
                    ),
                    if (_selectedPaymentStatus == 'Partial') ...[
                      const SizedBox(height: 16),
                      _buildModernField(
                        controller: _paidAmountController,
                        hint: 'Paid Amount',
                        icon: LucideIcons.dollarSign,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (v) => setState(() {}),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3. Product Selector
            _buildSection(
              title: 'Add Items',
              icon: LucideIcons.plusCircle,
              child: Column(
                children: [
                  _buildProductDropdown(),
                  const SizedBox(height: 16),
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
                        child: _buildModernField(
                          controller: _priceController,
                          hint: 'Price',
                          icon: LucideIcons.dollarSign,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => _calculate(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GlowButton(
                    text: 'Add to Cart',
                    icon: LucideIcons.plus,
                    onPressed: _addToCart,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Cart List
            if (_cartItems.isNotEmpty) ...[
              _buildSection(
                title: 'Cart List',
                icon: LucideIcons.shoppingCart,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _cartItems.length,
                  separatorBuilder: (_, __) => Divider(height: 32, color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    final item = _cartItems[index];
                    return Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryStart.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(LucideIcons.package, size: 20, color: AppColors.primaryStart),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                              Text('${item.quantity} x \$${item.sellingPrice.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('\$${item.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryStart, fontSize: 16)),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(LucideIcons.pencil, size: 16, color: AppColors.textSecondary),
                                  onPressed: () => _editCartItemPrice(index),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.redAccent),
                                  onPressed: () => setState(() => _cartItems.removeAt(index)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      ),
      GlassCard(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textSecondary)),
                  Text('\$ ${_totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 28, color: AppColors.primaryStart, letterSpacing: -1)),
                ],
              ),
              const SizedBox(height: 20),
              GlowButton(
                text: 'Checkout & Save',
                icon: LucideIcons.checkCircle2,
                loading: _isLoading,
                onPressed: _saveSale,
              ),
            ],
          ),
        ),
      ),
      ],
      ),
    );
  }

  void _editCartItemPrice(int index) {
    final item = _cartItems[index];
    final editController = TextEditingController(text: item.sellingPrice.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(LucideIcons.pencil, color: AppColors.primaryStart, size: 20),
              SizedBox(width: 8),
              Text('Edit Price', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.product.name, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 4),
              Text('Original price: \$${item.product.sellingPrice.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 16),
              TextField(
                controller: editController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'New Selling Price',
                  prefixText: '\$ ',
                  prefixIcon: const Icon(LucideIcons.dollarSign, size: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primaryStart, width: 2),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryStart,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                final newPrice = double.tryParse(editController.text);
                if (newPrice == null || newPrice <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid price')),
                  );
                  return;
                }
                setState(() {
                  _cartItems[index].sellingPrice = newPrice;
                  _cartItems[index].totalPrice = newPrice * item.quantity;
                  _cartItems[index].profit = (newPrice - item.product.purchasePrice) * item.quantity;
                });
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryStart.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: AppColors.primaryStart),
              ),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, fontSize: 16, letterSpacing: -0.3)),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, curve: Curves.easeOut);
  }

  Widget _buildModernField({required TextEditingController controller, required String hint, required IconData icon, TextInputType? keyboardType, Function(String)? onChanged}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, size: 20, color: AppColors.primaryStart.withValues(alpha: 0.5)),
        fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade50.withValues(alpha: 0.5),
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.transparent)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryStart, width: 2),
        ),
      ),
    );
  }

  // ── Branded payment method grid ─────────────────────────────────────────────
  Widget _buildPaymentMethodGrid() {
    final methods = [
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
      const _PaymentMeta(
        id: 'Split',
        label: 'Split',
        subtitle: 'Multiple Methods',
        bgColor: Color(0xFF6366F1),
        textColor: Colors.white,
        icon: LucideIcons.splitSquareHorizontal,
        badge: 'SP',
        badgeColor: Color(0xFF4338CA),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: methods.map((m) => _buildPaymentCard(m)).toList(),
    );
  }

  Widget _buildPaymentCard(_PaymentMeta m) {
    final isSelected = _selectedPaymentMethod == m.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = m.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutQuart,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected 
              ? m.bgColor 
              : (isDark ? m.bgColor.withValues(alpha: 0.08) : m.bgColor.withValues(alpha: 0.04)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? m.bgColor : (isDark ? m.bgColor.withValues(alpha: 0.2) : m.bgColor.withValues(alpha: 0.1)),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: m.bgColor.withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 8))]
              : [if (!isDark) BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  padding: m.imageAsset != null ? EdgeInsets.zero : const EdgeInsets.all(10),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white.withValues(alpha: 0.2) : m.bgColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: m.imageAsset != null
                      ? Image.asset(m.imageAsset!, fit: BoxFit.cover)
                      : Icon(m.icon, size: 22, color: isSelected ? Colors.white : m.bgColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isSelected ? Colors.white : (isDark ? Colors.white : const Color(0xFF1E293B)),
                          letterSpacing: -0.4,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        m.subtitle,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white.withValues(alpha: 0.8) : (isDark ? Colors.white.withValues(alpha: 0.5) : const Color(0xFF64748B)),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(LucideIcons.checkCircle2, color: m.bgColor, size: 16),
                ),
              ).animate().scale(duration: 200.ms, curve: Curves.easeOutBack),
          ],
        ),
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
        labelStyle: TextStyle(
          color: isSelected ? (color ?? AppColors.primaryStart) : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withValues(alpha: 0.05)
            : AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? (color ?? AppColors.primaryStart) : Colors.transparent,
          ),
        ),
      ),
    );
  }

  Widget _buildProductDropdown() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          children: [
            Expanded(
              child: DropdownMenu<Product>(
                controller: _productSearchController,
                width: constraints.maxWidth - 56, // Account for the button width
                hintText: 'Search or Select Product',
                enableFilter: true,
                enableSearch: true,
                requestFocusOnTap: true,
                leadingIcon: const Icon(LucideIcons.search, size: 18),
                inputDecorationTheme: InputDecorationTheme(
                  fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : AppColors.background,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                dropdownMenuEntries: _availableProducts.map((p) => DropdownMenuEntry<Product>(
                  value: p,
                  label: '${p.name} (\$${p.sellingPrice})',
                )).toList(),
                onSelected: (val) {
                  if (val != null) {
                    setState(() { 
                      _selectedProduct = val; 
                      _priceController.text = val.sellingPrice.toString();
                      _calculate(); 
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.primaryStart.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(LucideIcons.scanLine, color: AppColors.primaryStart),
                onPressed: _scanBarcode,
              ),
            ),
          ],
        );
      }
    );
  }
}

class CartItem {
  final Product product;
  final int quantity;
  double sellingPrice;
  double totalPrice;
  double profit;
  CartItem({
    required this.product,
    required this.quantity,
    required this.sellingPrice,
    required this.totalPrice,
    required this.profit,
  });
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
