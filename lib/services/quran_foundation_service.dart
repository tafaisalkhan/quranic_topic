import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/network/api_rate_limiter.dart';

class SurahSummary {
  const SurahSummary({
    required this.number,
    required this.nameSimple,
    required this.nameArabic,
    required this.versesCount,
    required this.revelationPlace,
  });

  final int number;
  final String nameSimple;
  final String nameArabic;
  final int versesCount;
  final String revelationPlace;

  factory SurahSummary.fromJson(Map<String, dynamic> json) {
    return SurahSummary(
      number: json['id'] as int? ?? 1,
      nameSimple: json['name_simple'] as String? ?? '',
      nameArabic: json['name_arabic'] as String? ?? '',
      versesCount: json['verses_count'] as int? ?? 0,
      revelationPlace: json['revelation_place'] as String? ?? '',
    );
  }
}

class QuranFoundationService {
  QuranFoundationService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final ApiRateLimiter _rateLimiter = ApiRateLimiter();
  static List<SurahSummary>? _cachedSurahs;
  static const String _prefsKey = 'surahs_cache_v1';

  Future<List<SurahSummary>> fetchSurahs() async {
    if (_cachedSurahs != null) {
      return _cachedSurahs!;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString(_prefsKey);
    if (savedJson != null && savedJson.isNotEmpty) {
      final chapters = jsonDecode(savedJson) as List<dynamic>;
      _cachedSurahs = chapters
          .map((e) => SurahSummary.fromJson(e as Map<String, dynamic>))
          .toList();
      return _cachedSurahs!;
    }

    if (!AppConfig.hasQuranCredentials || !_rateLimiter.canMakeRequest()) {
      return _fallbackSurahs;
    }

    try {
      final uri = Uri.parse('${AppConfig.quranApiBaseUrl}/chapters?language=en');
      final response = await _client.get(
        uri,
        headers: {'x-client-id': AppConfig.quranClientId},
      );

      if (response.statusCode != 200) {
        return _fallbackSurahs;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final chapters = decoded['chapters'] as List<dynamic>? ?? const [];
      await prefs.setString(_prefsKey, jsonEncode(chapters));
      _cachedSurahs = chapters
          .map((e) => SurahSummary.fromJson(e as Map<String, dynamic>))
          .toList();
      return _cachedSurahs!;
    } catch (_) {
      return _fallbackSurahs;
    }
  }

  int _translationIdForLanguage(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return 97; // Tafheem e Qur'an - Syed Abu Ala Maududi (Urdu)
      case 'tr':
        return 77; // Diyanet Isleri (Turkish)
      case 'id':
        return 33; // Indonesian Ministry of Religious Affairs
      case 'fr':
        return 136; // Montada Islamic Foundation (French)
      case 'es':
        return 83; // Sheikh Isa Garcia (Spanish)
      case 'en':
      default:
        return 131; // Saheeh International (English)
    }
  }

  /// Fetches a single Ayah by key (e.g. "2:30") with Uthmani Arabic text and translation
  /// in the selected language, caching permanently in SharedPreferences.
  Future<Map<String, String>?> fetchAyahByKey(
    String ayahKey, {
    String languageCode = 'en',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'ayah_cache_${languageCode}_$ayahKey';
    final saved = prefs.getString(cacheKey);
    if (saved != null && saved.isNotEmpty) {
      final decoded = jsonDecode(saved) as Map<String, dynamic>;
      return {
        'arabic': decoded['arabic'] as String? ?? '',
        'translation': decoded['translation'] as String? ?? '',
      };
    }

    if (!AppConfig.hasQuranCredentials || !_rateLimiter.canMakeRequest()) {
      return null;
    }

    try {
      final translationId = _translationIdForLanguage(languageCode);
      final uri = Uri.parse(
        '${AppConfig.quranApiBaseUrl}/verses/by_key/$ayahKey?language=$languageCode&translations=$translationId&fields=text_uthmani',
      );
      final response = await _client.get(
        uri,
        headers: {'x-client-id': AppConfig.quranClientId},
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final verse = decoded['verse'] as Map<String, dynamic>?;
        if (verse != null) {
          final arabic = verse['text_uthmani'] as String? ?? '';
          final translations = verse['translations'] as List<dynamic>? ?? const [];
          final translation = translations.isNotEmpty
              ? (translations.first['text'] as String? ?? '')
                  .replaceAll(RegExp(r'<[^>]*>'), '')
              : '';

          if (translation.isNotEmpty) {
            final result = {'arabic': arabic, 'translation': translation};
            await prefs.setString(cacheKey, jsonEncode(result));
            return result;
          }
        }
      }
    } catch (_) {}

    return _fetchFromAlQuranCloud(ayahKey, languageCode, prefs, cacheKey);
  }

  String _alQuranCloudEdition(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return 'ur.jalandhry';
      case 'tr':
        return 'tr.diyanet';
      case 'id':
        return 'id.indonesian';
      case 'fr':
        return 'fr.hamidullah';
      case 'es':
        return 'es.cortes';
      case 'ar':
        return 'ar.muyassar';
      case 'en':
      default:
        return 'en.sahih';
    }
  }

  Future<Map<String, String>?> _fetchFromAlQuranCloud(
    String ayahKey,
    String languageCode,
    SharedPreferences prefs,
    String cacheKey,
  ) async {
    try {
      final edition = _alQuranCloudEdition(languageCode);
      final uri = Uri.parse(
        'https://api.alquran.cloud/v1/ayah/$ayahKey/editions/quran-uthmani,$edition',
      );
      final response = await _client.get(uri);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'] as List<dynamic>? ?? const [];
      if (data.length < 2) return null;

      final arabic = (data[0] as Map<String, dynamic>)['text'] as String? ?? '';
      final translation =
          (data[1] as Map<String, dynamic>)['text'] as String? ?? '';
      if (arabic.isEmpty || translation.isEmpty) return null;

      final result = {'arabic': arabic, 'translation': translation};
      await prefs.setString(cacheKey, jsonEncode(result));
      return result;
    } catch (_) {
      return null;
    }
  }

  static const List<SurahSummary> _fallbackSurahs = [
    SurahSummary(
      number: 1,
      nameSimple: 'Al-Fatihah',
      nameArabic: 'الفاتحة',
      versesCount: 7,
      revelationPlace: 'makkah',
    ),
    SurahSummary(
      number: 16,
      nameSimple: 'An-Nahl',
      nameArabic: 'النحل',
      versesCount: 128,
      revelationPlace: 'makkah',
    ),
    SurahSummary(
      number: 27,
      nameSimple: 'An-Naml',
      nameArabic: 'النمل',
      versesCount: 93,
      revelationPlace: 'makkah',
    ),
  ];
}
