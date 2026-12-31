import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category_model.dart';
import '../models/word_model.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

class CategoryRepository {
  List<CategoryModel> getAllCategories() => _categories;

  static const List<CategoryModel> _categories = [
    CategoryModel(
      id: 'everyday',
      name: 'Everyday English',
      icon: Icons.wb_sunny_rounded,
      words: [
        WordModel(
          word: 'Errand',
          phonetic: '/ˈer.ənd/',
          partOfSpeech: 'noun',
          definition: 'A short journey undertaken to deliver or collect something.',
          example: 'I have a few errands to run before lunch.',
          synonyms: ['task', 'chore'],
          antonyms: ['leisure'],
        ),
        WordModel(
          word: 'Cozy',
          phonetic: '/ˈkəʊ.zi/',
          partOfSpeech: 'adjective',
          definition: 'Giving a feeling of comfort, warmth, and relaxation.',
          example: 'We found a cozy café near the station.',
          synonyms: ['comfortable', 'snug'],
          antonyms: ['uncomfortable', 'bleak'],
        ),
      ],
    ),
    CategoryModel(
      id: 'education',
      name: 'Education',
      icon: Icons.school_rounded,
      words: [
        WordModel(
          word: 'Curriculum',
          phonetic: '/kəˈrɪk.jə.ləm/',
          partOfSpeech: 'noun',
          definition: 'The subjects comprising a course of study in a school.',
          example: 'The new curriculum emphasizes critical thinking.',
          synonyms: ['syllabus', 'program'],
        ),
        WordModel(
          word: 'Pedagogy',
          phonetic: '/ˈped.ə.ɡɒdʒ.i/',
          partOfSpeech: 'noun',
          definition: 'The method and practice of teaching.',
          example: 'Modern pedagogy encourages active student participation.',
          synonyms: ['teaching', 'instruction'],
        ),
      ],
    ),
    CategoryModel(
      id: 'technology',
      name: 'Technology',
      icon: Icons.memory_rounded,
      words: [
        WordModel(
          word: 'Scalable',
          phonetic: '/ˈskeɪ.lə.bəl/',
          partOfSpeech: 'adjective',
          definition: 'Able to be changed in size or scale to handle growth.',
          example: 'They built a scalable cloud architecture.',
          synonyms: ['expandable', 'adaptable'],
          antonyms: ['rigid', 'fixed'],
        ),
        WordModel(
          word: 'Latency',
          phonetic: '/ˈleɪ.tən.si/',
          partOfSpeech: 'noun',
          definition: 'The delay before a transfer of data begins following an instruction.',
          example: 'Low latency is essential for real-time video calls.',
          synonyms: ['delay', 'lag'],
          antonyms: ['immediacy'],
        ),
      ],
    ),
    CategoryModel(
      id: 'science',
      name: 'Science',
      icon: Icons.science_rounded,
      words: [
        WordModel(
          word: 'Hypothesis',
          phonetic: '/haɪˈpɒθ.ə.sɪs/',
          partOfSpeech: 'noun',
          definition: 'A proposed explanation made on the basis of limited evidence.',
          example: 'The experiment tested their primary hypothesis.',
          synonyms: ['theory', 'assumption'],
          antonyms: ['proof', 'fact'],
        ),
        WordModel(
          word: 'Catalyst',
          phonetic: '/ˈkæt.əl.ɪst/',
          partOfSpeech: 'noun',
          definition: 'A substance that increases the rate of a chemical reaction.',
          example: 'Enzymes act as biological catalysts.',
          synonyms: ['accelerator', 'stimulus'],
        ),
      ],
    ),
    CategoryModel(
      id: 'business',
      name: 'Business',
      icon: Icons.business_center_rounded,
      words: [
        WordModel(
          word: 'Leverage',
          phonetic: '/ˈlev.ər.ɪdʒ/',
          partOfSpeech: 'verb',
          definition: 'Use something to maximum advantage.',
          example: 'We can leverage our user feedback to improve the product.',
          synonyms: ['utilize', 'capitalize on'],
        ),
        WordModel(
          word: 'Stakeholder',
          phonetic: '/ˈsteɪkˌhəʊl.dər/',
          partOfSpeech: 'noun',
          definition: 'A person with an interest or concern in something.',
          example: 'All stakeholders agreed on the quarterly roadmap.',
          synonyms: ['participant', 'investor'],
        ),
      ],
    ),
    CategoryModel(
      id: 'communication',
      name: 'Communication',
      icon: Icons.forum_rounded,
      words: [
        WordModel(
          word: 'Articulate',
          phonetic: '/ɑːrˈtɪk.jə.lət/',
          partOfSpeech: 'adjective',
          definition: 'Having or showing the ability to speak fluently and coherently.',
          example: 'She gave an articulate presentation to the board.',
          synonyms: ['eloquent', 'fluent'],
          antonyms: ['hesitant'],
        ),
        WordModel(
          word: 'Concise',
          phonetic: '/kənˈsaɪs/',
          partOfSpeech: 'adjective',
          definition: 'Giving a lot of information clearly and in a few words.',
          example: 'Keep your summary concise and focused.',
          synonyms: ['brief', 'succinct'],
          antonyms: ['wordy', 'verbose'],
        ),
      ],
    ),
    CategoryModel(
      id: 'travel',
      name: 'Travel',
      icon: Icons.flight_takeoff_rounded,
      words: [
        WordModel(
          word: 'Itinerary',
          phonetic: '/aɪˈtɪn.ər.ər.i/',
          partOfSpeech: 'noun',
          definition: 'A planned route or journey.',
          example: 'Our itinerary includes three cities in five days.',
          synonyms: ['schedule', 'route'],
        ),
        WordModel(
          word: 'Wanderlust',
          phonetic: '/ˈwɒn.də.lʌst/',
          partOfSpeech: 'noun',
          definition: 'A strong desire to travel.',
          example: 'Her wanderlust led her to explore Southeast Asia.',
          synonyms: ['restlessness', 'itchy feet'],
        ),
      ],
    ),
    CategoryModel(
      id: 'health',
      name: 'Health',
      icon: Icons.favorite_rounded,
      words: [
        WordModel(
          word: 'Vitality',
          phonetic: '/vaɪˈtæl.ə.ti/',
          partOfSpeech: 'noun',
          definition: 'The state of being strong and active; energy.',
          example: 'Regular exercise boosts physical vitality.',
          synonyms: ['energy', 'vigor'],
          antonyms: ['lethargy', 'fatigue'],
        ),
        WordModel(
          word: 'Holistic',
          phonetic: '/həʊˈlɪs.tɪk/',
          partOfSpeech: 'adjective',
          definition: 'Characterized by the treatment of the whole person.',
          example: 'She prefers a holistic approach to wellness.',
          synonyms: ['comprehensive', 'integrated'],
        ),
      ],
    ),
    CategoryModel(
      id: 'environment',
      name: 'Environment',
      icon: Icons.eco_rounded,
      words: [
        WordModel(
          word: 'Sustainable',
          phonetic: '/səˈsteɪ.nə.bəl/',
          partOfSpeech: 'adjective',
          definition: 'Able to be maintained at a certain rate or level.',
          example: 'Solar power is a sustainable energy source.',
          synonyms: ['renewable', 'viable'],
          antonyms: ['unsustainable'],
        ),
        WordModel(
          word: 'Biodiversity',
          phonetic: '/ˌbaɪ.əʊ.daɪˈvɜː.sə.ti/',
          partOfSpeech: 'noun',
          definition: 'The variety of plant and animal life in the world.',
          example: 'Protecting rainforests preserves global biodiversity.',
          synonyms: ['ecological variety'],
        ),
      ],
    ),
    CategoryModel(
      id: 'emotions',
      name: 'Emotions',
      icon: Icons.mood_rounded,
      words: [
        WordModel(
          word: 'Empathy',
          phonetic: '/ˈem.pə.θi/',
          partOfSpeech: 'noun',
          definition: 'The ability to understand and share the feelings of another.',
          example: 'Listening with empathy strengthens relationships.',
          synonyms: ['compassion', 'understanding'],
          antonyms: ['apathy', 'indifference'],
        ),
        WordModel(
          word: 'Serene',
          phonetic: '/səˈriːn/',
          partOfSpeech: 'adjective',
          definition: 'Calm, peaceful, and untroubled.',
          example: 'The lake looked serene at sunrise.',
          synonyms: ['tranquil', 'peaceful'],
          antonyms: ['agitated', 'turbulent'],
        ),
      ],
    ),
    CategoryModel(
      id: 'interview',
      name: 'Interview Vocabulary',
      icon: Icons.record_voice_over_rounded,
      words: [
        WordModel(
          word: 'Proficient',
          phonetic: '/prəˈfɪʃ.ənt/',
          partOfSpeech: 'adjective',
          definition: 'Competent or skilled in doing or using something.',
          example: 'I am proficient in Flutter and state management.',
          synonyms: ['skilled', 'adept'],
          antonyms: ['incompetent', 'unskilled'],
        ),
        WordModel(
          word: 'Initiative',
          phonetic: '/ɪˈnɪʃ.ə.tɪv/',
          partOfSpeech: 'noun',
          definition: 'The ability to assess and initiate things independently.',
          example: 'She took the initiative to automate the deployment.',
          synonyms: ['enterprise', 'drive'],
        ),
      ],
    ),
    CategoryModel(
      id: 'advanced',
      name: 'Advanced English',
      icon: Icons.auto_awesome_rounded,
      words: [
        WordModel(
          word: 'Ephemeral',
          phonetic: '/ɪˈfem.ər.əl/',
          partOfSpeech: 'adjective',
          definition: 'Lasting for a very short time.',
          example: 'Fame in the digital age can be ephemeral.',
          synonyms: ['transient', 'fleeting'],
          antonyms: ['permanent', 'enduring'],
        ),
        WordModel(
          word: 'Ubiquitous',
          phonetic: '/juːˈbɪk.wɪ.təs/',
          partOfSpeech: 'adjective',
          definition: 'Present, appearing, or found everywhere.',
          example: 'Smartphones have become ubiquitous in modern life.',
          synonyms: ['omnipresent', 'pervasive'],
          antonyms: ['rare', 'scarce'],
        ),
      ],
    ),
  ];
}
