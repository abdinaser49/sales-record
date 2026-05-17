import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  int _selectedFilter = 0; // 0: All, 1: Active, 2: Inactive

  // Mock data matching the design perfectly
  final List<Map<String, dynamic>> _users = [
    {
      'id': '#USR-001',
      'name': 'Ahmed Mohamed',
      'email': 'ahmed.m@gmail.com',
      'password': 'Ahmed@2024',
      'showPassword': true,
      'role': 'Admin',
      'status': 'Active',
      'color': const Color(0xFF3B82F6),
    },
    {
      'id': '#USR-002',
      'name': 'Faadumo Hassan',
      'email': 'faadumo.h@gmail.com',
      'password': '********',
      'showPassword': false,
      'role': 'Manager',
      'status': 'Active',
      'color': const Color(0xFF8B5CF6),
    },
    {
      'id': '#USR-003',
      'name': 'Cabdi Warsame',
      'email': 'cabdi.w@gmail.com',
      'password': '********',
      'showPassword': false,
      'role': 'User',
      'status': 'Active',
      'color': const Color(0xFF10B981),
    },
    {
      'id': '#USR-004',
      'name': 'Hodan Ali',
      'email': 'hodan.ali@gmail.com',
      'password': '********',
      'showPassword': false,
      'role': 'User',
      'status': 'Inactive',
      'color': const Color(0xFFF43F5E),
    },
    {
      'id': '#USR-005',
      'name': 'Mustafe Duale',
      'email': 'mustafe.d@gmail.com',
      'password': '********',
      'showPassword': false,
      'role': 'Manager',
      'status': 'Active',
      'color': const Color(0xFF10B981),
    },
    {
      'id': '#USR-006',
      'name': 'Sahra Omar',
      'email': 'sahra.omar@gmail.com',
      'password': '********',
      'showPassword': false,
      'role': 'User',
      'status': 'Active',
      'color': const Color(0xFFF59E0B),
    },
    {
      'id': '#USR-007',
      'name': 'Bashir Nur',
      'email': 'bashir.nur@gmail.com',
      'password': '********',
      'showPassword': false,
      'role': 'Admin',
      'status': 'Active',
      'color': const Color(0xFF3B82F6),
    },
    {
      'id': '#USR-008',
      'name': 'Ifrah Jama',
      'email': 'ifrah.jama@gmail.com',
      'password': '********',
      'showPassword': false,
      'role': 'User',
      'status': 'Inactive',
      'color': const Color(0xFF8B5CF6),
    },
  ];

  @override
  Widget build(BuildContext context) {
    // We enforce the beautiful dark theme colors exactly like the mockup
    const bgColor = Color(0xFF0F1423); // Extremely dark navy
    const cardColor = Color(0xFF161E31); // Slightly lighter navy
    const textPrimary = Colors.white;
    const textSecondary = Color(0xFF8B9BB4);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'User Management',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ).animate().fadeIn().slideX(begin: -0.1),
                        const SizedBox(height: 6),
                        Text(
                          'Manage all users, emails, passwords and access control',
                          style: TextStyle(
                            fontSize: 14,
                            color: textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ).animate().fadeIn(delay: 100.ms),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textPrimary,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                          backgroundColor: Colors.white.withValues(alpha: 0.05),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Export', style: TextStyle(fontWeight: FontWeight.w600)),
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _showAddUserDialog,
                        icon: const Icon(LucideIcons.plus, size: 18, color: Colors.white),
                        label: const Text(
                          'Add User',
                          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ).animate().fadeIn(delay: 300.ms).scale(),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Stats Row
              LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 600;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _buildStatCard(
                        title: 'Total Users',
                        value: '8',
                        subtitle: '↑ +3 this month',
                        icon: LucideIcons.users,
                        color: const Color(0xFF3B82F6),
                        cardColor: cardColor,
                        width: isMobile ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                      _buildStatCard(
                        title: 'Active Users',
                        value: '6',
                        subtitle: '↑ 75% rate',
                        icon: LucideIcons.checkCircle2,
                        color: const Color(0xFF10B981),
                        cardColor: cardColor,
                        width: isMobile ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
                      _buildStatCard(
                        title: 'Inactive Users',
                        value: '2',
                        subtitle: '↓ Suspended',
                        icon: LucideIcons.xCircle,
                        color: const Color(0xFFEF4444),
                        cardColor: cardColor,
                        width: isMobile ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                      ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
                      _buildStatCard(
                        title: 'Admins',
                        value: '2',
                        subtitle: 'Full access',
                        icon: LucideIcons.shield,
                        color: const Color(0xFFF59E0B),
                        cardColor: cardColor,
                        width: isMobile ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                      ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
                    ],
                  );
                },
              ),

              const SizedBox(height: 32),

              // Users Table Container
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Table Header Controls
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'All Users',
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            children: [
                              // Search input
                              Container(
                                width: 200,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  children: [
                                    Icon(LucideIcons.search, size: 16, color: textSecondary),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        style: const TextStyle(color: textPrimary, fontSize: 13),
                                        decoration: InputDecoration(
                                          hintText: 'Search users...',
                                          hintStyle: TextStyle(color: textSecondary, fontSize: 13),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Filters
                              Row(
                                children: [
                                  _buildFilterChip('All', 0),
                                  const SizedBox(width: 8),
                                  _buildFilterChip('Active', 1),
                                  const SizedBox(width: 8),
                                  _buildFilterChip('Inactive', 2),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),

                    // Table Data
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: DataTable(
                        headingTextStyle: TextStyle(
                          color: textSecondary.withValues(alpha: 0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                        dataTextStyle: const TextStyle(color: textPrimary, fontSize: 14),
                        dividerThickness: 1,
                        columnSpacing: 32,
                        horizontalMargin: 24,
                        border: TableBorder(
                          horizontalInside: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        columns: const [
                          DataColumn(label: Text('USER')),
                          DataColumn(label: Text('GMAIL / EMAIL')),
                          DataColumn(label: Text('PASSWORD')),
                          DataColumn(label: Text('ROLE')),
                          DataColumn(label: Text('STATUS')),
                          DataColumn(label: Text('ACT')),
                        ],
                        rows: _users.map((user) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: (user['color'] as Color).withValues(alpha: 0.2),
                                      child: Text(
                                        user['name'].split(' ').map((e) => e[0]).take(2).join(''),
                                        style: TextStyle(
                                          color: user['color'],
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user['name'],
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          user['id'],
                                          style: TextStyle(fontSize: 11, color: textSecondary),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              DataCell(Text(user['email'], style: TextStyle(color: textSecondary))),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: user['showPassword'] 
                                        ? const Color(0xFF3B82F6).withValues(alpha: 0.15) 
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                    border: user['showPassword'] 
                                        ? Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)) 
                                        : null,
                                  ),
                                  child: Text(
                                    user['password'],
                                    style: TextStyle(
                                      color: user['showPassword'] ? const Color(0xFF60A5FA) : textSecondary,
                                      letterSpacing: user['showPassword'] ? 0 : 2,
                                      fontSize: user['showPassword'] ? 13 : 16,
                                      fontWeight: user['showPassword'] ? FontWeight.w600 : FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getRoleColor(user['role']).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    user['role'],
                                    style: TextStyle(
                                      color: _getRoleColor(user['role']),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: user['status'] == 'Active'
                                          ? const Color(0xFF10B981).withValues(alpha: 0.3)
                                          : const Color(0xFFEF4444).withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: user['status'] == 'Active'
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFEF4444),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        user['status'],
                                        style: TextStyle(
                                          color: user['status'] == 'Active'
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFEF4444),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(LucideIcons.edit2, size: 14, color: textSecondary),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),

                    // Pagination footer
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Showing 8 of 8 users', style: TextStyle(color: textSecondary, fontSize: 13)),
                          Row(
                            children: [
                              _buildPageButton('<', false),
                              const SizedBox(width: 8),
                              _buildPageButton('1', true),
                              const SizedBox(width: 8),
                              _buildPageButton('>', false),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color cardColor,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8B9BB4),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: subtitle.contains('↓') ? const Color(0xFFEF4444) : (subtitle.contains('↑') ? const Color(0xFF10B981) : const Color(0xFFF59E0B)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3B82F6).withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF3B82F6) : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF60A5FA) : const Color(0xFF8B9BB4),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildPageButton(String label, bool isSelected) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF3B82F6) : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF8B9BB4),
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'Admin':
        return const Color(0xFF8B5CF6); // Purple
      case 'Manager':
        return const Color(0xFF3B82F6); // Blue
      default:
        return const Color(0xFF64748B); // Slate
    }
  }

  void _showAddUserDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xFF161E31), // cardColor
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add New User',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(LucideIcons.x, size: 18, color: Color(0xFF8B9BB4)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: _buildDialogInput('FIRST NAME', 'Ahmed')),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDialogInput('LAST NAME', 'Mohamed')),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDialogInput('GMAIL / EMAIL', 'ahmed.m@gmail.com'),
                const SizedBox(height: 16),
                _buildDialogInput('PASSWORD', '••••••••••••', isPassword: true),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildDialogInput('ROLE', 'User')),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDialogInput('STATUS', 'Active', isStatus: true)),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF8B9BB4), fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(LucideIcons.check, size: 18, color: Colors.white),
                      label: const Text('Save User', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 200.ms).scale(begin: const Offset(0.95, 0.95));
      },
    );
  }

  Widget _buildDialogInput(String label, String hint, {bool isPassword = false, bool isStatus = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF8B9BB4),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F1423),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isStatus ? const Color(0xFF10B981).withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05),
            ),
          ),
          child: TextField(
            obscureText: isPassword,
            style: TextStyle(
              color: isStatus ? const Color(0xFF10B981) : Colors.white,
              fontWeight: isStatus ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF4B5563), fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}
