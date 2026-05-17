import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../core/supabase/supabase_config.dart';
import '../auth/providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../sales/providers/sales_provider.dart';
import '../inventory/providers/inventory_provider.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/currency_provider.dart';
import '../../core/providers/notification_provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/pdf_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final email = user?.email ?? 'wllsalesrecord49';
    final username = user?.userMetadata?['username'] ?? email.split('@')[0];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context, ref, username)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 28),
                  _buildSectionLabel('Preferences'),
                  const SizedBox(height: 12),
                  _buildGroup([
                    _buildTile(
                      context,
                      icon: LucideIcons.languages,
                      iconColor: AppColors.primaryStart,
                      title: 'Language',
                      subtitle: ref.watch(languageProvider).languageCode == 'en' ? 'English' : 'Soomaali',
                      onTap: () => _showLanguageDialog(context, ref),
                    ),
                    _buildTile(
                      context,
                      icon: LucideIcons.globe,
                      iconColor: AppColors.info,
                      title: 'Currency',
                      subtitle: ref.watch(currencyProvider) == 'USD' ? 'USD (\$)' : ref.watch(currencyProvider) == 'SOS' ? 'Somali Shilling (SOS)' : 'Euro (€)',
                      onTap: () => _showCurrencyDialog(context, ref),
                    ),
                    _buildSwitchTile(
                      icon: LucideIcons.moon,
                      iconColor: const Color(0xFF818CF8),
                      title: 'Dark Mode',
                      value: ref.watch(themeProvider) == ThemeMode.dark,
                      onChanged: (_) => ref.read(themeProvider.notifier).toggleTheme(),
                    ),
                    _buildSwitchTile(
                      icon: LucideIcons.bell,
                      iconColor: AppColors.warning,
                      title: 'Notifications',
                      value: ref.watch(notificationsProvider),
                      onChanged: (val) => ref.read(notificationsProvider.notifier).setNotifications(val),
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: 28),
                  _buildSectionLabel('Data Management'),
                  const SizedBox(height: 12),
                  _buildGroup([
                    _buildTile(
                      context,
                      icon: LucideIcons.download,
                      iconColor: AppColors.success,
                      title: 'Export Data (PDF)',
                      onTap: () async {
                        final sales = ref.read(salesStreamProvider).value ?? [];
                        if (sales.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('No sales data available to export.')),
                          );
                          return;
                        }
                        await PdfService.generateSalesReport(sales);
                      },
                    ),
                    _buildTile(
                      context,
                      icon: LucideIcons.trash2,
                      iconColor: AppColors.error,
                      title: 'Clear All Data',
                      isDestructive: true,
                      onTap: () => _showClearDataDialog(context, ref),
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: 28),
                  _buildSectionLabel('Account'),
                  const SizedBox(height: 12),
                  _buildGroup([
                    _buildTile(
                      context,
                      icon: LucideIcons.logOut,
                      iconColor: AppColors.error,
                      title: AppLocalizations.of(context).translate('logout'),
                      isDestructive: true,
                      onTap: () async {
                        await ref.read(authProvider.notifier).signOut();
                        if (context.mounted) {
                          Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                          );
                        }
                      },
                      isLast: true,
                    ),
                  ]),
                  const SizedBox(height: 36),
                  const Center(
                    child: Text(
                      'Sales Record v1.0.0',
                      style: TextStyle(color: AppColors.textPlaceholder, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, String username) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).translate('settings'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => _showEditProfileDialog(context, ref, username),
            child: GlassCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                    child: Center(
                      child: Text(
                        username.isNotEmpty ? username[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(username, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Store Manager', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primaryStart.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(LucideIcons.pencil, size: 16, color: AppColors.primaryStart),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: 0.1),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildGroup(List<Widget> children) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(children: children),
    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.08);
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    bool isDestructive = false,
    bool isLast = false,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isDestructive ? AppColors.error : iconColor).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: isDestructive ? AppColors.error : iconColor),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 15, 
              fontWeight: FontWeight.w600, 
              color: isDestructive ? AppColors.error : Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          subtitle: subtitle != null
              ? Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))
              : null,
          trailing: isDestructive
              ? null
              : const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textPlaceholder),
          onTap: onTap,
        ),
        if (!isLast)
          Divider(height: 1, indent: 60, endIndent: 16, color: Colors.grey.withValues(alpha: 0.1)),
      ],
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          trailing: Switch(value: value, onChanged: onChanged, activeTrackColor: AppColors.primaryStart),
          onTap: () => onChanged(!value),
        ),
        if (!isLast)
          Divider(height: 1, indent: 60, endIndent: 16, color: Colors.grey.withValues(alpha: 0.1)),
      ],
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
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
                child: const Icon(LucideIcons.languages, color: AppColors.primaryStart, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                'Select Language',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text('English', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
                trailing: ref.watch(languageProvider).languageCode == 'en'
                    ? const Icon(Icons.check_circle, color: AppColors.primaryStart)
                    : null,
                onTap: () {
                  ref.read(languageProvider.notifier).setLanguage('en');
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text('Soomaali (Somali)', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
                trailing: ref.watch(languageProvider).languageCode == 'so'
                    ? const Icon(Icons.check_circle, color: AppColors.primaryStart)
                    : null,
                onTap: () {
                  ref.read(languageProvider.notifier).setLanguage('so');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCurrencyDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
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
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.globe, color: AppColors.info, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                'Select Currency',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text('USD (\$)', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
                trailing: ref.watch(currencyProvider) == 'USD' ? const Icon(Icons.check_circle, color: AppColors.primaryStart) : null,
                onTap: () { ref.read(currencyProvider.notifier).setCurrency('USD'); Navigator.pop(context); },
              ),
              const SizedBox(height: 8),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text('Somali Shilling (SOS)', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
                trailing: ref.watch(currencyProvider) == 'SOS' ? const Icon(Icons.check_circle, color: AppColors.primaryStart) : null,
                onTap: () { ref.read(currencyProvider.notifier).setCurrency('SOS'); Navigator.pop(context); },
              ),
              const SizedBox(height: 8),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text('Euro (€)', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
                trailing: ref.watch(currencyProvider) == 'EUR' ? const Icon(Icons.check_circle, color: AppColors.primaryStart) : null,
                onTap: () { ref.read(currencyProvider.notifier).setCurrency('EUR'); Navigator.pop(context); },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showClearDataDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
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
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.alertTriangle, color: AppColors.error, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                'Clear All Data?',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          content: Text(
            'This will permanently delete all your sales, products, and expenses. This action cannot be undone.',
            style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary, fontSize: 14),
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
                  final user = ref.read(authProvider).user;
                  if (user == null) return;
                  final client = SupabaseConfig.client;
                  await Future.wait([
                    client.from('sales').delete().eq('user_id', user.id),
                    client.from('products').delete().eq('user_id', user.id),
                    client.from('expenses').delete().eq('user_id', user.id),
                  ]);
                  ref.invalidate(salesStreamProvider);
                  ref.invalidate(productsStreamProvider);
                  ref.invalidate(expensesStreamProvider);
                  ref.invalidate(dashboardStatsProvider);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All data has been cleared.')));
                  }
                } catch (e) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Clear All', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
          ],
        );
      },
    );
  }

  void _showEditProfileDialog(BuildContext context, WidgetRef ref, String currentUsername) {
    final controller = TextEditingController(text: currentUsername);
    showDialog(
      context: context,
      builder: (context) {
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
                child: const Icon(LucideIcons.user, color: AppColors.primaryStart, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                'Edit Profile',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Business / Manager Name',
                style: TextStyle(color: isDark ? Colors.white60 : AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Enter name...',
                  hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontSize: 14),
                  prefixIcon: Icon(LucideIcons.edit3, size: 20, color: isDark ? Colors.white.withValues(alpha: 0.5) : AppColors.textSecondary),
                  filled: true,
                  fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade200)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200)),
                  focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: AppColors.primaryStart, width: 1.5)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ],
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
                final name = controller.text.trim();
                if (name.isEmpty) return;
                try {
                  await ref.read(authProvider.notifier).updateUsername(name);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated successfully.')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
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
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
          ],
        );
      },
    );
  }
}
