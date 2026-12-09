enum TopicStatus {
  draft,
  needsReview,
  verified,
  published,
}

enum AppSection {
  home('Home', 'الرئيسية'),
  exploreTopics('Explore Topics', 'استكشف المواضيع'),
  people('Pious Men', 'الصالحون'),
  piousWomen('Pious Women', 'الصالحات'),
  sinnerMen('Negative Examples (Men)', 'العصاة من الرجال'),
  sinnerWomen('Negative Examples (Women)', 'العاصيات من النساء'),
  animalsAndBirds('Animals and Birds', 'الحيوانات والطيور'),
  plantsAndNature('Plants, Fruits & Nature', 'النباتات والثمار والطبيعة'),
  allahNames('Allah\'s Names & Attributes', 'أسماء الله وصفاته'),
  finalProphet('The Final Prophet ﷺ', 'خَاتَمُ النَّبِيِّينَ ﷺ'),
  prophets('Prophets & Messengers', 'الأنبياء والمرسلون'),
  examples('Good & Bad Examples', 'القدوات والعبر'),
  morality('Human Nature & Morality', 'الأخلاق والنفس البشرية'),
  jannah('Jannah (Paradise)', 'الْجَنَّة'),
  jahannam('Jahannam (Hellfire)', 'جَهَنَّم'),
  angels('The Angels', 'الْمَلَائِكَة'),
  iblees('Iblees & Shaytan', 'إِبْلِيس وَالشَّيْطَان'),
  jinn('The Jinn', 'الْجِنّ'),
  stories('Stories & History', 'القصص والأحداث'),
  obligations('Obligations on Muslims', 'الْوَاجِبَات'),
  prohibitions('Prohibitions on Muslims', 'الْمُحَرَّمَات'),
  quranicLaws('Quranic Laws & Ethics', 'الْأَحْكَامُ الشَّرْعِيَّة'),
  guidance('Commands & Guidance', 'الأوامر والنواهي'),
  quranReader('Quran Reader', 'قارئ القرآن'),
  search('Search the Quran', 'البحث في القرآن'),
  dailyLearning('Daily Learning', 'التعلم اليومي'),
  bookmarks('Bookmarks & Progress', 'المحفوظات والتقدم');

  const AppSection(this.title, this.arabicTitle);
  final String title;
  final String arabicTitle;
}

class AyahReference {
  const AyahReference({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.arabicText,
    required this.translation,
    required this.translationSource,
    required this.contextNote,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String arabicText;
  final String translation;
  final String translationSource;
  final String contextNote;

  String get key => '$surahNumber:$ayahNumber';
}

class TafsirNote {
  const TafsirNote({
    required this.sourceName,
    required this.author,
    required this.summary,
  });

  final String sourceName;
  final String author;
  final String summary;
}

class HadithReference {
  const HadithReference({
    required this.collection,
    required this.referenceNumber,
    required this.grading,
    required this.text,
  });

  final String collection;
  final String referenceNumber;
  final String grading;
  final String text;
}

class TopicDetail {
  const TopicDetail({
    required this.id,
    required this.title,
    required this.arabicName,
    required this.section,
    required this.status,
    required this.shortIntroduction,
    required this.explicitQuranicStatement,
    required this.ayahs,
    required this.detailedExplanation,
    required this.tafsirNotes,
    required this.hadiths,
    required this.mainLessons,
    required this.practicalApplication,
    required this.commonQuestions,
    required this.relatedTopicIds,
    required this.references,
  });

  final String id;
  final String title;
  final String arabicName;
  final AppSection section;
  final TopicStatus status;
  final String shortIntroduction;
  final String explicitQuranicStatement;
  final List<AyahReference> ayahs;
  final String detailedExplanation;
  final List<TafsirNote> tafsirNotes;
  final List<HadithReference> hadiths;
  final List<String> mainLessons;
  final List<String> practicalApplication;
  final List<MapEntry<String, String>> commonQuestions;
  final List<String> relatedTopicIds;
  final List<String> references;
}
