import '../domain/ports/auth_repository.dart';

class CerrarSesion {
  final AuthRepository _repo;
  CerrarSesion(this._repo);

  Future<void> call() => _repo.cerrarSesion();
}
