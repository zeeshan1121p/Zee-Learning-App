import 'models.dart';

/// Curriculum ported 1:1 from the React app (src/App.jsx).

const List<String> lessonSteps = [
  'Intro',
  'اردو Explanation',
  'English Explanation',
  'Formula',
  'Examples',
  'Practice',
  'AI Challenge',
  'Quiz',
  'Writing',
  'Mastery',
];

const List<int> reviewIntervals = [1, 3, 7, 15, 30, 60, 90];

const List<DiagnosticItem> diagnostic = [
  DiagnosticItem(
      MCQItem(q: 'I ___ a student.', opts: ['am', 'is', 'are', 'be'], a: 0),
      "verb 'to be'"),
  DiagnosticItem(
      MCQItem(q: 'She ___ two brothers.', opts: ['have', 'has', 'is', 'are'], a: 1),
      'has/have'),
  DiagnosticItem(
      MCQItem(
          q: 'They ___ TV when I called them.',
          opts: ['watch', 'watched', 'were watching', 'watches'],
          a: 2),
      'past continuous'),
  DiagnosticItem(
      MCQItem(
          q: 'Ali is taller ___ Ahmed.',
          opts: ['then', 'than', 'that', 'as'],
          a: 1),
      'comparatives'),
  DiagnosticItem(
      MCQItem(
          q: 'If I ___ rich, I would travel the world.',
          opts: ['am', 'was', 'were', 'be'],
          a: 2),
      'conditionals'),
  DiagnosticItem(
      MCQItem(
          q: 'The letter ___ by the teacher yesterday.',
          opts: ['wrote', 'was written', 'is written', 'writes'],
          a: 1),
      'passive voice'),
];

