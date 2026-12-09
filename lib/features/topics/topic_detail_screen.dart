import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/localization/app_locale.dart';
import '../../core/theme/app_theme.dart';
import '../../models/quran_models.dart';
import '../../services/progress_store.dart';
import '../../services/quran_audio_service.dart';
import '../../services/settings_store.dart';
import '../../services/topic_repository.dart';

class TopicDetailScreen extends StatefulWidget {
  const TopicDetailScreen({super.key, required this.topic});

  final TopicDetail topic;

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen> {
  final PageController _ayahPageController = PageController();
  int _currentAyahIndex = 0;
  late List<AyahReference> _ayahs;

  @override
  void initState() {
    super.initState();
    _ayahs = List<AyahReference>.from(widget.topic.ayahs);
    _loadMoreAyahsFromJson();
  }

  Future<void> _loadMoreAyahsFromJson() async {
    try {
      final langCode = SettingsStore.instance.language.code;
      final index = await TopicRepository.instance.loadIndex();
      final match = index.where((e) => e.id == widget.topic.id).toList();
      if (match.isEmpty) return;

      final fetched = await TopicRepository.instance.loadAyahsForTopic(
        match.first,
        languageCode: langCode,
      );
      if (!mounted || fetched.isEmpty) return;

      if (langCode != 'en') {
        setState(() => _ayahs = fetched);
        return;
      }

      final existingKeys = _ayahs.map((a) => a.key).toSet();
      final merged = [..._ayahs];
      for (final a in fetched) {
        if (!existingKeys.contains(a.key)) {
          merged.add(a);
        }
      }
      if (merged.length > _ayahs.length) {
        setState(() => _ayahs = merged);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _ayahPageController.dispose();
    super.dispose();
  }

  TopicDetail get topic => widget.topic;

  @override
  Widget build(BuildContext context) {
    ProgressStore.instance.markCompleted(topic.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(topic.title),
        actions: [
          ListenableBuilder(
            listenable: ProgressStore.instance,
            builder: (context, _) {
              final saved = ProgressStore.instance.isBookmarked(topic.id);
              return IconButton(
                tooltip: saved ? 'Remove Bookmark' : 'Bookmark Topic',
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                onPressed: () => ProgressStore.instance.toggleBookmark(topic.id),
              );
            },
          ),
          IconButton(
            tooltip: 'Share to Facebook / Instagram',
            icon: const Icon(Icons.share),
            onPressed: () {
              final ayah = topic.ayahs.isNotEmpty ? topic.ayahs.first : null;
              final verseText = ayah != null
                  ? '\n\n${ayah.arabicText}\n"${ayah.translation}"\n— Surah ${ayah.surahName} (${ayah.key})'
                  : '';
              Share.share(
                '${topic.title} (${topic.arabicName})\n${topic.shortIntroduction}$verseText',
                subject: topic.title,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          topic.title,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      Text(
                        topic.arabicName,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text('Status: ${topic.status.name.toUpperCase()}'),
                    avatar: const Icon(Icons.verified_outlined, size: 18),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    topic.shortIntroduction,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: AppStrings.get(SettingsStore.instance.language, 'whatQuranSays'),
            child: Text(topic.explicitQuranicStatement),
          ),
          // E, F, G: All Related Ayah Cards (1 card per Ayah)
          if (_ayahs.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '${AppStrings.get(SettingsStore.instance.language, 'relatedAyahs')} (${_ayahs.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.emerald,
                  ),
            ),
            for (final ayah in _ayahs) ...[
              const SizedBox(height: 10),
              ListenableBuilder(
                listenable: Listenable.merge([
                  QuranAudioService.instance,
                  SettingsStore.instance,
                  ProgressStore.instance,
                ]),
                builder: (context, _) {
                  final audio = QuranAudioService.instance;
                  final isPlaying = audio.playingAyahKey == ayah.key;
                  final isSaved = ProgressStore.instance.isBookmarked(topic.id);

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isPlaying
                            ? AppTheme.emerald
                            : AppTheme.gold.withValues(alpha: 0.25),
                        width: isPlaying ? 1.8 : 1.0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isPlaying && audio.activeWordIndex != null)
                            RichText(
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                              text: TextSpan(
                                children: [
                                  for (var w = 0;
                                      w < ayah.arabicText.split(' ').length;
                                      w++)
                                    TextSpan(
                                      text: '${ayah.arabicText.split(' ')[w]} ',
                                      style: AppTheme.arabicAyahStyle.copyWith(
                                        fontSize: SettingsStore.instance.arabicFontSize,
                                        color: w == audio.activeWordIndex
                                            ? AppTheme.gold
                                            : AppTheme.emerald,
                                        backgroundColor: w == audio.activeWordIndex
                                            ? AppTheme.gold.withValues(alpha: 0.18)
                                            : null,
                                      ),
                                    ),
                                  TextSpan(
                                    text: '﴿${ayah.ayahNumber}﴾',
                                    style: AppTheme.arabicAyahStyle.copyWith(
                                      fontSize: SettingsStore.instance.arabicFontSize,
                                      color: AppTheme.emerald,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              '${ayah.arabicText} ﴿${ayah.ayahNumber}﴾',
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                              style: AppTheme.arabicAyahStyle.copyWith(
                                fontSize: SettingsStore.instance.arabicFontSize,
                                color: isPlaying ? AppTheme.emerald : null,
                              ),
                            ),
                          const Divider(height: 20),
                          Text(
                            'Surah ${ayah.surahName} • Verse ${ayah.ayahNumber} (${ayah.key})',
                            style: const TextStyle(
                              color: AppTheme.emerald,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ayah.translation,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${ayah.translationSource} • ${ayah.contextNote}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                tooltip: isPlaying ? 'Pause' : 'Play Recitation',
                                icon: Icon(
                                  isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: AppTheme.emerald,
                                ),
                                onPressed: () async {
                                  await audio.toggleAyahRecitation(ayah.key);
                                  if (audio.lastError != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Audio error: ${audio.lastError}')),
                                    );
                                  }
                                },
                              ),
                              IconButton(
                                tooltip: 'Bookmark',
                                icon: Icon(
                                  isSaved ? Icons.favorite : Icons.favorite_border,
                                  color: isSaved ? AppTheme.emerald : null,
                                ),
                                onPressed: () => ProgressStore.instance
                                    .toggleBookmark(topic.id),
                              ),
                              IconButton(
                                tooltip: 'Share',
                                icon: const Icon(
                                  Icons.share_outlined,
                                  color: AppTheme.emerald,
                                ),
                                onPressed: () {
                                  Share.share(
                                    '${ayah.arabicText}\n"${ayah.translation}"\n— Surah ${ayah.surahName} (${ayah.key})',
                                    subject: topic.title,
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
          const SizedBox(height: 12),
          Card(
            child: ExpansionTile(
              initiallyExpanded: true,
              title: Text(AppStrings.get(SettingsStore.instance.language, 'detailedExplanation')),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [Text(topic.detailedExplanation)],
            ),
          ),
          if (topic.tafsirNotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: ExpansionTile(
                title: Text(AppStrings.get(SettingsStore.instance.language, 'tafsir')),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  for (final tafsir in topic.tafsirNotes)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${tafsir.sourceName} (${tafsir.author})'),
                      subtitle: Text(tafsir.summary),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          _SectionCard(
            title: AppStrings.get(SettingsStore.instance.language, 'mainLessons'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final lesson in topic.mainLessons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $lesson'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: AppStrings.get(SettingsStore.instance.language, 'practicalApplication'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in topic.practicalApplication)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $item'),
                  ),
              ],
            ),
          ),
          if (topic.commonQuestions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: ExpansionTile(
                title: const Text('Common Questions'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  for (final qa in topic.commonQuestions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            qa.key,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(qa.value),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          _SectionCard(
            title: AppStrings.get(SettingsStore.instance.language, 'references'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final ref in topic.references)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $ref'),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: QuranAudioService.instance,
        builder: (context, _) {
          final audio = QuranAudioService.instance;
          if (audio.playingAyahKey == null) return const SizedBox.shrink();
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              border: Border(
                top: BorderSide(color: AppTheme.emerald.withValues(alpha: 0.2)),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      topic.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Verse ${audio.playingAyahKey}',
                      style: const TextStyle(color: AppTheme.emerald),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const LinearProgressIndicator(
                  color: AppTheme.emerald,
                  minHeight: 3,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.pause_rounded, color: AppTheme.emerald),
                      onPressed: audio.stop,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCorrectionDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report Reference Correction'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Describe the verse, translation, or tafsir correction...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final note = controller.text.trim();
              if (note.isNotEmpty) {
                ProgressStore.instance.submitCorrection(topic.id, note);
              }
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Correction submitted for review.')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
