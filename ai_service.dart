import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config.dart';
import '../data/models.dart';

/// All Claude AI calls go through the same secure Vercel backend (/api/chat)
/// as the website — the API key never lives inside the app.
class AiService {
  static Future<String> ask(
    String system,
    List<Map<String, String>> messages, {
    int maxTokens = 1000,
  }) async {
    if (!AppConfig.backendConfigured) {
      throw Exception(
          'Backend not configured. Open lib/core/config.dart and set your Vercel URL.');
    }
    final res = await http
        .post(
          Uri.parse(AppConfig.chatEndpoint),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'model': AppConfig.aiModel,
            'max_tokens': maxTokens,
            'system': system,
            'messages': messages,
          }),
        )
        .timeout(const Duration(seconds: 45));

    final data = jsonDecode(res.body);
    if (data is! Map || data['content'] == null) {
      throw Exception('Unexpected AI response');
    }
    final content = (data['content'] as List);
    return content
        .where((b) => b is Map && b['type'] == 'text')
        .map((b) => '${b['text']}')
        .join('\n');
  }

  /// Extract a JSON object from a model reply (strips ``` fences etc).
  static Map<String, dynamic> extractJson(String text) {
    final clean = text.replaceAll(RegExp(r'```json|```'), '');
    final s = clean.indexOf('{');
    final e = clean.lastIndexOf('}');
    if (s == -1 || e == -1 || e <= s) throw const FormatException('No JSON found');
    return jsonDecode(clean.substring(s, e + 1)) as Map<String, dynamic>;
  }

  /// AI-generated challenge MCQ (Step 7 of the lesson engine).
  static Future<MCQItem?> generateChallenge({
    required Lesson lesson,
    required String difficulty,
    required String klass,
  }) async {
    try {
      final existing = lesson.quiz.map((q) => q.q).join(' | ');
      final raw = await ask(
        'You generate one English grammar MCQ. Respond with ONLY valid JSON, no markdown, no preamble.',
        [
          {
            'role': 'user',
            'content':
                'Create ONE $difficulty difficulty multiple-choice question testing "${lesson.title}" for a Class $klass Urdu-speaking student. Do NOT reuse these: $existing. JSON shape: {"q":"sentence with ___","opts":["a","b","c","d"],"a":0,"explain_en":"one line","explain_ur":"one line in Urdu script"}'
          }
        ],
        maxTokens: 500,
      );
      final item = MCQItem.fromJson(extractJson(raw));
      return item.isValid ? item : null;
    } catch (_) {
      return null;
    }
  }

  /// AI writing evaluation (Step 9 of the lesson engine).
  static Future<WritingFeedback> evaluateWriting({
    required Lesson lesson,
    required String essay,
    required String klass,
    required String level,
  }) async {
    try {
      final raw = await ask(
        'You are an English writing evaluator for Urdu-speaking students. Respond with ONLY valid JSON, no markdown.',
        [
          {
            'role': 'user',
            'content':
                'Task: "${lesson.writing}". Student (Class $klass, level $level) wrote: "$essay". Return JSON: {"score": 1-10, "corrected": "fully corrected version", "mistakes":[{"wrong":"...","right":"...","why_en":"one short line","why_ur":"one short line in Urdu script"}], "praise":"one warm specific line"}'
          }
        ],
        maxTokens: 900,
      );
      return WritingFeedback.fromJson(extractJson(raw));
    } catch (_) {
      return WritingFeedback.offline();
    }
  }
}
