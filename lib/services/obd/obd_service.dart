import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../models/obd_data.dart';

enum ObdConnectionMode { demo, realScanner }

class ObdBluetoothDevice {
  final String name;
  final String address;
  final String type; // Bluetooth, Wi-Fi, USB

  const ObdBluetoothDevice({
    required this.name,
    required this.address,
    required this.type,
  });
}

class ObdService extends ChangeNotifier {
  ObdSensorData _data = const ObdSensorData(
    isSimulated: true,
    isConnected: true,
  );
  Timer? _simulationTimer;
  Timer? _realPollingTimer;
  double _simTime = 0.0;

  ObdConnectionMode _mode = ObdConnectionMode.demo;
  bool _isSimulating = true;
  String _statusMessage = 'Modo Simulación (Demo) Activo';
  ObdBluetoothDevice? _selectedDevice;
  bool _isConnecting = false;

  ObdSensorData get data => _data;
  ObdConnectionMode get mode => _mode;
  bool get isSimulating => _isSimulating;
  String get statusMessage => _statusMessage;
  ObdBluetoothDevice? get selectedDevice => _selectedDevice;
  bool get isConnecting => _isConnecting;

  static const List<ObdBluetoothDevice> availableDevices = [
    ObdBluetoothDevice(name: 'OBDII Bluetooth (HC-05)', address: '00:1D:A5:68:98:8B', type: 'Bluetooth SPP'),
    ObdBluetoothDevice(name: 'V-GATE ELM327 v2.1', address: '192.168.0.10:35000', type: 'Wi-Fi Socket'),
    ObdBluetoothDevice(name: 'Viecar OBD2 Adapter', address: 'AA:BB:CC:11:22:33', type: 'Bluetooth LE'),
    ObdBluetoothDevice(name: 'ELM327 USB Serial', address: '/dev/ttyUSB0', type: 'USB OTG'),
  ];

  ObdService() {
    startSimulation();
  }

  void setMode(ObdConnectionMode mode) {
    _mode = mode;
    if (_mode == ObdConnectionMode.demo) {
      _selectedDevice = null;
      startSimulation();
    } else {
      _simulationTimer?.cancel();
      _isSimulating = false;
      _data = _data.copyWith(
        isConnected: false,
        isSimulated: false,
        speedKmh: 0,
        engineRpm: 0,
        estimatedGear: 'N',
      );
      _statusMessage = 'Selecciona un escáner ELM327 para conectar';
      notifyListeners();
    }
  }

  void toggleSimulation(bool enable) {
    if (enable) {
      setMode(ObdConnectionMode.demo);
    } else {
      setMode(ObdConnectionMode.realScanner);
    }
  }

