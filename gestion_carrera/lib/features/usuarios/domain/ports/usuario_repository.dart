import '../../../auth/domain/entities/usuario.dart';

/// Puerto: operaciones de gestión de usuarios.
/// (La creación se hace con RegistrarUsuario, del feature auth.)
abstract class UsuarioRepository {
  Future<List<Usuario>> listar();

  Future<Usuario> actualizar({
    required String id,
    required String username,
    required String nombre,
  });

  Future<void> eliminar(String id);
}
