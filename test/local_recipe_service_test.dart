import 'package:flutter_test/flutter_test.dart';
import 'package:sabi/services/local_recipe_service.dart';
import 'package:sabi/models/models.dart';

void main() {
  group('LocalRecipeService.recommend', () {
    test('returns clearly local recipes for a focused ingredient', () {
      final recipes = LocalRecipeService.recommend(focus: 'susu');

      expect(recipes, isNotEmpty);
      expect(
        recipes.every((recipe) =>
            recipe.id.startsWith('local_') &&
            recipe.ingredients.any((ingredient) =>
                ingredient.name.toLowerCase().contains('susu'))),
        isTrue,
      );
    });

    test('returns no results for an unsupported focused ingredient', () {
      expect(
        LocalRecipeService.recommend(focus: 'buah naga'),
        isEmpty,
      );
    });

    test('includes local recipes for carrots', () {
      final recipes = LocalRecipeService.recommend(focus: 'wortel');

      expect(recipes, isNotEmpty);
      expect(
        recipes.every((recipe) => recipe.ingredients
            .any((ingredient) => ingredient.name.toLowerCase() == 'wortel')),
        isTrue,
      );
    });

    test('matches recipes against available stock', () {
      final stock = [
        FoodItem(
          id: '1',
          name: 'Ikan kembung',
          amount: 1,
          unit: 'ekor',
          category: 'Protein',
          emoji: '🐟',
          expiry: DateTime.now().add(const Duration(days: 1)),
          createdAt: DateTime.now(),
        ),
      ];

      final recipes = LocalRecipeService.recommend(stock: stock);

      expect(recipes, isNotEmpty);
      expect(
        recipes.every((recipe) => recipe.ingredients
            .any((ingredient) => ingredient.name.toLowerCase() == 'ikan')),
        isTrue,
      );
    });
  });
}
