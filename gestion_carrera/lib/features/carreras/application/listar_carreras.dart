import '../domain/entities/carrera.dart';
import '../domain/ports/carrera_repository.dart';

class ListarCarreras {
  final CarreraRepository _repo;
  ListarCarreras(this._repo);

  Future<List<Carrera>> call() => _repo.listar();
}
