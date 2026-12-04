import '../entities/usuario.dart';

/// Puerto: define QUÉ necesita el sistema, no CÓMO se hace.
abstract class AuthRepository {
  Future<Usuario> registrar({
    required String username,
    required String nombre,
    required String email,
    required String password,
  });

  /// [identificador] puede ser username o email.
  Future<Usuario> iniciarSesion({
    required String identificador,
    required String password,
  });

  Future<void> cerrarSesion();

  Future<Usuario?> obtenerSesionActual();
}
