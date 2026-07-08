import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../data/curriculum.dart';
import '../data/models.dart';
import '../services/ai_service.dart';
import '../services/tts_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// The gated 10-step Lesson Engine. Steps are locked in order — mastery,
/// not speed. Ports every step and rule from the React LessonFlow/StepBody.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _step = 0;
  String? _banner;

  void _adaptive(bool correct) {
    final banner = context.read<AppState>().registerAnswer(correct);
    if (banner != null && mounted) setState(() => _banner = banner);
  }

  void _next() {
    setState(() {
      _banner = null;
      _step++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final lesson = app.currentLesson;
    if (lesson == null) {
      // Safety: nothing to show, go back.
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => context.read<AppState>().go(Screen.roadmap));
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top bar
          Row(
            children: [
              TextButton(
                onPressed: () => context.read<AppState>().go(Screen.roadmap),
                child: Text('← Exit',
                    style: AppText.body(
                        size: 14, color: AppColors.text.withOpacity(0.6))),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  'Step ${_step + 1} of ${lessonSteps.length} · ${lessonSteps[_step]} · ${app.difficulty}',
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                      size: 12, color: AppColors.text.withOpacity(0.6)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Segmented progress bar
          Row(
            children: List.generate(lessonSteps.length, (i) {
              Color c;
              if (i < _step) {
                c = AppColors.teal;
              } else if (i == _step) {
                c = AppColors.violet;
              } else {
                c = Colors.white.withOpacity(0.1);
              }
              return Expanded(
                child: Container(
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                      color: c, borderRadius: BorderRadius.circular(3)),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          if (_banner != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: GlassCard(
                soft: true,
                borderColor: AppColors.violet.withOpacity(0.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(_banner!, style: AppText.body(size: 14)),
              ),
            ),
          GlassCard(
            glow: true,
            padding: const EdgeInsets.all(28),
            child: _buildStep(lesson, app),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text('Steps are locked in order — mastery, not speed. 🔒',
                style: AppText.body(
                    size: 12, color: AppColors.text.withOpacity(0.4))),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(Lesson lesson, AppState app) {
    switch (_step) {
      case 0:
        return _IntroStep(lesson: lesson, onNext: _next);
      case 1:
        return _UrduStep(lesson: lesson, onNext: _next);
      case 2:
        return _EnglishStep(lesson: lesson, onNext: _next);
      case 3:
        return _FormulaStep(lesson: lesson, onNext: _next);
      case 4:
        return _ExamplesStep(lesson: lesson, onNext: _next);
      case 5:
        return _PracticeStep(
            lesson: lesson, onAdaptive: _adaptive, onNext: _next);
      case 6:
        return _AiChallengeStep(
            lesson: lesson, onAdaptive: _adaptive, onNext: _next);
      case 7:
        return _QuizStep(lesson: lesson, onAdaptive: _adaptive, onNext: _next);
      case 8:
        return _WritingStep(lesson: lesson, onNext: _next);
      case 9:
        return _MasteryStep(lesson: lesson);
      default:
        return const SizedBox.shrink();
    }
  }
}

// ============================ Content steps ============================

class _IntroStep extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onNext;
  const _IntroStep({required this.lesson, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(lesson.emoji, style: const TextStyle(fontSize: 40)),
        const SizedBox(height: 10),
        Text(lesson.title, style: AppText.display(size: 30)),
        Text(lesson.urduTitle,
            textDirection: TextDirection.rtl, style: AppText.urdu(size: 20)),
        const SizedBox(height: 14),
        Text(lesson.intro,
            style: AppText.body(
                size: 16, color: AppColors.text.withOpacity(0.75))),
        const SizedBox(height: 24),
        AppButton(label: "Let's begin →", onTap: onNext),
      ],
    );
  }
}

class _UrduStep extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onNext;
  const _UrduStep({required this.lesson, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('PEHLE URDU MEIN SAMJHEIN',
            color: AppColors.violet),
        Text(lesson.urdu,
            textDirection: TextDirection.rtl,
            style: AppText.urdu(size: 18, color: const Color(0xFFEDE8FF))),
        const SizedBox(height: 22),
        AppButton(label: 'Samajh gaya! →', onTap: onNext),
      ],
    );
  }
}

class _EnglishStep extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onNext;
  const _EnglishStep({required this.lesson, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('NOW IN SIMPLE ENGLISH'),
        Text(lesson.english,
            style: AppText.body(
                size: 17, height: 1.8, color: AppColors.text.withOpacity(0.85))),
        const SizedBox(height: 14),
        AppButton(
            label: '🔊 Listen',
            kind: BtnKind.ghost,
            onTap: () => TtsService.instance.speak(lesson.english)),
        const SizedBox(height: 22),
        AppButton(label: 'Got it →', onTap: onNext),
      ],
    );
  }
}

class _FormulaStep extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onNext;
  const _FormulaStep({required this.lesson, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SectionLabel('THE FORMULA', color: AppColors.gold),
        GlassCard(
          soft: true,
          borderColor: AppColors.gold.withOpacity(0.4),
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              lesson.formula,
              textAlign: TextAlign.center,
              style: AppText.display(
                  size: 18, weight: FontWeight.w700, color: AppColors.gold),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('🧠 ${lesson.trick}',
            textAlign: TextAlign.center,
            style:
                AppText.body(size: 15, color: AppColors.text.withOpacity(0.7))),
        const SizedBox(height: 20),
        AppButton(label: 'Show me examples →', onTap: onNext),
      ],
    );
  }
}

class _ExamplesStep extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onNext;
  const _ExamplesStep({required this.lesson, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('EXAMPLES — READ & LISTEN', color: AppColors.blue),
        ...lesson.examples.map((ex) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                soft: true,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ex.en,
                              style: AppText.body(
                                  size: 16, weight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(ex.ur,
                              textDirection: TextDirection.rtl,
                              style: AppText.urdu(size: 15)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => TtsService.instance.speak(ex.en),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.blue.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.blue.withOpacity(0.4)),
                        ),
                        child: const Text('🔊',
                            style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 10),
        AppButton(label: 'Practice time →', onTap: onNext),
      ],
    );
  }
}

// ============================ Practice ============================

class _PracticeStep extends StatefulWidget {
  final Lesson lesson;
  final ValueChanged<bool> onAdaptive;
  final VoidCallback onNext;
  const _PracticeStep(
      {required this.lesson, required this.onAdaptive, required this.onNext});

  @override
  State<_PracticeStep> createState() => _PracticeStepState();
}

class _PracticeStepState extends State<_PracticeStep> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    final item = widget.lesson.practice[_idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(
            'PRACTICE ${_idx + 1} / ${widget.lesson.practice.length} — HINTS IN URDU IF YOU SLIP'),
        McqWidget(
          key: ValueKey(_idx),
          item: item,
          urduHint: item.hint,
          onResult: (ok) {
            widget.onAdaptive(ok);
            Future.delayed(const Duration(milliseconds: 300), () {
              if (!mounted) return;
              if (_idx + 1 < widget.lesson.practice.length) {
                setState(() => _idx++);
              } else {
                widget.onNext();
              }
            });
          },
        ),
      ],
    );
  }
}

