import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../services/ai_service.dart';
import '../state/app_state.dart';
import 'common.dart';

/// Floating Ustad AI button (ports the fixed 🧑‍🏫 button).
class UstadChatFab extends StatelessWidget {
  const UstadChatFab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
            colors: [AppColors.violet, AppColors.violetDark]),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
              color: AppColors.violet.withOpacity(0.35),
              blurRadius: 30,
              spreadRadius: 2),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const UstadChatSheet(),
          ),
          child: const Center(child: Text('🧑‍🏫', style: TextStyle(fontSize: 26))),
        ),
      ),
    );
  }
}

class UstadChatSheet extends StatefulWidget {
  const UstadChatSheet({super.key});
  @override
  State<UstadChatSheet> createState() => _UstadChatSheetState();
}

class _UstadChatSheetState extends State<UstadChatSheet> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _busy = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _busy) return;
    final app = context.read<AppState>();
    app.addChat('user', text);
    _ctrl.clear();
    setState(() => _busy = true);
    _scrollToEnd();
    try {
      final reply = await AiService.ask(
        app.buildTeacherSystemPrompt(),
        List<Map<String, String>>.from(app.chatMessages),
        maxTokens: 800,
      );
      app.addChat('assistant', reply.isEmpty ? '…' : reply);
    } catch (e) {
      app.addChat('assistant',
          'I could not reach the AI service just now — please check your internet and try again in a moment.');
    }
    if (mounted) setState(() => _busy = false);
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.72,
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xF2141830),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              child: Row(
                children: [
                  const Text('🧑‍🏫', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text('Ustad AI',
                              style: AppText.display(
                                  size: 16, weight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          Text('اُستاد',
                              style: AppText.urdu(size: 13)),
                        ]),
                        Text('● online 24/7 — asks nothing, judges nothing',
                            style: AppText.body(
                                size: 11, color: AppColors.teal)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.text),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Messages
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  if (app.chatMessages.isEmpty)
                    GlassCard(
                      soft: true,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'Assalam-o-alaikum ${app.name}! 👋 Ask me anything about English — grammar, words, sentences.',
                              style: AppText.body(size: 14)),
                          const SizedBox(height: 6),
                          Text(
                              'مجھ سے انگریزی کا کوئی بھی سوال پوچھیں — اردو میں بھی پوچھ سکتے ہیں۔',
                              textDirection: TextDirection.rtl,
                              style: AppText.urdu(size: 15)),
                        ],
                      ),
                    ),
                  ...app.chatMessages.map((m) {
                    final isUser = m['role'] == 'user';
                    return Align(
                      alignment:
                          isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.72),
                        decoration: BoxDecoration(
                          color: isUser
                              ? AppColors.teal.withOpacity(0.16)
                              : Colors.white.withOpacity(0.06),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.1)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SelectableText(m['content'] ?? '',
                            style: AppText.body(size: 14)),
                      ),
                    );
                  }),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: TypingDots(prefix: 'Ustad is thinking'),
                    ),
                ],
              ),
            ),
            // Input
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: AppText.body(size: 14),
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Ask in English, Urdu or Roman Urdu…',
                        hintStyle: AppText.body(
                            size: 14,
                            color: AppColors.text.withOpacity(0.4)),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.06),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.14)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.14)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppButton(label: '➤', onTap: _busy ? null : _send),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
