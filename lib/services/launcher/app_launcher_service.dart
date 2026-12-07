import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/app_link.dart';

class AppLauncherService extends ChangeNotifier {
  final List<AppLink> _shortcuts = [
    const AppLink(
      id: 'zlink',
      label: 'CarPlay / Zlink',
      packageName: 'com.zspace.zlink',
      iconData: Icons.directions_car_rounded,
      accentColor: Colors.blueAccent,
      isLauncherShortcut: true,
    ),
    const AppLink(
      id: 'radio',
      label: 'Radio FM',
      packageName: 'com.android.fmradio',
      iconData: Icons.radio_rounded,
      accentColor: Colors.amber,
      isLauncherShortcut: true,
    ),
    const AppLink(
      id: 'bt_music',
      label: 'BT Music',
      packageName: 'com.android.bluetooth.music',
      iconData: Icons.bluetooth_audio_rounded,
      accentColor: Colors.cyan,
      isLauncherShortcut: true,
    ),
    const AppLink(
      id: 'maps',
      label: 'Google Maps',
      packageName: 'com.google.android.apps.maps',
      iconData: Icons.map_rounded,
      accentColor: Colors.greenAccent,
      isLauncherShortcut: true,
    ),
    const AppLink(
      id: 'settings',
      label: 'Ajustes Auto',
      packageName: 'com.android.settings',
      iconData: Icons.settings_rounded,
      accentColor: Colors.purpleAccent,
      isLauncherShortcut: true,
    ),
  ];

  List<AppLink> get shortcuts => List.unmodifiable(_shortcuts);

  Future<bool> launchApp(AppLink app) async {
    try {
      // Try scheme launching or fallback URL
      final Uri uri = Uri.parse('android-app://${app.packageName}');
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('Launch app error: $e');
    }
    return false;
  }
}