// ============================ AI Challenge ============================

class _AiChallengeStep extends StatefulWidget {
  final Lesson lesson;
  final ValueChanged<bool> onAdaptive;
  final VoidCallback onNext;
  const _AiChallengeStep(
      {required this.lesson, required this.onAdaptive, required this.onNext});

  @override
  State<_AiChallengeStep> createState() => _AiChallengeStepState();
}

class _AiChallengeStepState extends State<_AiChallengeStep> {
  MCQItem? _item;
  bool _error = false;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final app = context.read<AppState>();
    final item = await AiService.generateChallenge(
        lesson: widget.lesson, difficulty: app.difficulty, klass: app.klass);
    if (!mounted) return;
    setState(() {
      if (item != null) {
        _item = item;
      } else {
        _error = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(
            '⚡ AI-GENERATED CHALLENGE · ${app.difficulty.toUpperCase()} MODE',
            color: AppColors.violet),
        if (_item == null && !_error)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(
                child:
                    TypingDots(prefix: 'Ustad AI is writing a fresh question')),
          ),
        if (_error) ...[
          Text(
              'The AI question service is unreachable — skipping this challenge for now.',
              style: AppText.body(color: AppColors.text.withOpacity(0.7))),
          const SizedBox(height: 14),
          AppButton(label: 'Continue →', onTap: widget.onNext),
        ],
        if (_item != null) ...[
          McqWidget(
            item: _item!,
            urduHint: _item!.hint,
            onResult: (ok) {
              widget.onAdaptive(ok);
              setState(() => _answered = true);
            },
          ),
          const SizedBox(height: 18),
          AppButton(
              label: 'Continue to quiz →',
              kind: BtnKind.ghost,
              onTap: _answered ? widget.onNext : null),
        ],
      ],
    );
  }
}

