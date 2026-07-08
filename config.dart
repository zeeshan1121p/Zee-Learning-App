/// App-wide configuration.
class AppConfig {
  /// ⚠️ IMPORTANT: put YOUR deployed Vercel URL here (no trailing slash).
  /// Example: https://zeeshan-academy.vercel.app
  /// The Flutter app reuses the same secure /api/chat backend as your website,
  /// so your Anthropic API key stays hidden on the server.
  static const String backendUrl = "https://YOUR-PROJECT.vercel.app";

  static const String chatEndpoint = "$backendUrl/api/chat";
  static const String aiModel = "claude-sonnet-4-6";

  static bool get backendConfigured => !backendUrl.contains("YOUR-PROJECT");
}
