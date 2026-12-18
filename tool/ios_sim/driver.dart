// Driver de la simulación en iPhone: guarda capturas y el reporte en build/.
// Lo copia el workflow a test_driver/ (ver ios_simulator.yml).
import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    // La captura lleva las credenciales de la cuenta local de prueba.
    if (name == '03_login_completo') return true;
    final file = File('build/sim_shots/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes);
    return true;
  },
  responseDataCallback: (data) async {
    final file = File('build/sim_report.json');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
  },
);
