import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/supabase/supabase_config.dart';
import '../auth/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _businessNameController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _notesController;
  String _selectedBusinessType = 'Retail';
  String? _avatarUrl;
  Uint8List? _selectedImageBytes; // Local preview bytes (cross-platform, no dart:io File)

  final List<String> _businessTypes = ['Retail', 'Wholesale', 'Services', 'E-commerce', 'Other'];
  bool _isLoading = false;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    final meta = user?.userMetadata ?? {};

    final firstName = meta['first_name'] ?? '';
    final lastName = meta['last_name'] ?? '';
    final businessName = meta['business_name'] ?? '';
    final rawPhone = meta['phone'] ?? '';
    final phone = rawPhone.toString().replaceAll('+252 ', '');
    final location = meta['location'] ?? '';
    final initialBusinessType = meta['business_type'] ?? 'Retail';
    final notes = meta['notes'] ?? '';
    _avatarUrl = meta['avatar_url'];

    _firstNameController = TextEditingController(text: firstName);
    _lastNameController = TextEditingController(text: lastName);
    _businessNameController = TextEditingController(text: businessName);
    _phoneController = TextEditingController(text: phone);
    _locationController = TextEditingController(text: location);
    _notesController = TextEditingController(text: notes);
    _selectedBusinessType = initialBusinessType;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _businessNameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85);

    if (pickedFile == null) return;

    // Read bytes immediately — works on Windows, Android, iOS without
    // going through dart:io File (which crashes on Windows with _Namespace).
    final bytes = await pickedFile.readAsBytes();

    setState(() {
      _selectedImageBytes = bytes;
      _isUploadingImage = true;
    });

    try {
      final user = ref.read(authProvider).user;
      if (user == null) throw Exception('No user logged in');

      final fileExtension =
          pickedFile.name.split('.').last.toLowerCase();
      final fileName =
          '${user.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExtension';

      // Upload raw bytes — no dart:io File involved.
      await SupabaseConfig.client.storage.from('product-images').uploadBinary(
        'avatars/$fileName',
        bytes,
        fileOptions:
            FileOptions(contentType: 'image/$fileExtension', upsert: true),
      );

      final imageUrl = SupabaseConfig.client.storage
          .from('product-images')
          .getPublicUrl('avatars/$fileName');

      setState(() {
        _avatarUrl = imageUrl;
        _isUploadingImage = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture uploaded successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploadingImage = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not upload image: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleSave() async {
    final fName = _firstNameController.text.trim();
    final lName = _lastNameController.text.trim();
    final bName = _businessNameController.text.trim();
    final phoneNum = _phoneController.text.trim();
    final loc = _locationController.text.trim();
    final notesText = _notesController.text.trim();

    if (fName.isEmpty || lName.isEmpty || bName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('First Name, Last Name, and Business Name are required.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Update custom profile method with avatar_url included
      await SupabaseConfig.client.auth.updateUser(
        UserAttributes(
          data: {
            'username': bName,
            'first_name': fName,
            'last_name': lName,
            'business_name': bName,
            'phone': phoneNum.isNotEmpty ? '+252 $phoneNum' : '',
            'location': loc,
            'business_type': _selectedBusinessType,
            'notes': notesText,
            if (_avatarUrl != null) 'avatar_url': _avatarUrl,
          },
        ),
      );
      
      // Update local state by signing out and refreshing if needed, but updateUser updates the local session usually.
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: Theme.of(context).textTheme.bodyLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar Section
              Center(
                child: GestureDetector(
                  onTap: _isUploadingImage ? null : _pickImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: _avatarUrl == null && _selectedImageBytes == null
                              ? AppColors.primaryGradient
                              : null,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryStart.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          image: _selectedImageBytes != null
                              ? DecorationImage(
                                  image: MemoryImage(_selectedImageBytes!),
                                  fit: BoxFit.cover)
                              : (_avatarUrl != null
                                  ? DecorationImage(
                                      image: NetworkImage(_avatarUrl!),
                                      fit: BoxFit.cover)
                                  : null),
                        ),
                        child: _avatarUrl == null && _selectedImageBytes == null
                            ? Center(
                                child: Text(
                                  _businessNameController.text.isNotEmpty 
                                    ? _businessNameController.text[0].toUpperCase() 
                                    : 'U',
                                  style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                                ),
                              )
                            : null,
                      ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                      
                      // Loading indicator or camera icon
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryStart,
                          shape: BoxShape.circle,
                          border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 3),
                        ),
                        child: _isUploadingImage 
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(LucideIcons.camera, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Form Fields
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      label: 'First Name',
                      controller: _firstNameController,
                      hint: 'First name',
                      icon: LucideIcons.user,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildField(
                      label: 'Last Name',
                      controller: _lastNameController,
                      hint: 'Last name',
                      icon: LucideIcons.user,
                      isDark: isDark,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
              const SizedBox(height: 20),

              _buildField(
                label: 'Business Name',
                controller: _businessNameController,
                hint: 'Enter business name',
                icon: LucideIcons.briefcase,
                isDark: isDark,
                onChanged: (val) => setState(() {}), // Refresh avatar initials
              ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),
              const SizedBox(height: 20),

              _buildPhoneField(isDark).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
              const SizedBox(height: 20),

              _buildField(
                label: 'Location / Address',
                controller: _locationController,
                hint: 'Enter location',
                icon: LucideIcons.mapPin,
                isDark: isDark,
              ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1),
              const SizedBox(height: 20),

              _buildDropdownField(isDark).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
              const SizedBox(height: 20),

              _buildField(
                label: 'Notes / Info',
                controller: _notesController,
                hint: 'Additional information...',
                icon: LucideIcons.fileText,
                isDark: isDark,
                maxLines: 3,
              ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.1),
              const SizedBox(height: 40),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryStart,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Changes',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                ),
              ).animate().fadeIn(delay: 400.ms).scale(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white70 : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          onChanged: onChanged,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontSize: 14),
            prefixIcon: maxLines == 1 ? Icon(icon, size: 20, color: AppColors.textSecondary) : null,
            filled: true,
            fillColor: isDark ? const Color(0xFF131B2E) : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: maxLines > 1 ? 16 : 14),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phone Number',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white70 : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131B2E) : Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    Image.network('https://flagcdn.com/w20/so.png', width: 20),
                    const SizedBox(width: 8),
                    const Text('+252', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 15),
                  decoration: const InputDecoration(
                    hintText: '61 1234567',
                    hintStyle: TextStyle(color: AppColors.textPlaceholder, fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Business Type',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white70 : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131B2E) : Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedBusinessType,
              isExpanded: true,
              dropdownColor: isDark ? const Color(0xFF161E31) : Colors.white,
              icon: const Icon(LucideIcons.chevronDown, color: AppColors.textSecondary),
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 15, fontWeight: FontWeight.w500),
              items: _businessTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedBusinessType = val);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
