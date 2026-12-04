import '../domain/entities/carrera.dart';
import '../domain/ports/carrera_repository.dart';
import 'validar_carrera.dart';

class CrearCarrera {
  final CarreraRepository _repo;
  CrearCarrera(this._repo);

  Future<Carrera> call(Carrera carrera) async {
    validarCarrera(carrera);
    return _repo.crear(carrera);
  }
}
