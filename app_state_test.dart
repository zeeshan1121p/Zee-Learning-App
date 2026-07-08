import 'package:flutter_test/flutter_test.dart';
import 'package:zeeshan_academy/data/curriculum.dart';
import 'package:zeeshan_academy/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Diagnostic level detection', () {
    test('score 0-2 -> A1', () {
      final s = AppState();
      s.finishDiagnostic(2, ['has/have']);
      expect(s.level, 'A1');
      expect(s.xp, 20); // +20 XP for finishing the diagnostic
      expect(s.weak, contains('has/have'));
    });

    test('score 3-4 -> A2', () {
      final s = AppState();
      s.finishDiagnostic(4, []);
      expect(s.level, 'A2');
    });

    test('score 5-6 -> B1', () {
      final s = AppState();
      s.finishDiagnostic(6, []);
      expect(s.level, 'B1');
    });
  });

  group('Adaptive difficulty engine', () {
    test('3 consecutive wrong answers lowers difficulty to easy', () {
      final s = AppState();
      expect(s.registerAnswer(false), isNull);
      expect(s.registerAnswer(false), isNull);
      final banner = s.registerAnswer(false);
      expect(s.difficulty, 'easy');
      expect(banner, isNotNull);
    });

    test('5 consecutive right answers raises difficulty to hard', () {
      final s = AppState();
      for (var i = 0; i < 4; i++) {
        expect(s.registerAnswer(true), isNull);
      }
      final banner = s.registerAnswer(true);
      expect(s.difficulty, 'hard');
      expect(banner, isNotNull);
    });

    test('a correct answer resets the wrong-streak', () {
      final s = AppState();
      s.registerAnswer(false);
      s.registerAnswer(false);
      s.registerAnswer(true); // streak broken
      s.registerAnswer(false);
      s.registerAnswer(false);
      expect(s.difficulty, 'normal'); // still not 3 in a row
    });

    test('forceEasy (3 failed quiz attempts) sets easy directly', () {
      final s = AppState();
      s.forceEasy();
      expect(s.difficulty, 'easy');
    });
  });

  group('Mastery rewards & spaced repetition', () {
    test('completing a lesson grants +120 XP, +30 coins, +1 streak', () {
      final s = AppState();
      final xp = s.xp, coins = s.coins, streak = s.streak;
      s.completeLesson();
      expect(s.xp, xp + 120);
      expect(s.coins, coins + 30);
      expect(s.streak, streak + 1);
      expect(s.completed, contains(lessons.first.title));
      expect(s.reviews, hasLength(1));
      expect(s.lessonIdx, 1);
      expect(s.screen, Screen.roadmap);
    });

    test('curriculum integrity: 3 lessons, 6 diagnostic questions, 10 steps',
        () {
      expect(lessons, hasLength(3));
      expect(diagnostic, hasLength(6));
      expect(lessonSteps, hasLength(10));
      for (final l in lessons) {
        expect(l.practice, isNotEmpty);
        expect(l.quiz, hasLength(4));
        expect(l.examples, hasLength(3));
        for (final q in [...l.practice, ...l.quiz]) {
          expect(q.isValid, isTrue,
              reason: 'MCQ "${q.q}" must have 4 options and a valid answer');
        }
      }
      expect(reviewIntervals, [1, 3, 7, 15, 30, 60, 90]);
    });
  });
}
