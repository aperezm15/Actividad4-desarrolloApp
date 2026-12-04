import '../domain/ports/carrera_repository.dart';

class EliminarCarrera {
  final CarreraRepository _repo;
  EliminarCarrera(this._repo);

  Future<void> call(int id) => _repo.eliminar(id);
}
