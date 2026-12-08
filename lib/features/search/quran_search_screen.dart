import 'package:flutter/material.dart';
import '../../data/sample_topics.dart';
import '../../models/quran_models.dart';
import '../topics/topic_detail_screen.dart';

class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  String _query = '';

  List<TopicDetail> get _results {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return sampleTopics;
    return sampleTopics.where((topic) {
      final inTitle = topic.title.toLowerCase().contains(q);
      final inArabic = topic.arabicName.contains(_query.trim());
      final inIntro = topic.shortIntroduction.toLowerCase().contains(q);
      final inAyah = topic.ayahs.any(
        (a) =>
            a.key.contains(q) ||
            a.surahName.toLowerCase().contains(q) ||
            a.translation.toLowerCase().contains(q),
      );
      return inTitle || inArabic || inIntro || inAyah;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search topics, Arabic, Surah:Ayah (e.g. 27:18), or keywords...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(child: Text('No matching verified topics found.'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final topic = results[index];
                    return Card(
                      child: ListTile(
                        title: Text(topic.title),
                        subtitle: Text(topic.shortIntroduction),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TopicDetailScreen(topic: topic),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
