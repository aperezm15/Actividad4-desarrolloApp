import '../../../core/errors/failure.dart';
import '../domain/entities/usuario.dart';
import '../domain/ports/auth_repository.dart';

class IniciarSesion {
  final AuthRepository _repo;
  IniciarSesion(this._repo);

  Future<Usuario> call({
    required String identificador,
    required String password,
  }) async {
    if (identificador.trim().isEmpty || password.isEmpty) {
      throw const Failure('Completa todos los campos');
    }
    return _repo.iniciarSesion(
      identificador: identificador.trim(),
      password: password,
    );
  }
}
