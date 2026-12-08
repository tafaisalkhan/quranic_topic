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
import '../topics/topic_detail_screen.dart';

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
        actions: [
          IconButton(
            tooltip: 'Ask Verified AI',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AiQaScreen()),
              );
            },
          ),
          IconButton(
            tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded),
            label: AppStrings.get(widget.language, 'dashboard'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: AppStrings.get(widget.language, 'favorites'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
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
            s != AppSection.bookmarks)
        .toList();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final section = categories[index];
        final count = sampleTopics.where((t) => t.section == section).length;
        final pastel = _pastels[index % _pastels.length];
        final accent = _accentColors[index % _accentColors.length];

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 240 + (index * 45)),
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
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Theme.of(context).cardColor
                  : pastel,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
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
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _iconForSection(section),
                        color: accent,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$count ${count == 1 ? 'topic' : 'topics'}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.inkMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                section.arabicTitle,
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
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppTheme.emerald,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionPage extends StatelessWidget {
  const _SectionPage({required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    if (section == AppSection.animalsAndBirds) {
      return Scaffold(
        appBar: AppBar(title: Text(section.title)),
        body: const AnimalsShowcaseScreen(),
      );
    }

    final matching = sampleTopics.where((t) => t.section == section).toList();

    return Scaffold(
      appBar: AppBar(title: Text(section.title)),
      body: matching.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Topics for this category are being verified.'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: matching.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final topic = matching[index];
                final pastel = _DashboardCategoriesView
                    ._pastels[index % _DashboardCategoriesView._pastels.length];
                final accent = _DashboardCategoriesView
                    ._accentColors[index % _DashboardCategoriesView._accentColors.length];
                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).cardColor
                        : pastel,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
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
                              Expanded(
                                child: Text(
                                  topic.title,
                                  style: TextStyle(
                                    fontSize: 17,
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
                          Text(
                            topic.shortIntroduction,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${topic.ayahs.length} related ${topic.ayahs.length == 1 ? 'Ayah' : 'Ayahs'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.emerald,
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
