import 'package:flutter_test/flutter_test.dart';
import 'package:aveo_car_ui/services/obd/obd_service.dart';
import 'package:aveo_car_ui/services/obd/dtc_descriptions.dart';
import 'package:aveo_car_ui/services/obd/obd_pid_catalog.dart';

void main() {
  group('ObdService Tests', () {
    test('Initial simulation state produces valid telemetry', () {
      final obd = ObdService();
      expect(obd.isSimulating, isTrue);
      expect(obd.data.isConnected, isTrue);
      expect(obd.data.coolantTempC, greaterThan(0));
      obd.dispose();
    });

    test('DTC scanning and clearing works correctly', () {
      final obd = ObdService();
      obd.scanDtcCodes();
      expect(obd.data.dtcCodes, contains('P0300'));

      obd.clearDtcCodes();
      expect(obd.data.dtcCodes, isEmpty);
      obd.dispose();
    });

    test('PID catalog lookups return correct metadata', () {
      final rpmPid = ObdPidCatalog.catalog['010C'];
      expect(rpmPid, isNotNull);
      expect(rpmPid!.name, equals('RPM del Motor'));
      expect(rpmPid.unit, equals('RPM'));
    });

    test('DTC description catalog returns correct info', () {
      final info = DtcDescriptions.getInfo('P0300');
      expect(info.code, equals('P0300'));
      expect(info.severity, equals('High'));
    });
  });
}
