import '../models/models.dart';

class LocalRecipeService {
  static final _recipes = <Recipe>[
    Recipe(
      id: 'local_susu_pancake',
      title: 'Pancake Susu Sederhana',
      difficulty: 'Mudah',
      minutes: 15,
      servings: 2,
      ingredients: [
        Ingredient('Susu', '150 ml'),
        Ingredient('Tepung terigu', '100 g'),
        Ingredient('Telur', '1 butir'),
        Ingredient('Gula', '1 sdm'),
        Ingredient('Minyak', 'secukupnya'),
      ],
      steps: [
        'Campur susu, tepung, telur, dan gula sampai adonan rata.',
        'Panaskan sedikit minyak di wajan dengan api kecil.',
        'Tuang adonan, masak sampai bagian bawah kecokelatan, lalu balik sampai matang.',
      ],
      tips: ['Jika tidak ada gula, boleh dilewati.'],
    ),
    Recipe(
      id: 'local_susu_telur',
      title: 'Telur Orak-arik Susu',
      difficulty: 'Mudah',
      minutes: 10,
      servings: 1,
      ingredients: [
        Ingredient('Telur', '2 butir'),
        Ingredient('Susu', '2 sdm'),
        Ingredient('Garam', 'secukupnya'),
        Ingredient('Margarin', '1 sdt'),
      ],
      steps: [
        'Kocok telur bersama susu dan sedikit garam.',
        'Lelehkan margarin di wajan dengan api kecil.',
        'Tuang telur dan aduk perlahan sampai matang dan tidak cair.',
      ],
      tips: ['Aduk terus dengan api kecil agar telur tetap lembut.'],
    ),
    Recipe(
      id: 'local_susu_pisang',
      title: 'Pisang Susu Hangat',
      difficulty: 'Mudah',
      minutes: 8,
      servings: 1,
      ingredients: [
        Ingredient('Susu', '200 ml'),
        Ingredient('Pisang', '1 buah'),
        Ingredient('Madu atau gula', 'secukupnya, opsional'),
      ],
      steps: [
        'Kupas dan lumatkan pisang di dalam mangkuk.',
        'Hangatkan susu tanpa perlu mendidih.',
        'Tuang susu ke pisang, lalu aduk. Tambahkan madu atau gula jika ada.',
      ],
      tips: ['Bisa dimakan sebagai sarapan ringan atau camilan.'],
    ),
    Recipe(
      id: 'local_ikan_kecap',
      title: 'Ikan Masak Kecap',
      difficulty: 'Mudah',
      minutes: 25,
      servings: 2,
      ingredients: [
        Ingredient('Ikan', '2 potong'),
        Ingredient('Kecap manis', '2 sdm'),
        Ingredient('Bawang putih', '2 siung'),
        Ingredient('Minyak', '1 sdm'),
        Ingredient('Air', '100 ml'),
      ],
      steps: [
        'Bersihkan ikan dan potong bawang putih.',
        'Panaskan minyak, lalu tumis bawang putih sampai harum.',
        'Masukkan ikan, kecap, dan air. Tutup dan masak sampai ikan matang sempurna.',
      ],
      tips: [
        'Pastikan bagian dalam ikan matang dan mudah terurai dengan garpu.'
      ],
    ),
    Recipe(
      id: 'local_sup_ikan',
      title: 'Sup Ikan Tomat',
      difficulty: 'Mudah',
      minutes: 25,
      servings: 2,
      ingredients: [
        Ingredient('Ikan', '2 potong'),
        Ingredient('Tomat', '1 buah'),
        Ingredient('Bawang putih', '2 siung'),
        Ingredient('Air', '400 ml'),
        Ingredient('Garam', 'secukupnya'),
      ],
      steps: [
        'Didihkan air bersama bawang putih dan tomat yang sudah dipotong.',
        'Masukkan ikan dan sedikit garam.',
        'Masak sampai ikan matang sempurna, lalu koreksi rasa.',
      ],
      tips: ['Jangan mengaduk ikan terlalu kuat agar tidak hancur.'],
    ),
    Recipe(
      id: 'local_nasi_goreng_telur',
      title: 'Nasi Goreng Telur',
      difficulty: 'Mudah',
      minutes: 12,
      servings: 1,
      ingredients: [
        Ingredient('Nasi', '1 piring'),
        Ingredient('Telur', '1 butir'),
        Ingredient('Bawang putih', '1 siung'),
        Ingredient('Kecap manis', '1 sdm'),
        Ingredient('Minyak', '1 sdm'),
      ],
      steps: [
        'Panaskan minyak dan tumis bawang putih sampai harum.',
        'Masukkan telur, lalu orak-arik sampai matang.',
        'Tambahkan nasi dan kecap, lalu aduk sampai panas merata.',
      ],
      tips: ['Gunakan nasi dingin agar nasi goreng tidak lembek.'],
    ),
    Recipe(
      id: 'local_mi_telur',
      title: 'Mi Telur Praktis',
      difficulty: 'Mudah',
      minutes: 12,
      servings: 1,
      ingredients: [
        Ingredient('Mi', '1 porsi'),
        Ingredient('Telur', '1 butir'),
        Ingredient('Sayur', 'segenggam, opsional'),
      ],
      steps: [
        'Rebus mi sesuai petunjuk kemasan.',
        'Masukkan telur dan sayur, lalu masak sampai telur matang.',
        'Tiriskan atau sajikan berkuah sesuai selera.',
      ],
      tips: ['Bumbui secukupnya sesuai bumbu yang tersedia.'],
    ),
    Recipe(
      id: 'local_tempe_kecap',
      title: 'Tempe Kecap Sederhana',
      difficulty: 'Mudah',
      minutes: 15,
      servings: 2,
      ingredients: [
        Ingredient('Tempe', '1 papan kecil'),
        Ingredient('Kecap manis', '2 sdm'),
        Ingredient('Bawang merah', '2 siung'),
        Ingredient('Air', '100 ml'),
        Ingredient('Minyak', '1 sdm'),
      ],
      steps: [
        'Potong tempe dan iris bawang merah.',
        'Tumis bawang dengan minyak sampai harum, lalu masukkan tempe.',
        'Tambahkan kecap dan air. Masak sampai air menyusut dan tempe matang.',
      ],
      tips: ['Tambahkan cabai jika suka pedas.'],
    ),
    Recipe(
      id: 'local_tahu_telur',
      title: 'Tahu Telur Sederhana',
      difficulty: 'Mudah',
      minutes: 15,
      servings: 1,
      ingredients: [
        Ingredient('Tahu', '2 potong'),
        Ingredient('Telur', '1 butir'),
        Ingredient('Garam', 'secukupnya'),
        Ingredient('Minyak', '1 sdm'),
      ],
      steps: [
        'Hancurkan tahu, lalu campur dengan telur dan sedikit garam.',
        'Panaskan minyak di wajan.',
        'Tuang adonan dan masak kedua sisi sampai matang.',
      ],
      tips: ['Potong kecil agar bagian tengah lebih cepat matang.'],
    ),
    Recipe(
      id: 'local_kentang_telur',
      title: 'Tumis Kentang Telur',
      difficulty: 'Mudah',
      minutes: 20,
      servings: 2,
      ingredients: [
        Ingredient('Kentang', '2 buah'),
        Ingredient('Telur', '1 butir'),
        Ingredient('Bawang putih', '1 siung'),
        Ingredient('Minyak', '1 sdm'),
        Ingredient('Garam', 'secukupnya'),
      ],
      steps: [
        'Kupas kentang, potong dadu kecil, lalu rebus sampai hampir empuk.',
        'Tumis bawang putih dengan minyak, kemudian masukkan kentang.',
        'Tambahkan telur dan garam, lalu aduk sampai telur matang.',
      ],
      tips: ['Potongan kentang kecil membuatnya lebih cepat matang.'],
    ),
    Recipe(
      id: 'local_wortel_telur',
      title: 'Tumis Wortel Telur',
      difficulty: 'Mudah',
      minutes: 15,
      servings: 2,
      ingredients: [
        Ingredient('Wortel', '2 buah'),
        Ingredient('Telur', '1 butir'),
        Ingredient('Bawang putih', '1 siung'),
        Ingredient('Air', '2 sdm'),
        Ingredient('Minyak', '1 sdm'),
        Ingredient('Garam', 'secukupnya'),
      ],
      steps: [
        'Kupas wortel dan iris tipis agar cepat matang.',
        'Tumis bawang putih dengan minyak sampai harum, lalu masukkan wortel dan air.',
        'Masak sampai wortel empuk, masukkan telur dan garam, lalu aduk sampai telur matang.',
      ],
      tips: ['Tambahkan sedikit air lagi jika wortel belum empuk.'],
    ),
    Recipe(
      id: 'local_sup_wortel',
      title: 'Sup Wortel Kentang',
      difficulty: 'Mudah',
      minutes: 20,
      servings: 2,
      ingredients: [
        Ingredient('Wortel', '1 buah'),
        Ingredient('Kentang', '1 buah'),
        Ingredient('Bawang putih', '1 siung'),
        Ingredient('Air', '500 ml'),
        Ingredient('Garam', 'secukupnya'),
      ],
      steps: [
        'Kupas dan potong wortel serta kentang menjadi ukuran kecil.',
        'Didihkan air bersama bawang putih dan sedikit garam.',
        'Masukkan kentang dan wortel, lalu masak sampai keduanya empuk.',
      ],
      tips: ['Potong sayuran dengan ukuran serupa agar matang merata.'],
    ),
    Recipe(
      id: 'local_ayam_kecap',
      title: 'Ayam Kecap Rumahan',
      difficulty: 'Mudah',
      minutes: 30,
      servings: 2,
      ingredients: [
        Ingredient('Ayam', '250 g'),
        Ingredient('Kecap manis', '2 sdm'),
        Ingredient('Bawang putih', '2 siung'),
        Ingredient('Air', '150 ml'),
        Ingredient('Minyak', '1 sdm'),
      ],
      steps: [
        'Potong ayam menjadi bagian kecil dan iris bawang putih.',
        'Tumis bawang putih, masukkan ayam, lalu aduk sampai permukaannya berubah warna.',
        'Tambahkan kecap dan air. Tutup dan masak sampai ayam matang sempurna.',
      ],
      tips: ['Pastikan bagian dalam ayam matang sebelum disajikan.'],
    ),
    Recipe(
      id: 'local_tumis_sayur',
      title: 'Tumis Sayur Praktis',
      difficulty: 'Mudah',
      minutes: 12,
      servings: 2,
      ingredients: [
        Ingredient('Sayur', '2 genggam'),
        Ingredient('Bawang putih', '1 siung'),
        Ingredient('Air', '2 sdm'),
        Ingredient('Minyak', '1 sdm'),
        Ingredient('Garam', 'secukupnya'),
      ],
      steps: [
        'Cuci dan potong sayuran.',
        'Tumis bawang putih dengan minyak sampai harum.',
        'Masukkan sayur, air, dan garam. Masak sampai sayur matang sesuai selera.',
      ],
      tips: ['Masukkan sayuran yang keras lebih dulu.'],
    ),
  ];

