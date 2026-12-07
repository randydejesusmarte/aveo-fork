import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/theme/liquid_glass_service.dart';
import '../../theme/app_theme.dart';
import 'liquid_glass_container.dart';

class LiquidGlassSettingsDialog extends StatelessWidget {
  const LiquidGlassSettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = Provider.of<LiquidGlassService>(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: LiquidGlassContainer(
        width: 680,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Close Button
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: glass.borderGlowColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.blur_on_rounded, color: glass.borderGlowColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PERSONALIZAR LIQUID GLASS',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'Ajusta desenfoque, brillo especular, opacidad y tonos de cristal',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Divider(color: AppTheme.cardBorderDark),
              const SizedBox(height: 12),

              // Live Preview Card
              const Text(
                'VISTA PREVIA EN TIEMPO REAL',
                style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),
              LiquidGlassContainer(
                height: 75,
                child: Row(
                  children: [
                    Icon(Icons.directions_car_rounded, color: glass.borderGlowColor, size: 36),
                    const SizedBox(width: 14),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CHEVROLET AVEO • HIGH-TECH COCKPIT',
                          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                        ),
                        Text(
                          'Blur: ${glass.blurSigma.toStringAsFixed(1)} | Opacidad: ${(glass.glassOpacity * 100).toStringAsFixed(0)}%',
                          style: TextStyle(color: glass.borderGlowColor, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: glass.borderGlowColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: glass.borderGlowColor),
                      ),
                      child: const Text(
                        'ACTIVO',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Theme Presets
              const Text(
                'PRESABETS DE TEMA',
                style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: LiquidGlassService.themePresets.map((preset) {
                    final isSelected = glass.borderGlowColor.toARGB32() == preset.borderGlowColor.toARGB32() &&
                        glass.glassTint.toARGB32() == preset.glassTint.toARGB32();
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(preset.name),
                        selected: isSelected,
                        selectedColor: preset.borderGlowColor.withValues(alpha: 0.25),
                        backgroundColor: AppTheme.cardDark,
                        side: BorderSide(
                          color: isSelected ? preset.borderGlowColor : AppTheme.cardBorderDark,
                          width: isSelected ? 1.5 : 1,
                        ),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (_) => glass.applyPreset(preset),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),

              // Sliders Section
              Row(
                children: [
                  // Left Sliders
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Intensidad Desenfoque (Blur)', style: TextStyle(color: AppTheme.textPrimary, fontSize: 12)),
                            Text('${glass.blurSigma.toStringAsFixed(1)} px', style: const TextStyle(color: AppTheme.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        Slider(
                          value: glass.blurSigma,
                          min: 0.0,
                          max: 25.0,
                          activeColor: glass.borderGlowColor,
                          onChanged: (val) => glass.updateSettings(blurSigma: val),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Opacidad Fondo Cristal', style: TextStyle(color: AppTheme.textPrimary, fontSize: 12)),
                            Text('${(glass.glassOpacity * 100).toStringAsFixed(0)}%', style: const TextStyle(color: AppTheme.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        Slider(
                          value: glass.glassOpacity,
                          min: 0.05,
                          max: 0.70,
                          activeColor: glass.borderGlowColor,
                          onChanged: (val) => glass.updateSettings(glassOpacity: val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Right Sliders
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Brillo de Borde Especular', style: TextStyle(color: AppTheme.textPrimary, fontSize: 12)),
                            Text('${(glass.borderOpacity * 100).toStringAsFixed(0)}%', style: const TextStyle(color: AppTheme.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        Slider(
                          value: glass.borderOpacity,
                          min: 0.1,
                          max: 1.0,
                          activeColor: glass.borderGlowColor,
                          onChanged: (val) => glass.updateSettings(borderOpacity: val),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Radio de Esquinas', style: TextStyle(color: AppTheme.textPrimary, fontSize: 12)),
                            Text('${glass.borderRadius.toStringAsFixed(0)} px', style: const TextStyle(color: AppTheme.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        Slider(
                          value: glass.borderRadius,
                          min: 8.0,
                          max: 32.0,
                          activeColor: glass.borderGlowColor,
                          onChanged: (val) => glass.updateSettings(borderRadius: val),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Colors Picker Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Border Glow Colors
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Color de Brillo Especular', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.bold, fontSize: 11)),
                        const SizedBox(height: 8),
                        Row(
                          children: LiquidGlassService.borderGlowPresets.map((c) {
                            final isSel = glass.borderGlowColor.toARGB32() == c.toARGB32();
                            return GestureDetector(
                              onTap: () => glass.updateSettings(borderGlowColor: c),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSel ? Colors.white : Colors.transparent,
                                    width: 2.5,
                                  ),
                                  boxShadow: isSel
                                      ? [BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 8, spreadRadius: 1)]
                                      : [],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  // Glass Base Tint Colors
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tono de Cristal Base', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.bold, fontSize: 11)),
                        const SizedBox(height: 8),
                        Row(
                          children: LiquidGlassService.glassTintPresets.map((c) {
                            final isSel = glass.glassTint.toARGB32() == c.toARGB32();
                            return GestureDetector(
                              onTap: () => glass.updateSettings(glassTint: c),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSel ? glass.borderGlowColor : AppTheme.cardBorderDark,
                                    width: 2,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Refraction Switch & Action Buttons
              Row(
                children: [
                  Switch(
                    value: glass.enableRefractionSheen,
                    activeTrackColor: glass.borderGlowColor,
                    onChanged: (val) => glass.updateSettings(enableRefractionSheen: val),
                  ),
                  const Text(
                    'Reflejo Especular Diagonal',
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Restablecer'),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.amberWarning),
                    onPressed: () => glass.resetToDefaults(),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: const Text('Listo'),
                    style: ElevatedButton.styleFrom(backgroundColor: glass.borderGlowColor, foregroundColor: Colors.black),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
