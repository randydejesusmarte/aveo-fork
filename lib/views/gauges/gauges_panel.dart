import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/obd/obd_service.dart';
import '../../theme/app_theme.dart';
import '../widgets/liquid_glass_container.dart';
import 'custom_gauge_widget.dart';

class GaugesPanel extends StatelessWidget {
  const GaugesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ObdService>(
      builder: (context, obd, child) {
        final data = obd.data;

        return Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Top Primary Gauges Row (Speed & Tachometer)
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(10),
                        child: CustomGaugeWidget(
                          value: data.speedKmh,
                          minValue: 0,
                          maxValue: 220,
                          title: 'Velocidad',
                          unit: 'km/h',
                          primaryColor: AppTheme.cyanAccent,
                          icon: Icons.speed_rounded,
                          centerSubtitle: 'MARCHA: ${data.estimatedGear}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(10),
                        child: CustomGaugeWidget(
                          value: data.engineRpm,
                          minValue: 0,
                          maxValue: 8000,
                          title: 'Tacómetro',
                          unit: 'RPM',
                          primaryColor: AppTheme.blueAccent,
                          warningThreshold: 6000,
                          warningColor: AppTheme.redCritical,
                          icon: Icons.av_timer_rounded,
                          centerSubtitle: 'ECT: ${data.coolantTempC.toStringAsFixed(0)}°C',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Bottom Secondary Telemetry Gauges Row (6 Parameter Gauges)
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    // 1. Coolant Temp Gauge
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(6),
                        child: CustomGaugeWidget(
                          value: data.coolantTempC,
                          minValue: 0,
                          maxValue: 120,
                          title: 'Refrigerante',
                          unit: '°C',
                          decimalPlaces: 1,
                          primaryColor: data.coolantTempC > 100 ? AppTheme.redCritical : AppTheme.greenSuccess,
                          warningThreshold: 100,
                          warningColor: AppTheme.redCritical,
                          icon: Icons.thermostat_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 2. Intake Temp Gauge
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(6),
                        child: CustomGaugeWidget(
                          value: data.intakeTempC,
                          minValue: 0,
                          maxValue: 80,
                          title: 'Aire Admisión',
                          unit: '°C',
                          decimalPlaces: 1,
                          primaryColor: AppTheme.cyanAccent,
                          icon: Icons.air_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 3. Throttle Position Gauge (TPS)
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(6),
                        child: CustomGaugeWidget(
                          value: data.throttlePosPercent,
                          minValue: 0,
                          maxValue: 100,
                          title: 'Acelerador',
                          unit: '%',
                          decimalPlaces: 0,
                          primaryColor: AppTheme.amberWarning,
                          icon: Icons.tune_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 4. ECU Battery Voltage Gauge
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(6),
                        child: CustomGaugeWidget(
                          value: data.batteryVoltage,
                          minValue: 9,
                          maxValue: 16,
                          title: 'Batería ECU',
                          unit: 'V',
                          decimalPlaces: 1,
                          primaryColor: data.batteryVoltage < 12.0 ? AppTheme.amberWarning : AppTheme.greenSuccess,
                          lowWarningThreshold: 12.0,
                          warningColor: AppTheme.amberWarning,
                          icon: Icons.battery_charging_full_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 5. Engine Load Gauge
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(6),
                        child: CustomGaugeWidget(
                          value: data.engineLoadPercent,
                          minValue: 0,
                          maxValue: 100,
                          title: 'Carga Motor',
                          unit: '%',
                          decimalPlaces: 0,
                          primaryColor: Colors.purpleAccent,
                          warningThreshold: 85,
                          warningColor: AppTheme.amberWarning,
                          icon: Icons.engineering_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 6. Fuel Level Gauge
                    Expanded(
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(6),
                        child: CustomGaugeWidget(
                          value: data.fuelLevelPercent,
                          minValue: 0,
                          maxValue: 100,
                          title: 'Combustible',
                          unit: '%',
                          decimalPlaces: 0,
                          primaryColor: AppTheme.cyanAccent,
                          lowWarningThreshold: 15,
                          warningColor: AppTheme.redCritical,
                          icon: Icons.local_gas_station_rounded,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
