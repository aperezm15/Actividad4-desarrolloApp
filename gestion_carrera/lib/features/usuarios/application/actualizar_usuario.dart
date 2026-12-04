import '../../../core/errors/failure.dart';
import '../../auth/application/registrar_usuario.dart';
import '../../auth/domain/entities/usuario.dart';
import '../domain/ports/usuario_repository.dart';

class ActualizarUsuario {
  final UsuarioRepository _repo;
  ActualizarUsuario(this._repo);

  Future<Usuario> call({
    required String id,
    required String username,
    required String nombre,
  }) async {
    if (!RegistrarUsuario.usernameRegex.hasMatch(username.trim())) {
      throw const Failure(
        'El usuario debe tener 3-20 caracteres (letras, números o _)',
      );
    }
    if (nombre.trim().isEmpty) {
      throw const Failure('El nombre es obligatorio');
    }
    return _repo.actualizar(
      id: id,
      username: username.trim(),
      nombre: nombre.trim(),
    );
  }
}
