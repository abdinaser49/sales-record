import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/main_navigation.dart';
import '../../core/widgets/country_picker.dart';
import 'providers/auth_provider.dart';
import 'otp_verification_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  String _businessType = 'Retail';
  String _status = 'Active';
  DateTime _dateRegistered = DateTime.now();
  bool _obscurePassword = true;
  CountryCode _selectedCountry = const CountryCode(
    name: 'Somalia',
    flag: '🇸🇴',
    dialCode: '+252',
  );

  final List<String> _businessTypes = ['Retail', 'Wholesale', 'Services', 'E-commerce', 'Other'];
  final List<String> _statuses = ['Active', 'Pending', 'Inactive'];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _businessNameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final businessName = _businessNameController.text.trim();
    final phone = _phoneController.text.trim();
    final location = _locationController.text.trim();
    final notes = _notesController.text.trim();

    if (email.isEmpty || password.isEmpty || firstName.isEmpty || lastName.isEmpty || businessName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields (First Name, Last Name, Business Name, Email, Password)'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final metadata = {
      'username': businessName,
      'first_name': firstName,
      'last_name': lastName,
      'business_name': businessName,
      'phone': '${_selectedCountry.dialCode} $phone',
      'location': location,
      'business_type': _businessType,
      'date_registered': _dateRegistered.toIso8601String(),
      'status': _status,
      'notes': notes,
    };

    await ref.read(authProvider.notifier).signUp(email, password, data: metadata);
    
    final authState = ref.read(authProvider);
    if (authState.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authState.error!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      if (mounted) {
        final session = ref.read(authProvider).user;
        if (session != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created successfully! Welcome.'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
            (route) => false,
          );
        } else {
          // If email confirmation is enabled, redirect to OTP verification screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Verification code sent! Please check your email.'),
              backgroundColor: AppColors.primaryStart,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => OtpVerificationScreen(email: email),
            ),
          );
        }
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateRegistered,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: const Color(0xFF2563EB),
              onPrimary: Colors.white,
              surface: Colors.grey.shade900,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dateRegistered) {
      setState(() {
        _dateRegistered = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF000000) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Row(
          children: [
            // Left Panel (Branding) - Hidden on mobile, visible on desktop/wide screens
            if (isDesktop)
              Expanded(
                flex: 4,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF0F172A),
                        Color(0xFF1E293B),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Grid pattern background
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.03,
                          child: Image.asset(
                            'assets/logo.png', // Fallback pattern
                            repeat: ImageRepeat.repeat,
                          ),
                        ),
                      ),
                      
                      Padding(
                        padding: const EdgeInsets.all(48.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Logo block
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                  ),
                                  child: Image.asset(
                                    'assets/logo.png',
                                    width: 72,
                                    height: 72,
                                  ),
                                ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                                const SizedBox(height: 24),
                                const Text(
                                  'Sales Record',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: 40,
                                  height: 3,
                                  color: const Color(0xFF2563EB),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Manage your sales records easily and efficiently',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),

                            // Bottom glowing chart decoration
                            Expanded(
                              child: Center(
                                child: Container(
                                  width: double.infinity,
                                  constraints: const BoxConstraints(maxHeight: 280),
                                  margin: const EdgeInsets.only(top: 40),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    color: Colors.white.withValues(alpha: 0.02),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                                  ),
                                  child: Stack(
                                    children: [
                                      // Glowing core
                                      Positioned(
                                        bottom: 20,
                                        right: 20,
                                        child: Container(
                                          width: 140,
                                          height: 140,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: const Color(0xFF2563EB).withValues(alpha: 0.15),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                                                blurRadius: 60,
                                                spreadRadius: 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Minimalist chart simulation
                                      Padding(
                                        padding: const EdgeInsets.all(32.0),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: List.generate(5, (index) {
                                            final heights = [100.0, 140.0, 110.0, 180.0, 150.0];
                                            return Container(
                                              width: 32,
                                              height: heights[index],
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: index == 3
                                                      ? [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)]
                                                      : [Colors.white10, Colors.white.withValues(alpha: 0.02)],
                                                ),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            );
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Lock label
                            Row(
                              children: [
                                Icon(LucideIcons.lock, size: 16, color: Colors.white.withValues(alpha: 0.4)),
                                const SizedBox(width: 8),
                                Text(
                                  'Secure end-to-end data encryption',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.4),
                                    fontSize: 12,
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
              ),

            // Right Panel (Form) - Full screen on mobile
            Expanded(
              flex: 6,
              child: Container(
                color: isDark ? const Color(0xFF0A0F1D) : Colors.white,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Back arrow/Header on Mobile
                    SliverAppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      leading: IconButton(
                        icon: Icon(LucideIcons.arrowLeft, color: isDark ? Colors.white : Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                      floating: true,
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 60.0 : 20.0,
                          vertical: 10.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title block matching mockup
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    LucideIcons.userPlus,
                                    color: Color(0xFF2563EB),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Register New Record',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w900,
                                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Add a new customer or business',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isDark ? Colors.white54 : const Color(0xFF64748B),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ).animate().fadeIn().slideY(begin: 0.1),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24.0),
                              child: Divider(color: Colors.black12),
                            ),

                            // Fields grid/form
                            _buildInputGroup(
                              label: 'First Name',
                              controller: _firstNameController,
                              hint: 'Enter first name',
                              icon: LucideIcons.user,
                            ),
                            _buildInputGroup(
                              label: 'Last Name',
                              controller: _lastNameController,
                              hint: 'Enter last name',
                              icon: LucideIcons.user,
                            ),
                            _buildInputGroup(
                              label: 'Business Name',
                              controller: _businessNameController,
                              hint: 'Enter business name',
                              icon: LucideIcons.briefcase,
                            ),

                            // Phone input with Somalia flag mockup
                            _buildPhoneInputGroup(
                              label: 'Phone Number',
                              controller: _phoneController,
                            ),

                            _buildInputGroup(
                              label: 'Email Address',
                              controller: _emailController,
                              hint: 'Enter email address',
                              icon: LucideIcons.mail,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            _buildInputGroup(
                              label: 'Location / Address',
                              controller: _locationController,
                              hint: 'Enter location or address',
                              icon: LucideIcons.mapPin,
                            ),

                            // Business Type selector
                            _buildDropdownGroup(
                              label: 'Business Type',
                              value: _businessType,
                              items: _businessTypes,
                              icon: LucideIcons.tag,
                              onChanged: (val) {
                                if (val != null) setState(() => _businessType = val);
                              },
                            ),

                            // Double grid rows for Date and Status
                            Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: isDesktop
                                  ? Row(
                                      children: [
                                        // Date Registered
                                        Expanded(
                                          child: _buildDatePickerField(
                                            label: 'Date Registered',
                                            value: DateFormat('dd MMM yyyy').format(_dateRegistered),
                                            icon: LucideIcons.calendar,
                                            onTap: () => _selectDate(context),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        // Status
                                        Expanded(
                                          child: _buildStatusField(),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        _buildDatePickerField(
                                          label: 'Date Registered',
                                          value: DateFormat('dd MMM yyyy').format(_dateRegistered),
                                          icon: LucideIcons.calendar,
                                          onTap: () => _selectDate(context),
                                        ),
                                        const SizedBox(height: 20),
                                        _buildStatusField(),
                                      ],
                                    ),
                            ),

                            _buildInputGroup(
                              label: 'Notes / Info',
                              controller: _notesController,
                              hint: 'Additional information...',
                              icon: LucideIcons.fileText,
                              maxLines: 4,
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.0),
                              child: Divider(color: Colors.black12),
                            ),

                            // Password fields for Supabase Auth integration
                            _buildInputGroup(
                              label: 'Choose Password (Required)',
                              controller: _passwordController,
                              hint: 'Minimum 6 characters',
                              icon: LucideIcons.lock,
                              isPassword: true,
                              obscureText: _obscurePassword,
                              onTogglePassword: () {
                                setState(() => _obscurePassword = !_obscurePassword);
                              },
                            ),
                            _buildInputGroup(
                              label: 'Confirm Password (Required)',
                              controller: _confirmPasswordController,
                              hint: 'Re-enter your password',
                              icon: LucideIcons.shieldAlert,
                              isPassword: true,
                              obscureText: _obscurePassword,
                            ),

                            const SizedBox(height: 36),

                            // Action buttons
                            Row(
                              children: [
                                // Cancel Button
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(LucideIcons.x, size: 20, color: Color(0xFF64748B)),
                                    label: const Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(double.infinity, 56),
                                      side: const BorderSide(color: Colors.black12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Save Record Button
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: authState.isLoading ? null : _handleRegister,
                                    icon: authState.isLoading 
                                      ? const SizedBox(
                                          width: 18, 
                                          height: 18, 
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                                        )
                                      : const Icon(LucideIcons.save, size: 20, color: Colors.white),
                                    label: const Text(
                                      'Save Record',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(double.infinity, 56),
                                      backgroundColor: const Color(0xFF2563EB),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

                            const SizedBox(height: 32),

                            // Sign in link
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Already have an account? ",
                                    style: TextStyle(
                                      color: isDark ? Colors.white70 : const Color(0xFF64748B),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Log In',
                                      style: TextStyle(
                                        color: Color(0xFF2563EB),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(delay: 150.ms),

                            const SizedBox(height: 32),

                            // Secure footer
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(LucideIcons.lock, size: 14, color: isDark ? Colors.white38 : const Color(0xFF64748B)),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Your data is safe and secure with us',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: isDark ? Colors.white38 : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Error Banner at the bottom
      floatingActionButton: authState.error != null
          ? Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF87171), // Salmon red
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.alertCircle, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      authState.error!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.white, size: 16),
                    onPressed: () {
                      // Note: Standard state management would clear this in the provider,
                      // but here we just hide it by context.
                    },
                  ),
                ],
              ),
            ).animate().slideY(begin: 1, duration: 500.ms, curve: Curves.easeOutCirc)
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  // Modern input field generator matching mockup design
  Widget _buildInputGroup({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white70 : const Color(0xFF334155),
                ),
              ),
              if (label.contains('Required') || label.contains('First Name') || label.contains('Last Name') || label.contains('Business Name'))
                const Text(' *', style: TextStyle(color: Colors.red, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Circular icon container on the left
              Container(
                width: 48,
                height: 48,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
              ),
              const SizedBox(width: 12),
              // Beautiful text field
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF131B2E) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    maxLines: maxLines,
                    obscureText: obscureText,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: TextStyle(color: isDark ? Colors.white30 : const Color(0xFF94A3B8), fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: InputBorder.none,
                      suffixIcon: isPassword
                          ? IconButton(
                              icon: Icon(
                                obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
                                color: const Color(0xFF94A3B8),
                                size: 18,
                              ),
                              onPressed: onTogglePassword,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Phone number field with full country picker (flag + dial code + search)
  Widget _buildPhoneInputGroup({
    required String label,
    required TextEditingController controller,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white70 : const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Phone icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.phone, color: Color(0xFF2563EB), size: 20),
              ),
              const SizedBox(width: 12),
              // Combined country picker + phone input
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF131B2E) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Country picker button
                      CountryPickerButton(
                        selected: _selectedCountry,
                        onChanged: (c) => setState(() => _selectedCountry = c),
                      ),
                      // Divider
                      Container(
                        width: 1,
                        height: 24,
                        color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                      ),
                      // Phone number input
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Phone number',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white30 : const Color(0xFF94A3B8),
                              fontSize: 14,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Modern Dropdown selection field
  Widget _buildDropdownGroup({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white70 : const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF131B2E) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: value,
                      isExpanded: true,
                      dropdownColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                      items: items.map((e) {
                        return DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        );
                      }).toList(),
                      onChanged: onChanged,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Modern Date picker field
  Widget _buildDatePickerField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white70 : const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF131B2E) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Icon(
                        LucideIcons.calendar,
                        size: 16,
                        color: isDark ? Colors.white30 : const Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Modern Status field with shield icon and colors matching mockup
  Widget _buildStatusField() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color statusColor = const Color(0xFF16A34A); // Default green
    if (_status == 'Pending') statusColor = const Color(0xFFD97706); // Orange
    if (_status == 'Inactive') statusColor = const Color(0xFFDC2626); // Red

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white70 : const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(LucideIcons.shield, color: statusColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF131B2E) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _status,
                    isExpanded: true,
                    dropdownColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                    style: TextStyle(
                      fontSize: 14,
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                    items: _statuses.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _status = val);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
