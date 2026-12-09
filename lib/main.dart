import 'package:flutter/material.dart';
import 'core/localization/app_locale.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_shell.dart';
import 'features/splash/splash_screen.dart';
import 'services/settings_store.dart';

void main() {
  runApp(const QuranicEncyclopediaApp());
}

class QuranicEncyclopediaApp extends StatefulWidget {
  const QuranicEncyclopediaApp({super.key});

  @override
  State<QuranicEncyclopediaApp> createState() => _QuranicEncyclopediaAppState();
}

class _QuranicEncyclopediaAppState extends State<QuranicEncyclopediaApp> {
  bool _isDarkMode = false;
  AppLanguage _language = AppLanguage.english;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quranic Topics',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        return Directionality(
          textDirection: _language.direction,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: SplashScreen(
        nextScreen: HomeShell(
          isDarkMode: _isDarkMode,
          onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
          language: _language,
          onChangeLanguage: (lang) {
            SettingsStore.instance.setLanguage(lang);
            setState(() => _language = lang);
          },
        ),
      ),
    );
  }
}
