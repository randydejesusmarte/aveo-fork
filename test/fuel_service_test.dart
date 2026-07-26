import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aveo_car_ui/services/fuel/fuel_service.dart';
import 'package:aveo_car_ui/models/fuel_entry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('FuelService Tests', () {
    test('Calculates fuel consumption metrics correctly', () {
      final fuel = FuelService();
      fuel.updateTripStats(3600.0, 60.0); // 1 hour driving at 60 km/h = 60 km
      expect(fuel.distanceKm, greaterThan(60.0));
      expect(fuel.estimatedTripFuelLiters, greaterThan(0));
      expect(fuel.averageConsumptionL100km, greaterThan(0));
    });

    test('Add and delete fuel log entries', () async {
      final fuel = FuelService();
      final entry = FuelEntry(
        id: 'test_1',
        date: DateTime.now(),
        liters: 30.0,
        pricePerLiter: 1.20,
        totalCost: 36.0,
        odometerKm: 140000,
      );

      await fuel.addFuelEntry(entry);
      expect(fuel.entries.any((e) => e.id == 'test_1'), isTrue);

      await fuel.deleteFuelEntry('test_1');
      expect(fuel.entries.any((e) => e.id == 'test_1'), isFalse);
    });
  });
}
