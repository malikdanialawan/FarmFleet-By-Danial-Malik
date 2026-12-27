abstract final class AppConfig {
  static const String cloudinaryCloudName = 'r7efz53s';
  static const String cloudinaryUploadPreset = 'farmfleet_unsigned';

  // TODO: Replace with real FarmFleet support WhatsApp number before production launch.
  static const String supportWhatsApp = '923000000000';

  // TODO: Replace with your Gemini API key before enabling live AI responses.
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'YOUR_GEMINI_API_KEY',
  );
  static const String geminiModel = 'gemini-3.5-flash-lite';
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';
}
