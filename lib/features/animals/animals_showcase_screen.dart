import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/animals_topics.dart';
import '../../models/quran_models.dart';
import '../topics/topic_detail_screen.dart';

enum AnimalFilter { all, birds, insects, sea }

class AnimalsShowcaseScreen extends StatefulWidget {
  const AnimalsShowcaseScreen({super.key});

  @override
  State<AnimalsShowcaseScreen> createState() => _AnimalsShowcaseScreenState();
}

class _AnimalsShowcaseScreenState extends State<AnimalsShowcaseScreen> {
  AnimalFilter _filter = AnimalFilter.all;

  List<TopicDetail> get _filteredTopics {
    switch (_filter) {
      case AnimalFilter.all:
        return animalsTopics;
      case AnimalFilter.birds:
        return animalsTopics
            .where((t) => t.id.contains('hoopoe') || t.id.contains('crow'))
            .toList();
      case AnimalFilter.insects:
        return animalsTopics
            .where((t) =>
                t.id.contains('ant') ||
                t.id.contains('bee') ||
                t.id.contains('spider'))
            .toList();
      case AnimalFilter.sea:
        return animalsTopics.where((t) => t.id.contains('fish')).toList();
    }
  }

  String _imageAssetForTopic(String id) {
    if (id.contains('ant')) return 'assets/images/card_ant.png';
    if (id.contains('bee')) return 'assets/images/card_bee.png';
    if (id.contains('hoopoe')) return 'assets/images/card_hoopoe.png';
    if (id.contains('crow')) return 'assets/images/card_crow.png';
    if (id.contains('spider')) return 'assets/images/card_spider.png';
    return 'assets/images/card_fish.png';
  }

  IconData _iconForTopic(String id) {
    if (id.contains('hoopoe') || id.contains('crow')) return Icons.flutter_dash;
    if (id.contains('fish')) return Icons.water;
    return Icons.bug_report_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final topics = _filteredTopics;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.emerald, Color(0xFF0A3F34)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.emerald.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.gold.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.gold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Text(
                          'VERIFIED QURANIC CATALOG',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.gold,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Flexible(
                      child: Text(
                        'الحيوانات والطيور',
                        textDirection: TextDirection.rtl,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.gold,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Animals, Birds & Insects in the Quran',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore every creature mentioned in the Holy Quran with exact Surah:Ayah references, context, and scholarly tafsir.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final f in AnimalFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.name.toUpperCase()),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final topic = topics[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 240 + (index * 50)),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: _AnimalShowcaseCard(
                      topic: topic,
                      icon: _iconForTopic(topic.id),
                      imageAsset: _imageAssetForTopic(topic.id),
                      pastelColor: Theme.of(context).cardColor,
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
                );
              },
              childCount: topics.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimalShowcaseCard extends StatefulWidget {
  const _AnimalShowcaseCard({
    required this.topic,
    required this.icon,
    required this.imageAsset,
    required this.pastelColor,
    required this.onTap,
  });

  final TopicDetail topic;
  final IconData icon;
  final String imageAsset;
  final Color pastelColor;
  final VoidCallback onTap;

  @override
  State<_AnimalShowcaseCard> createState() => _AnimalShowcaseCardState();
}

class _AnimalShowcaseCardState extends State<_AnimalShowcaseCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ayahCount = widget.topic.ayahs.length;
    final ayahKey =
        widget.topic.ayahs.isNotEmpty ? widget.topic.ayahs.first.key : '';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          color: widget.pastelColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.topic.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.inkDark,
                        ),
                      ),
                      Text(
                        '$ayahCount ${ayahCount == 1 ? 'verse' : 'verses'} • $ayahKey',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.inkMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        widget.imageAsset,
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Icon(widget.icon, size: 34, color: AppTheme.emerald),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.topic.arabicName,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.emerald,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
