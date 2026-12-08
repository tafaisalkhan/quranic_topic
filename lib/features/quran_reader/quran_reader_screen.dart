import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/quran_foundation_service.dart';

class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({super.key});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  final QuranFoundationService _service = QuranFoundationService();
  late Future<List<SurahSummary>> _surahsFuture;

  @override
  void initState() {
    super.initState();
    _surahsFuture = _service.fetchSurahs();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SurahSummary>>(
      future: _surahsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final surahs = snapshot.data ?? const [];
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: surahs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final surah = surahs[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.emerald,
                  foregroundColor: Colors.white,
                  child: Text('${surah.number}'),
                ),
                title: Text(surah.nameSimple),
                subtitle: Text(
                  '${surah.versesCount} Ayahs • ${surah.revelationPlace.toUpperCase()}',
                ),
                trailing: Text(
                  surah.nameArabic,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.gold,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
