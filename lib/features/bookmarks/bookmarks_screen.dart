import 'package:flutter/material.dart';
import '../../data/sample_topics.dart';
import '../../services/progress_store.dart';
import '../topics/topic_detail_screen.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProgressStore.instance,
      builder: (context, _) {
        final store = ProgressStore.instance;
        final bookmarked = sampleTopics
            .where((t) => store.isBookmarked(t.id))
            .toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.school_outlined),
                title: const Text('Learning Progress'),
                subtitle: Text(
                  '${store.completedTopicIds.length} of ${sampleTopics.length} verified topics completed',
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (bookmarked.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No bookmarked topics yet. Tap the bookmark icon on any topic.'),
                ),
              )
            else
              for (final topic in bookmarked)
                Card(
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
                ),
          ],
        );
      },
    );
  }
}
