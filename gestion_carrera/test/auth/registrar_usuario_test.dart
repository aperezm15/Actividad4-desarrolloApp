import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_carrera/core/errors/failure.dart';
import 'package:gestion_carrera/features/auth/application/registrar_usuario.dart';
import 'package:gestion_carrera/features/auth/domain/entities/usuario.dart';
import 'package:gestion_carrera/features/auth/domain/ports/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Future<Usuario> registrar({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) async =>
      Usuario(id: '1', username: username, nombre: nombre, email: email);

  @override
  Future<Usuario> iniciarSesion(
          {required String identificador, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> cerrarSesion() => throw UnimplementedError();

  @override
  Future<Usuario?> obtenerSesionActual() => throw UnimplementedError();
}

void main() {
  final caso = RegistrarUsuario(FakeAuthRepository());

  test('registra con datos válidos', () async {
    final u = await caso(
        username: 'alvaro',
        nombre: 'Alvaro',
        email: 'a@correo.com',
        password: '123456');
    expect(u.username, 'alvaro');
  });

  test('rechaza contraseña corta', () {
    expect(
      () => caso(
          username: 'alvaro',
          nombre: 'Alvaro',
          email: 'a@correo.com',
          password: '123'),
      throwsA(isA<Failure>()),
    );
  });

  test('rechaza correo inválido', () {
    expect(
      () => caso(
          username: 'alvaro',
          nombre: 'Alvaro',
          email: 'correo-malo',
          password: '123456'),
      throwsA(isA<Failure>()),
    );
  });
}