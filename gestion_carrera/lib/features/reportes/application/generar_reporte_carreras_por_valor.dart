import '../../../core/errors/failure.dart';
import '../domain/entities/carrera_reporte.dart';
import '../domain/ports/reporte_repository.dart';

class GenerarReporteCarrerasPorValor {
  final ReporteRepository _repo;
  GenerarReporteCarrerasPorValor(this._repo);

  Future<List<CarreraReporte>> call({
    String? universidad,
    double? valorMin,
    double? valorMax,
  }) async {
    final min = valorMin ?? 0;
    if (min < 0 || (valorMax != null && valorMax < 0)) {
      throw const Failure('Los valores no pueden ser negativos');
    }
    if (valorMax != null && valorMax < min) {
      throw const Failure('El valor máximo no puede ser menor que el mínimo');
    }
    final uni = universidad?.trim();
    return _repo.carrerasPorValor(
      universidad: (uni == null || uni.isEmpty) ? null : uni,
      valorMin: min,
      valorMax: valorMax,
    );
  }
}
