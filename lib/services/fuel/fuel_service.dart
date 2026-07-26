import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/fuel_entry.dart';

class FuelService extends ChangeNotifier {
  static const String _prefsKey = 'aveo_fuel_entries';

  List<FuelEntry> _entries = [];
  double _idleSeconds = 1420.0;
  double _drivingSeconds = 4850.0;
  double _distanceKm = 64.5;
  final double _fuelPricePerLiter = 1.15; // default currency / liter price

  List<FuelEntry> get entries => List.unmodifiable(_entries);
  double get idleSeconds => _idleSeconds;
  double get drivingSeconds => _drivingSeconds;
  double get distanceKm => _distanceKm;
  double get fuelPricePerLiter => _fuelPricePerLiter;

  // Estimated consumption parameters for Chevrolet Aveo 1.5L / 1.6L E-TEC II
  // Idle: ~0.8 L/hour (~0.000222 L/sec)
  // Driving: ~7.5 L/100km (~0.075 L/km)
  double get estimatedTripFuelLiters =>
      (_idleSeconds * 0.000222) + (_distanceKm * 0.075);

  double get averageConsumptionL100km {
    if (_distanceKm <= 0) return 0.0;
    return (estimatedTripFuelLiters / _distanceKm) * 100;
  }

  double get totalSpentOverall {
    return _entries.fold(0.0, (sum, entry) => sum + entry.totalCost);
  }

  double get totalLitersRefueled {
    return _entries.fold(0.0, (sum, entry) => sum + entry.liters);
  }

  FuelService() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonStr = prefs.getString(_prefsKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List<dynamic> list = jsonDecode(jsonStr);
        _entries = list.map((e) => FuelEntry.fromJson(e)).toList();
      } else {
        // Pre-populate with sample history for demo/initial view
        _entries = [
          FuelEntry(
            id: '1',
            date: DateTime.now().subtract(const Duration(days: 7)),
            liters: 38.5,
            pricePerLiter: 1.12,
            totalCost: 43.12,
            odometerKm: 142500,
            notes: 'Gasolinera Principal',
          ),
          FuelEntry(
            id: '2',
            date: DateTime.now().subtract(const Duration(days: 14)),
            liters: 40.0,
            pricePerLiter: 1.10,
            totalCost: 44.00,
            odometerKm: 141980,
            notes: 'Tanque Lleno 95 Oct',
          ),
        ];
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading fuel entries: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String jsonStr = jsonEncode(_entries.map((e) => e.toJson()).toList());
      await prefs.setString(_prefsKey, jsonStr);
    } catch (e) {
      debugPrint('Error saving fuel entries: $e');
    }
  }

  void updateTripStats(double deltaSeconds, double speedKmh) {
    if (speedKmh < 3.0) {
      _idleSeconds += deltaSeconds;
    } else {
      _drivingSeconds += deltaSeconds;
      _distanceKm += (speedKmh * (deltaSeconds / 3600.0));
    }
    notifyListeners();
  }

  Future<void> addFuelEntry(FuelEntry entry) async {
    _entries.insert(0, entry);
    notifyListeners();
    await _saveToPrefs();
  }

  Future<void> deleteFuelEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _saveToPrefs();
  }
}
