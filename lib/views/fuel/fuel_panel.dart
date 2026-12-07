import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/fuel_entry.dart';
import '../../services/fuel/fuel_service.dart';
import '../../theme/app_theme.dart';
import 'dialog_fuel_entry.dart';

class FuelPanel extends StatelessWidget {
  const FuelPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FuelService>(
      builder: (context, fuel, child) {
        final idleMin = (fuel.idleSeconds / 60).toStringAsFixed(0);
        final drivingMin = (fuel.drivingSeconds / 60).toStringAsFixed(0);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top Live Consumption Overview Banner
              Row(
                children: [
                  _buildStatTile(
                    title: 'Consumo Promedio',
                    value: '${fuel.averageConsumptionL100km.toStringAsFixed(1)} L/100km',
                    subtitle: 'Estimado Aveo 1.5L',
                    icon: Icons.local_gas_station_rounded,
                    color: AppTheme.amberWarning,
                  ),
                  const SizedBox(width: 12),
                  _buildStatTile(
                    title: 'Distancia de Recorrido',
                    value: '${fuel.distanceKm.toStringAsFixed(1)} km',
                    subtitle: 'Odómetro de viaje',
                    icon: Icons.route_rounded,
                    color: AppTheme.cyanAccent,
                  ),
                  const SizedBox(width: 12),
                  _buildStatTile(
                    title: 'Tiempo en Ralentí',
                    value: '$idleMin min',
                    subtitle: 'Con motor encendido ($drivingMin min en marcha)',
                    icon: Icons.timer_rounded,
                    color: AppTheme.blueAccent,
                  ),
                  const SizedBox(width: 12),
                  _buildStatTile(
                    title: 'Gasto Total en Registros',
                    value: '\$${fuel.totalSpentOverall.toStringAsFixed(2)}',
                    subtitle: '${fuel.totalLitersRefueled.toStringAsFixed(1)} Litros acumulados',
                    icon: Icons.monetization_on_rounded,
                    color: AppTheme.greenSuccess,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Main Section: Refuel History List with Add Button
              Expanded(
                child: Card(
                  color: AppTheme.cardDark,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.history_rounded, color: AppTheme.amberWarning),
                                SizedBox(width: 8),
                                Text(
                                  'HISTORIAL DE REABASTECIMIENTO DE COMBUSTIBLE',
                                  style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Registrar Carga'),
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.amberWarning),
                              onPressed: () async {
                                final FuelEntry? newEntry = await showDialog<FuelEntry>(
                                  context: context,
                                  builder: (_) => const DialogFuelEntry(),
                                );
                                if (newEntry != null) {
                                  fuel.addFuelEntry(newEntry);
                                }
                              },
                            ),
                          ],
                        ),
                        const Divider(color: AppTheme.cardBorderDark, height: 16),
                        Expanded(
                          child: fuel.entries.isEmpty
                              ? const Center(
                                  child: Text('No hay registros de combustible aún.', style: TextStyle(color: AppTheme.textSecondary)),
                                )
                              : ListView.separated(
                                  itemCount: fuel.entries.length,
                                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final entry = fuel.entries[index];
                                    return Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceDark,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppTheme.cardBorderDark),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: AppTheme.amberWarning.withValues(alpha: 0.15),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.local_gas_station_rounded, color: AppTheme.amberWarning, size: 24),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${entry.liters.toStringAsFixed(1)} Litros @ \$${entry.pricePerLiter.toStringAsFixed(2)}/L',
                                                  style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                                                ),
                                                Text(
                                                  '${entry.formattedDate} • Odómetro: ${entry.odometerKm.toStringAsFixed(0)} km',
                                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                                                ),
                                                if (entry.notes.isNotEmpty)
                                                  Text(
                                                    entry.notes,
                                                    style: const TextStyle(color: AppTheme.cyanAccent, fontSize: 11, fontStyle: FontStyle.italic),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            '\$${entry.totalCost.toStringAsFixed(2)}',
                                            style: const TextStyle(color: AppTheme.amberWarning, fontSize: 18, fontWeight: FontWeight.bold),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.textMuted, size: 20),
                                            onPressed: () => fuel.deleteFuelEntry(entry.id),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatTile({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        color: AppTheme.cardDark,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 22),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }
}
