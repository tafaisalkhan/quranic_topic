import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/sample_topics.dart';
import '../../models/quran_models.dart';
import '../../services/qaf_ai_service.dart';
import '../topics/topic_detail_screen.dart';

class AiQaScreen extends StatefulWidget {
  const AiQaScreen({super.key});

  @override
  State<AiQaScreen> createState() => _AiQaScreenState();
}

class _AiQaScreenState extends State<AiQaScreen> {
  final TextEditingController _controller = TextEditingController();
  final QafAiService _qafAiService = QafAiService();

  bool _isLoading = false;
  String? _answer;
  List<TopicDetail> _matchedTopics = const [];

  Future<void> _askQuestion() async {
    final question = _controller.text.trim();
    if (question.isEmpty) return;

    setState(() {
      _isLoading = true;
      _answer = null;
    });

    final q = question.toLowerCase();
    final matches = sampleTopics.where((topic) {
      return topic.title.toLowerCase().contains(q) ||
          topic.shortIntroduction.toLowerCase().contains(q) ||
          topic.explicitQuranicStatement.toLowerCase().contains(q) ||
          topic.ayahs.any((a) => a.translation.toLowerCase().contains(q));
    }).toList();

    if (matches.isEmpty) {
      setState(() {
        _isLoading = false;
        _matchedTopics = const [];
        _answer =
            'Evidence needs verification: no matching verified topic was found in the current catalog for "$question".';
      });
      return;
    }

    final snippets = matches.map((t) {
      final refs = t.ayahs.map((a) => '${a.surahName} ${a.key}: ${a.translation}').join(' | ');
      return '${t.title} — ${t.explicitQuranicStatement} [$refs]';
    }).toList();

    final aiResponse = await _qafAiService.askVerifiedQuestion(
      question: question,
      verifiedContextSnippets: snippets,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _matchedTopics = matches;
      _answer = aiResponse;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask Quranic Encyclopedia (Verified AI)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Ask a question (e.g. "ant", "bee", "arrogance", "Jannah")...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _isLoading ? null : _askQuestion,
                ),
              ),
              onSubmitted: (_) => _askQuestion(),
            ),
            const SizedBox(height: 16),
            if (_isLoading) const LinearProgressIndicator(),
            if (_answer != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Source-Grounded Answer',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.emerald,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_answer!),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_matchedTopics.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _matchedTopics.length,
                  itemBuilder: (context, index) {
                    final topic = _matchedTopics[index];
                    return Card(
                      child: ListTile(
                        title: Text(topic.title),
                        subtitle: Text(
                          'Sources: ${topic.ayahs.map((a) => a.key).join(', ')}',
                        ),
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
        ),
      ),
    );
  }
}
