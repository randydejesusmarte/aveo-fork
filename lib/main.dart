import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/fuel/fuel_service.dart';
import 'services/launcher/app_launcher_service.dart';
import 'services/media/spotify_service.dart';
import 'services/media/youtube_service.dart';
import 'services/obd/obd_service.dart';
import 'services/theme/liquid_glass_service.dart';
import 'theme/app_theme.dart';
import 'views/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Prefer landscape orientation for automotive head units
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Hide Android status bar & navigation bar for immersive head unit display
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const AveoCarApp());
}

class AveoCarApp extends StatelessWidget {
  const AveoCarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LiquidGlassService()),
        ChangeNotifierProvider(create: (_) => ObdService()),
        ChangeNotifierProvider(create: (_) => FuelService()),
        ChangeNotifierProvider(create: (_) => SpotifyService()),
        ChangeNotifierProvider(create: (_) => YouTubeService()),
        ChangeNotifierProvider(create: (_) => AppLauncherService()),
      ],
      child: MaterialApp(
        title: 'Chevrolet Aveo Car UI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