// ============================ Quiz ============================

class _QuizStep extends StatefulWidget {
  final Lesson lesson;
  final ValueChanged<bool> onAdaptive;
  final VoidCallback onNext;
  const _QuizStep(
      {required this.lesson, required this.onAdaptive, required this.onNext});

  @override
  State<_QuizStep> createState() => _QuizStepState();
}

class _QuizStepState extends State<_QuizStep> {
  int _idx = 0;
  int _score = 0;
  int _fails = 0;
  bool _done = false;

  void _retry() {
    final app = context.read<AppState>();
    setState(() {
      _fails++;
      if (_fails >= 3) app.forceEasy();
      _idx = 0;
      _score = 0;
      _done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final need = app.difficulty == 'easy' ? 2 : 3;

    if (_done) {
      final passed = _score >= need;
      return Column(
        children: [
          Text(passed ? '🎉' : '💪', style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 6),
          Text('$_score / ${widget.lesson.quiz.length} correct',
              style: AppText.display(size: 24)),
          const SizedBox(height: 8),
          Text(
            passed
                ? 'Quiz passed — the writing gate is open.'
                : 'You need $need correct. ${_fails + 1 >= 3 ? "Difficulty lowered — Ustad believes in you." : "Review the formula and try again — no rush."}',
            textAlign: TextAlign.center,
            style: AppText.body(color: AppColors.text.withOpacity(0.7)),
          ),
          const SizedBox(height: 18),
          passed
              ? AppButton(label: 'Continue →', onTap: widget.onNext)
              : AppButton(label: 'Try again', onTap: _retry),
        ],
      );
    }

    final item = widget.lesson.quiz[_idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(
            'MASTERY QUIZ · ${_idx + 1} / ${widget.lesson.quiz.length} · PASS MARK $need',
            color: AppColors.gold),
        McqWidget(
          key: ValueKey('$_idx-$_fails'),
          item: item,
          onResult: (ok) {
            widget.onAdaptive(ok);
            Future.delayed(const Duration(milliseconds: 200), () {
              if (!mounted) return;
              setState(() {
                if (ok) _score++;
                if (_idx + 1 < widget.lesson.quiz.length) {
                  _idx++;
                } else {
                  _done = true;
                }
              });
            });
          },
        ),
      ],
    );
  }
}

// ============================ Writing ============================

class _WritingStep extends StatefulWidget {
  final Lesson lesson;
  final VoidCallback onNext;
  const _WritingStep({required this.lesson, required this.onNext});

  @override
  State<_WritingStep> createState() => _WritingStepState();
}

class _WritingStepState extends State<_WritingStep> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  WritingFeedback? _feedback;

