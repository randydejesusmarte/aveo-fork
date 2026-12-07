import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/fuel/fuel_service.dart';
import '../../services/obd/obd_service.dart';
import '../../services/theme/liquid_glass_service.dart';
import '../../theme/app_theme.dart';
import '../fuel/fuel_panel.dart';
import '../gauges/gauges_panel.dart';
import '../launcher/app_launcher_dialog.dart';
import '../maps/maps_panel.dart';
import '../obd/obd_diagnostics_panel.dart';
import '../spotify/spotify_panel.dart';
import '../widgets/liquid_glass_container.dart';
import '../widgets/liquid_glass_settings_dialog.dart';
import '../youtube/youtube_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedPanelIndex = 0; // 0: Gauges, 1: OBD, 2: Maps, 3: Fuel, 4: Spotify, 5: YouTube
  late Timer _clockTimer;
  String _currentTimeStr = '';
  String _currentDateStr = '';

  // Volume OSD overlay state
  double _volumeLevel = 0.7;
  bool _showVolumeOsd = false;
  Timer? _volumeOsdTimer;

  @override
  void initState() {
    super.initState();
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
  }

  void _updateClock() {
    final now = DateTime.now();
    setState(() {
      _currentTimeStr = DateFormat('HH:mm:ss').format(now);
      _currentDateStr = DateFormat('EEE, d MMM').format(now).toUpperCase();
    });
  }

  void _adjustVolume(double delta) {
    setState(() {
      _volumeLevel = (_volumeLevel + delta).clamp(0.0, 1.0);
      _showVolumeOsd = true;
    });
    _volumeOsdTimer?.cancel();
    _volumeOsdTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showVolumeOsd = false);
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _volumeOsdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final obd = Provider.of<ObdService>(context);
    final fuel = Provider.of<FuelService>(context, listen: false);
    final glass = Provider.of<LiquidGlassService>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fuel.updateTripStats(0.25, obd.data.speedKmh);
    });

    return Scaffold(
      body: Stack(
        children: [
          // Dynamic Ambient Liquid Background Orbs
          Positioned(
            top: -60,
            left: 120,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: glass.borderGlowColor.withValues(alpha: 0.18),
                boxShadow: [
                  BoxShadow(
                    color: glass.borderGlowColor.withValues(alpha: 0.25),
                    blurRadius: 100,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: 80,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.blueAccent.withValues(alpha: 0.15),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.blueAccent.withValues(alpha: 0.20),
                    blurRadius: 120,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Dashboard Header Bar
                _buildTopHeader(context, obd, glass),

                // Volume OSD Floating Bar (if active)
                if (_showVolumeOsd) _buildVolumeOsdBar(),

                // Main Body: Left Navigation Sidebar & Center Panel Content
                Expanded(
                  child: Row(
                    children: [
                      _buildNavigationSidebar(glass),
                      Expanded(
                        child: IndexedStack(
                          index: _selectedPanelIndex,
                          children: const [
                            GaugesPanel(),
                            ObdDiagnosticsPanel(),
                            MapsPanel(),
                            FuelPanel(),
                            SpotifyPanel(),
                            YouTubePanel(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, ObdService obd, LiquidGlassService glass) {
    final data = obd.data;
    return LiquidGlassContainer(
      height: 62,
      borderRadius: 0,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Logo & Car Name
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: glass.borderGlowColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.directions_car_filled_rounded, color: glass.borderGlowColor, size: 24),
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CHEVROLET AVEO',
                      style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
                    ),
                    Text(
                      'LIQUID GLASS • FLUTTER FORK',
                      style: TextStyle(color: glass.borderGlowColor, fontWeight: FontWeight.w600, fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(width: 20),
            const SizedBox(
              height: 32,
              child: VerticalDivider(color: AppTheme.cardBorderDark),
            ),
            const SizedBox(width: 12),

            // Speed & RPM Telemetry Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: glass.glassTint.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: glass.borderGlowColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.speed_rounded, color: glass.borderGlowColor, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    '${data.speedKmh.toStringAsFixed(0)} km/h',
                    style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${data.engineRpm.toStringAsFixed(0)} RPM',
                    style: const TextStyle(color: AppTheme.blueAccent, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 20),

            // Volume Adjust Quick Buttons
            IconButton(
              icon: const Icon(Icons.volume_down_rounded, color: AppTheme.textSecondary, size: 22),
              onPressed: () => _adjustVolume(-0.05),
            ),
            IconButton(
              icon: const Icon(Icons.volume_up_rounded, color: AppTheme.textSecondary, size: 22),
              onPressed: () => _adjustVolume(0.05),
            ),

            const SizedBox(
              height: 32,
              child: VerticalDivider(color: AppTheme.cardBorderDark),
            ),
            const SizedBox(width: 8),

            // Liquid Glass Personalization Button
            IconButton(
              icon: Icon(Icons.blur_on_rounded, color: glass.borderGlowColor, size: 26),
              tooltip: 'Personalizar Liquid Glass',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => const LiquidGlassSettingsDialog(),
                );
              },
            ),

            const SizedBox(width: 8),

            // App Launcher Grid Button
            IconButton(
              icon: const Icon(Icons.grid_view_rounded, color: AppTheme.textPrimary, size: 24),
              tooltip: 'Lanzador de Aplicaciones',
              onPressed: () {
                showDialog(context: context, builder: (_) => const AppLauncherDialog());
              },
            ),

            const SizedBox(width: 12),

            // OBD Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: data.isConnected ? AppTheme.greenSuccess.withValues(alpha: 0.15) : AppTheme.redCritical.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: data.isConnected ? AppTheme.greenSuccess : AppTheme.redCritical),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: data.isConnected ? AppTheme.greenSuccess : AppTheme.redCritical,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    data.isConnected ? (obd.isSimulating ? 'SIM OBD' : 'OBD OK') : 'OFFLINE',
                    style: TextStyle(
                      color: data.isConnected ? AppTheme.greenSuccess : AppTheme.redCritical,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Digital Clock & Date
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _currentTimeStr,
                  style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5),
                ),
                Text(
                  _currentDateStr,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 9, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVolumeOsdBar() {
    return Container(
      color: AppTheme.blueAccent.withValues(alpha: 0.9),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.volume_up_rounded, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Text(
            'VOLUMEN: ${(_volumeLevel * 100).toStringAsFixed(0)}%',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: LinearProgressIndicator(
              value: _volumeLevel,
              backgroundColor: Colors.black26,
              color: AppTheme.cyanAccent,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationSidebar(LiquidGlassService glass) {
    return LiquidGlassContainer(
      width: 76,
      borderRadius: 0,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          _buildNavTab(0, Icons.speed_rounded, 'Gauges', glass),
          _buildNavTab(1, Icons.build_rounded, 'OBD2', glass),
          _buildNavTab(2, Icons.map_rounded, 'Mapa', glass),
          _buildNavTab(3, Icons.local_gas_station_rounded, 'Gasolina', glass),
          _buildNavTab(4, Icons.music_note_rounded, 'Spotify', glass),
          _buildNavTab(5, Icons.play_circle_fill_rounded, 'YouTube', glass),
        ],
      ),
    );
  }

  Widget _buildNavTab(int index, IconData icon, String label, LiquidGlassService glass) {
    final bool isSelected = _selectedPanelIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedPanelIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 72,
        height: 64,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(
              color: isSelected ? glass.borderGlowColor : Colors.transparent,
              width: 4,
            ),
          ),
          color: isSelected ? glass.borderGlowColor.withValues(alpha: 0.15) : Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? glass.borderGlowColor : AppTheme.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.textPrimary : AppTheme.textMuted,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
