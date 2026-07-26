class ObdPid {
  final String code;
  final String name;
  final String description;
  final String unit;
  final double min;
  final double max;

  const ObdPid({
    required this.code,
    required this.name,
    required this.description,
    required this.unit,
    required this.min,
    required this.max,
  });
}

class ObdPidCatalog {
  static const Map<String, ObdPid> catalog = {
    '010C': ObdPid(
      code: '010C',
      name: 'RPM del Motor',
      description: 'Revoluciones por minuto del cigüeñal',
      unit: 'RPM',
      min: 0,
      max: 8000,
    ),
    '010D': ObdPid(
      code: '010D',
      name: 'Velocidad',
      description: 'Velocidad actual del vehículo',
      unit: 'km/h',
      min: 0,
      max: 220,
    ),
    '0105': ObdPid(
      code: '0105',
      name: 'Temp. Refrigerante',
      description: 'Temperatura del líquido refrigerante (ECT)',
      unit: '°C',
      min: -40,
      max: 130,
    ),
    '010F': ObdPid(
      code: '010F',
      name: 'Temp. Aire Admisión',
      description: 'Temperatura del aire de entrada (IAT)',
      unit: '°C',
      min: -40,
      max: 90,
    ),
    '0111': ObdPid(
      code: '0111',
      name: 'Posición del Acelerador',
      description: 'Porcentaje de apertura de la mariposa (TPS)',
      unit: '%',
      min: 0,
      max: 100,
    ),
    '012F': ObdPid(
      code: '012F',
      name: 'Nivel de Nivel de Combustible',
      description: 'Porcentaje de gasolina en tanque',
      unit: '%',
      min: 0,
      max: 100,
    ),
    '0142': ObdPid(
      code: '0142',
      name: 'Voltaje de Batería',
      description: 'Tensión eléctrica del módulo de control (ECU)',
      unit: 'V',
      min: 8.0,
      max: 16.0,
    ),
    '0104': ObdPid(
      code: '0104',
      name: 'Carga Calculada',
      description: 'Carga porcentual solicitada al motor',
      unit: '%',
      min: 0,
      max: 100,
    ),
  };
}
