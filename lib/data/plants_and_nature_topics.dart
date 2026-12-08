import '../models/quran_models.dart';

const List<TopicDetail> plantsAndNatureTopics = [
  TopicDetail(
    id: 'fig-and-olive',
    title: 'The Fig & The Olive (At-Tin)',
    arabicName: 'التِّين وَالزَّيْتُون',
    section: AppSection.plantsAndNature,
    status: TopicStatus.verified,
    shortIntroduction:
        'Allah swears by the fig and the olive in Surah At-Tin (95:1), drawing attention to their blessings and the sacred lands associated with revelation.',
    explicitQuranicStatement:
        'Allah swears by the fig and the olive, Mount Sinai, and the secure city (Makkah), affirming that humanity was created in the best of stature.',
    ayahs: [
      AyahReference(
        surahNumber: 95,
        surahName: 'At-Tin',
        ayahNumber: 1,
        arabicText: 'وَالتِّينِ وَالزَّيْتُونِ',
        translation: 'By the fig and the olive',
        translationSource: 'Saheeh International',
        contextNote:
            'Opening oath of Surah At-Tin highlighting blessed fruits and lands of prophethood.',
      ),
    ],
    detailedExplanation:
        'Classical commentators note both the literal blessings of these fruits and their association with the lands of Sham/Jerusalem where Prophets Isa and others lived.',
    tafsirNotes: [
      TafsirNote(
        sourceName: 'Tafsir Ibn Kathir',
        author: 'Ibn Kathir',
        summary:
            'Scholars mention the fig and olive as blessed fruits and also as symbols of the regions where earlier revelations occurred.',
      ),
    ],
    hadiths: [],
    mainLessons: [
      'Appreciate the blessings of lawful food and reflect on human dignity.',
    ],
    practicalApplication: [
      'Thank Allah for wholesome provision and strive for righteous character.',
    ],
    commonQuestions: [],
    relatedTopicIds: ['bee-an-nahl'],
    references: [
      'Quran 95:1-4 (Saheeh International)',
      'Tafsir Ibn Kathir on Surah At-Tin 95:1',
    ],
  ),
  TopicDetail(
    id: 'date-palm-maryam',
    title: 'The Date Palm (An-Nakhl)',
    arabicName: 'النَّخْل',
    section: AppSection.plantsAndNature,
    status: TopicStatus.verified,
    shortIntroduction: 'Allah provided fresh ripe dates to Maryam from the trunk of a date palm during childbirth.',
    explicitQuranicStatement: 'And shake toward you the trunk of the palm tree; it will drop upon you ripe, fresh dates.',
    ayahs: [
      AyahReference(
        surahNumber: 19,
        surahName: 'Maryam',
        ayahNumber: 25,
        arabicText: 'وَهُزِّي إِلَيْكِ بِجِذْعِ النَّخْلَةِ تُسَاقِطْ عَلَيْكِ رُطَبًا جَنِيًّا',
        translation: 'And shake toward you the trunk of the palm tree; it will drop upon you ripe, fresh dates.',
        translationSource: 'Saheeh International',
        contextNote: 'Quran 19:25.',
      ),
    ],
    detailedExplanation: 'Date palms are among the most frequently praised blessed trees in the Quran.',
    tafsirNotes: [],
    hadiths: [],
    mainLessons: ['Take practical effort while relying on Allah\'s provision.'],
    practicalApplication: ['Thank Allah for wholesome fruits and nourishment.'],
    commonQuestions: [],
    relatedTopicIds: ['maryam-righteous-woman'],
    references: ['Quran 19:25, 55:11 (Saheeh International)'],
  ),
  TopicDetail(
    id: 'pomegranate-and-grapes',
    title: 'Pomegranates & Grapes',
    arabicName: 'الرُّمَّان وَالْأَعْنَاب',
    section: AppSection.plantsAndNature,
    status: TopicStatus.verified,
    shortIntroduction: 'Mentioned as signs of Allah\'s creation through rain and gardens on earth, as well as fruits of Jannah.',
    explicitQuranicStatement: 'And gardens of grapevines and olives and pomegranates, similar yet varied.',
    ayahs: [
      AyahReference(
        surahNumber: 6,
        surahName: 'Al-An\'am',
        ayahNumber: 99,
        arabicText: 'وَجَنَّاتٍ مِّنْ أَعْنَابٍ وَالزَّيْتُونَ وَالرُّمَّانَ مُشْتَبِهًا وَغَيْرَ مُتَشَابِهٍ',
        translation: 'And gardens of grapevines and olives and pomegranates, similar yet varied. Look at [each of] its fruit when it yields and [at] its ripening.',
        translationSource: 'Saheeh International',
        contextNote: 'Quran 6:99.',
      ),
    ],
    detailedExplanation: 'The variety of tastes and colors from the same water and soil is a sign of Allah\'s wisdom.',
    tafsirNotes: [],
    hadiths: [],
    mainLessons: ['Reflect on Allah\'s signs in nature and growth.'],
    practicalApplication: ['Observe nature with gratitude.'],
    commonQuestions: [],
    relatedTopicIds: ['fig-and-olive'],
    references: ['Quran 6:99, 55:68 (Saheeh International)'],
  ),
];
