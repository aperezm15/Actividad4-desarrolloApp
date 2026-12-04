import '../../auth/domain/entities/usuario.dart';
import '../domain/ports/usuario_repository.dart';

class ListarUsuarios {
  final UsuarioRepository _repo;
  ListarUsuarios(this._repo);

  Future<List<Usuario>> call() => _repo.listar();
}
