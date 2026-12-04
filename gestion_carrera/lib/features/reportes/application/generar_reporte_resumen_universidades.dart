import '../../../core/errors/failure.dart';
import '../../carreras/domain/entities/carrera.dart';
import '../domain/entities/resumen_universidad.dart';
import '../domain/ports/reporte_repository.dart';

class GenerarReporteResumenUniversidades {
  final ReporteRepository _repo;
  GenerarReporteResumenUniversidades(this._repo);

  Future<List<ResumenUniversidad>> call({
    String? nivel,
    bool? acreditada,
  }) async {
    if (nivel != null && !nivelesFormacion.contains(nivel)) {
      throw const Failure('Selecciona un nivel de formación válido');
    }
    return _repo.resumenPorUniversidad(nivel: nivel, acreditada: acreditada);
  }
}
