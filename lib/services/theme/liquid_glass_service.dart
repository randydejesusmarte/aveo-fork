import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LiquidGlassPreset {
  final String name;
  final Color borderGlowColor;
  final Color glassTint;
  final double blurSigma;
  final double glassOpacity;
  final double borderOpacity;

  const LiquidGlassPreset({
    required this.name,
    required this.borderGlowColor,
    required this.glassTint,
    required this.blurSigma,
    required this.glassOpacity,
    required this.borderOpacity,
  });
}

class LiquidGlassService extends ChangeNotifier {
  static const String _prefsBlurKey = 'aveo_glass_blur';
  static const String _prefsOpacityKey = 'aveo_glass_opacity';
  static const String _prefsBorderOpacityKey = 'aveo_glass_border_opacity';
  static const String _prefsBorderColorKey = 'aveo_glass_border_color';
  static const String _prefsTintKey = 'aveo_glass_tint';
  static const String _prefsSheenKey = 'aveo_glass_sheen';
  static const String _prefsRadiusKey = 'aveo_glass_radius';

  double _blurSigma = 12.0;
  double _glassOpacity = 0.22;
  double _borderOpacity = 0.40;
  Color _borderGlowColor = const Color(0xFF00E5FF); // Cyan Accent
  Color _glassTint = const Color(0xFF131822); // Surface Dark
  bool _enableRefractionSheen = true;
  double _borderRadius = 16.0;

  double get blurSigma => _blurSigma;
  double get glassOpacity => _glassOpacity;
  double get borderOpacity => _borderOpacity;
  Color get borderGlowColor => _borderGlowColor;
  Color get glassTint => _glassTint;
  bool get enableRefractionSheen => _enableRefractionSheen;
  double get borderRadius => _borderRadius;

  static const List<Color> borderGlowPresets = [
    Color(0xFF00E5FF), // Cyan
    Color(0xFF2979FF), // Electric Blue
    Color(0xFFD500F9), // Cyber Violet
    Color(0xFF00E676), // Emerald
    Color(0xFFFF9100), // Amber Gold
    Color(0xFFFFFFFF), // Crystal White
  ];

  static const List<Color> glassTintPresets = [
    Color(0xFF131822), // Carbon Dark
    Color(0xFF0A192F), // Deep Azure
    Color(0xFF190A2F), // Midnight Purple
    Color(0xFF0A2F1D), // Dark Emerald
    Color(0xFF000000), // Pure Black Glass
  ];

  static const List<LiquidGlassPreset> themePresets = [
    LiquidGlassPreset(
      name: 'Cyan Cyber',
      borderGlowColor: Color(0xFF00E5FF),
      glassTint: Color(0xFF131822),
      blurSigma: 14.0,
      glassOpacity: 0.22,
      borderOpacity: 0.45,
    ),
    LiquidGlassPreset(
      name: 'Neon Violet',
      borderGlowColor: Color(0xFFD500F9),
      glassTint: Color(0xFF190A2F),
      blurSigma: 16.0,
      glassOpacity: 0.25,
      borderOpacity: 0.50,
    ),
    LiquidGlassPreset(
      name: 'Emerald Sport',
      borderGlowColor: Color(0xFF00E676),
      glassTint: Color(0xFF0A2F1D),
      blurSigma: 12.0,
      glassOpacity: 0.20,
      borderOpacity: 0.40,
    ),
    LiquidGlassPreset(
      name: 'Gold Amber',
      borderGlowColor: Color(0xFFFF9100),
      glassTint: Color(0xFF1D1408),
      blurSigma: 15.0,
      glassOpacity: 0.24,
      borderOpacity: 0.55,
    ),
    LiquidGlassPreset(
      name: 'Pure Crystal',
      borderGlowColor: Color(0xFFFFFFFF),
      glassTint: Color(0xFF090C10),
      blurSigma: 20.0,
      glassOpacity: 0.15,
      borderOpacity: 0.60,
    ),
  ];

  LiquidGlassService() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _blurSigma = prefs.getDouble(_prefsBlurKey) ?? 12.0;
      _glassOpacity = prefs.getDouble(_prefsOpacityKey) ?? 0.22;
      _borderOpacity = prefs.getDouble(_prefsBorderOpacityKey) ?? 0.40;
      _enableRefractionSheen = prefs.getBool(_prefsSheenKey) ?? true;
      _borderRadius = prefs.getDouble(_prefsRadiusKey) ?? 16.0;

      final int? borderVal = prefs.getInt(_prefsBorderColorKey);
      if (borderVal != null) _borderGlowColor = Color(borderVal);

      final int? tintVal = prefs.getInt(_prefsTintKey);
      if (tintVal != null) _glassTint = Color(tintVal);

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading LiquidGlass prefs: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefsBlurKey, _blurSigma);
      await prefs.setDouble(_prefsOpacityKey, _glassOpacity);
      await prefs.setDouble(_prefsBorderOpacityKey, _borderOpacity);
      await prefs.setBool(_prefsSheenKey, _enableRefractionSheen);
      await prefs.setDouble(_prefsRadiusKey, _borderRadius);
      await prefs.setInt(_prefsBorderColorKey, _borderGlowColor.toARGB32());
      await prefs.setInt(_prefsTintKey, _glassTint.toARGB32());
    } catch (e) {
      debugPrint('Error saving LiquidGlass prefs: $e');
    }
  }

  void updateSettings({
    double? blurSigma,
    double? glassOpacity,
    double? borderOpacity,
    Color? borderGlowColor,
    Color? glassTint,
    bool? enableRefractionSheen,
    double? borderRadius,
  }) {
    if (blurSigma != null) _blurSigma = blurSigma;
    if (glassOpacity != null) _glassOpacity = glassOpacity;
    if (borderOpacity != null) _borderOpacity = borderOpacity;
    if (borderGlowColor != null) _borderGlowColor = borderGlowColor;
    if (glassTint != null) _glassTint = glassTint;
    if (enableRefractionSheen != null) {
      _enableRefractionSheen = enableRefractionSheen;
    }
    if (borderRadius != null) _borderRadius = borderRadius;

    notifyListeners();
    _saveToPrefs();
  }

  void applyPreset(LiquidGlassPreset preset) {
    _borderGlowColor = preset.borderGlowColor;
    _glassTint = preset.glassTint;
    _blurSigma = preset.blurSigma;
    _glassOpacity = preset.glassOpacity;
    _borderOpacity = preset.borderOpacity;
    notifyListeners();
    _saveToPrefs();
  }

  void resetToDefaults() {
    _blurSigma = 12.0;
    _glassOpacity = 0.22;
    _borderOpacity = 0.40;
    _borderGlowColor = const Color(0xFF00E5FF);
    _glassTint = const Color(0xFF131822);
    _enableRefractionSheen = true;
    _borderRadius = 16.0;
    notifyListeners();
    _saveToPrefs();
  }
}