const List<Lesson> lessons = [
  Lesson(
    id: 'present-simple',
    title: 'Present Simple',
    urduTitle: 'فعل حالِ سادہ',
    kingdom: 'Grammar Kingdom',
    emoji: '☀️',
    intro:
        'This tense describes habits, facts and daily routines — the things you do every day.',
    urdu:
        'Present Simple وہ زمانہ ہے جو ہم روزمرہ کی عادتوں، حقیقتوں اور معمولات کے لیے استعمال کرتے ہیں۔ جیسے: میں ہر روز اسکول جاتا ہوں — I go to school every day. یاد رکھیں: جب فاعل he, she یا it ہو تو فعل کے آخر میں s یا es لگاتے ہیں۔',
    english:
        'Use Present Simple for things that happen regularly or are always true. "I play cricket on Sundays." "The sun rises in the east." With he, she and it, add -s to the verb: "She walks to school."',
    formula:
        'Subject + Verb (base form) + Object   •   He / She / It → Verb + s',
    trick:
        "Memory trick: He, She, It — 's' laganā fit! (with he/she/it, the verb wears an 's').",
    writing:
        'Write 3–4 sentences about your daily routine using Present Simple. (e.g., what time you wake up, what you do at school)',
    examples: [
      ExamplePair('I drink tea every morning.', 'میں ہر صبح چائے پیتا ہوں۔'),
      ExamplePair('She teaches English at our school.',
          'وہ ہمارے اسکول میں انگریزی پڑھاتی ہیں۔'),
      ExamplePair('Water boils at 100 degrees.', 'پانی سو ڈگری پر اُبلتا ہے۔'),
    ],
    practice: [
      MCQItem(
          q: 'She ___ to school every day.',
          opts: ['walk', 'walks', 'walking', 'walked'],
          a: 1,
          hint: 'فاعل she ہے، اس لیے فعل کے ساتھ s لگے گا۔'),
      MCQItem(
          q: 'I ___ cricket on Sundays.',
          opts: ['plays', 'play', 'playing', 'played'],
          a: 1,
          hint: 'فاعل I ہے — فعل کی سادہ شکل استعمال ہوگی، بغیر s کے۔'),
    ],
    quiz: [
      MCQItem(
          q: 'The sun ___ in the east.',
          opts: ['rise', 'rises', 'rising', 'rose'],
          a: 1),
      MCQItem(
          q: 'They ___ in Lahore.',
          opts: ['lives', 'live', 'living', 'lived'],
          a: 1),
      MCQItem(
          q: 'My father ___ tea every morning.',
          opts: ['drink', 'drinks', 'drank', 'drinking'],
          a: 1),
      MCQItem(
          q: 'We ___ English at school.',
          opts: ['learns', 'learn', 'learning', 'learned'],
          a: 1),
    ],
  ),
  Lesson(
    id: 'present-continuous',
    title: 'Present Continuous',
    urduTitle: 'فعل حالِ جاری',
    kingdom: 'Grammar Kingdom',
    emoji: '🏃',
    intro:
        'This tense describes actions happening right now, at this very moment.',
    urdu:
        'Present Continuous وہ زمانہ ہے جو اِس وقت جاری کام کے لیے استعمال ہوتا ہے۔ جیسے: میں ابھی کھانا کھا رہا ہوں — I am eating food right now. اس میں is / am / are کے ساتھ فعل کے آخر میں ing لگتا ہے۔',
    english:
        'Use Present Continuous for actions happening now: "I am reading this lesson." "They are playing outside." Build it with is / am / are + verb-ing. Signal words: now, right now, at the moment, Listen!, Look!',
    formula: 'Subject + is / am / are + Verb + ing',
    trick:
        "Memory trick: if you can say 'abhi / is waqt' (right now) in the sentence, it is Present Continuous.",
    writing:
        'Look around you. Write 3 sentences about what is happening right now using Present Continuous.',
    examples: [
      ExamplePair('Look! It is raining.', 'دیکھو! بارش ہو رہی ہے۔'),
      ExamplePair('I am doing my homework right now.',
          'میں ابھی اپنا ہوم ورک کر رہا ہوں۔'),
      ExamplePair('They are waiting for the bus.', 'وہ بس کا انتظار کر رہے ہیں۔'),
    ],
    practice: [
      MCQItem(
          q: 'Look! The baby ___.',
          opts: ['cries', 'is crying', 'cry', 'cried'],
          a: 1,
          hint: 'Look! اشارہ ہے کہ کام ابھی ہو رہا ہے — is/am/are + ing'),
      MCQItem(
          q: 'I ___ my homework right now.',
          opts: ['do', 'am doing', 'does', 'did'],
          a: 1,
          hint: 'right now = ابھی — اس لیے am + doing'),
    ],
    quiz: [
      MCQItem(
          q: 'She ___ a book now.',
          opts: ['reads', 'is reading', 'read', 'reading'],
          a: 1),
      MCQItem(
          q: 'They ___ football at the moment.',
          opts: ['play', 'are playing', 'plays', 'played'],
          a: 1),
      MCQItem(
          q: 'Listen! Someone ___ the door.',
          opts: ['knocks', 'is knocking', 'knock', 'knocked'],
          a: 1),
      MCQItem(
          q: 'We ___ for the bus.',
          opts: ['wait', 'are waiting', 'waits', 'waited'],
          a: 1),
    ],
  ),
  Lesson(
    id: 'present-perfect',
    title: 'Present Perfect',
    urduTitle: 'فعل ماضی قریب',
    kingdom: 'Grammar Kingdom',
    emoji: '✅',
    intro:
        'This tense connects the past with the present — actions completed recently or experiences in your life.',
    urdu:
        'Present Perfect وہ زمانہ ہے جو ایسے کام کے لیے استعمال ہوتا ہے جو ابھی ابھی مکمل ہوا ہو یا زندگی کے کسی تجربے کے بارے میں ہو۔ جیسے: میں نے اپنا کام مکمل کر لیا ہے — I have finished my work. اس میں has / have کے ساتھ فعل کی تیسری شکل آتی ہے۔',
    english:
        'Use Present Perfect for actions completed at an unspecified time, or life experiences: "I have finished my homework." "She has visited Karachi twice." Build it with has / have + past participle (3rd form). Signal words: already, just, ever, never, since, for.',
    formula:
        'Subject + has / have + Verb (3rd form)   •   He / She / It → has',
    trick:
        "Memory trick: 'chukā hai / chukī hai' in Urdu almost always means Present Perfect in English.",
    writing:
        "Write 3 sentences about things you have done in your life using Present Perfect (use 'have/has' + 3rd form).",
    examples: [
      ExamplePair('I have eaten biryani many times.',
          'میں نے کئی بار بریانی کھائی ہے۔'),
      ExamplePair('She has just left the classroom.',
          'وہ ابھی ابھی کلاس روم سے گئی ہے۔'),
      ExamplePair('We have lived here since 2020.', 'ہم 2020 سے یہاں رہ رہے ہیں۔'),
    ],
    practice: [
      MCQItem(
          q: 'I ___ my homework.',
          opts: ['have finished', 'has finished', 'finishing', 'finish'],
          a: 0,
          hint: 'فاعل I ہے، اس لیے have + تیسری شکل (finished)'),
      MCQItem(
          q: 'She ___ to Karachi twice.',
          opts: ['has been', 'have been', 'is being', 'was'],
          a: 0,
          hint: 'she کے ساتھ has آتا ہے — has been'),
    ],
    quiz: [
      MCQItem(
          q: 'They ___ the movie already.',
          opts: ['have watched', 'has watched', 'watching', 'watch'],
          a: 0),
      MCQItem(
          q: 'He ___ his keys.',
          opts: ['has lost', 'have lost', 'losing', 'lost has'],
          a: 0),
      MCQItem(
          q: 'We ___ here since 2020.',
          opts: ['have lived', 'has lived', 'living', 'live'],
          a: 0),
      MCQItem(
          q: '___ you ever ___ biryani?',
          opts: ['Have / eaten', 'Has / eaten', 'Did / ate', 'Are / eating'],
          a: 0),
    ],
  ),
];
