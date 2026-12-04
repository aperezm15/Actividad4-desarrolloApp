import '../../../core/errors/failure.dart';
import '../domain/entities/carrera.dart';
import '../domain/ports/carrera_repository.dart';
import 'validar_carrera.dart';

class ActualizarCarrera {
  final CarreraRepository _repo;
  ActualizarCarrera(this._repo);

  Future<Carrera> call(Carrera carrera) async {
    if (carrera.id == null) {
      throw const Failure('La carrera no tiene identificador');
    }
    validarCarrera(carrera);
    return _repo.actualizar(carrera);
  }
}
