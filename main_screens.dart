import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../data/curriculum.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

// ============================ WELCOME ============================

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _nameCtrl = TextEditingController();
  String? _klass;
  static const _classes = ['5', '6', '7', '8', '9', '10', '11', '12', 'Self-learner'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canStart = _nameCtrl.text.trim().isNotEmpty && _klass != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      child: Column(
        children: [
          const Text('🧑‍🏫', style: TextStyle(fontSize: 54)),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              style: AppText.display(size: 38, letterSpacing: -1),
              children: const [
                TextSpan(text: 'Zeeshan '),
                TextSpan(
                    text: 'Academy', style: TextStyle(color: AppColors.teal)),
              ],
            ),
          ),
          Text('زیشان اکیڈمی — آپ کا ذاتی انگریزی اُستاد',
              textDirection: TextDirection.rtl,
              style: AppText.urdu(size: 18)),
          const SizedBox(height: 14),
          Text(
            'One mission at a time. Master each skill, unlock the next.\nYour personal English teacher, awake 24 hours.',
            textAlign: TextAlign.center,
            style: AppText.body(color: AppColors.text.withOpacity(0.65)),
          ),
          const SizedBox(height: 32),
          GlassCard(
            glow: true,
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR NAME',
                    style: AppText.label(
                        color: AppColors.text.withOpacity(0.6))),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameCtrl,
                  onChanged: (_) => setState(() {}),
                  style: AppText.body(size: 16),
                  decoration: InputDecoration(
                    hintText: 'e.g. Ayesha',
                    hintStyle: AppText.body(
                        size: 16, color: AppColors.text.withOpacity(0.35)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.06),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: Colors.white.withOpacity(0.15)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.teal),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('YOUR CLASS',
                    style: AppText.label(
                        color: AppColors.text.withOpacity(0.6))),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _classes.map((c) {
                    final sel = _klass == c;
                    return InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _klass = c),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppColors.teal.withOpacity(0.15)
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: sel
                                  ? AppColors.teal
                                  : Colors.white.withOpacity(0.15)),
                        ),
                        child: Text(
                          c == 'Self-learner' ? c : 'Class $c',
                          style: AppText.body(
                              size: 14,
                              weight: FontWeight.w600,
                              color: sel ? AppColors.teal : AppColors.text),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Begin diagnostic test →',
                  full: true,
                  onTap: canStart
                      ? () => context
                          .read<AppState>()
                          .start(_nameCtrl.text.trim(), _klass!)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================ DIAGNOSTIC ============================

class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({super.key});
  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  int _i = 0;
  int _score = 0;
  final List<String> _wrong = [];

  void _onResult(bool correct) {
    final item = diagnostic[_i];
    final ns = correct ? _score + 1 : _score;
    if (!correct) _wrong.add(item.skill);
    if (_i + 1 < diagnostic.length) {
      setState(() {
        _score = ns;
        _i++;
      });
    } else {
      context.read<AppState>().finishDiagnostic(ns, List.of(_wrong));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('DIAGNOSTIC TEST',
                  style: AppText.label(
                      color: AppColors.text.withOpacity(0.65))),
              Text('Question ${_i + 1} / ${diagnostic.length}',
                  style: AppText.body(
                      size: 13, color: AppColors.text.withOpacity(0.65))),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: _i / diagnostic.length,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: const AlwaysStoppedAnimation(AppColors.teal),
            ),
          ),
          const SizedBox(height: 28),
          GlassCard(
            glow: true,
            padding: const EdgeInsets.all(28),
            child: McqWidget(
                key: ValueKey(_i),
                item: diagnostic[_i].item,
                onResult: _onResult),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              "Don't worry about mistakes — this only helps Ustad AI find your true level.",
              textAlign: TextAlign.center,
              style: AppText.body(
                  size: 13, color: AppColors.text.withOpacity(0.45)),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================ RESULTS ============================

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  static const _levelInfo = {
    'A1': [
      'Foundation',
      'We will build your English from the very base — step by step.'
    ],
    'A2': [
      'Elementary',
      'You know the basics! We will strengthen grammar and add real fluency.'
    ],
    'B1': [
      'Intermediate',
      'Strong start! We will push you toward confident, natural English.'
    ],
  };

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final info = _levelInfo[app.level] ?? _levelInfo['A1']!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 56),
      child: GlassCard(
        glow: true,
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Text('🎯', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 8),
            Text('AI EVALUATION COMPLETE',
                style:
                    AppText.label(color: AppColors.text.withOpacity(0.6))),
            const SizedBox(height: 8),
            Text('${app.level} — ${info[0]}',
                textAlign: TextAlign.center,
                style: AppText.display(size: 32, color: AppColors.teal)),
            const SizedBox(height: 6),
            Text(info[1],
                textAlign: TextAlign.center,
                style:
                    AppText.body(color: AppColors.text.withOpacity(0.7))),
            if (app.weak.isNotEmpty) ...[
              const SizedBox(height: 18),
              GlassCard(
                soft: true,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('WEAKNESS DETECTION',
                        style: AppText.label(
                            color: AppColors.text.withOpacity(0.6))),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: app.weak
                          .map((w) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.rose.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                      color:
                                          AppColors.rose.withOpacity(0.4)),
                                ),
                                child: Text(w,
                                    style: AppText.body(
                                        size: 13,
                                        color: const Color(0xFFFFB3C4))),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                        'Your roadmap has been personalised around these areas.',
                        style: AppText.body(
                            size: 13,
                            color: AppColors.text.withOpacity(0.6))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 26),
            AppButton(
                label: 'Generate my roadmap →',
                full: true,
                onTap: () => context.read<AppState>().go(Screen.roadmap)),
          ],
        ),
      ),
    );
  }
}