  static List<Recipe> recommend({
    List<FoodItem> stock = const [],
    String? focus,
  }) {
    final terms = (focus ?? '')
        .split(RegExp(r'[,;+]'))
        .map((term) => term.trim().toLowerCase())
        .where((term) => term.isNotEmpty)
        .toList();

    if (terms.isNotEmpty) {
      return _recipes
          .where((recipe) => terms.any((term) => _matchesRecipe(recipe, term)))
          .take(6)
          .toList();
    }

    if (stock.isEmpty) return [];

    final matches = _recipes
        .where((recipe) => _stockScore(recipe, stock) > 0)
        .toList()
      ..sort((a, b) => _stockScore(b, stock).compareTo(_stockScore(a, stock)));
    return matches.take(6).toList();
  }

  static bool _matchesRecipe(Recipe recipe, String term) =>
      recipe.title.toLowerCase().contains(term) ||
      recipe.ingredients.any((ingredient) => _matches(ingredient.name, term));

  static int _stockScore(Recipe recipe, List<FoodItem> stock) =>
      recipe.ingredients
          .where((ingredient) =>
              stock.any((item) => _matches(ingredient.name, item.name)))
          .length;

  static bool _matches(String first, String second) {
    final a = first.toLowerCase().trim();
    final b = second.toLowerCase().trim();
    return a.contains(b) || b.contains(a);
  }
}
