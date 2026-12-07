import 'package:material_ui/material_ui.dart';
import '../../models/fuel_entry.dart';
import '../../theme/app_theme.dart';

class DialogFuelEntry extends StatefulWidget {
  const DialogFuelEntry({super.key});

  @override
  State<DialogFuelEntry> createState() => _DialogFuelEntryState();
}

class _DialogFuelEntryState extends State<DialogFuelEntry> {
  final _formKey = GlobalKey<FormState>();
  final _litersController = TextEditingController(text: '35.0');
  final _priceController = TextEditingController(text: '1.15');
  final _odometerController = TextEditingController(text: '142850');
  final _notesController = TextEditingController();

  double get _calculatedTotal {
    final l = double.tryParse(_litersController.text) ?? 0.0;
    final p = double.tryParse(_priceController.text) ?? 0.0;
    return l * p;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.local_gas_station_rounded, color: AppTheme.amberWarning),
          SizedBox(width: 10),
          Text('Registrar Recarga de Gasolina'),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _litersController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Litros Reabastecidos',
                          suffixText: 'L',
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) => (v == null || double.tryParse(v) == null) ? 'Requerido' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Precio por Litro',
                          suffixText: '\$',
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) => (v == null || double.tryParse(v) == null) ? 'Requerido' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _odometerController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Lectura de Odómetro (km)',
                    suffixText: 'km',
                  ),
                  validator: (v) => (v == null || double.tryParse(v) == null) ? 'Requerido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notas / Estación de Servicio',
                    hintText: 'Ej. Gasolinera Central',
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.amberWarning.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Costo Total Calculado:',
                        style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '\$${_calculatedTotal.toStringAsFixed(2)}',
                        style: const TextStyle(color: AppTheme.amberWarning, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancelar'),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.amberWarning),
          child: const Text('Guardar Registro', style: TextStyle(color: Colors.black)),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final entry = FuelEntry(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                date: DateTime.now(),
                liters: double.parse(_litersController.text),
                pricePerLiter: double.parse(_priceController.text),
                totalCost: _calculatedTotal,
                odometerKm: double.parse(_odometerController.text),
                notes: _notesController.text,
              );
              Navigator.pop(context, entry);
            }
          },
        ),
      ],
    );
  }
}
