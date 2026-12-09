import 'package:flutter/material.dart';
import '../../core/localization/app_locale.dart';
import '../../core/theme/app_theme.dart';
import '../../services/settings_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.language = AppLanguage.english,
    this.onChangeLanguage,
    this.isDarkMode = false,
    this.onToggleTheme,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage>? onChangeLanguage;
  final bool isDarkMode;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsStore.instance,
      builder: (context, _) {
          final store = SettingsStore.instance;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (onToggleTheme != null) ...[
                Card(
                  child: SwitchListTile(
                    dense: true,
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Light / Dark theme'),
                    secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
                    value: isDarkMode,
                    onChanged: (_) => onToggleTheme!(),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (onChangeLanguage != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.get(language, 'language'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<AppLanguage>(
                          initialValue: language,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            for (final lang in AppLanguage.values)
                              DropdownMenuItem(
                                value: lang,
                                child: Text(lang.label),
                              ),
                          ],
                          onChanged: (val) {
                            if (val != null) onChangeLanguage!(val);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Arabic Quran Font Size (${store.arabicFontSize.round()} px)',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Slider(
                        min: 20,
                        max: 38,
                        divisions: 9,
                        value: store.arabicFontSize,
                        label: '${store.arabicFontSize.round()}',
                        onChanged: store.setArabicFontSize,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: AppTheme.arabicAyahStyle.copyWith(
                          fontSize: store.arabicFontSize,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recitation Voice (Quran Foundation API)',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: store.reciterId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final reciter in SettingsStore.reciters)
                            DropdownMenuItem(
                              value: reciter.id,
                              child: Text(reciter.name),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            store.setReciterId(value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data Sources & Credits',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '• Quranic Text & Translations: Quran Foundation API & AlQuran.cloud (Saheeh International, Maududi, Diyanet, Indonesian Ministry, Hamidullah, Cortes)\n'
                        '• Recitation Audio: Quran Foundation API & EveryAyah\n'
                        '• Scholarly Tafsir: Tafsir Ibn Kathir & Tafsir al-Sa\'di',
                        style: TextStyle(fontSize: 12.5, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      );
  }
}
