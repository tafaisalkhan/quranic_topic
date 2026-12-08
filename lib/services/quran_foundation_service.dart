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

  /// Fetches a single Ayah by key (e.g. "2:30") with Uthmani Arabic text and English translation,
  /// caching permanently in SharedPreferences to avoid repeat API calls.
  Future<Map<String, String>?> fetchAyahByKey(String ayahKey) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'ayah_cache_$ayahKey';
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
      final uri = Uri.parse(
        '${AppConfig.quranApiBaseUrl}/verses/by_key/$ayahKey?language=en&translations=131&fields=text_uthmani',
      );
      final response = await _client.get(
        uri,
        headers: {'x-client-id': AppConfig.quranClientId},
      );
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final verse = decoded['verse'] as Map<String, dynamic>?;
      if (verse == null) return null;

      final arabic = verse['text_uthmani'] as String? ?? '';
      final translations = verse['translations'] as List<dynamic>? ?? const [];
      final translation = translations.isNotEmpty
          ? (translations.first['text'] as String? ?? '')
              .replaceAll(RegExp(r'<[^>]*>'), '')
          : '';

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
