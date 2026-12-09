import 'package:flutter/foundation.dart';
import '../core/localization/app_locale.dart';

class ReciterOption {
  const ReciterOption({required this.id, required this.name});

  final int id;
  final String name;
}

class SettingsStore extends ChangeNotifier {
  SettingsStore._();
  static final SettingsStore instance = SettingsStore._();

  static const List<ReciterOption> reciters = [
    ReciterOption(id: 7, name: 'Mishary Rashid Alafasy'),
    ReciterOption(id: 2, name: 'AbdulBaset AbdulSamad'),
    ReciterOption(id: 3, name: 'Abdur-Rahman as-Sudais'),
    ReciterOption(id: 4, name: 'Abu Bakr al-Shatri'),
    ReciterOption(id: 5, name: 'Hani ar-Rifai'),
  ];

  double _arabicFontSize = 26.0;
  int _reciterId = 7;
  AppLanguage _language = AppLanguage.english;

  double get arabicFontSize => _arabicFontSize;
  int get reciterId => _reciterId;
  AppLanguage get language => _language;

  String get reciterName => reciters
      .firstWhere((r) => r.id == _reciterId, orElse: () => reciters.first)
      .name;

  void setArabicFontSize(double size) {
    _arabicFontSize = size;
    notifyListeners();
  }

  void setReciterId(int id) {
    _reciterId = id;
    notifyListeners();
  }

  void setLanguage(AppLanguage lang) {
    _language = lang;
    notifyListeners();
  }
}
