import 'package:flutter/material.dart';

enum AppLanguage {
  english('en', 'English', TextDirection.ltr),
  arabic('ar', 'العربية', TextDirection.rtl),
  urdu('ur', 'اردو', TextDirection.rtl),
  turkish('tr', 'Türkçe', TextDirection.ltr),
  indonesian('id', 'Bahasa Indonesia', TextDirection.ltr),
  french('fr', 'Français', TextDirection.ltr),
  spanish('es', 'Español', TextDirection.ltr);

  const AppLanguage(this.code, this.label, this.direction);
  final String code;
  final String label;
  final TextDirection direction;
}

class AppStrings {
  static const Map<String, Map<String, String>> _values = {
    'en': {
      'appTitle': 'Quranic Topics',
      'dashboard': 'Dashboard',
      'favorites': 'Favorites',
      'settings': 'Settings',
      'language': 'App Language',
      'fontSize': 'Arabic Quran Font Size',
      'reciter': 'Recitation Voice',
      'tafsir': 'Scholarly Tafsir',
    },
    'ar': {
      'appTitle': 'مواضيع القرآن',
      'dashboard': 'الرئيسية',
      'favorites': 'المفضلة',
      'settings': 'الإعدادات',
      'language': 'لغة التطبيق',
      'fontSize': 'حجم خط القرآن',
      'reciter': 'صوت القارئ',
      'tafsir': 'التفسير العلمي',
    },
    'ur': {
      'appTitle': 'قرآنی موضوعات',
      'dashboard': 'ڈیش بورڈ',
      'favorites': 'پسندیدہ',
      'settings': 'ترتیبات',
      'language': 'ایپ کی زبان',
      'fontSize': 'قرآنی خط کا سائز',
      'reciter': 'قاری کی آواز',
      'tafsir': 'تفسیر',
    },
    'tr': {
      'appTitle': 'Kur\'an Konuları',
      'dashboard': 'Ana Sayfa',
      'favorites': 'Favoriler',
      'settings': 'Ayarlar',
      'language': 'Uygulama Dili',
      'fontSize': 'Arapça Yazı Boyutu',
      'reciter': 'Kari Sesi',
      'tafsir': 'Tefsir',
    },
    'id': {
      'appTitle': 'Topik Al-Qur\'an',
      'dashboard': 'Beranda',
      'favorites': 'Favorit',
      'settings': 'Pengaturan',
      'language': 'Bahasa Aplikasi',
      'fontSize': 'Ukuran Font Arab',
      'reciter': 'Suara Qari',
      'tafsir': 'Tafsir',
    },
    'fr': {
      'appTitle': 'Thèmes du Coran',
      'dashboard': 'Accueil',
      'favorites': 'Favoris',
      'settings': 'Paramètres',
      'language': 'Langue',
      'fontSize': 'Taille du texte arabe',
      'reciter': 'Récitateur',
      'tafsir': 'Tafsir',
    },
    'es': {
      'appTitle': 'Temas del Corán',
      'dashboard': 'Inicio',
      'favorites': 'Favoritos',
      'settings': 'Ajustes',
      'language': 'Idioma',
      'fontSize': 'Tamaño de fuente árabe',
      'reciter': 'Recitador',
      'tafsir': 'Tafsir',
    },
  };

  static String get(AppLanguage lang, String key) {
    return _values[lang.code]?[key] ?? _values['en']![key] ?? key;
  }
}
