import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/models.dart';

// ============================ Buttons ============================

enum BtnKind { primary, ghost, gold }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final bool full;

  const AppButton({
    super.key,
    required this.label,
    this.onTap,
    this.kind = BtnKind.primary,
    this.full = false,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    Gradient? gradient;
    Color? bg;
    Color fg;
    Border? border;
    switch (kind) {
      case BtnKind.primary:
        gradient = const LinearGradient(
            colors: [AppColors.teal, AppColors.tealDark]);
        fg = const Color(0xFF04110D);
        break;
      case BtnKind.gold:
        gradient = const LinearGradient(
            colors: [AppColors.gold, AppColors.goldDark]);
        fg = const Color(0xFF1A1200);
        break;
      case BtnKind.ghost:
        bg = Colors.white.withOpacity(0.07);
        fg = AppColors.text;
        border = Border.all(color: Colors.white.withOpacity(0.15));
        break;
    }
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Ink(
            width: full ? double.infinity : null,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 26),
            decoration: BoxDecoration(
              gradient: gradient,
              color: bg,
              border: border,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppText.display(
                  size: 15, weight: FontWeight.w700, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================ Stat chip ============================

class StatChip extends StatelessWidget {
  final String icon, label, value;
  final Color color;
  const StatChip(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      soft: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: AppText.label(
                      size: 9, color: AppColors.text.withOpacity(0.55))),
              Text(value,
                  style: AppText.display(
                      size: 15, weight: FontWeight.w700, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================ Section label ============================

class SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  const SectionLabel(this.text, {super.key, this.color = AppColors.teal});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(text, style: AppText.label(color: color)),
    );
  }
}

// ============================ MCQ widget ============================

class McqWidget extends StatefulWidget {
  final MCQItem item;
  final String? urduHint;
  final ValueChanged<bool> onResult;

  const McqWidget(
      {super.key, required this.item, this.urduHint, required this.onResult});

  @override
  State<McqWidget> createState() => _McqWidgetState();
}

class _McqWidgetState extends State<McqWidget> {
  int? picked;

  void _pick(int i) {
    if (picked != null) return;
    setState(() => picked = i);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) widget.onResult(i == widget.item.a);
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = picked != null;
    final correct = picked == widget.item.a;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.item.q,
            style: AppText.display(size: 20, weight: FontWeight.w600)),
        const SizedBox(height: 18),
        ...List.generate(widget.item.opts.length, (i) {
          Color borderC = Colors.white.withOpacity(0.14);
          Color bg = Colors.white.withOpacity(0.05);
          if (done && i == widget.item.a) {
            borderC = AppColors.teal;
            bg = AppColors.teal.withOpacity(0.14);
          } else if (done && i == picked && !correct) {
            borderC = AppColors.rose;
            bg = AppColors.rose.withOpacity(0.12);
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: done ? null : () => _pick(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderC),
                  ),
                  child: Row(
                    children: [
                      Text(String.fromCharCode(65 + i),
                          style: AppText.body(
                              weight: FontWeight.w700,
                              color: AppColors.text.withOpacity(0.5))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(widget.item.opts[i],
                              style: AppText.body(size: 16))),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (done && !correct && widget.urduHint != null) ...[
          const SizedBox(height: 6),
          Text('💡 ${widget.urduHint}',
              textDirection: TextDirection.rtl,
              style: AppText.urdu(size: 15)),
        ],
        if (done)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              correct ? 'Shabash! Correct ✓' : 'Not quite — see the green answer',
              style: AppText.display(
                  size: 15,
                  weight: FontWeight.w700,
                  color: correct ? AppColors.teal : AppColors.rose),
            ),
          ),
      ],
    );
  }
}

// ============================ Confetti ============================

class _Particle {
  final double x, delay, size, phase, rotSpeed;
  final Color color;
  _Particle(Random r)
      : x = r.nextDouble(),
        delay = r.nextDouble() * 0.25,
        size = 8 + r.nextDouble() * 8,
        phase = r.nextDouble() * pi * 2,
        rotSpeed = 2 + r.nextDouble() * 4,
        color = const [
          AppColors.teal,
          AppColors.gold,
          AppColors.violet,
          AppColors.rose,
          AppColors.blue,
        ][r.nextInt(5)];
}

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key});
  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rand = Random();
    _particles = List.generate(60, (_) => _Particle(rand));
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3200))
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_particles, _c.value),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;
  _ConfettiPainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final local =
          ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0).toDouble();
      if (local <= 0) continue;
      final y = local * (size.height + 40) - 20;
      final x = p.x * size.width + sin(local * 6 + p.phase) * 22;
      paint.color = p.color.withOpacity(1 - local * 0.25);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * p.rotSpeed * pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero, width: p.size * 0.6, height: p.size),
            const Radius.circular(3)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

// ============================ Typing dots ============================

class TypingDots extends StatefulWidget {
  final String prefix;
  const TypingDots({super.key, this.prefix = ''});
  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        double op(int i) {
          final v = (_c.value + i * 0.2) % 1.0;
          return 0.3 + 0.7 * (0.5 + 0.5 * sin(v * pi * 2));
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.prefix.isNotEmpty)
              Text('${widget.prefix} ',
                  style: AppText.body(
                      size: 13, color: AppColors.text.withOpacity(0.7))),
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Opacity(
                    opacity: op(i),
                    child: const Text('●',
                        style: TextStyle(fontSize: 10, color: AppColors.text))),
              ),
          ],
        );
      },
    );
  }
}
