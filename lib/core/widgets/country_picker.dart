import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CountryCode {
  final String name;
  final String flag;
  final String dialCode;
  const CountryCode({required this.name, required this.flag, required this.dialCode});
}

const List<CountryCode> kAllCountries = [
  CountryCode(name: 'Afghanistan', flag: '🇦🇫', dialCode: '+93'),
  CountryCode(name: 'Albania', flag: '🇦🇱', dialCode: '+355'),
  CountryCode(name: 'Algeria', flag: '🇩🇿', dialCode: '+213'),
  CountryCode(name: 'Andorra', flag: '🇦🇩', dialCode: '+376'),
  CountryCode(name: 'Angola', flag: '🇦🇴', dialCode: '+244'),
  CountryCode(name: 'Argentina', flag: '🇦🇷', dialCode: '+54'),
  CountryCode(name: 'Armenia', flag: '🇦🇲', dialCode: '+374'),
  CountryCode(name: 'Australia', flag: '🇦🇺', dialCode: '+61'),
  CountryCode(name: 'Austria', flag: '🇦🇹', dialCode: '+43'),
  CountryCode(name: 'Azerbaijan', flag: '🇦🇿', dialCode: '+994'),
  CountryCode(name: 'Bahrain', flag: '🇧🇭', dialCode: '+973'),
  CountryCode(name: 'Bangladesh', flag: '🇧🇩', dialCode: '+880'),
  CountryCode(name: 'Belarus', flag: '🇧🇾', dialCode: '+375'),
  CountryCode(name: 'Belgium', flag: '🇧🇪', dialCode: '+32'),
  CountryCode(name: 'Belize', flag: '🇧🇿', dialCode: '+501'),
  CountryCode(name: 'Benin', flag: '🇧🇯', dialCode: '+229'),
  CountryCode(name: 'Bhutan', flag: '🇧🇹', dialCode: '+975'),
  CountryCode(name: 'Bolivia', flag: '🇧🇴', dialCode: '+591'),
  CountryCode(name: 'Bosnia', flag: '🇧🇦', dialCode: '+387'),
  CountryCode(name: 'Botswana', flag: '🇧🇼', dialCode: '+267'),
  CountryCode(name: 'Brazil', flag: '🇧🇷', dialCode: '+55'),
  CountryCode(name: 'Brunei', flag: '🇧🇳', dialCode: '+673'),
  CountryCode(name: 'Bulgaria', flag: '🇧🇬', dialCode: '+359'),
  CountryCode(name: 'Burkina Faso', flag: '🇧🇫', dialCode: '+226'),
  CountryCode(name: 'Burundi', flag: '🇧🇮', dialCode: '+257'),
  CountryCode(name: 'Cambodia', flag: '🇰🇭', dialCode: '+855'),
  CountryCode(name: 'Cameroon', flag: '🇨🇲', dialCode: '+237'),
  CountryCode(name: 'Canada', flag: '🇨🇦', dialCode: '+1'),
  CountryCode(name: 'Cape Verde', flag: '🇨🇻', dialCode: '+238'),
  CountryCode(name: 'Central African Republic', flag: '🇨🇫', dialCode: '+236'),
  CountryCode(name: 'Chad', flag: '🇹🇩', dialCode: '+235'),
  CountryCode(name: 'Chile', flag: '🇨🇱', dialCode: '+56'),
  CountryCode(name: 'China', flag: '🇨🇳', dialCode: '+86'),
  CountryCode(name: 'Colombia', flag: '🇨🇴', dialCode: '+57'),
  CountryCode(name: 'Comoros', flag: '🇰🇲', dialCode: '+269'),
  CountryCode(name: 'Congo', flag: '🇨🇬', dialCode: '+242'),
  CountryCode(name: 'Costa Rica', flag: '🇨🇷', dialCode: '+506'),
  CountryCode(name: 'Croatia', flag: '🇭🇷', dialCode: '+385'),
  CountryCode(name: 'Cuba', flag: '🇨🇺', dialCode: '+53'),
  CountryCode(name: 'Cyprus', flag: '🇨🇾', dialCode: '+357'),
  CountryCode(name: 'Czech Republic', flag: '🇨🇿', dialCode: '+420'),
  CountryCode(name: 'Denmark', flag: '🇩🇰', dialCode: '+45'),
  CountryCode(name: 'Djibouti', flag: '🇩🇯', dialCode: '+253'),
  CountryCode(name: 'Dominican Republic', flag: '🇩🇴', dialCode: '+1-809'),
  CountryCode(name: 'DR Congo', flag: '🇨🇩', dialCode: '+243'),
  CountryCode(name: 'Ecuador', flag: '🇪🇨', dialCode: '+593'),
  CountryCode(name: 'Egypt', flag: '🇪🇬', dialCode: '+20'),
  CountryCode(name: 'El Salvador', flag: '🇸🇻', dialCode: '+503'),
  CountryCode(name: 'Equatorial Guinea', flag: '🇬🇶', dialCode: '+240'),
  CountryCode(name: 'Eritrea', flag: '🇪🇷', dialCode: '+291'),
  CountryCode(name: 'Estonia', flag: '🇪🇪', dialCode: '+372'),
  CountryCode(name: 'Eswatini', flag: '🇸🇿', dialCode: '+268'),
  CountryCode(name: 'Ethiopia', flag: '🇪🇹', dialCode: '+251'),
  CountryCode(name: 'Fiji', flag: '🇫🇯', dialCode: '+679'),
  CountryCode(name: 'Finland', flag: '🇫🇮', dialCode: '+358'),
  CountryCode(name: 'France', flag: '🇫🇷', dialCode: '+33'),
  CountryCode(name: 'Gabon', flag: '🇬🇦', dialCode: '+241'),
  CountryCode(name: 'Gambia', flag: '🇬🇲', dialCode: '+220'),
  CountryCode(name: 'Georgia', flag: '🇬🇪', dialCode: '+995'),
  CountryCode(name: 'Germany', flag: '🇩🇪', dialCode: '+49'),
  CountryCode(name: 'Ghana', flag: '🇬🇭', dialCode: '+233'),
  CountryCode(name: 'Greece', flag: '🇬🇷', dialCode: '+30'),
  CountryCode(name: 'Guatemala', flag: '🇬🇹', dialCode: '+502'),
  CountryCode(name: 'Guinea', flag: '🇬🇳', dialCode: '+224'),
  CountryCode(name: 'Guinea-Bissau', flag: '🇬🇼', dialCode: '+245'),
  CountryCode(name: 'Guyana', flag: '🇬🇾', dialCode: '+592'),
  CountryCode(name: 'Haiti', flag: '🇭🇹', dialCode: '+509'),
  CountryCode(name: 'Honduras', flag: '🇭🇳', dialCode: '+504'),
  CountryCode(name: 'Hungary', flag: '🇭🇺', dialCode: '+36'),
  CountryCode(name: 'Iceland', flag: '🇮🇸', dialCode: '+354'),
  CountryCode(name: 'India', flag: '🇮🇳', dialCode: '+91'),
  CountryCode(name: 'Indonesia', flag: '🇮🇩', dialCode: '+62'),
  CountryCode(name: 'Iran', flag: '🇮🇷', dialCode: '+98'),
  CountryCode(name: 'Iraq', flag: '🇮🇶', dialCode: '+964'),
  CountryCode(name: 'Ireland', flag: '🇮🇪', dialCode: '+353'),
  CountryCode(name: 'Israel', flag: '🇮🇱', dialCode: '+972'),
  CountryCode(name: 'Italy', flag: '🇮🇹', dialCode: '+39'),
  CountryCode(name: 'Ivory Coast', flag: '🇨🇮', dialCode: '+225'),
  CountryCode(name: 'Jamaica', flag: '🇯🇲', dialCode: '+1-876'),
  CountryCode(name: 'Japan', flag: '🇯🇵', dialCode: '+81'),
  CountryCode(name: 'Jordan', flag: '🇯🇴', dialCode: '+962'),
  CountryCode(name: 'Kazakhstan', flag: '🇰🇿', dialCode: '+7'),
  CountryCode(name: 'Kenya', flag: '🇰🇪', dialCode: '+254'),
  CountryCode(name: 'Kuwait', flag: '🇰🇼', dialCode: '+965'),
  CountryCode(name: 'Kyrgyzstan', flag: '🇰🇬', dialCode: '+996'),
  CountryCode(name: 'Laos', flag: '🇱🇦', dialCode: '+856'),
  CountryCode(name: 'Latvia', flag: '🇱🇻', dialCode: '+371'),
  CountryCode(name: 'Lebanon', flag: '🇱🇧', dialCode: '+961'),
  CountryCode(name: 'Lesotho', flag: '🇱🇸', dialCode: '+266'),
  CountryCode(name: 'Liberia', flag: '🇱🇷', dialCode: '+231'),
  CountryCode(name: 'Libya', flag: '🇱🇾', dialCode: '+218'),
  CountryCode(name: 'Liechtenstein', flag: '🇱🇮', dialCode: '+423'),
  CountryCode(name: 'Lithuania', flag: '🇱🇹', dialCode: '+370'),
  CountryCode(name: 'Luxembourg', flag: '🇱🇺', dialCode: '+352'),
  CountryCode(name: 'Madagascar', flag: '🇲🇬', dialCode: '+261'),
  CountryCode(name: 'Malawi', flag: '🇲🇼', dialCode: '+265'),
  CountryCode(name: 'Malaysia', flag: '🇲🇾', dialCode: '+60'),
  CountryCode(name: 'Maldives', flag: '🇲🇻', dialCode: '+960'),
  CountryCode(name: 'Mali', flag: '🇲🇱', dialCode: '+223'),
  CountryCode(name: 'Malta', flag: '🇲🇹', dialCode: '+356'),
  CountryCode(name: 'Mauritania', flag: '🇲🇷', dialCode: '+222'),
  CountryCode(name: 'Mauritius', flag: '🇲🇺', dialCode: '+230'),
  CountryCode(name: 'Mexico', flag: '🇲🇽', dialCode: '+52'),
  CountryCode(name: 'Moldova', flag: '🇲🇩', dialCode: '+373'),
  CountryCode(name: 'Monaco', flag: '🇲🇨', dialCode: '+377'),
  CountryCode(name: 'Mongolia', flag: '🇲🇳', dialCode: '+976'),
  CountryCode(name: 'Montenegro', flag: '🇲🇪', dialCode: '+382'),
  CountryCode(name: 'Morocco', flag: '🇲🇦', dialCode: '+212'),
  CountryCode(name: 'Mozambique', flag: '🇲🇿', dialCode: '+258'),
  CountryCode(name: 'Myanmar', flag: '🇲🇲', dialCode: '+95'),
  CountryCode(name: 'Namibia', flag: '🇳🇦', dialCode: '+264'),
  CountryCode(name: 'Nepal', flag: '🇳🇵', dialCode: '+977'),
  CountryCode(name: 'Netherlands', flag: '🇳🇱', dialCode: '+31'),
  CountryCode(name: 'New Zealand', flag: '🇳🇿', dialCode: '+64'),
  CountryCode(name: 'Nicaragua', flag: '🇳🇮', dialCode: '+505'),
  CountryCode(name: 'Niger', flag: '🇳🇪', dialCode: '+227'),
  CountryCode(name: 'Nigeria', flag: '🇳🇬', dialCode: '+234'),
  CountryCode(name: 'North Korea', flag: '🇰🇵', dialCode: '+850'),
  CountryCode(name: 'North Macedonia', flag: '🇲🇰', dialCode: '+389'),
  CountryCode(name: 'Norway', flag: '🇳🇴', dialCode: '+47'),
  CountryCode(name: 'Oman', flag: '🇴🇲', dialCode: '+968'),
  CountryCode(name: 'Pakistan', flag: '🇵🇰', dialCode: '+92'),
  CountryCode(name: 'Palestine', flag: '🇵🇸', dialCode: '+970'),
  CountryCode(name: 'Panama', flag: '🇵🇦', dialCode: '+507'),
  CountryCode(name: 'Papua New Guinea', flag: '🇵🇬', dialCode: '+675'),
  CountryCode(name: 'Paraguay', flag: '🇵🇾', dialCode: '+595'),
  CountryCode(name: 'Peru', flag: '🇵🇪', dialCode: '+51'),
  CountryCode(name: 'Philippines', flag: '🇵🇭', dialCode: '+63'),
  CountryCode(name: 'Poland', flag: '🇵🇱', dialCode: '+48'),
  CountryCode(name: 'Portugal', flag: '🇵🇹', dialCode: '+351'),
  CountryCode(name: 'Qatar', flag: '🇶🇦', dialCode: '+974'),
  CountryCode(name: 'Romania', flag: '🇷🇴', dialCode: '+40'),
  CountryCode(name: 'Russia', flag: '🇷🇺', dialCode: '+7'),
  CountryCode(name: 'Rwanda', flag: '🇷🇼', dialCode: '+250'),
  CountryCode(name: 'Saudi Arabia', flag: '🇸🇦', dialCode: '+966'),
  CountryCode(name: 'Senegal', flag: '🇸🇳', dialCode: '+221'),
  CountryCode(name: 'Serbia', flag: '🇷🇸', dialCode: '+381'),
  CountryCode(name: 'Sierra Leone', flag: '🇸🇱', dialCode: '+232'),
  CountryCode(name: 'Singapore', flag: '🇸🇬', dialCode: '+65'),
  CountryCode(name: 'Slovakia', flag: '🇸🇰', dialCode: '+421'),
  CountryCode(name: 'Slovenia', flag: '🇸🇮', dialCode: '+386'),
  CountryCode(name: 'Somalia', flag: '🇸🇴', dialCode: '+252'),
  CountryCode(name: 'South Africa', flag: '🇿🇦', dialCode: '+27'),
  CountryCode(name: 'South Korea', flag: '🇰🇷', dialCode: '+82'),
  CountryCode(name: 'South Sudan', flag: '🇸🇸', dialCode: '+211'),
  CountryCode(name: 'Spain', flag: '🇪🇸', dialCode: '+34'),
  CountryCode(name: 'Sri Lanka', flag: '🇱🇰', dialCode: '+94'),
  CountryCode(name: 'Sudan', flag: '🇸🇩', dialCode: '+249'),
  CountryCode(name: 'Suriname', flag: '🇸🇷', dialCode: '+597'),
  CountryCode(name: 'Sweden', flag: '🇸🇪', dialCode: '+46'),
  CountryCode(name: 'Switzerland', flag: '🇨🇭', dialCode: '+41'),
  CountryCode(name: 'Syria', flag: '🇸🇾', dialCode: '+963'),
  CountryCode(name: 'Taiwan', flag: '🇹🇼', dialCode: '+886'),
  CountryCode(name: 'Tajikistan', flag: '🇹🇯', dialCode: '+992'),
  CountryCode(name: 'Tanzania', flag: '🇹🇿', dialCode: '+255'),
  CountryCode(name: 'Thailand', flag: '🇹🇭', dialCode: '+66'),
  CountryCode(name: 'Timor-Leste', flag: '🇹🇱', dialCode: '+670'),
  CountryCode(name: 'Togo', flag: '🇹🇬', dialCode: '+228'),
  CountryCode(name: 'Trinidad and Tobago', flag: '🇹🇹', dialCode: '+1-868'),
  CountryCode(name: 'Tunisia', flag: '🇹🇳', dialCode: '+216'),
  CountryCode(name: 'Turkey', flag: '🇹🇷', dialCode: '+90'),
  CountryCode(name: 'Turkmenistan', flag: '🇹🇲', dialCode: '+993'),
  CountryCode(name: 'Uganda', flag: '🇺🇬', dialCode: '+256'),
  CountryCode(name: 'Ukraine', flag: '🇺🇦', dialCode: '+380'),
  CountryCode(name: 'United Arab Emirates', flag: '🇦🇪', dialCode: '+971'),
  CountryCode(name: 'United Kingdom', flag: '🇬🇧', dialCode: '+44'),
  CountryCode(name: 'United States', flag: '🇺🇸', dialCode: '+1'),
  CountryCode(name: 'Uruguay', flag: '🇺🇾', dialCode: '+598'),
  CountryCode(name: 'Uzbekistan', flag: '🇺🇿', dialCode: '+998'),
  CountryCode(name: 'Venezuela', flag: '🇻🇪', dialCode: '+58'),
  CountryCode(name: 'Vietnam', flag: '🇻🇳', dialCode: '+84'),
  CountryCode(name: 'Yemen', flag: '🇾🇪', dialCode: '+967'),
  CountryCode(name: 'Zambia', flag: '🇿🇲', dialCode: '+260'),
  CountryCode(name: 'Zimbabwe', flag: '🇿🇼', dialCode: '+263'),
];

