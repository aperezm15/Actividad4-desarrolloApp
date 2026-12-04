import '../domain/entities/usuario.dart';
import '../domain/ports/auth_repository.dart';

class ObtenerSesionActual {
  final AuthRepository _repo;
  ObtenerSesionActual(this._repo);

  Future<Usuario?> call() => _repo.obtenerSesionActual();
}
