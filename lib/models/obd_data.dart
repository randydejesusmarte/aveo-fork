class ObdSensorData {
  final double speedKmh;
  final double engineRpm;
  final double coolantTempC;
  final double intakeTempC;
  final double throttlePosPercent;
  final double fuelLevelPercent;
  final double batteryVoltage;
  final double engineLoadPercent;
  final String estimatedGear;
  final List<String> dtcCodes;
  final bool isConnected;
  final bool isSimulated;

  const ObdSensorData({
    this.speedKmh = 0.0,
    this.engineRpm = 0.0,
    this.coolantTempC = 85.0,
    this.intakeTempC = 25.0,
    this.throttlePosPercent = 0.0,
    this.fuelLevelPercent = 75.0,
    this.batteryVoltage = 14.1,
    this.engineLoadPercent = 15.0,
    this.estimatedGear = 'N',
    this.dtcCodes = const [],
    this.isConnected = false,
    this.isSimulated = false,
  });

  ObdSensorData copyWith({
    double? speedKmh,
    double? engineRpm,
    double? coolantTempC,
    double? intakeTempC,
    double? throttlePosPercent,
    double? fuelLevelPercent,
    double? batteryVoltage,
    double? engineLoadPercent,
    String? estimatedGear,
    List<String>? dtcCodes,
    bool? isConnected,
    bool? isSimulated,
  }) {
    return ObdSensorData(
      speedKmh: speedKmh ?? this.speedKmh,
      engineRpm: engineRpm ?? this.engineRpm,
      coolantTempC: coolantTempC ?? this.coolantTempC,
      intakeTempC: intakeTempC ?? this.intakeTempC,
      throttlePosPercent: throttlePosPercent ?? this.throttlePosPercent,
      fuelLevelPercent: fuelLevelPercent ?? this.fuelLevelPercent,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      engineLoadPercent: engineLoadPercent ?? this.engineLoadPercent,
      estimatedGear: estimatedGear ?? this.estimatedGear,
      dtcCodes: dtcCodes ?? this.dtcCodes,
      isConnected: isConnected ?? this.isConnected,
      isSimulated: isSimulated ?? this.isSimulated,
    );
  }
}
