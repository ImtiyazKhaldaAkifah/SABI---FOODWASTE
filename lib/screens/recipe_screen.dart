import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import 'recipe_detail_screen.dart';

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({super.key});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  String _selectedCategory = 'Semua Resep';
  String _selectedSubCategory = 'Semua';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _focusController = TextEditingController();

  final List<Map<String, dynamic>> _filters = [
    {'name': 'Semua Resep', 'icon': Icons.menu_book},
    {'name': 'Favorit', 'icon': Icons.favorite},
    {'name': 'Pilih Bahan', 'icon': Icons.egg_alt},
    {'name': 'Tingkat Kesulitan', 'icon': Icons.bar_chart},
    {'name': 'Durasi Masak', 'icon': Icons.timer},
    {'name': 'Tipe Masakan', 'icon': Icons.restaurant},
  ];

  List<String> get _subFilters {
    switch (_selectedCategory) {
      case 'Pilih Bahan':
        return ['Semua', 'Sayuran', 'Protein', 'Karbohidrat', 'Buah', 'Bumbu'];
      case 'Tingkat Kesulitan':
        return ['Semua', 'Mudah', 'Sedang', 'Sulit'];
      case 'Durasi Masak':
        return ['Semua', '< 15 Menit', '15 - 30 Menit', '> 30 Menit'];
      case 'Tipe Masakan':
        return ['Semua', 'Goreng', 'Tumis', 'Rebus', 'Kukus'];
      default:
        return [];
    }
  }

  // 🔴 FUNGSI BARU: Nentuin emoji berdasarkan judul resep
  String _getFoodEmoji(String title) {
    final t = title.toLowerCase();
    if (t.contains('brokoli') ||
        t.contains('broccoli') ||
        t.contains('kembang kol')) {
      return '🥦';
    }
    if (t.contains('ayam')) return '🍗';
    if (t.contains('ikan')) return '🐟';
    if (t.contains('daging') || t.contains('sapi')) return '🥩';
    if (t.contains('telur')) return '🥚';
    if (t.contains('sayur') || t.contains('kangkung') || t.contains('bayam'))
      return '🥬';
    if (t.contains('tahu') || t.contains('tempe')) return '🍢';
    if (t.contains('mie') || t.contains('nasi')) return '🍜';
    if (t.contains('kentang')) return '🥔';
    if (t.contains('sup') || t.contains('kuah')) return '🍲';
    return '🍲'; // Default
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();

    final filteredRecipes = s.recipes.where((recipe) {
      if (_searchQuery.isNotEmpty &&
          !recipe.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }
      if (_selectedCategory == 'Favorit') {
        if (!s.favorites.contains(recipe.id)) return false;
      } else if (_selectedCategory == 'Tingkat Kesulitan') {
        if (_selectedSubCategory != 'Semua' &&
            recipe.difficulty.toLowerCase() !=
                _selectedSubCategory.toLowerCase()) return false;
      } else if (_selectedCategory == 'Durasi Masak') {
        if (_selectedSubCategory == '< 15 Menit' && recipe.minutes >= 15)
          return false;
        if (_selectedSubCategory == '15 - 30 Menit' &&
            (recipe.minutes < 15 || recipe.minutes > 30)) return false;
        if (_selectedSubCategory == '> 30 Menit' && recipe.minutes <= 30)
          return false;
      } else if (_selectedCategory == 'Pilih Bahan') {
        if (_selectedSubCategory != 'Semua') {
          final vegKeywords = [
            'sayur',
            'wortel',
            'bayam',
            'kangkung',
            'brokoli',
            'tomat',
            'bawang',
            'cabai',
            'timun',
            'terong'
          ];
          final proteinKeywords = [
            'ayam',
            'sapi',
            'telur',
            'ikan',
            'tahu',
            'tempe',
            'daging',
            'udang'
          ];

          bool match = false;
          for (var ing in recipe.ingredients) {
            String name = ing.name.toLowerCase();
            if (_selectedSubCategory == 'Sayuran' &&
                vegKeywords.any((k) => name.contains(k))) {
              match = true;
              break;
            }
            if (_selectedSubCategory == 'Protein' &&
                proteinKeywords.any((k) => name.contains(k))) {
              match = true;
              break;
            }
          }
          if (!match) return false;
        }
      } else if (_selectedCategory == 'Tipe Masakan') {
        if (_selectedSubCategory != 'Semua') {
          final title = recipe.title.toLowerCase();
          final steps = recipe.steps.join(' ').toLowerCase();
          final sub = _selectedSubCategory.toLowerCase();

          bool match = false;
          if (sub == 'goreng' &&
              (title.contains('goreng') || steps.contains('goreng')))
            match = true;
          if (sub == 'tumis' &&
              (title.contains('tumis') || steps.contains('tumis')))
            match = true;
          if (sub == 'rebus' &&
              (title.contains('rebus') ||
                  title.contains('kuah') ||
                  title.contains('sup') ||
                  steps.contains('rebus'))) match = true;
          if (sub == 'kukus' &&
              (title.contains('kukus') || steps.contains('kukus')))
            match = true;

          if (!match) return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: C.bgBottom,
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Column(
                children: [
                  Text('REKOMENDASI', style: ts(size: 14, w: FontWeight.w700)),
                  Text('RESEP MASAKAN',
                      style: ts(size: 24, w: FontWeight.w900)),
                  const SizedBox(height: 16),

                  // 🔴 KOLOM KETIK BAHAN MANUAL
                  TextField(
                    controller: _focusController,
                    decoration: InputDecoration(
                      hintText: 'Mau masak apa? (cth: Ayam, Telur)',
                      hintStyle: ts(size: 12, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      prefixIcon: const Icon(Icons.restaurant_menu,
                          color: Colors.grey, size: 20),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 🔴 TOMBOL AI
                  ElevatedButton.icon(
                    onPressed: s.aiLoading
                        ? null
                        : () {
                            final focus = _focusController.text.trim().isEmpty
                                ? null
                                : _focusController.text.trim();
                            s.generateAi(focus: focus);
                          },
                    icon: s.aiLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.auto_awesome,
                            color: Colors.white, size: 18),
                    label: Text(
                        s.aiLoading
                            ? 'AI SEDANG MEMBUAT RESEP...'
                            : 'BUAT RESEP DENGAN AI',
                        style: ts(
                            size: 12, w: FontWeight.w800, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: C.teal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: s.aiLoading
                        ? null
                        : () {
                            final focus = _focusController.text.trim().isEmpty
                                ? null
                                : _focusController.text.trim();
                            s.generateLocalRecipes(focus: focus);
                          },
                    icon: const Icon(Icons.offline_bolt),
                    label: Text(
                      'COBA RESEP LOKAL GRATIS',
                      style: ts(size: 11, w: FontWeight.w700),
                    ),
                  ),
                  if (s.recipeNotice != null)
                    Text(
                      s.recipeNotice!,
                      textAlign: TextAlign.center,
                      style: ts(size: 11, w: FontWeight.w600, color: C.teal),
                    ),
                  if (s.aiError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      s.aiError!,
                      textAlign: TextAlign.center,
                      style: ts(size: 12, w: FontWeight.w600, color: C.red),
                    ),
                  ],
                ],
              ),
            ),

            // --- KONTEN UTAMA ---
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4))
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 600;
                      return Column(
                        children: [
                          if (isCompact)
                            SizedBox(
                                height: 76,
                                child: _buildFilterSelector(compact: true)),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!isCompact)
                                  SizedBox(
                                    width: 90,
                                    child: Container(
                                      color: Colors.grey.shade50,
                                      child:
                                          _buildFilterSelector(compact: false),
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      // Search Bar
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: TextField(
                                          controller: _searchController,
                                          onChanged: (val) => setState(
                                              () => _searchQuery = val),
                                          decoration: InputDecoration(
                                            hintText: 'Cari resep...',
                                            hintStyle: ts(
                                                size: 12, color: Colors.grey),
                                            prefixIcon: const Icon(Icons.search,
                                                size: 20, color: Colors.grey),
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 10),
                                            filled: true,
                                            fillColor: Colors.grey.shade100,
                                            border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                                borderSide: BorderSide.none),
                                          ),
                                        ),
                                      ),

                                      // Sub-Filter
                                      if (_subFilters.isNotEmpty)
                                        SizedBox(
                                          height: 40,
                                          child: ListView.separated(
                                            scrollDirection: Axis.horizontal,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12),
                                            itemCount: _subFilters.length,
                                            separatorBuilder: (_, __) =>
                                                const SizedBox(width: 8),
                                            itemBuilder: (context, index) {
                                              final sub = _subFilters[index];
                                              final isSubSelected =
                                                  _selectedSubCategory == sub;
                                              return ChoiceChip(
                                                label: Text(sub,
                                                    style: ts(
                                                        size: 10,
                                                        w: FontWeight.w700,
                                                        color: isSubSelected
                                                            ? Colors.white
                                                            : Colors.black87)),
                                                selected: isSubSelected,
                                                selectedColor: C.teal,
                                                backgroundColor:
                                                    Colors.grey.shade200,
                                                onSelected: (val) {
                                                  setState(() =>
                                                      _selectedSubCategory =
                                                          sub);
                                                },
                                              );
                                            },
                                          ),
                                        ),

                                      // 🔴 LIST RESEP 🔴
                                      Expanded(
                                        child: filteredRecipes.isEmpty
                                            ? Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(20),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      if (s.aiLoading) ...[
                                                        const CircularProgressIndicator(
                                                            color: C.teal),
                                                        const SizedBox(
                                                            height: 16),
                                                        Text(
                                                            'AI sedang memasak resep...',
                                                            style: ts(
                                                                size: 14,
                                                                w: FontWeight
                                                                    .w700,
                                                                color: C.teal)),
                                                      ] else if (s.aiError !=
                                                          null) ...[
                                                        Icon(
                                                            Icons.error_outline,
                                                            size: 50,
                                                            color: Colors
                                                                .red.shade300),
                                                        const SizedBox(
                                                            height: 12),
                                                        Text(s.aiError!,
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: ts(
                                                                size: 14,
                                                                w: FontWeight
                                                                    .w700,
                                                                color: Colors
                                                                    .red)),
                                                      ] else ...[
                                                        Icon(
                                                            Icons
                                                                .restaurant_menu,
                                                            size: 50,
                                                            color: Colors
                                                                .grey.shade300),
                                                        const SizedBox(
                                                            height: 12),
                                                        Text(
                                                            'Belum ada resep nih.',
                                                            style: ts(
                                                                size: 14,
                                                                w: FontWeight
                                                                    .w700,
                                                                color: Colors
                                                                    .grey
                                                                    .shade600)),
                                                        const SizedBox(
                                                            height: 4),
                                                        Text(
                                                            'Ketik bahan atau klik "BUAT RESEP DENGAN AI"',
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: ts(
                                                                size: 12,
                                                                color: Colors
                                                                    .grey
                                                                    .shade500)),
                                                      ]
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : ListView.separated(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                itemCount:
                                                    filteredRecipes.length,
                                                separatorBuilder: (_, __) =>
                                                    const SizedBox(height: 12),
                                                itemBuilder: (context, index) {
                                                  final recipe =
                                                      filteredRecipes[index];
                                                  return _buildRecipeCard(
                                                      context, recipe, s);
                                                },
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSelector({required bool compact}) {
    return ListView.builder(
      scrollDirection: compact ? Axis.horizontal : Axis.vertical,
      itemCount: _filters.length,
      itemBuilder: (context, index) {
        final category = _filters[index];
        final isSelected = _selectedCategory == category['name'];
        return GestureDetector(
          onTap: () => setState(() {
            _selectedCategory = category['name'];
            _selectedSubCategory = 'Semua';
          }),
          child: Container(
            width: compact ? 90 : null,
            padding:
                EdgeInsets.symmetric(vertical: compact ? 8 : 16, horizontal: 8),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              border: compact
                  ? Border(
                      bottom: BorderSide(
                          color: isSelected ? C.teal : Colors.transparent,
                          width: 3))
                  : Border(
                      left: BorderSide(
                          color: isSelected ? C.teal : Colors.transparent,
                          width: 4),
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category['icon'] as IconData,
                    color: isSelected ? C.teal : Colors.grey.shade600,
                    size: compact ? 22 : 24),
                const SizedBox(height: 4),
                Text(
                  category['name'].toUpperCase(),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ts(
                      size: compact ? 9 : 10,
                      w: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? Colors.black : Colors.grey.shade600),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 🔴 DESAIN KARTU RESEP (INI YANG KITA UBAH GAMBARNYA)
  Widget _buildRecipeCard(BuildContext context, Recipe recipe, AppState s) {
    int missingCount = 0;
    for (var ing in recipe.ingredients) {
      if (s.stockFor(ing.name) == null) missingCount++;
    }

    return InkWell(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => RecipeDetailScreen(recipe: recipe))),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🟢 GAMBAR MAKANAN (GANTI PAKE EMOJI KALAU GAGAL)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: recipe.localImageAsset == null
                  ? Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey.shade100,
                      child: Center(
                          child: Text(_getFoodEmoji(recipe.title),
                              style: const TextStyle(fontSize: 40))),
                    )
                  : Image.asset(
                      recipe.localImageAsset!,
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 90,
                        height: 90,
                        color: Colors.grey.shade100,
                        child: Center(
                          child: Text(_getFoodEmoji(recipe.title),
                              style: const TextStyle(fontSize: 40)),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),

            // Info Resep
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.title,
                      style: ts(size: 14, w: FontWeight.w900),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.timer, size: 12, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text('${recipe.minutes} Menit',
                          style: ts(
                              size: 10,
                              w: FontWeight.w600,
                              color: Colors.grey.shade600)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(4)),
                        child: Text(recipe.difficulty,
                            style: ts(
                                size: 9,
                                w: FontWeight.w800,
                                color: Colors.green.shade800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 12,
                          color: missingCount > 0 ? Colors.red : Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        missingCount > 0
                            ? '$missingCount bahan tidak ditemukan'
                            : 'Semua bahan tersedia',
                        style: ts(
                            size: 10,
                            w: FontWeight.w600,
                            color:
                                missingCount > 0 ? Colors.red : Colors.green),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  RecipeDetailScreen(recipe: recipe))),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: C.teal,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      child: Text('LIHAT RESEP',
                          style: ts(
                              size: 10,
                              w: FontWeight.w800,
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
