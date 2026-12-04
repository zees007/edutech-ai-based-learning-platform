import 'package:url_launcher/url_launcher.dart';

/// Centralized mobile store URLs for EduTech AI's iOS and Android apps.
///
/// Replace these placeholder URLs with your live App Store and Google Play
/// listing links once published.
class AppStoreLinks {
  AppStoreLinks._();

  // TODO(release): Replace with live Apple App Store URL once published.
  static const String iosAppStoreUrl =
      'https://apps.apple.com/app/edutech-ai/id0000000000';

  // TODO(release): Replace with live Google Play Store URL once published.
  static const String androidPlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.devzees.edutechai';

  /// Launches an external app store URL safely.
  static Future<bool> openStoreUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return false;
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
