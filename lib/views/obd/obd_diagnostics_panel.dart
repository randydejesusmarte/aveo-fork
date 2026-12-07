import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/obd/dtc_descriptions.dart';
import '../../services/obd/obd_pid_catalog.dart';
import '../../services/obd/obd_service.dart';
import '../../theme/app_theme.dart';

class ObdDiagnosticsPanel extends StatelessWidget {
  const ObdDiagnosticsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ObdService>(
      builder: (context, obd, child) {
        final data = obd.data;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top Status & Controller Header
              Card(
                color: AppTheme.cardDark,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        data.isConnected ? Icons.bluetooth_connected_rounded : Icons.bluetooth_disabled_rounded,
                        color: data.isConnected ? AppTheme.greenSuccess : AppTheme.redCritical,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            obd.isSimulating
                                ? 'MODO DEMO / SIMULADOR OBD2'
                                : (obd.selectedDevice != null
                                    ? 'ESCÁNER REAL: ${obd.selectedDevice!.name}'
                                    : 'MODO ESCÁNER REAL (DESCONECTADO)'),
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            obd.statusMessage,
                            style: const TextStyle(color: AppTheme.cyanAccent, fontSize: 11),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Mode Selector (Demo vs Real)
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Simulaciones (Demo)'),
                            selected: obd.isSimulating,
                            selectedColor: AppTheme.cyanAccent.withValues(alpha: 0.25),
                            backgroundColor: AppTheme.surfaceDark,
                            side: BorderSide(color: obd.isSimulating ? AppTheme.cyanAccent : AppTheme.cardBorderDark),
                            onSelected: (_) => obd.setMode(ObdConnectionMode.demo),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Escáner Real ELM327'),
                            selected: !obd.isSimulating,
                            selectedColor: AppTheme.blueAccent.withValues(alpha: 0.25),
                            backgroundColor: AppTheme.surfaceDark,
                            side: BorderSide(color: !obd.isSimulating ? AppTheme.blueAccent : AppTheme.cardBorderDark),
                            onSelected: (_) {
                              obd.setMode(ObdConnectionMode.realScanner);
                              _showDeviceSelectionDialog(context, obd);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.bluetooth_searching_rounded, size: 18),
                        label: const Text('Conectar ELM327'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.blueAccent, foregroundColor: Colors.white),
                        onPressed: () => _showDeviceSelectionDialog(context, obd),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Escanear DTC'),
                        onPressed: () => obd.scanDtcCodes(),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.cleaning_services_rounded, size: 18, color: AppTheme.redCritical),
                        label: const Text('Borrar Códigos', style: TextStyle(color: AppTheme.redCritical)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.redCritical),
                        ),
                        onPressed: () => _confirmClearDtc(context, obd),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Main Diagnostic Content (PID grid & DTC list)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Live PIDs Grid
                    Expanded(
                      flex: 3,
                      child: Card(
                        color: AppTheme.cardDark,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SENSORES EN TIEMPO REAL (PIDs)',
                                style: TextStyle(
                                  color: AppTheme.cyanAccent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const Divider(color: AppTheme.cardBorderDark, height: 16),
                              Expanded(
                                child: ListView(
                                  children: [
                                    _buildPidRow('010C', '${data.engineRpm.toStringAsFixed(0)} RPM', data.engineRpm / 8000),
                                    _buildPidRow('010D', '${data.speedKmh.toStringAsFixed(0)} km/h', data.speedKmh / 220),
                                    _buildPidRow('0105', '${data.coolantTempC.toStringAsFixed(1)} °C', (data.coolantTempC + 40) / 170),
                                    _buildPidRow('010F', '${data.intakeTempC.toStringAsFixed(1)} °C', (data.intakeTempC + 40) / 130),
                                    _buildPidRow('0111', '${data.throttlePosPercent.toStringAsFixed(0)} %', data.throttlePosPercent / 100),
                                    _buildPidRow('0142', '${data.batteryVoltage.toStringAsFixed(2)} V', (data.batteryVoltage - 8) / 8),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Right Column: Active DTC Codes
                    Expanded(
                      flex: 2,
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
                                  const Text(
                                    'CÓDIGOS DE FALLA (DTC)',
                                    style: TextStyle(
                                      color: AppTheme.amberWarning,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: data.dtcCodes.isEmpty
                                          ? AppTheme.greenSuccess.withValues(alpha: 0.2)
                                          : AppTheme.redCritical.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: data.dtcCodes.isEmpty ? AppTheme.greenSuccess : AppTheme.redCritical,
                                      ),
                                    ),
                                    child: Text(
                                      '${data.dtcCodes.length} Fallas',
                                      style: TextStyle(
                                        color: data.dtcCodes.isEmpty ? AppTheme.greenSuccess : AppTheme.redCritical,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(color: AppTheme.cardBorderDark, height: 16),
                              Expanded(
                                child: data.dtcCodes.isEmpty
                                    ? const Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.check_circle_outline_rounded, color: AppTheme.greenSuccess, size: 48),
                                            SizedBox(height: 8),
                                            Text(
                                              'No se encontraron códigos de falla en la ECU',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      )
                                    : ListView.separated(
                                        itemCount: data.dtcCodes.length,
                                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                                        itemBuilder: (context, index) {
                                          final code = data.dtcCodes[index];
                                          final info = DtcDescriptions.getInfo(code);
                                          return _buildDtcCard(info);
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
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPidRow(String pidCode, String valueStr, double percent) {
    final pid = ObdPidCatalog.catalog[pidCode];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${pid?.name ?? pidCode} ($pidCode)',
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              Text(
                valueStr,
                style: const TextStyle(color: AppTheme.cyanAccent, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percent.clamp(0.0, 1.0),
            backgroundColor: AppTheme.surfaceDark,
            color: AppTheme.cyanAccent,
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildDtcCard(DtcInfo info) {
    Color severityColor = AppTheme.amberWarning;
    if (info.severity == 'High' || info.severity == 'Critical') {
      severityColor = AppTheme.redCritical;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: severityColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: severityColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  info.code,
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  info.title,
                  style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            info.description,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  void _showDeviceSelectionDialog(BuildContext context, ObdService obd) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.bluetooth_searching_rounded, color: AppTheme.blueAccent),
            SizedBox(width: 10),
            Text('Seleccionar Escáner ELM327 OBD2'),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dispositivos Bluetooth y Serie vinculados en la radio/cabina:',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 12),
              ...ObdService.availableDevices.map((dev) {
                final isSelected = obd.selectedDevice?.address == dev.address;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.blueAccent.withValues(alpha: 0.15) : AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isSelected ? AppTheme.blueAccent : AppTheme.cardBorderDark),
                  ),
                  child: ListTile(
                    leading: Icon(
                      dev.type.contains('USB') ? Icons.usb_rounded : Icons.bluetooth_rounded,
                      color: isSelected ? AppTheme.blueAccent : AppTheme.cyanAccent,
                    ),
                    title: Text(dev.name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('${dev.address} • ${dev.type}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: AppTheme.blueAccent)
                        : TextButton(
                            child: const Text('Conectar'),
                            onPressed: () {
                              Navigator.pop(ctx);
                              obd.connectToRealDevice(dev);
                            },
                          ),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Volver a Simulación Demo'),
            onPressed: () {
              obd.setMode(ObdConnectionMode.demo);
              Navigator.pop(ctx);
            },
          ),
          ElevatedButton(
            child: const Text('Cerrar'),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  void _confirmClearDtc(BuildContext context, ObdService obd) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar Códigos DTC?'),
        content: const Text('Esta acción enviará el comando OBD2 04 para limpiar las fallas almacenadas en la ECU del motor.'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.redCritical),
            child: const Text('Borrar Fallas', style: TextStyle(color: Colors.white)),
            onPressed: () {
              obd.clearDtcCodes();
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}
