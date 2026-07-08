import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../data/curriculum.dart';
import '../data/models.dart';
import '../services/storage_service.dart';

enum Screen { welcome, diagnostic, results, roadmap, lesson }

/// Central application state (Provider / ChangeNotifier).
/// Ports every piece of business logic from App.jsx:
/// diagnostic evaluation, adaptive engine, XP/coins/streak,
/// lesson unlocking and spaced repetition — plus persistence.
class AppState extends ChangeNotifier {
  // ---- Student profile ----
  String name = '';
  String klass = '';
  String? level; // A1 / A2 / B1
  int xp = 0;
  int coins = 0;
  int streak = 0;
  List<String> weak = [];
  List<String> completed = [];
  List<ReviewEntry> reviews = [];

  // ---- Adaptive engine ----
  String difficulty = 'normal'; // easy | normal | hard
  int consecRight = 0;
  int consecWrong = 0;

  // ---- Navigation / progress ----
  int lessonIdx = 0;
  Screen screen = Screen.welcome;
  bool loaded = false;

  // ---- Ustad AI chat history (persists across opens) ----
  final List<Map<String, String>> chatMessages = [];

  Lesson? get currentLesson =>
      lessonIdx < lessons.length ? lessons[lessonIdx] : null;

  bool get allLessonsDone => lessonIdx >= lessons.length;

  int get progressPct =>
      ((completed.length / lessons.length) * 100).round();

  // -------------------- Lifecycle --------------------

  Future<void> load() async {
    final saved = await StorageService.load();
    if (saved != null) {
      name = '${saved['name'] ?? ''}';
      klass = '${saved['klass'] ?? ''}';
      level = saved['level']?.toString();
      xp = saved['xp'] ?? 0;
      coins = saved['coins'] ?? 0;
      streak = saved['streak'] ?? 0;
      weak = List<String>.from(saved['weak'] ?? []);
      completed = List<String>.from(saved['completed'] ?? []);
      reviews = ((saved['reviews'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ReviewEntry.fromJson)
          .toList();
      difficulty = '${saved['difficulty'] ?? 'normal'}';
      lessonIdx = saved['lessonIdx'] ?? 0;
      // Resume where the student left off.
      if (name.isNotEmpty && level != null) screen = Screen.roadmap;
    }
    loaded = true;
    notifyListeners();
  }

  void _persist() {
    StorageService.save({
      'name': name,
      'klass': klass,
      'level': level,
      'xp': xp,
      'coins': coins,
      'streak': streak,
      'weak': weak,
      'completed': completed,
      'reviews': reviews.map((r) => r.toJson()).toList(),
      'difficulty': difficulty,
      'lessonIdx': lessonIdx,
    });
  }

  // -------------------- Navigation --------------------

  void go(Screen s) {
    screen = s;
    notifyListeners();
  }

  // -------------------- Onboarding & diagnostic --------------------

  void start(String studentName, String studentClass) {
    name = studentName;
    klass = studentClass;
    screen = Screen.diagnostic;
    _persist();
    notifyListeners();
  }

  void finishDiagnostic(int score, List<String> wrongSkills) {
    level = score <= 2
        ? 'A1'
        : score <= 4
            ? 'A2'
            : 'B1';
    weak = wrongSkills;
    xp += 20;
    screen = Screen.results;
    _persist();
    notifyListeners();
  }

  // -------------------- Adaptive engine --------------------
  // 3 consecutive fails  -> difficulty down (+ supportive banner)
  // 5 consecutive wins   -> difficulty up   (+ fire banner)

  String? registerAnswer(bool correct) {
    String? banner;
    if (correct) {
      consecRight++;
      consecWrong = 0;
    } else {
      consecWrong++;
      consecRight = 0;
    }
    if (consecWrong >= 3 && difficulty != 'easy') {
      difficulty = 'easy';
      consecWrong = 0;
      banner =
          "Adaptive engine: difficulty lowered — let's rebuild the base together 💚";
    }
    if (consecRight >= 5 && difficulty != 'hard') {
      difficulty = 'hard';
      consecRight = 0;
      banner = "Adaptive engine: you're on fire — difficulty increased 🔥";
    }
    _persist();
    notifyListeners();
    return banner;
  }

  /// Bug-fix over React version: after 3 failed quiz attempts the original
  /// called adaptive(false) three times as a hack. This is the clean version.
  void forceEasy() {
    difficulty = 'easy';
    consecWrong = 0;
    _persist();
    notifyListeners();
  }

  // -------------------- Mastery & rewards --------------------

  void completeLesson() {
    final lesson = currentLesson;
    if (lesson == null) return;
    xp += 120;
    coins += 30;
    streak += 1;
    completed.add(lesson.title);
    final firstReview = DateTime.now().add(const Duration(days: 1));
    reviews.add(ReviewEntry(
      lesson: lesson.title,
      date: DateFormat('d MMM').format(firstReview),
    ));
    lessonIdx += 1;
    screen = Screen.roadmap;
    _persist();
    notifyListeners();
  }

  // -------------------- Ustad AI chat --------------------

  void addChat(String role, String content) {
    chatMessages.add({'role': role, 'content': content});
    notifyListeners();
  }

  String buildTeacherSystemPrompt() {
    final lessonTitle = currentLesson?.title ?? 'none';
    return 'You are Ustad AI (اُستاد), the AI English teacher of "Zeeshan Academy", a warm, expert English teacher for Urdu-speaking students in Pakistan.\n'
        'STUDENT PROFILE (use it, this is your memory of the student): Name: ${name.isEmpty ? "Student" : name}. Class: $klass. CEFR level: ${level ?? "unknown"}. XP: $xp. '
        'Weak areas from diagnostic: ${weak.isEmpty ? "none recorded" : weak.join(", ")}. '
        'Completed lessons: ${completed.isEmpty ? "none yet" : completed.join(", ")}. '
        'Current lesson: $lessonTitle. Current difficulty setting: $difficulty.\n'
        'TEACHING RULES: Answer exactly like a human English teacher, never like a search engine. For grammar questions give: (1) simple English explanation, (2) short Urdu explanation in Urdu script, (3) the formula, (4) one memory trick, (5) one common mistake Urdu speakers make, (6) 2 examples, (7) end with ONE short practice question for the student. '
        'Keep the whole reply under 220 words. Be encouraging; use the student\'s name sometimes. If the student writes in Urdu or Roman Urdu, that\'s fine — still teach English.';
  }
}
