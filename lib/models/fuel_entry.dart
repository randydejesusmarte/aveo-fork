import 'package:intl/intl.dart';

class FuelEntry {
  final String id;
  final DateTime date;
  final double liters;
  final double pricePerLiter;
  final double totalCost;
  final double odometerKm;
  final String notes;

  FuelEntry({
    required this.id,
    required this.date,
    required this.liters,
    required this.pricePerLiter,
    required this.totalCost,
    required this.odometerKm,
    this.notes = '',
  });

  String get formattedDate => DateFormat('dd/MM/yyyy HH:mm').format(date);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'liters': liters,
      'pricePerLiter': pricePerLiter,
      'totalCost': totalCost,
      'odometerKm': odometerKm,
      'notes': notes,
    };
  }

  factory FuelEntry.fromJson(Map<String, dynamic> json) {
    return FuelEntry(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      liters: (json['liters'] as num).toDouble(),
      pricePerLiter: (json['pricePerLiter'] as num).toDouble(),
      totalCost: (json['totalCost'] as num).toDouble(),
      odometerKm: (json['odometerKm'] as num).toDouble(),
      notes: json['notes'] as String? ?? '',
    );
  }
}