// ============================ ROADMAP ============================

class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final lesson = app.currentLesson;
    final allDone = app.allLessonsDone;
    final int nextIdx =
        (app.lessonIdx + 1).clamp(0, lessons.length - 1).toInt();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Salam, ${app.name} 👋',
                      style: AppText.display(size: 22)),
                  Text('Level ${app.level} · Class ${app.klass}',
                      style: AppText.body(
                          size: 13,
                          color: AppColors.text.withOpacity(0.55))),
                ],
              ),
              Wrap(spacing: 10, runSpacing: 10, children: [
                StatChip(
                    icon: '⚡',
                    label: 'XP',
                    value: '${app.xp}',
                    color: AppColors.gold),
                StatChip(
                    icon: '🪙',
                    label: 'Coins',
                    value: '${app.coins}',
                    color: AppColors.gold),
                StatChip(
                    icon: '🔥',
                    label: 'Streak',
                    value: '${app.streak}',
                    color: AppColors.orange),
              ]),
            ],
          ),
          const SizedBox(height: 26),
          Text("TODAY'S GOAL · GRAMMAR KINGDOM 👑",
              style: AppText.label(color: AppColors.text.withOpacity(0.55))),
          const SizedBox(height: 10),

          // Mission card
          if (!allDone && lesson != null)
            GlassCard(
              glow: true,
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CURRENT MISSION',
                      style: AppText.label(color: AppColors.teal)),
                  const SizedBox(height: 10),
                  Text('${lesson.emoji} ${lesson.title}',
                      style: AppText.display(size: 32)),
                  Text(lesson.urduTitle,
                      textDirection: TextDirection.rtl,
                      style: AppText.urdu(size: 20)),
                  const SizedBox(height: 12),
                  Text(lesson.intro,
                      style: AppText.body(
                          color: AppColors.text.withOpacity(0.7))),
                  const SizedBox(height: 22),
                  AppButton(
                      label: 'Start mission →   +120 XP',
                      onTap: () =>
                          context.read<AppState>().go(Screen.lesson)),
                ],
              ),
            )
          else
            GlassCard(
              glow: true,
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Text('🏆', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 8),
                  Text('Grammar Kingdom — Chapter 1 complete!',
                      textAlign: TextAlign.center,
                      style: AppText.display(size: 24)),
                  const SizedBox(height: 8),
                  Text(
                    'New missions arrive here in the full platform. Keep your reviews fresh below, and talk to Ustad AI anytime.',
                    textAlign: TextAlign.center,
                    style: AppText.body(
                        color: AppColors.text.withOpacity(0.7)),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 14),

          // Progress + milestone
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GlassCard(
                  soft: true,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PROGRESS',
                          style: AppText.label(
                              color: AppColors.text.withOpacity(0.55))),
                      Text('${app.progressPct}%',
                          style: AppText.display(
                              size: 26, color: AppColors.teal)),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: app.progressPct / 100,
                          minHeight: 6,
                          backgroundColor: Colors.white.withOpacity(0.08),
                          valueColor: const AlwaysStoppedAnimation(
                              AppColors.teal),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: GlassCard(
                  soft: true,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('NEXT MILESTONE',
                          style: AppText.label(
                              color: AppColors.text.withOpacity(0.55))),
                      const SizedBox(height: 6),
                      Text(
                        allDone
                            ? 'Vocabulary Kingdom 🔒'
                            : app.lessonIdx + 1 < lessons.length
                                ? '${lessons[nextIdx].emoji} ${lessons[nextIdx].title}'
                                : 'Kingdom Badge 🏅',
                        style: AppText.display(
                            size: 15, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text('Unlocks after mastery — no skipping.',
                          style: AppText.body(
                              size: 12,
                              color: AppColors.text.withOpacity(0.5))),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Spaced repetition
          if (app.reviews.isNotEmpty) ...[
            const SizedBox(height: 14),
            GlassCard(
              soft: true,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SPACED REPETITION',
                      style: AppText.label(
                          color: AppColors.text.withOpacity(0.55))),
                  const SizedBox(height: 4),
                  Text(
                      '📅 Review ${app.reviews.first.lesson} on ${app.reviews.first.date}',
                      style: AppText.body(size: 14)),
                  Text('then 3 → 7 → 15 → 30 → 60 → 90 days',
                      style: AppText.body(
                          size: 12,
                          color: AppColors.text.withOpacity(0.5))),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
