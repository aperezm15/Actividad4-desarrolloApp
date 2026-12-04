import '../entities/carrera_reporte.dart';
import '../entities/resumen_universidad.dart';

abstract class ReporteRepository {
  Future<List<CarreraReporte>> carrerasPorValor({
    String? universidad,
    required double valorMin,
    double? valorMax,
  });

  Future<List<ResumenUniversidad>> resumenPorUniversidad({
    String? nivel,
    bool? acreditada,
  });
}
