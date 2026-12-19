import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config.dart';
import '../models/models.dart';
import 'notification_service.dart';
import 'local_recipe_service.dart';
import 'recipe_ai_service.dart';
import 'shelf_life.dart';

class AppState extends ChangeNotifier {
  final List<FoodItem> items = [];
  String? syncError;
  final List<Recipe> recipes = [];
  final Set<String> favorites = {};
  bool aiLoading = false;
  String? aiError;
  String? recipeNotice;
  bool notifOn = true;

  SupabaseClient get _db => Supabase.instance.client;

  Future<void> init() => load();

  Future<void> load() async {
    syncError = null;
    if (!AppConfig.ready || _db.auth.currentUser == null) {
      items.clear();
      notifyListeners();
      return;
    }
    try {
      final rows = await _db.from('stock_items').select().order('expiry');
      items
        ..clear()
        ..addAll(rows.map(_fromRow));
      for (final f in items) {
        await NotificationService.scheduleExpiry(f);
      }
    } catch (e) {
      syncError = '$e';
      debugPrint('SABI load stok gagal: $e');
    }
    notifyListeners();
  }

  FoodItem _fromRow(Map<String, dynamic> r) => FoodItem(
        id: '${r['id']}',
        name: '${r['name']}',
        amount: (r['amount'] as num).toInt(),
        unit: '${r['unit']}',
        category: '${r['category']}',
        emoji: '${r['emoji']}',
        expiry: DateTime.parse('${r['expiry']}'),
        // 🔴 PENGAMAN BUAT DATA LAMA YANG BELUM ADA created_at
        createdAt: r['created_at'] != null
            ? DateTime.parse('${r['created_at']}')
            : DateTime.now(),
      );

  List<FoodItem> get expiring => (items.where((e) => e.daysLeft <= 4).toList()
    ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft)));

  Future<void> addItem(FoodItem f) async {
    var item = f;
    if (AppConfig.ready && _db.auth.currentUser != null) {
      try {
        final row = await _db
            .from('stock_items')
            .insert({
              'user_id': _db.auth.currentUser!.id,
              'name': f.name,
              'amount': f.amount,
              'unit': f.unit,
              'category': f.category,
              'emoji': f.emoji,
              'expiry': f.expiry.toIso8601String().substring(0, 10),
            })
            .select()
            .single();
        item = _fromRow(row);
      } catch (e) {
        syncError = '$e';
        debugPrint('SABI simpan stok gagal: $e');
      }
    }
    items.add(item);
    notifyListeners();
    if (notifOn) {
      try {
        await NotificationService.scheduleExpiry(item);
      } catch (e) {
        debugPrint('SABI jadwalkan notifikasi gagal: $e');
      }
    }
  }

  Future<void> removeItem(FoodItem f) async {
    items.remove(f);
    notifyListeners();
    await NotificationService.cancel(f);
    if (AppConfig.ready && _db.auth.currentUser != null) {
      try {
        await _db.from('stock_items').delete().eq('id', f.id);
      } catch (e) {
        debugPrint('SABI hapus stok gagal: $e');
      }
    }
  }

  Future<void> updateItem(FoodItem updatedItem) async {
    if (AppConfig.ready && _db.auth.currentUser != null) {
      try {
        await _db.from('stock_items').update({
          'name': updatedItem.name,
          'amount': updatedItem.amount,
          'unit': updatedItem.unit,
          'category': updatedItem.category,
          'emoji': updatedItem.emoji,
          'expiry': updatedItem.expiry.toIso8601String().substring(0, 10),
        }).eq('id', updatedItem.id);
      } catch (e) {
        syncError = '$e';
        debugPrint('SABI update stok gagal: $e');
      }
    }

    final index = items.indexWhere((e) => e.id == updatedItem.id);
    if (index != -1) {
      items[index] = updatedItem;
      notifyListeners();
      if (notifOn) await NotificationService.scheduleExpiry(updatedItem);
    }
  }

  bool _match(String a, String b) {
    a = a.toLowerCase();
    b = b.toLowerCase();
    return a.contains(b) || b.contains(a);
  }

  FoodItem? stockFor(String ingredient) {
    final ing = ingredient.toLowerCase();
    for (final s in items) {
      if (_match(s.name, ing)) return s;
      if (ShelfLife.toEnglish(s.name) == ing) return s;
    }
    return null;
  }

  int available(Recipe r) =>
      r.ingredients.where((i) => stockFor(i.name) != null).length;

  void toggleFav(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
  }

  Future<void> generateAi({String? focus}) async {
    if (aiLoading) return;
    aiLoading = true;
    aiError = null;
    recipeNotice = null;
    recipes.removeWhere((recipe) => recipe.id.startsWith('local_'));
    notifyListeners();
    try {
      if (items.isEmpty && (focus == null || focus.trim().isEmpty)) {
        throw Exception('Stok bahan masih kosong, tambahkan dulu ya!');
      }

      final r = await RecipeAiService.generate(items, focus: focus);

      final newTitles = r.map((recipe) => recipe.title.toLowerCase()).toSet();
      recipes.removeWhere((recipe) =>
          recipe.isAi && newTitles.contains(recipe.title.toLowerCase()));
      recipes.insertAll(0, r);
      recipeNotice = null;
    } catch (e) {
      final message = '$e';
      final reason = message.startsWith('Exception: ')
          ? message.substring('Exception: '.length)
          : message;
      aiError = 'Gagal bikin resep: $reason';
    }
    aiLoading = false;
    notifyListeners();
  }

  void generateLocalRecipes({String? focus}) {
    if (aiLoading) return;
    aiError = null;
    final localRecipes =
        LocalRecipeService.recommend(stock: items, focus: focus);
    if (localRecipes.isEmpty) {
      recipeNotice = null;
      aiError = focus == null || focus.trim().isEmpty
          ? 'Belum ada resep lokal yang cocok dengan stok saat ini.'
          : 'Belum ada resep lokal untuk "$focus". Coba bahan seperti susu, telur, ikan, ayam, tahu, tempe, nasi, mi, kentang, atau wortel.';
    } else {
      recipes.removeWhere(
          (recipe) => recipe.isAi || recipe.id.startsWith('local_'));
      recipes.insertAll(0, localRecipes);
      recipeNotice = 'Resep lokal gratis (tanpa AI).';
    }
    notifyListeners();
  }
}
