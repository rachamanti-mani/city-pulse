import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyService {
  EmergencyService._();

  static final EmergencyService instance = EmergencyService._();

  Future<void> callPolice() async {
    await _call("112");
  }

  Future<void> callAmbulance() async {
    await _call("108");
  }

  Future<void> callFire() async {
    await _call("101");
  }

  Future<void> callWomenHelpline() async {
    await _call("181");
  }

  Future<void> openLocation(
      double latitude,
      double longitude,
      ) async {
    final uri = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude",
    );

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> openNearbyHospitals() async {
    final uri = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=hospitals+near+me",
    );

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> shareLocation(
      String mapsUrl,
      ) async {
    await Share.share(
      '''
🚨 EMERGENCY

I need immediate assistance.

📍 My Live Location:
$mapsUrl

Shared from City Pulse.
''',
    );
  }

  Future<void> _call(String number) async {
    final uri = Uri.parse("tel:$number");

    await launchUrl(uri);
  }
}