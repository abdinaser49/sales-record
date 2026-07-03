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
  String _searchQuery = '';
  int _currentPage = 1;
  static const int _itemsPerPage = 5;

  final TextEditingController _searchController = TextEditingController();

  // Active in-memory user database
  late List<Map<String, dynamic>> _users;

  @override
  void initState() {
    super.initState();
    _users = [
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
        'password': 'Faadumo@Pass2',
        'showPassword': false,
        'role': 'Manager',
        'status': 'Active',
        'color': const Color(0xFF8B5CF6),
      },
      {
        'id': '#USR-003',
        'name': 'Cabdi Warsame',
        'email': 'cabdi.w@gmail.com',
        'password': 'Cabdi#Secure9',
        'showPassword': false,
        'role': 'User',
        'status': 'Active',
        'color': const Color(0xFF10B981),
      },
      {
        'id': '#USR-004',
        'name': 'Hodan Ali',
        'email': 'hodan.ali@gmail.com',
        'password': 'Hodan@Private8',
        'showPassword': false,
        'role': 'User',
        'status': 'Inactive',
        'color': const Color(0xFFF43F5E),
      },
      {
        'id': '#USR-005',
        'name': 'Mustafe Duale',
        'email': 'mustafe.d@gmail.com',
        'password': 'Mustafe!2026',
        'showPassword': false,
        'role': 'Manager',
        'status': 'Active',
        'color': const Color(0xFF10B981),
      },
      {
        'id': '#USR-006',
        'name': 'Sahra Omar',
        'email': 'sahra.omar@gmail.com',
        'password': 'Sahra#Pass77',
        'showPassword': false,
        'role': 'User',
        'status': 'Active',
        'color': const Color(0xFFF59E0B),
      },
      {
        'id': '#USR-007',
        'name': 'Bashir Nur',
        'email': 'bashir.nur@gmail.com',
        'password': 'Bashir\$Admin9',
        'showPassword': false,
        'role': 'Admin',
        'status': 'Active',
        'color': const Color(0xFF3B82F6),
      },
      {
        'id': '#USR-008',
        'name': 'Ifrah Jama',
        'email': 'ifrah.jama@gmail.com',
        'password': 'Ifrah@Siri123',
        'showPassword': false,
        'role': 'User',
        'status': 'Inactive',
        'color': const Color(0xFF8B5CF6),
      },
    ];

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
        _currentPage = 1; // Reset to page 1 on search
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Helper colors for premium UI
  static const Color bgColor = Color(0xFF0F1423); // Extremely dark navy
  static const Color cardColor = Color(0xFF161E31); // Slightly lighter navy
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF8B9BB4);

  // Statistics dynamically calculated
  int get _totalUsersCount => _users.length;
  int get _activeUsersCount => _users.where((u) => u['status'] == 'Active').length;
  int get _inactiveUsersCount => _users.where((u) => u['status'] == 'Inactive').length;
  int get _adminUsersCount => _users.where((u) => u['role'] == 'Admin').length;

  // Filtered Users List
  List<Map<String, dynamic>> get _filteredUsers {
    return _users.where((user) {
      // 1. Status Filter
      if (_selectedFilter == 1 && user['status'] != 'Active') return false;
      if (_selectedFilter == 2 && user['status'] != 'Inactive') return false;

      // 2. Search Query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final name = user['name'].toString().toLowerCase();
        final email = user['email'].toString().toLowerCase();
        final role = user['role'].toString().toLowerCase();
        final id = user['id'].toString().toLowerCase();
        return name.contains(query) || email.contains(query) || role.contains(query) || id.contains(query);
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredUsers;
    final totalFiltered = filteredList.length;
    final totalPages = (totalFiltered / _itemsPerPage).ceil() == 0 ? 1 : (totalFiltered / _itemsPerPage).ceil();

    // Bounds checking for current page
    if (_currentPage > totalPages) {
      _currentPage = totalPages;
    }

    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage < totalFiltered) ? startIndex + _itemsPerPage : totalFiltered;
    final paginatedUsers = totalFiltered == 0 ? <Map<String, dynamic>>[] : filteredList.sublist(startIndex, endIndex);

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
                        const Text(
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
                        onPressed: _exportUserData,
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
                        onPressed: () => _showUserFormDialog(),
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

              // Stats Row (Dynamically calculated based on state)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 600;
                  final cardWidth = isMobile ? constraints.maxWidth : (constraints.maxWidth - 48) / 4;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _buildStatCard(
                        title: 'Total Users',
                        value: '$_totalUsersCount',
                        subtitle: 'Active & Inactive',
                        icon: LucideIcons.users,
                        color: const Color(0xFF3B82F6),
                        cardColor: cardColor,
                        width: cardWidth,
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                      _buildStatCard(
                        title: 'Active Users',
                        value: '$_activeUsersCount',
                        subtitle: 'Permission Active',
                        icon: LucideIcons.checkCircle2,
                        color: const Color(0xFF10B981),
                        cardColor: cardColor,
                        width: cardWidth,
                      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
                      _buildStatCard(
                        title: 'Inactive Users',
                        value: '$_inactiveUsersCount',
                        subtitle: 'Suspended Access',
                        icon: LucideIcons.xCircle,
                        color: const Color(0xFFEF4444),
                        cardColor: cardColor,
                        width: cardWidth,
                      ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
                      _buildStatCard(
                        title: 'Admins',
                        value: '$_adminUsersCount',
                        subtitle: 'Full System Access',
                        icon: LucideIcons.shield,
                        color: const Color(0xFFF59E0B),
                        cardColor: cardColor,
                        width: cardWidth,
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
                                width: 220,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  children: [
                                    const Icon(LucideIcons.search, size: 16, color: textSecondary),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        controller: _searchController,
                                        style: const TextStyle(color: textPrimary, fontSize: 13),
                                        decoration: InputDecoration(
                                          hintText: 'Search users...',
                                          hintStyle: const TextStyle(color: textSecondary, fontSize: 13),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                          suffixIconConstraints: const BoxConstraints(),
                                          suffixIcon: _searchQuery.isNotEmpty
                                              ? GestureDetector(
                                                  onTap: () => _searchController.clear(),
                                                  child: const Icon(LucideIcons.x, size: 14, color: textSecondary),
                                                )
                                              : null,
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
                    totalFiltered == 0
                        ? Container(
                            height: 250,
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.users, size: 48, color: textSecondary.withValues(alpha: 0.3)),
                                const SizedBox(height: 16),
                                const Text(
                                  'No matching users found.',
                                  style: TextStyle(color: textSecondary, fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Try adjusting your search query or status filter.',
                                  style: TextStyle(color: textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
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
                                DataColumn(label: Text('ACTIONS')),
                              ],
                              rows: paginatedUsers.map((user) {
                                final isPasswordShown = user['showPassword'] as bool;
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 18,
                                            backgroundColor: (user['color'] as Color).withValues(alpha: 0.2),
                                            child: Text(
                                              user['name'].split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join(''),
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
                                                style: const TextStyle(fontSize: 11, color: textSecondary),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    DataCell(Text(user['email'], style: const TextStyle(color: textSecondary))),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isPasswordShown
                                              ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(6),
                                          border: isPasswordShown
                                              ? Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3))
                                              : null,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              isPasswordShown ? user['password'] : '••••••••',
                                              style: TextStyle(
                                                color: isPasswordShown ? const Color(0xFF60A5FA) : textSecondary,
                                                letterSpacing: isPasswordShown ? 0 : 2,
                                                fontSize: isPasswordShown ? 13 : 16,
                                                fontWeight: isPasswordShown ? FontWeight.w600 : FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  user['showPassword'] = !isPasswordShown;
                                                });
                                              },
                                              child: MouseRegion(
                                                cursor: SystemMouseCursors.click,
                                                child: Icon(
                                                  isPasswordShown ? LucideIcons.eyeOff : LucideIcons.eye,
                                                  size: 14,
                                                  color: textSecondary,
                                                ),
                                              ),
                                            ),
                                          ],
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
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // Edit
                                          IconButton(
                                            onPressed: () => _showUserFormDialog(userToEdit: user),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            icon: Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(alpha: 0.05),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(LucideIcons.edit2, size: 14, color: textSecondary),
                                            ),
                                            tooltip: 'Edit User',
                                          ),
                                          const SizedBox(width: 8),
                                          // Delete
                                          IconButton(
                                            onPressed: () => _confirmDeleteUser(user),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            icon: Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(LucideIcons.trash2, size: 14, color: Color(0xFFEF4444)),
                                            ),
                                            tooltip: 'Delete User',
                                          ),
                                        ],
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
                          Text(
                            totalFiltered == 0
                                ? 'Showing 0 users'
                                : 'Showing ${startIndex + 1} to $endIndex of $totalFiltered users',
                            style: const TextStyle(color: textSecondary, fontSize: 13),
                          ),
                          Row(
                            children: [
                              _buildPageButton('<', _currentPage > 1, () {
                                if (_currentPage > 1) {
                                  setState(() => _currentPage--);
                                }
                              }),
                              const SizedBox(width: 8),
                              ...List.generate(totalPages, (index) {
                                final pageNum = index + 1;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: _buildPageButton(
                                    '$pageNum',
                                    true,
                                    () => setState(() => _currentPage = pageNum),
                                    isSelected: pageNum == _currentPage,
                                  ),
                                );
                              }),
                              _buildPageButton('>', _currentPage < totalPages, () {
                                if (_currentPage < totalPages) {
                                  setState(() => _currentPage++);
                                }
                              }),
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
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedFilter = index;
        _currentPage = 1; // Reset page on filter change
      }),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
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
      ),
    );
  }

  Widget _buildPageButton(
    String label,
    bool isEnabled,
    VoidCallback onTap, {
    bool isSelected = false,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: MouseRegion(
        cursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: Opacity(
          opacity: isEnabled ? 1.0 : 0.4,
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF3B82F6) : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: isSelected
                  ? null
                  : Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF8B9BB4),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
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
        return const Color(0xFF10B981); // Green/User
    }
  }

  // --- Export Database Action ---
  void _exportUserData() {
    // Show glassmorphic circular progress indicator overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) {
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Exporting Database...',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Preparing CSV and PDF exports',
                  style: TextStyle(color: textSecondary.withValues(alpha: 0.8), fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Simulate delay
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        Navigator.pop(context); // Pop loading dialog
        _showSuccessNotification('Database exported successfully as PDF and CSV!');
      }
    });
  }

  // --- Success Notification ---
  void _showSuccessNotification(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(LucideIcons.checkCircle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // --- Delete Confirmation Flow ---
  void _confirmDeleteUser(Map<String, dynamic> user) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.alertTriangle, color: Color(0xFFEF4444), size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Delete User Profile',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: textSecondary, fontSize: 14, height: 1.5),
                    children: [
                      const TextSpan(text: 'Are you sure you want to permanently delete the profile of '),
                      TextSpan(
                        text: user['name'],
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      const TextSpan(text: '? This action will revoke their login access and clear all privileges.'),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: textSecondary, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Pop confirm
                        _deleteUser(user);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        minimumSize: const Size(100, 44),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Delete User',
                        style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 150.ms).scale(begin: const Offset(0.95, 0.95));
      },
    );
  }

  void _deleteUser(Map<String, dynamic> user) {
    final index = _users.indexOf(user);
    if (index == -1) return;

    setState(() {
      _users.removeAt(index);
    });

    // Sleek Undo SnackBar
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(LucideIcons.trash2, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Deleted user ${user['name']}',
                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: const Color(0xFF3B82F6),
          onPressed: () {
            setState(() {
              _users.insert(index, user);
            });
            _showSuccessNotification('Restored profile of ${user['name']}!');
          },
        ),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // --- Add / Edit Form Dialog ---
  void _showUserFormDialog({Map<String, dynamic>? userToEdit}) {
    final isEditing = userToEdit != null;

    final formKey = GlobalKey<FormState>();

    // Parse name
    String firstName = '';
    String lastName = '';
    if (isEditing) {
      final parts = userToEdit['name'].toString().split(' ');
      if (parts.isNotEmpty) firstName = parts[0];
      if (parts.length > 1) lastName = parts.sublist(1).join(' ');
    }

    final firstNameController = TextEditingController(text: firstName);
    final lastNameController = TextEditingController(text: lastName);
    final emailController = TextEditingController(text: isEditing ? userToEdit['email'] : '');
    final passwordController = TextEditingController(text: isEditing ? userToEdit['password'] : '');

    String selectedRole = isEditing ? userToEdit['role'] : 'User';
    String selectedStatus = isEditing ? userToEdit['status'] : 'Active';

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 500,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Form Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isEditing ? 'Edit User Profile' : 'Add New User',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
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

                        // First and Last Name Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildFormInputField(
                                label: 'FIRST NAME',
                                controller: firstNameController,
                                hint: 'e.g. Ahmed',
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) return 'Required';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildFormInputField(
                                label: 'LAST NAME',
                                controller: lastNameController,
                                hint: 'e.g. Mohamed',
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) return 'Required';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Email Field
                        _buildFormInputField(
                          label: 'GMAIL / EMAIL',
                          controller: emailController,
                          hint: 'e.g. ahmed.m@gmail.com',
                          keyboardType: TextInputType.emailAddress,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Email is required';
                            final regExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!regExp.hasMatch(val.trim())) return 'Enter a valid email address';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        _buildFormInputField(
                          label: 'PASSWORD',
                          controller: passwordController,
                          hint: 'e.g. ••••••••••••',
                          isPassword: true,
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'Password is required';
                            if (val.length < 6) return 'Must be at least 6 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Role and Status Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Role selector
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ACCESS ROLE',
                                    style: TextStyle(
                                      color: Color(0xFF8B9BB4),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0F1423),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: selectedRole,
                                        isExpanded: true,
                                        dropdownColor: const Color(0xFF0F1423),
                                        icon: const Icon(LucideIcons.chevronDown, size: 16, color: Color(0xFF8B9BB4)),
                                        style: const TextStyle(color: Colors.white, fontSize: 14),
                                        items: <String>['Admin', 'Manager', 'User'].map((String role) {
                                          return DropdownMenuItem<String>(
                                            value: role,
                                            child: Text(role),
                                          );
                                        }).toList(),
                                        onChanged: (newRole) {
                                          if (newRole != null) {
                                            setDialogState(() {
                                              selectedRole = newRole;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Status selector
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ACCESS STATUS',
                                    style: TextStyle(
                                      color: Color(0xFF8B9BB4),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0F1423),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: selectedStatus == 'Active'
                                            ? const Color(0xFF10B981).withValues(alpha: 0.3)
                                            : const Color(0xFFEF4444).withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: selectedStatus,
                                        isExpanded: true,
                                        dropdownColor: const Color(0xFF0F1423),
                                        icon: Icon(
                                          LucideIcons.chevronDown,
                                          size: 16,
                                          color: selectedStatus == 'Active'
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFEF4444),
                                        ),
                                        style: TextStyle(
                                          color: selectedStatus == 'Active'
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFEF4444),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        items: <String>['Active', 'Inactive'].map((String status) {
                                          return DropdownMenuItem<String>(
                                            value: status,
                                            child: Text(status),
                                          );
                                        }).toList(),
                                        onChanged: (newStatus) {
                                          if (newStatus != null) {
                                            setDialogState(() {
                                              selectedStatus = newStatus;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Form Actions
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Cancel',
                                  style: TextStyle(color: Color(0xFF8B9BB4), fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                                  final fullName =
                                      '${firstNameController.text.trim()} ${lastNameController.text.trim()}';

                                  if (isEditing) {
                                    // Update existing user
                                    setState(() {
                                      userToEdit['name'] = fullName;
                                      userToEdit['email'] = emailController.text.trim();
                                      userToEdit['password'] = passwordController.text;
                                      userToEdit['role'] = selectedRole;
                                      userToEdit['status'] = selectedStatus;
                                    });
                                    Navigator.pop(context); // Close dialog
                                    _showSuccessNotification('Successfully updated profile of $fullName');
                                  } else {
                                    // Generate randomized color for avatar
                                    final avatarColors = [
                                      const Color(0xFF3B82F6),
                                      const Color(0xFF8B5CF6),
                                      const Color(0xFF10B981),
                                      const Color(0xFFF59E0B),
                                      const Color(0xFFEC4899),
                                      const Color(0xFF06B6D4),
                                    ];
                                    final randomColor = avatarColors[_users.length % avatarColors.length];

                                    // Add new user
                                    final newId = '#USR-00${_users.length + 1}';
                                    setState(() {
                                      _users.add({
                                        'id': newId,
                                        'name': fullName,
                                        'email': emailController.text.trim(),
                                        'password': passwordController.text,
                                        'showPassword': false,
                                        'role': selectedRole,
                                        'status': selectedStatus,
                                        'color': randomColor,
                                      });
                                    });
                                    Navigator.pop(context); // Close dialog
                                    _showSuccessNotification('Successfully created profile of $fullName');
                                  }
                                }
                              },
                              icon: const Icon(LucideIcons.check, size: 18, color: Colors.white),
                              label: Text(
                                isEditing ? 'Save Changes' : 'Save User',
                                style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3B82F6),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                minimumSize: const Size(120, 50),
                                elevation: 0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFormInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    bool obscureText = isPassword;
    return StatefulBuilder(
      builder: (context, setFieldState) {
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
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: TextFormField(
                controller: controller,
                obscureText: obscureText,
                keyboardType: keyboardType,
                validator: validator,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Color(0xFF4B5563), fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  isDense: true,
                  errorStyle: const TextStyle(fontSize: 11),
                  suffixIcon: isPassword
                      ? GestureDetector(
                          onTap: () {
                            setFieldState(() {
                              obscureText = !obscureText;
                            });
                          },
                          child: Icon(
                            obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
                            size: 16,
                            color: const Color(0xFF8B9BB4),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
