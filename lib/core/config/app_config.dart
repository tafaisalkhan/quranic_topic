/// Runtime configuration loaded via `--dart-define` (never hardcode secrets).
class AppConfig {
  static const String quranApiBaseUrl = String.fromEnvironment(
    'QURAN_API_BASE_URL',
    defaultValue: 'https://apis-prelive.quran.foundation/content/api/v4',
  );

  static const String quranClientId = String.fromEnvironment(
    'QURAN_CLIENT_ID',
    defaultValue: '',
  );

  static const String qafApiBaseUrl = String.fromEnvironment(
    'QAF_API_BASE_URL',
    defaultValue: 'https://api.qaf.ai/v1',
  );

  static const String qafApiKey = String.fromEnvironment(
    'QAF_API_KEY',
    defaultValue: '',
  );

  static bool get hasQuranCredentials => quranClientId.isNotEmpty;
  static bool get hasQafCredentials => qafApiKey.isNotEmpty;
}