/// A button that shows the selected country flag + dial code.
/// Tapping it opens a searchable bottom sheet to pick a country.
class CountryPickerButton extends StatelessWidget {
  final CountryCode selected;
  final ValueChanged<CountryCode> onChanged;

  const CountryPickerButton({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => _showPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selected.flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 4),
            Text(
              selected.dialCode,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white70 : const Color(0xFF475569),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountryPickerSheet(
        selected: selected,
        onChanged: (c) {
          onChanged(c);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final CountryCode selected;
  final ValueChanged<CountryCode> onChanged;
  const _CountryPickerSheet({required this.selected, required this.onChanged});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';
  final _ctrl = TextEditingController();

  List<CountryCode> get _filtered {
    if (_query.isEmpty) return kAllCountries;
    final q = _query.toLowerCase();
    return kAllCountries
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.dialCode.contains(q) ||
            c.flag.contains(q))
        .toList();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final filtered = _filtered;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                const Text(
                  'Select Country',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.white10
                        : Colors.grey.shade100,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Search field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _ctrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search country or code...',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textSecondary, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _ctrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor:
                    isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Country list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 48,
                            color: isDark ? Colors.white24 : Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          'No country found',
                          style: TextStyle(
                            color: isDark ? Colors.white38 : Colors.grey.shade400,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final c = filtered[index];
                      final isSelected = c.dialCode == widget.selected.dialCode &&
                          c.name == widget.selected.name;
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => widget.onChanged(c),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryStart.withValues(alpha: 0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.primaryStart
                                          .withValues(alpha: 0.3))
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Text(c.flag,
                                    style: const TextStyle(fontSize: 24)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    c.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primaryStart
                                          : (isDark
                                              ? Colors.white
                                              : const Color(0xFF1E293B)),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryStart
                                        : (isDark
                                            ? Colors.white10
                                            : const Color(0xFFEFF6FF)),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    c.dialCode,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? Colors.white
                                          : (isDark
                                              ? Colors.white70
                                              : AppColors.primaryStart),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
