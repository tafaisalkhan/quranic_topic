import 'package:flutter/material.dart';
import '../../core/localization/app_locale.dart';
import '../../core/theme/app_theme.dart';
import '../../data/sample_topics.dart';
import '../../models/quran_models.dart';
import '../ai_qa/ai_qa_screen.dart';
import '../animals/animals_showcase_screen.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../quran_reader/quran_reader_screen.dart';
import '../search/quran_search_screen.dart';
import '../settings/settings_screen.dart';
import '../../core/localization/app_locale.dart';
import '../../services/settings_store.dart';
import '../topics/topic_detail_screen.dart';
import '../../services/quran_audio_service.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.language,
    required this.onChangeLanguage,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onChangeLanguage;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _DashboardCategoriesView(),
      const BookmarksScreen(),
      SettingsScreen(
        language: widget.language,
        onChangeLanguage: widget.onChangeLanguage,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    final titles = [
      AppStrings.get(widget.language, 'appTitle'),
      AppStrings.get(widget.language, 'favorites'),
      AppStrings.get(widget.language, 'settings'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tabIndex]),
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.emerald,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard_outlined, size: 22),
            activeIcon: const Icon(Icons.dashboard_rounded, size: 22),
            label: AppStrings.get(widget.language, 'dashboard'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border, size: 22),
            activeIcon: const Icon(Icons.favorite, size: 22),
            label: AppStrings.get(widget.language, 'favorites'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined, size: 22),
            activeIcon: const Icon(Icons.settings, size: 22),
            label: AppStrings.get(widget.language, 'settings'),
          ),
        ],
      ),
    );
  }
}

class _DashboardCategoriesView extends StatelessWidget {
  const _DashboardCategoriesView();

  static const List<Color> _pastels = [
    Color(0xFFE6F4F1), // Mint
    Color(0xFFEDE9FE), // Lavender
    Color(0xFFFEF3C7), // Warm Sand
    Color(0xFFE0F2FE), // Sky Blue
    Color(0xFFFCE7F3), // Soft Rose
    Color(0xFFDCFCE7), // Soft Green
  ];

  static const List<Color> _accentColors = [
    Color(0xFF0F5E4D), // Deep Emerald
    Color(0xFF4C1D95), // Deep Indigo
    Color(0xFF92400E), // Warm Amber-Brown
    Color(0xFF075985), // Deep Ocean Blue
    Color(0xFF831843), // Deep Plum
    Color(0xFF166534), // Forest Green
  ];

  static const List<Color> _darkAccentColors = [
    Color(0xFF6EE7B7), // Bright Mint
    Color(0xFFC4B5FD), // Bright Lavender
    Color(0xFFFCD34D), // Bright Gold
    Color(0xFF7DD3FC), // Bright Sky
    Color(0xFFF9A8D4), // Bright Rose
    Color(0xFF86EFAC), // Bright Green
  ];

