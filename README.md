# Complete Quranic Encyclopedia (`quranic_topic`)

A modular Flutter application for exploring topics in the Holy Quran with verified `Surah:Ayah` references, translations, scholarly tafsir, Quran Foundation API integration, and source-grounded Qaf.ai Q&A.

## Setup

1. Install dependencies:
   ```powershell
   flutter pub get
   ```
2. Configure your credentials in `dart_defines.json` (gitignored):
   - `QURAN_CLIENT_ID`: Your Quran Foundation Prelive (dev) or Production Client ID
   - `QURAN_API_BASE_URL`: `https://apis-prelive.quran.foundation/content/api/v4` (Prelive) or `https://apis.quran.foundation/content/api/v4` (Production)
   - `QAF_API_KEY`: Your Qaf.ai API key

## Run

```powershell
flutter run -d chrome --dart-define-from-file=dart_defines.json
```

## Test

```powershell
flutter test
```

## Production Build (Web)

```powershell
flutter build web --dart-define-from-file=dart_defines.json
```

## Adding New Verified Topics

Add entries to the appropriate module under `lib/data/` (`animals_topics.dart`, `people_and_prophets_topics.dart`, `plants_and_nature_topics.dart`, `morality_and_hereafter_topics.dart`) with `TopicStatus.verified`, exact `Surah:Ayah` references, translation source, and tafsir attribution.
