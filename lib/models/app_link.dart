import 'package:material_ui/material_ui.dart';

class AppLink {
  final String id;
  final String label;
  final String packageName;
  final IconData iconData;
  final Color accentColor;
  final bool isLauncherShortcut;

  const AppLink({
    required this.id,
    required this.label,
    required this.packageName,
    required this.iconData,
    this.accentColor = Colors.cyan,
    this.isLauncherShortcut = false,
  });
}
