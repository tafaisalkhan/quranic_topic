import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/quran_models.dart';
import 'quran_foundation_service.dart';

class TopicIndexEntry {
  const TopicIndexEntry({
    required this.id,
    required this.title,
    required this.arabicName,
    required this.section,
    required this.shortIntroduction,
    required this.ayahKeys,
    required this.references,
  });

  final String id;
  final String title;
  final String arabicName;
  final String section;
  final String shortIntroduction;
  final List<String> ayahKeys;
  final List<String> references;

  factory TopicIndexEntry.fromJson(Map<String, dynamic> json) {
    return TopicIndexEntry(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      arabicName: json['arabicName'] as String? ?? '',
      section: json['section'] as String? ?? '',
      shortIntroduction: json['shortIntroduction'] as String? ?? '',
      ayahKeys: (json['ayahKeys'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      references: (json['references'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class TopicRepository {
  TopicRepository._();
  static final TopicRepository instance = TopicRepository._();

  final QuranFoundationService _api = QuranFoundationService();
  List<TopicIndexEntry>? _indexCache;

  Future<List<TopicIndexEntry>> loadIndex() async {
    if (_indexCache != null) return _indexCache!;
    final raw = await rootBundle.loadString('assets/data/topics_index.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _indexCache = list
        .map((e) => TopicIndexEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    return _indexCache!;
  }

  /// Resolves all Ayah keys for a topic from local cache or Quran Foundation API.
  Future<List<AyahReference>> loadAyahsForTopic(
    TopicIndexEntry entry, {
    String languageCode = 'en',
  }) async {
    final results = <AyahReference>[];
    for (final key in entry.ayahKeys) {
      final parts = key.split(':');
      final surah = int.tryParse(parts.first) ?? 1;
      final ayah = int.tryParse(parts.last) ?? 1;
      final data = await _api.fetchAyahByKey(key, languageCode: languageCode);
      if (data != null && (data['arabic']?.isNotEmpty ?? false)) {
        results.add(
          AyahReference(
            surahNumber: surah,
            surahName: 'Surah $surah',
            ayahNumber: ayah,
            arabicText: data['arabic']!,
            translation: data['translation'] ?? '',
            translationSource: 'Quran Foundation ($languageCode)',
            contextNote: entry.shortIntroduction,
          ),
        );
      }
    }
    return results;
  }
}
