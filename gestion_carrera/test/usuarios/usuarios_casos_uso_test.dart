import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_carrera/core/errors/failure.dart';
import 'package:gestion_carrera/features/auth/domain/entities/usuario.dart';
import 'package:gestion_carrera/features/usuarios/application/actualizar_usuario.dart';
import 'package:gestion_carrera/features/usuarios/application/eliminar_usuario.dart';
import 'package:gestion_carrera/features/usuarios/domain/ports/usuario_repository.dart';

class FakeUsuarioRepository implements UsuarioRepository {
  final eliminados = <String>[];

  @override
  Future<List<Usuario>> listar() async => [];

  @override
  Future<Usuario> actualizar({
    required String id,
    required String username,
    required String nombre,
  }) async => Usuario(
    id: id,
    username: username,
    nombre: nombre,
    email: 'a@correo.com',
  );

  @override
  Future<void> eliminar(String id) async => eliminados.add(id);
}

void main() {
  late FakeUsuarioRepository repo;
  setUp(() => repo = FakeUsuarioRepository());

  test('actualiza con datos válidos', () async {
    final u = await ActualizarUsuario(repo)(
      id: '1',
      username: 'alvaro_p',
      nombre: 'Alvaro Pérez',
    );
    expect(u.username, 'alvaro_p');
  });

  test('rechaza username inválido', () {
    expect(
      () => ActualizarUsuario(repo)(id: '1', username: 'a b', nombre: 'Alvaro'),
      throwsA(isA<Failure>()),
    );
  });

  test('no permite eliminar el propio usuario', () async {
    await expectLater(
      EliminarUsuario(repo)(id: 'u1', idSesionActual: 'u1'),
      throwsA(isA<Failure>()),
    );
    expect(repo.eliminados, isEmpty);
  });

  test('elimina a otro usuario', () async {
    await EliminarUsuario(repo)(id: 'u2', idSesionActual: 'u1');
    expect(repo.eliminados, ['u2']);
  });
}
