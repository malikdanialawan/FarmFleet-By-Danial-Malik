import 'package:farmfleet/core/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';

abstract final class WhatsAppSupportLauncher {
  static Uri get supportUri => Uri.https('wa.me', '/${AppConfig.supportWhatsApp}');

  static Future<bool> launchSupportChat() async {
    final uri = supportUri;
    try {
      final launchedExternal = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launchedExternal) {
        return true;
      }
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }
}
