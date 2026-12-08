import 'package:flutter_test/flutter_test.dart';
import 'package:quranic_topic/data/sample_topics.dart';
import 'package:quranic_topic/main.dart';
import 'package:quranic_topic/models/quran_models.dart';

void main() {
  testWidgets('App renders HomeShell', (WidgetTester tester) async {
    await tester.pumpWidget(const QuranicEncyclopediaApp());
    expect(find.text('Home'), findsWidgets);
  });

  test('All sample topics are verified and have Quranic references', () {
    expect(sampleTopics, isNotEmpty);
    for (final topic in sampleTopics) {
      expect(
        topic.status == TopicStatus.verified ||
            topic.status == TopicStatus.published,
        isTrue,
        reason: '${topic.id} must be verified or published',
      );
      expect(
        topic.ayahs,
        isNotEmpty,
        reason: '${topic.id} must cite at least one Ayah',
      );
      expect(
        topic.references,
        isNotEmpty,
        reason: '${topic.id} must list its sources',
      );
    }
  });
}