  IconData _iconForSection(AppSection section) {
    switch (section) {
      case AppSection.animalsAndBirds:
        return Icons.flutter_dash_rounded;
      case AppSection.people:
        return Icons.diversity_3_rounded;
      case AppSection.prophets:
        return Icons.mosque_rounded;
      case AppSection.plantsAndNature:
        return Icons.park_rounded;
      case AppSection.allahNames:
        return Icons.brightness_7_rounded;
      case AppSection.examples:
        return Icons.balance_rounded;
      case AppSection.morality:
        return Icons.volunteer_activism_rounded;
      case AppSection.jannah:
        return Icons.park_outlined;
      case AppSection.jahannam:
        return Icons.local_fire_department_rounded;
      case AppSection.angels:
        return Icons.auto_awesome_rounded;
      case AppSection.iblees:
        return Icons.warning_amber_rounded;
      case AppSection.jinn:
        return Icons.nights_stay_rounded;
      case AppSection.stories:
        return Icons.history_edu_rounded;
      case AppSection.obligations:
        return Icons.check_circle_outline_rounded;
      case AppSection.prohibitions:
        return Icons.block_rounded;
      case AppSection.quranicLaws:
        return Icons.gavel_rounded;
      case AppSection.guidance:
        return Icons.explore_rounded;
      case AppSection.dailyLearning:
        return Icons.lightbulb_rounded;
      default:
        return Icons.auto_stories_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = AppSection.values
        .where((s) =>
            s != AppSection.home &&
            s != AppSection.exploreTopics &&
            s != AppSection.quranReader &&
            s != AppSection.search &&
            s != AppSection.bookmarks &&
            s != AppSection.dailyLearning &&
            s != AppSection.guidance &&
            s != AppSection.morality &&
            s != AppSection.examples &&
            s != AppSection.finalProphet &&
            s != AppSection.allahNames)
        .toList();

    final dailyAyahs = sampleTopics
        .expand((t) => t.ayahs)
        .take(10)
        .toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: _DailyAyahCarousel(ayahs: dailyAyahs),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Text(
              AppStrings.get(SettingsStore.instance.language, 'exploreCategories'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.85,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final section = categories[index];
              final count = sampleTopics.where((t) => t.section == section).length;
              final pastel = _pastels[index % _pastels.length];
              final accent = isDark
                  ? _darkAccentColors[index % _darkAccentColors.length]
                  : _accentColors[index % _accentColors.length];

              return Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B2E29) : pastel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: accent.withValues(alpha: isDark ? 0.45 : 0.22),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.07),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _SectionPage(section: section),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            section.arabicTitle,
                            textDirection: TextDirection.rtl,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          child: Text(
                            AppStrings.sectionTitle(
                              SettingsStore.instance.language,
                              section.name,
                              section.title,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DailyAyahCarousel extends StatefulWidget {
  const _DailyAyahCarousel({required this.ayahs});

  final List<AyahReference> ayahs;

  @override
  State<_DailyAyahCarousel> createState() => _DailyAyahCarouselState();
}

class _DailyAyahCarouselState extends State<_DailyAyahCarousel> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.ayahs.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            itemCount: widget.ayahs.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final ayah = widget.ayahs[index];
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(18),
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
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ayah of the Day (${index + 1}/${widget.ayahs.length})',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              'Surah ${ayah.surahName} • ${ayah.key}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        ListenableBuilder(
                          listenable: QuranAudioService.instance,
                          builder: (context, _) {
                            final audio = QuranAudioService.instance;
                            final isPlaying = audio.playingAyahKey == ayah.key;
                            return CircleAvatar(
                              backgroundColor: Colors.white.withValues(alpha: 0.18),
                              child: IconButton(
                                icon: Icon(
                                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: () async {
                                  await audio.toggleAyahRecitation(ayah.key);
                                  if (audio.lastError != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Audio: ${audio.lastError}')),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Text(
                      ayah.arabicText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                    Text(
                      ayah.translation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.ayahs.length; i++)
              Container(
                width: i == _page ? 16 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i == _page
                      ? AppTheme.emerald
                      : AppTheme.emerald.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SectionPage extends StatelessWidget {
  const _SectionPage({required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    final matching = sampleTopics.where((t) => t.section == section).toList();
    final expandAyahCards = matching.length == 1 && matching.first.ayahs.length > 1;
    final itemCount = expandAyahCards ? matching.first.ayahs.length : matching.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.sectionTitle(
            SettingsStore.instance.language,
            section.name,
            section.title,
          ),
        ),
      ),
      body: matching.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Topics for this category are being verified.'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: itemCount,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                final topic = expandAyahCards ? matching.first : matching[index];
                final singleAyah = expandAyahCards ? topic.ayahs[index] : null;
                final pastel = _DashboardCategoriesView
                    ._pastels[index % _DashboardCategoriesView._pastels.length];
                final accent = isDark
                    ? _DashboardCategoriesView._darkAccentColors[
                        index % _DashboardCategoriesView._darkAccentColors.length]
                    : _DashboardCategoriesView._accentColors[
                        index % _DashboardCategoriesView._accentColors.length];
                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B2E29) : pastel,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: accent.withValues(alpha: isDark ? 0.45 : 0.22),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.07),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (!expandAyahCards && topic.ayahs.length > 1) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => _TopicAyahListPage(topic: topic),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TopicDetailScreen(topic: topic),
                          ),
                        );
                      }
                    },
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
                                  singleAyah != null
                                      ? 'Surah ${singleAyah.surahName} (${singleAyah.key})'
                                      : topic.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ),
                              Text(
                                topic.arabicName,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.gold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (singleAyah != null) ...[
                            Text(
                              singleAyah.arabicText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            singleAyah != null
                                ? singleAyah.translation
                                : topic.shortIntroduction,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                singleAyah != null
                                    ? 'Tap for Arabic, Audio & Tafsir'
                                    : '${topic.ayahs.length} related ${topic.ayahs.length == 1 ? 'Ayah' : 'Ayahs'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: accent,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 15,
                                color: AppTheme.emerald,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _TopicAyahListPage extends StatelessWidget {
  const _TopicAyahListPage({required this.topic});

  final TopicDetail topic;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: topic.ayahs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final ayah = topic.ayahs[index];
          final pastel = _DashboardCategoriesView
              ._pastels[index % _DashboardCategoriesView._pastels.length];
          final accent = isDark
              ? _DashboardCategoriesView._darkAccentColors[
                  index % _DashboardCategoriesView._darkAccentColors.length]
              : _DashboardCategoriesView._accentColors[
                  index % _DashboardCategoriesView._accentColors.length];

          return Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B2E29) : pastel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.45 : 0.22),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.07),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TopicDetailScreen(topic: topic),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Surah ${ayah.surahName} (${ayah.key})',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 15,
                          color: accent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ayah.arabicText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ayah.translation,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