  int get _wordCount => _ctrl.text.trim().isEmpty
      ? 0
      : _ctrl.text.trim().split(RegExp(r'\s+')).length;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_wordCount < 10 || _busy) return;
    setState(() => _busy = true);
    final app = context.read<AppState>();
    final fb = await AiService.evaluateWriting(
      lesson: widget.lesson,
      essay: _ctrl.text.trim(),
      klass: app.klass,
      level: app.level ?? 'A1',
    );
    if (!mounted) return;
    setState(() {
      _feedback = fb;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fb = _feedback;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('WRITING EXERCISE — USTAD AI WILL CORRECT YOU',
            color: AppColors.blue),
        Text(widget.lesson.writing,
            style: AppText.body(color: AppColors.text.withOpacity(0.8))),
        const SizedBox(height: 14),
        TextField(
          controller: _ctrl,
          maxLines: 5,
          onChanged: (_) => setState(() {}),
          style: AppText.body(size: 15, height: 1.7),
          decoration: InputDecoration(
            hintText: 'Write here… (at least 10 words)',
            hintStyle: AppText.body(
                size: 15, color: AppColors.text.withOpacity(0.35)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.06),
            contentPadding: const EdgeInsets.all(16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.blue),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text('$_wordCount words',
            style: AppText.body(
                size: 12, color: AppColors.text.withOpacity(0.5))),
        const SizedBox(height: 14),
        if (fb == null)
          AppButton(
            label: _busy
                ? 'Ustad is reading your writing…'
                : 'Submit for AI correction →',
            onTap: (_busy || _wordCount < 10) ? null : _submit,
          ),
        if (fb != null)
          GlassCard(
            soft: true,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (fb.score != null)
                  Text('Score: ${fb.score} / 10',
                      style:
                          AppText.display(size: 22, color: AppColors.teal)),
                const SizedBox(height: 8),
                Text('💚 ${fb.praise}',
                    style: AppText.body(
                        color: AppColors.text.withOpacity(0.85))),
                if (fb.corrected != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.teal.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Corrected version:',
                            style: AppText.body(
                                size: 14, weight: FontWeight.w700)),
                        Text(fb.corrected!,
                            style: AppText.body(size: 14, height: 1.7)),
                      ],
                    ),
                  ),
                ],
                ...fb.mistakes.take(4).map((m) => Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.only(left: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                            left:
                                BorderSide(color: AppColors.rose, width: 3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: AppText.body(size: 14),
                              children: [
                                TextSpan(
                                  text: m.wrong,
                                  style: const TextStyle(
                                    color: Color(0xFFFF9DB3),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                const TextSpan(text: '  →  '),
                                TextSpan(
                                  text: m.right,
                                  style: const TextStyle(
                                      color: AppColors.teal,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          if (m.whyEn.isNotEmpty)
                            Text(m.whyEn,
                                style: AppText.body(
                                    size: 13,
                                    color:
                                        AppColors.text.withOpacity(0.65))),
                          if (m.whyUr.isNotEmpty)
                            Text(m.whyUr,
                                textDirection: TextDirection.rtl,
                                style: AppText.urdu(size: 14)),
                        ],
                      ),
                    )),
                const SizedBox(height: 16),
                AppButton(label: 'Claim mastery →', onTap: widget.onNext),
              ],
            ),
          ),
      ],
    );
  }
}

// ============================ Mastery ============================

class _MasteryStep extends StatefulWidget {
  final Lesson lesson;
  const _MasteryStep({required this.lesson});

  @override
  State<_MasteryStep> createState() => _MasteryStepState();
}

class _MasteryStepState extends State<_MasteryStep> {
  bool _claimed = false;

  void _claim() {
    if (_claimed) return;
    setState(() => _claimed = true);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) context.read<AppState>().completeLesson();
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dates = reviewIntervals
        .take(4)
        .map((d) =>
            DateFormat('d MMM').format(now.add(Duration(days: d))))
        .join(' · ');

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text('🏅', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 8),
            Text('Mastery achieved!',
                style: AppText.display(size: 28), textAlign: TextAlign.center),
            Text('شاباش! آپ نے ${widget.lesson.urduTitle} مکمل کر لیا',
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: AppText.urdu(size: 18)),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                _rewardChip('+120 XP', AppColors.gold),
                _rewardChip('+30 🪙', AppColors.gold),
                _rewardChip('🔥 Streak +1', AppColors.orange),
              ],
            ),
            const SizedBox(height: 22),
            GlassCard(
              soft: true,
              padding: const EdgeInsets.all(14),
              child: Text('📅 Spaced repetition scheduled: $dates …',
                  textAlign: TextAlign.center,
                  style: AppText.body(
                      size: 13, color: AppColors.text.withOpacity(0.75))),
            ),
            const SizedBox(height: 22),
            AppButton(
              label: _claimed
                  ? 'Unlocking next mission…'
                  : 'Claim reward & unlock next 🎁',
              kind: BtnKind.gold,
              onTap: _claimed ? null : _claim,
            ),
          ],
        ),
        if (_claimed)
          const Positioned.fill(
            child: SizedBox(height: 400, child: ConfettiOverlay()),
          ),
      ],
    );
  }

  Widget _rewardChip(String text, Color color) => GlassCard(
        soft: true,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Text(text,
            style: AppText.display(
                size: 15, weight: FontWeight.w800, color: color)),
      );
}
