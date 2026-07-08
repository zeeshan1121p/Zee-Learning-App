/// Domain models (clean architecture: pure Dart, no Flutter imports).

class MCQItem {
  final String q;
  final List<String> opts;
  final int a;
  final String? hint; // Urdu hint / explanation

  const MCQItem({required this.q, required this.opts, required this.a, this.hint});

  factory MCQItem.fromJson(Map<String, dynamic> j) => MCQItem(
        q: (j['q'] ?? '').toString(),
        opts: List<String>.from((j['opts'] ?? []).map((e) => e.toString())),
        a: (j['a'] is int) ? j['a'] as int : int.tryParse('${j['a']}') ?? 0,
        hint: j['explain_ur']?.toString(),
      );

  bool get isValid => q.isNotEmpty && opts.length == 4 && a >= 0 && a < 4;
}

class DiagnosticItem {
  final MCQItem item;
  final String skill;
  const DiagnosticItem(this.item, this.skill);
}

class ExamplePair {
  final String en;
  final String ur;
  const ExamplePair(this.en, this.ur);
}

class Lesson {
  final String id, title, urduTitle, kingdom, emoji;
  final String intro, urdu, english, formula, trick, writing;
  final List<ExamplePair> examples;
  final List<MCQItem> practice;
  final List<MCQItem> quiz;

  const Lesson({
    required this.id,
    required this.title,
    required this.urduTitle,
    required this.kingdom,
    required this.emoji,
    required this.intro,
    required this.urdu,
    required this.english,
    required this.formula,
    required this.trick,
    required this.writing,
    required this.examples,
    required this.practice,
    required this.quiz,
  });
}

class ReviewEntry {
  final String lesson;
  final String date;
  const ReviewEntry({required this.lesson, required this.date});

  Map<String, dynamic> toJson() => {'lesson': lesson, 'date': date};
  factory ReviewEntry.fromJson(Map<String, dynamic> j) =>
      ReviewEntry(lesson: '${j['lesson']}', date: '${j['date']}');
}

class Mistake {
  final String wrong, right, whyEn, whyUr;
  const Mistake(
      {required this.wrong,
      required this.right,
      required this.whyEn,
      required this.whyUr});

  factory Mistake.fromJson(Map<String, dynamic> j) => Mistake(
        wrong: '${j['wrong'] ?? ''}',
        right: '${j['right'] ?? ''}',
        whyEn: '${j['why_en'] ?? ''}',
        whyUr: '${j['why_ur'] ?? ''}',
      );
}

class WritingFeedback {
  final int? score;
  final String? corrected;
  final List<Mistake> mistakes;
  final String praise;

  const WritingFeedback(
      {this.score, this.corrected, this.mistakes = const [], required this.praise});

  factory WritingFeedback.fromJson(Map<String, dynamic> j) => WritingFeedback(
        score: j['score'] is int ? j['score'] as int : int.tryParse('${j['score']}'),
        corrected: j['corrected']?.toString(),
        mistakes: ((j['mistakes'] as List?) ?? [])
            .whereType<Map<String, dynamic>>()
            .map(Mistake.fromJson)
            .toList(),
        praise: '${j['praise'] ?? 'Well done for writing in English!'}',
      );

  factory WritingFeedback.offline() => const WritingFeedback(
      praise:
          'The AI evaluator is unreachable right now — your writing is saved, carry on!');
}
