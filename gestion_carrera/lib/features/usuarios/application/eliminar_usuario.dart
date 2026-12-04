import '../../../core/errors/failure.dart';
import '../domain/ports/usuario_repository.dart';

class EliminarUsuario {
  final UsuarioRepository _repo;
  EliminarUsuario(this._repo);

  Future<void> call({
    required String id,
    required String idSesionActual,
  }) async {
    if (id == idSesionActual) {
      throw const Failure('No puedes eliminar tu propio usuario');
    }
    await _repo.eliminar(id);
  }
}
