import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class RecipeAiService {
  static const _key = String.fromEnvironment('GEMINI_API_KEY');
  
  static const _models = ['gemini-3.8-flash'];
  static const _cacheKey = 'cached_recipes';

  static String _apiErrorMessage(http.Response response) {
    var message = '';
    try {
      final body = jsonDecode(response.body);
      final error = body is Map ? body['error'] : null;
      if (error is Map && error['message'] is String) {
        message = error['message'] as String;
      }
    } on FormatException {
      message = '';
    }

    if (response.statusCode == 429) {
      return message.isEmpty
          ? 'Kuota atau batas permintaan AI tercapai (HTTP 429). Coba lagi nanti.'
          : 'Kuota atau batas permintaan AI tercapai (HTTP 429): $message';
    }
    if (response.statusCode == 400 &&
        message.toLowerCase().contains('api key not valid')) {
      return 'API key Gemini tidak valid atau sudah dicabut. Buat key baru di '
          'Google AI Studio, lalu jalankan ulang aplikasi.';
    }
    if (response.statusCode == 403 &&
        (message.toLowerCase().contains('free tier is not available') ||
            message.toLowerCase().contains('project-unavailable'))) {
      return 'Project Gemini ini tidak memiliki akses ke free tier. Pilih '
          'project lain yang memenuhi syarat di Google AI Studio atau aktifkan '
          'billing untuk project ini.';
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      return message.isEmpty
          ? 'Akses API AI ditolak (HTTP ${response.statusCode}). Periksa izin API key.'
          : 'Akses API AI ditolak (HTTP ${response.statusCode}): $message';
    }
    return message.isEmpty
        ? 'Permintaan AI gagal (HTTP ${response.statusCode}).'
        : 'Permintaan AI gagal (HTTP ${response.statusCode}): $message';
  }

  static Future<List<Recipe>> generate(List<FoodItem> stock, {String? focus}) async {
    if (_key.isEmpty) {
      throw Exception(
        'API key Gemini belum masuk ke build. Jalankan ulang dari folder '
        'project dengan flutter run --dart-define-from-file=secrets.json.',
      );
    }
    final trimmedFocus = focus?.trim();
    final cacheKey = trimmedFocus == null || trimmedFocus.isEmpty
        ? _cacheKey
        : '$_cacheKey.${Uri.encodeComponent(trimmedFocus.toLowerCase())}';

    String prompt;
    if (trimmedFocus != null && trimmedFocus.isNotEmpty) {
      prompt = '''
User meminta resep dengan bahan utama: "$trimmedFocus".
TUGAS UTAMA: Buat 3 resep sederhana dan murah yang menggunakan "$trimmedFocus" sebagai bahan utama.
Balas HANYA JSON array dengan format:
[{"title":"","difficulty":"Mudah|Sedang|Sulit","minutes":15,"servings":2,
"ingredients":[{"name":"","qty":""}],"steps":[""],"tips":[""]}]''';
    } else {
      final stockText = (stock.toList()..sort((a, b) => a.daysLeft.compareTo(b.daysLeft)))
          .map((e) => '${e.name} (${e.amount} ${e.unit}, ${e.daysLeft} hari lagi kadaluarsa)')
          .join('; ');
      prompt = '''
Stok bahan di kulkas: $stockText.
Prioritaskan bahan yang paling cepat kadaluarsa.
Buat 3 resep sederhana dan murah.
Balas HANYA JSON array dengan format:
[{"title":"","difficulty":"Mudah|Sedang|Sulit","minutes":15,"servings":2,
"ingredients":[{"name":"","qty":""}],"steps":[""],"tips":[""]}]''';
    }

    String? lastError;
    for (final model in _models) {
      for (var attempt = 0; attempt < 2; attempt++) {
        try {
          final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent');
          
          // 🟢 KUNCI: Kirim key HANYA lewat header x-goog-api-key
          final res = await http.post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': _key,
            },
            body: jsonEncode({
              'systemInstruction': {
                'parts': [
                  {'text': 'Kamu asisten masak anak kos. ATURAN MUTLAK: 1) WAJIB jawab HANYA pakai Bahasa Indonesia. 2) DILARANG KERAS pakai bahasa Inggris. 3) SELALU ikuti perintah user.'}
                ]
              },
              'contents': [{'parts': [{'text': prompt}]}],
              'generationConfig': {
                'responseMimeType': 'application/json',
                'maxOutputTokens': 4096,
                'thinkingConfig': {'thinkingLevel': 'low'},
              },
            }),
          ).timeout(const Duration(seconds: 60));

          if (res.statusCode == 200) {
            final text = jsonDecode(res.body)['candidates'][0]['content']['parts'][0]['text'] as String;
            final list = jsonDecode(text) as List;
            final recipes = [for (var i = 0; i < list.length; i++) Recipe.fromJson(list[i] as Map<String, dynamic>, i)];

            final prefs = await SharedPreferences.getInstance();
            final listJson = list.map((e) => jsonEncode(e)).toList(); 
            await prefs.setStringList(cacheKey, listJson);

            return recipes;
          }
          
          if (res.statusCode == 429 || res.statusCode == 503) {
            if (attempt == 1) {
              throw Exception(_apiErrorMessage(res));
            }
            final retryAfter = int.tryParse(res.headers['retry-after'] ?? '');
            final waitTime = res.statusCode == 429
                ? Duration(seconds: (retryAfter ?? 10).clamp(1, 60))
                : Duration(
                    milliseconds:
                        pow(2, attempt).toInt() + Random().nextInt(1000));
            await Future.delayed(waitTime);
            continue; 
          }

          print('=== DETAIL ERROR DARI GOOGLE ===');
          print('Status: ${res.statusCode}');
          print('Body: ${res.body}');
          print('================================');
          throw Exception(_apiErrorMessage(res));

        } on TimeoutException {
          lastError =
              'Server AI tidak merespons dalam 60 detik. Periksa koneksi internet lalu coba lagi.';
          break;
        } catch (e) {
          final message = '$e';
          lastError = message.startsWith('Exception: ')
              ? message.substring('Exception: '.length)
              : message;
          print('Percobaan ke-${attempt + 1} untuk model $model gagal: $e');
          if (attempt == 1) break;
        }
      }
    }

    print('Semua model gagal. Mencoba mengambil dari cache lokal...');
    final prefs = await SharedPreferences.getInstance();
    final cachedList = prefs.getStringList(cacheKey);

    if (cachedList != null && cachedList.isNotEmpty) {
      return [
        for (var i = 0; i < cachedList.length; i++) 
          Recipe.fromJson(jsonDecode(cachedList[i]), i)
      ];
    } else {
      throw Exception(lastError ?? 'Server AI gagal merespons. Coba lagi nanti.');
    }
  }
}