import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/forfait.dart';
import '../services/api_service.dart';
import 'forfait_purchase_screen.dart';

class ForfaitsScreen extends StatefulWidget {
  const ForfaitsScreen({super.key});

  @override
  State<ForfaitsScreen> createState() => _ForfaitsScreenState();
}

class _ForfaitsScreenState extends State<ForfaitsScreen> {
  String _selectedFilter = 'Tous';
  String _searchQuery = '';
  final _filters = ['Tous', 'Data', 'Combo', 'Nuit'];
  List<Forfait> _allForfaits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadForfaits();
  }

  Future<void> _loadForfaits() async {
    try {
      final data = await ApiService.getForfaits();
      if (!mounted) return;
      setState(() {
        _allForfaits = data.map<Forfait>((e) => Forfait.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<Forfait> get _filteredForfaits {
    var list = _allForfaits;

    if (_selectedFilter != 'Tous') {
      list = list.where((f) => f.category == _selectedFilter.toLowerCase()).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((f) =>
          f.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          f.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final forfaits = _filteredForfaits;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Forfaits Internet',
                    style: TextStyle(
                      color: AppTheme.textWhite,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Activez un forfait data Blue',
                    style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                  ),
                  const SizedBox(height: 16),

                  // Search bar
                  TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: const TextStyle(color: AppTheme.textWhite),
                    decoration: InputDecoration(
                      hintText: 'Rechercher les forfaits...',
                      prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                      filled: true,
                      fillColor: AppTheme.cardDark,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Filter chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = _filters[index];
                        final isSelected = _selectedFilter == filter;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = filter),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.primaryColor : AppTheme.cardDark,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryColor : Colors.white12,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              filter,
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppTheme.textGrey,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Forfait list
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                  : forfaits.isEmpty
                  ? const Center(
                      child: Text(
                        'Aucun forfait trouvé',
                        style: TextStyle(color: AppTheme.textGrey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: forfaits.length,
                      itemBuilder: (context, index) {
                        return _ForfaitCard(
                          forfait: forfaits[index],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ForfaitPurchaseScreen(
                                  forfait: forfaits[index],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForfaitCard extends StatelessWidget {
  final Forfait forfait;
  final VoidCallback onTap;

  const _ForfaitCard({required this.forfait, required this.onTap});

  IconData get _categoryIcon {
    switch (forfait.category) {
      case 'nuit':
        return Icons.nightlight_round;
      case 'combo':
        return Icons.all_inclusive;
      default:
        return Icons.wifi;
    }
  }

  Color get _categoryColor {
    switch (forfait.category) {
      case 'nuit':
        return const Color(0xFF7C4DFF);
      case 'combo':
        return AppTheme.secondaryColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _categoryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_categoryIcon, color: _categoryColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    forfait.name,
                    style: const TextStyle(
                      color: AppTheme.textWhite,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${forfait.description} • ${forfait.duration}',
                    style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _categoryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${forfait.price} F',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
