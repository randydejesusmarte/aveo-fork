class DtcInfo {
  final String code;
  final String title;
  final String description;
  final String severity; // Low, Medium, High, Critical

  const DtcInfo({
    required this.code,
    required this.title,
    required this.description,
    required this.severity,
  });
}

class DtcDescriptions {
  static final Map<String, DtcInfo> dtcMap = {
    'P0300': const DtcInfo(
      code: 'P0300',
      title: 'Fallo de Encendido Múltiple / Aleatorio',
      description: 'Se detectaron misfires en varios cilindros. Revisar bujías, cables de encendido o bobina.',
      severity: 'High',
    ),
    'P0301': const DtcInfo(
      code: 'P0301',
      title: 'Fallo de Encendido - Cilindro 1',
      description: 'Fallo en la combustión del Cilindro 1. Chequear bujía 1 e inyector.',
      severity: 'Medium',
    ),
    'P0302': const DtcInfo(
      code: 'P0302',
      title: 'Fallo de Encendido - Cilindro 2',
      description: 'Fallo en la combustión del Cilindro 2. Chequear bujía 2 e inyector.',
      severity: 'Medium',
    ),
    'P0303': const DtcInfo(
      code: 'P0303',
      title: 'Fallo de Encendido - Cilindro 3',
      description: 'Fallo en la combustión del Cilindro 3. Chequear bujía 3 e inyector.',
      severity: 'Medium',
    ),
    'P0304': const DtcInfo(
      code: 'P0304',
      title: 'Fallo de Encendido - Cilindro 4',
      description: 'Fallo en la combustión del Cilindro 4. Chequear bujía 4 e inyector.',
      severity: 'Medium',
    ),
    'P0171': const DtcInfo(
      code: 'P0171',
      title: 'Mezcla Demasiado Pobre (Banco 1)',
      description: 'Demasiado aire o poco combustible. Posible fuga de vacío, sensor MAP/MAF sujo o baja presión de gasolina.',
      severity: 'High',
    ),
    'P0172': const DtcInfo(
      code: 'P0172',
      title: 'Mezcla Demasiado Rica (Banco 1)',
      description: 'Demasiado combustible. Inyectores goteando, presión de gasolina alta o regulador defectuoso.',
      severity: 'High',
    ),
    'P0420': const DtcInfo(
      code: 'P0420',
      title: 'Eficiencia del Catalizador por Debajo del Umbral',
      description: 'El catalizador no está convirtiendo eficientemente. Sensor de oxígeno 2 con lecturas anómalas.',
      severity: 'Low',
    ),
    'P0113': const DtcInfo(
      code: 'P0113',
      title: 'Entrada Alta del Sensor IAT (Temp Aire)',
      description: 'Circuito abierto o sensor de temperatura de aire desconectado.',
      severity: 'Low',
    ),
    'P0117': const DtcInfo(
      code: 'P0117',
      title: 'Entrada Baja del Sensor ECT (Temp Refrigerante)',
      description: 'Sensor de temperatura del motor en cortocircuito a masa o motor sobrecalentado.',
      severity: 'Critical',
    ),
  };

  static DtcInfo getInfo(String code) {
    return dtcMap[code.toUpperCase()] ??
        DtcInfo(
          code: code,
          title: 'Código de Falla Desconocido ($code)',
          description: 'Consulte el manual de taller de Chevrolet Aveo para más detalles sobre esta falla.',
          severity: 'Medium',
        );
  }
}
