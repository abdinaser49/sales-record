import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/models.dart';
import '../../core/services/product_service.dart';
import 'providers/inventory_provider.dart';
import '../sales/providers/sales_provider.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../auth/providers/auth_provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/custom_widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';


class AddInventoryScreen extends ConsumerStatefulWidget {
  final Product? productToEdit;
  const AddInventoryScreen({super.key, this.productToEdit});

  @override
  ConsumerState<AddInventoryScreen> createState() => _AddInventoryScreenState();
}

class _AddInventoryScreenState extends ConsumerState<AddInventoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _productNameController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _stockController;
  late TextEditingController _barcodeController;

  String? _selectedCategory;
  bool _isLoading = false;
  bool _isUploadingImage = false;
  Uint8List? _imageBytes;
  String? _imageName;
  String? _currentImageUrl;

  final List<String> _categoryKeys = [
    'cat_baby',
    'cat_accessories',
    'cat_automotive',
    'cat_cosmetics',
    'cat_stationery',
    'cat_industrial',
    'cat_office',
    'cat_pets',
    'cat_digital',
    'cat_furniture',
    'cat_gardening',
    'cat_toys',
    'cat_books',
    'cat_health',
    'cat_gaming',
    'cat_food',
    'cat_jewelry',
    'cat_pharma',
    'cat_clothing',
    'cat_electronics',
    'cat_art',
    'cat_hardware',
    'cat_sports',
    'cat_kitchen',
    'cat_audio',
    'cat_building',
    'cat_tools',
    'cat_appliances',
    'cat_musical',
    'cat_beauty',
    'cat_groceries',
    'cat_services',
    'cat_software',
    'cat_other',
  ];




  @override
  void initState() {
    super.initState();
    final p = widget.productToEdit;
    _productNameController = TextEditingController(text: p?.name ?? '');
    _purchasePriceController = TextEditingController(text: p?.purchasePrice.toString() ?? '');
    _sellingPriceController = TextEditingController(text: p?.sellingPrice.toString() ?? '');
    _stockController = TextEditingController(text: p?.stockQuantity.toString() ?? '');
    _barcodeController = TextEditingController(text: p?.barcode ?? '');
    _selectedCategory = p?.category;
    _currentImageUrl = p?.imageUrl;
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = pickedFile.name;
      });
    }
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
      setState(() {
        _barcodeController.text = res;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(LucideIcons.alertCircle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedCategory == null) {
      _showErrorSnackBar(AppLocalizations.of(context).translate('category'));
      return;
    }
    
    final purchasePrice = double.tryParse(_purchasePriceController.text);
    final sellingPrice = double.tryParse(_sellingPriceController.text);
    final stock = int.tryParse(_stockController.text);

    if (purchasePrice == null || sellingPrice == null) {
      _showErrorSnackBar('Please enter valid prices');
      return;
    }

    if (stock == null) {
      _showErrorSnackBar('Please enter a valid stock quantity');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(authProvider);
      final userId = authState.user?.id ?? Supabase.instance.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('User authentication failed. Please sign in again. (Auth ID is null)');
      }

      String? imageUrl = _currentImageUrl;
      if (_imageBytes != null && _imageName != null) {
        setState(() => _isUploadingImage = true);
        imageUrl = await ProductService().uploadProductImage(_imageBytes!, _imageName!);
        setState(() => _isUploadingImage = false);
      }

      final productData = {
        'name': _productNameController.text.trim(),
        'category': _selectedCategory!,
        'purchase_price': purchasePrice,
        'selling_price': sellingPrice,
        'stock_quantity': stock,
        'user_id': userId,
        'barcode': _barcodeController.text.trim(),
        if (imageUrl != null) 'image_url': imageUrl,
      };

      if (widget.productToEdit != null) {
        await ProductService().updateProduct(widget.productToEdit!.id, productData);
      } else {
        await ProductService().addProduct(Product.fromMap({
          ...productData,
          'id': 'temp',
          'created_at': DateTime.now().toIso8601String(),
        }));
      }

      // Force refresh all relevant data providers immediately
      ref.invalidate(productsStreamProvider);
      ref.invalidate(salesStreamProvider); 
      ref.invalidate(dashboardStatsProvider); 

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(LucideIcons.checkCircle2, color: Colors.white),
                const SizedBox(width: 12),
                Text(widget.productToEdit != null 
                  ? AppLocalizations.of(context).translate('update') 
                  : 'Product saved successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(e.toString());
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productToEdit != null;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 8.0, bottom: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade200),
            ),
            child: IconButton(
              icon: Icon(LucideIcons.arrowLeft, color: Theme.of(context).textTheme.bodyLarge?.color, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          isEditing 
            ? AppLocalizations.of(context).translate('edit_product') 
            : 'Add Product',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 8.0, bottom: 8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade200),
              ),
              child: IconButton(
                icon: const Icon(LucideIcons.scanLine, color: AppColors.primaryStart, size: 20),
                onPressed: _scanBarcode,
              ),
            ),
          ),
        ],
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
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryEnd.withValues(alpha: 0.05),
              ),
            ),
          ).animate().fadeIn(duration: 1000.ms).scale(),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageUpload(),
                    const SizedBox(height: 24),
                    
                    _buildSection(
                      title: 'Basic Information',
                      icon: LucideIcons.info,
                      child: Column(
                        children: [
                          _buildTextField(
                            controller: _productNameController,
                            labelText: 'Product Name',
                            hintText: 'Enter product name',
                            icon: LucideIcons.tag,
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildDropdown(
                            value: _selectedCategory,
                            labelText: 'Category',
                            hint: 'Select category',
                            icon: LucideIcons.layoutGrid,
                            items: _categoryKeys,
                            itemLabelBuilder: (key) => AppLocalizations.of(context).translate(key),
                            onChanged: (val) => setState(() => _selectedCategory = val),
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _barcodeController,
                            labelText: 'Barcode',
                            hintText: 'Scan or enter barcode',
                            icon: LucideIcons.scanLine,
                            suffixIcon: IconButton(
                              icon: const Icon(LucideIcons.scanLine, color: AppColors.primaryStart),
                              onPressed: _scanBarcode,
                            ),
                          ),
                        ],
                      ),
                    ),

                    _buildSection(
                      title: 'Pricing',
                      icon: LucideIcons.dollarSign,
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _purchasePriceController,
                              labelText: 'Cost Price',
                              hintText: 'Enter cost price',
                              icon: LucideIcons.circleDollarSign,
                              prefixText: '\$ ',
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              controller: _sellingPriceController,
                              labelText: 'Selling Price',
                              hintText: 'Enter selling price',
                              icon: LucideIcons.circleDollarSign,
                              prefixText: '\$ ',
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                    ),

                    _buildSection(
                      title: 'Inventory',
                      icon: LucideIcons.package,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _stockController,
                              labelText: 'Quantity',
                              hintText: 'Enter quantity',
                              icon: LucideIcons.packageOpen,
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    GlowButton(
                      text: isEditing 
                        ? AppLocalizations.of(context).translate('update') 
                        : 'Save Product',
                      onPressed: _saveProduct,
                      loading: _isLoading,
                      icon: LucideIcons.save,
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.transparent),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryStart.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primaryStart, size: 18),
              ),
              const SizedBox(width: 12),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color)),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildImageUpload() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 220,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primaryStart.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryStart.withValues(alpha: 0.15), width: 1.5),
        ),
        child: _imageBytes != null 
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(_imageBytes!, fit: BoxFit.cover),
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(LucideIcons.xCircle, color: Colors.white, shadows: [Shadow(color: Colors.black45, blurRadius: 10)]),
                    onPressed: () => setState(() { 
                      _imageBytes = null; 
                      _imageName = null;
                    }),
                  ),
                ),
              ],
            )
          : (_currentImageUrl != null && _currentImageUrl!.isNotEmpty
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      _currentImageUrl!, 
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Icon(LucideIcons.imageOff, color: AppColors.textSecondary, size: 32),
                      ),
                    ),
                    if (_isUploadingImage)
                      Container(
                        color: Colors.black26,
                        child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                      ),
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(LucideIcons.xCircle, color: Colors.white, shadows: [Shadow(color: Colors.black45, blurRadius: 10)]),
                        onPressed: () => setState(() { _currentImageUrl = null; }),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryStart.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.packageOpen, color: AppColors.primaryStart, size: 32),
                    ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: 16),
                    Text(
                      'No product image',
                      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add an image to showcase\nyour product',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primaryStart.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(12),
                        color: Theme.of(context).colorScheme.surface,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.upload, color: AppColors.primaryStart, size: 16),
                          SizedBox(width: 8),
                          Text('Upload Image', style: TextStyle(color: AppColors.primaryStart, fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                )),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required IconData icon,
    String? prefixText,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: '$labelText ${validator != null ? '*' : ''}',
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        floatingLabelStyle: const TextStyle(color: AppColors.primaryStart, fontSize: 14, fontWeight: FontWeight.bold),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontSize: 14),
        prefixText: prefixText,
        prefixStyle: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold, fontSize: 14),
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryStart, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String labelText,
    required String hint,
    required IconData icon,
    required List<String> items,
    String Function(String)? itemLabelBuilder,
    required Function(String?) onChanged,
  }) {
    final displayValue = value != null && itemLabelBuilder != null ? itemLabelBuilder(value) : (value ?? hint);

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (sheetContext) {
            String searchQuery = '';
            return StatefulBuilder(
              builder: (BuildContext context, StateSetter setModalState) {
                final filteredItems = items.where((item) {
                  final label = itemLabelBuilder != null ? itemLabelBuilder(item) : item;
                  return label.toLowerCase().contains(searchQuery.toLowerCase());
                }).toList();

                return DraggableScrollableSheet(
                  initialChildSize: 0.75,
                  minChildSize: 0.5,
                  maxChildSize: 0.95,
                  builder: (_, scrollController) {
                    return Container(
                      padding: const EdgeInsets.only(top: 16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context).translate('category'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextField(
                              autofocus: true,
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(context).translate('search'),
                                prefixIcon: const Icon(LucideIcons.search),
                                filled: true,
                                fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: (val) {
                                setModalState(() {
                                  searchQuery = val;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: ListView.builder(
                              controller: scrollController,
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                final label = itemLabelBuilder != null ? itemLabelBuilder(item) : item;
                                final isSelected = item == value;

                                return ListTile(
                                  title: Text(
                                    label,
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      color: isSelected ? AppColors.primaryStart : null,
                                    ),
                                  ),
                                  trailing: isSelected ? const Icon(LucideIcons.check, color: AppColors.primaryStart) : null,
                                  onTap: () {
                                    onChanged(item);
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: '$labelText *',
          labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          floatingLabelStyle: const TextStyle(color: AppColors.primaryStart, fontSize: 14, fontWeight: FontWeight.bold),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primaryStart, width: 1.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                displayValue,
                style: TextStyle(
                  color: value != null ? Theme.of(context).textTheme.bodyLarge?.color : AppColors.textPlaceholder,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(LucideIcons.chevronDown, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

}
