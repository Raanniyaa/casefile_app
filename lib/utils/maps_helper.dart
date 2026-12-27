import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// Google Maps mein jagah kholo (directions true ho to raasta dikhao)
Future<void> openInGoogleMaps(
    BuildContext context,
    double lat,
    double lng, {
      bool directions = false,
    }) async {
  final url = directions
      ? 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'
      : 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

  bool opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    debugPrint('openInGoogleMaps error: $e');
  }

  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open Google Maps')),
    );
  }
}