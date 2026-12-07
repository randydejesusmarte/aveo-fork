import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aveo_car_ui/services/theme/liquid_glass_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LiquidGlassService Unit Tests', () {
    test('Initializes with default liquid glass values', () {
      final service = LiquidGlassService();
      expect(service.blurSigma, equals(12.0));
      expect(service.glassOpacity, equals(0.22));
      expect(service.borderOpacity, equals(0.40));
      expect(service.borderGlowColor, equals(const Color(0xFF00E5FF)));
      expect(service.enableRefractionSheen, isTrue);
    });

    test('Updates customization settings correctly', () {
      final service = LiquidGlassService();

      service.updateSettings(
        blurSigma: 18.5,
        glassOpacity: 0.35,
        borderGlowColor: const Color(0xFFD500F9),
        enableRefractionSheen: false,
      );

      expect(service.blurSigma, equals(18.5));
      expect(service.glassOpacity, equals(0.35));
      expect(service.borderGlowColor, equals(const Color(0xFFD500F9)));
      expect(service.enableRefractionSheen, isFalse);
    });

    test('Applies theme presets', () {
      final service = LiquidGlassService();
      final preset = LiquidGlassService.themePresets[1]; // Neon Violet

      service.applyPreset(preset);

      expect(service.borderGlowColor, equals(preset.borderGlowColor));
      expect(service.glassTint, equals(preset.glassTint));
      expect(service.blurSigma, equals(preset.blurSigma));
    });

    test('Resets settings to defaults', () {
      final service = LiquidGlassService();
      service.updateSettings(blurSigma: 25.0, glassOpacity: 0.65);
      service.resetToDefaults();

      expect(service.blurSigma, equals(12.0));
      expect(service.glassOpacity, equals(0.22));
    });
  });
}