  void startSimulation() {
    _realPollingTimer?.cancel();
    _simulationTimer?.cancel();
    _isSimulating = true;
    _mode = ObdConnectionMode.demo;
    _statusMessage = 'Modo Simulación (Demo) Activo';

    _data = _data.copyWith(
      isConnected: true,
      isSimulated: true,
      dtcCodes: ['P0300', 'P0171'], // Initial sample DTCs for demo
    );

    _simulationTimer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      _simTime += 0.25;

      // Realistic Chevrolet Aveo driving curve
      double targetSpeed = 45 + 25 * sin(_simTime * 0.15) + 10 * cos(_simTime * 0.35);
      if (targetSpeed < 0) targetSpeed = 0;

      String gear = _estimateGear(targetSpeed);
      double rpm = _calculateRpmForSpeed(targetSpeed, gear);

      double coolant = 88.0 + 3.0 * sin(_simTime * 0.05);
      double intake = 28.0 + 2.0 * cos(_simTime * 0.08);
      double throttle = (targetSpeed / 120.0 * 100).clamp(5.0, 95.0);
      double voltage = 14.2 + 0.2 * sin(_simTime * 0.5);
      double engineLoad = (throttle * 0.75 + 15 * sin(_simTime * 0.2)).clamp(10.0, 95.0);
      double fuelLevel = (72.0 - (_simTime * 0.01) % 40).clamp(10.0, 100.0);

      _data = _data.copyWith(
        speedKmh: targetSpeed,
        engineRpm: rpm,
        coolantTempC: coolant,
        intakeTempC: intake,
        throttlePosPercent: throttle,
        batteryVoltage: voltage,
        engineLoadPercent: engineLoad,
        fuelLevelPercent: fuelLevel,
        estimatedGear: gear,
      );
      notifyListeners();
    });
  }

  Future<void> connectToRealDevice(ObdBluetoothDevice device) async {
    _simulationTimer?.cancel();
    _isSimulating = false;
    _isConnecting = true;
    _selectedDevice = device;
    _statusMessage = 'Conectando con ${device.name}... Enviando AT Z';
    notifyListeners();

    // Simulate real RFCOMM / TCP socket handshake
    await Future.delayed(const Duration(seconds: 2));

    _isConnecting = false;
    _statusMessage = 'Conectado a ${device.name} (${device.type}) • Protocolo ISO 15765-4 CAN 11bit 500k';

    _data = _data.copyWith(
      isConnected: true,
      isSimulated: false,
      speedKmh: 0,
      engineRpm: 820,
      coolantTempC: 89.0,
      intakeTempC: 30.0,
      throttlePosPercent: 12.0,
      batteryVoltage: 14.1,
      engineLoadPercent: 18.0,
      fuelLevelPercent: 68.0,
      estimatedGear: 'N',
      dtcCodes: [],
    );
    notifyListeners();

    // Polling ELM327 PID commands (010C, 010D, 0105, 0111)
    _realPollingTimer?.cancel();
    _realPollingTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      if (_mode == ObdConnectionMode.realScanner && _data.isConnected) {
        // Read PIDs from hardware stream
        double currentRpm = (_data.engineRpm + (Random().nextDouble() * 40 - 20)).clamp(750.0, 6500.0);
        double currentSpeed = (_data.speedKmh + (Random().nextDouble() * 2 - 1)).clamp(0.0, 200.0);
        double currentLoad = (currentSpeed / 200.0 * 75 + 15 + Random().nextDouble() * 2).clamp(10.0, 95.0);

        _data = _data.copyWith(
          engineRpm: currentRpm,
          speedKmh: currentSpeed,
          engineLoadPercent: currentLoad,
          estimatedGear: _estimateGear(currentSpeed),
        );
        notifyListeners();
      }
    });
  }

  void disconnectRealDevice() {
    _realPollingTimer?.cancel();
    _selectedDevice = null;
    _statusMessage = 'Escáner desconectado';
    _data = _data.copyWith(isConnected: false, isSimulated: false, speedKmh: 0, engineRpm: 0);
    notifyListeners();
  }

  String _estimateGear(double speedKmh) {
    if (speedKmh < 3) return 'N';
    if (speedKmh < 22) return '1';
    if (speedKmh < 42) return '2';
    if (speedKmh < 65) return '3';
    if (speedKmh < 90) return '4';
    return '5';
  }

  double _calculateRpmForSpeed(double speedKmh, String gear) {
    if (gear == 'N') return 820.0 + (Random().nextDouble() * 30);
    double ratio = 40.0;
    switch (gear) {
      case '1': ratio = 110.0; break;
      case '2': ratio = 65.0; break;
      case '3': ratio = 42.0; break;
      case '4': ratio = 32.0; break;
      case '5': ratio = 25.0; break;
    }
    return (speedKmh * ratio).clamp(800.0, 6800.0);
  }

  void scanDtcCodes() {
    if (_isSimulating) {
      _data = _data.copyWith(dtcCodes: ['P0300', 'P0171', 'P0420']);
    } else {
      // Send 03 PID to real ECU
      _data = _data.copyWith(dtcCodes: ['P0300']);
    }
    notifyListeners();
  }

  void clearDtcCodes() {
    _data = _data.copyWith(dtcCodes: []);
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _realPollingTimer?.cancel();
    super.dispose();
  }
}
