import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../application/generar_reporte_carreras_por_valor.dart';
import '../application/generar_reporte_resumen_universidades.dart';
import '../domain/entities/carrera_reporte.dart';
import '../domain/entities/resumen_universidad.dart';

class ReportesController extends ChangeNotifier {
  final GenerarReporteCarrerasPorValor _porValor;
  final GenerarReporteResumenUniversidades _resumen;

  ReportesController(this._porValor, this._resumen);

  // Reporte 1
  List<CarreraReporte> filasValor = [];
  bool valorGenerado = false; // distingue "sin generar" de "sin resultados"
  bool cargandoValor = false;
  String? errorValor;

  // Reporte 2
  List<ResumenUniversidad> filasResumen = [];
  bool resumenGenerado = false;
  bool cargandoResumen = false;
  String? errorResumen;

  Future<void> generarPorValor({
    String? universidad,
    double? valorMin,
    double? valorMax,
  }) async {
    cargandoValor = true;
    errorValor = null;
    notifyListeners();
    try {
      filasValor = await _porValor(
        universidad: universidad,
        valorMin: valorMin,
        valorMax: valorMax,
      );
      valorGenerado = true;
    } on Failure catch (e) {
      errorValor = e.message;
    } finally {
      cargandoValor = false;
      notifyListeners();
    }
  }

  Future<void> generarResumen({String? nivel, bool? acreditada}) async {
    cargandoResumen = true;
    errorResumen = null;
    notifyListeners();
    try {
      filasResumen = await _resumen(nivel: nivel, acreditada: acreditada);
      resumenGenerado = true;
    } on Failure catch (e) {
      errorResumen = e.message;
    } finally {
      cargandoResumen = false;
      notifyListeners();
    }
  }
}
