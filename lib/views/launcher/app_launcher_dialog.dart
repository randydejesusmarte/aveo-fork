import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/launcher/app_launcher_service.dart';
import '../../theme/app_theme.dart';

class AppLauncherDialog extends StatelessWidget {
  const AppLauncherDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppLauncherService>(
      builder: (context, launcher, child) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.apps_rounded, color: AppTheme.cyanAccent),
              SizedBox(width: 10),
              Text('Accesos Directos del Auto / Aplicaciones'),
            ],
          ),
          content: SizedBox(
            width: 500,
            height: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: launcher.shortcuts.length,
              itemBuilder: (context, index) {
                final app = launcher.shortcuts[index];
                return InkWell(
                  onTap: () {
                    launcher.launchApp(app);
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: app.accentColor.withValues(alpha: 0.6), width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(app.iconData, color: app.accentColor, size: 36),
                        const SizedBox(height: 8),
                        Text(
                          app.label,
                          style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cerrar'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }
}
