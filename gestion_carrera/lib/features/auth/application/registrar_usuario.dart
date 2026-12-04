import '../../../core/errors/failure.dart';
import '../domain/entities/usuario.dart';
import '../domain/ports/auth_repository.dart';

class RegistrarUsuario {
  final AuthRepository _repo;
  RegistrarUsuario(this._repo);

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

  Future<Usuario> call({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) async {
    if (!usernameRegex.hasMatch(username.trim())) {
      throw const Failure(
        'El usuario debe tener 3-20 caracteres (letras, números o _)',
      );
    }
    if (nombre.trim().isEmpty) {
      throw const Failure('El nombre es obligatorio');
    }
    if (!_emailRegex.hasMatch(email.trim())) {
      throw const Failure('Correo electrónico inválido');
    }
    if (password.length < 6) {
      throw const Failure('La contraseña debe tener al menos 6 caracteres');
    }
    return _repo.registrar(
      username: username.trim(),
      nombre: nombre.trim(),
      email: email.trim(),
      password: password,
    );
  }
}
