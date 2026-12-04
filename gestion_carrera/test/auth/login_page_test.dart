import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_carrera/core/errors/failure.dart';
import 'package:gestion_carrera/features/auth/application/cerrar_sesion.dart';
import 'package:gestion_carrera/features/auth/application/iniciar_sesion.dart';
import 'package:gestion_carrera/features/auth/application/obtener_sesion_actual.dart';
import 'package:gestion_carrera/features/auth/application/registrar_usuario.dart';
import 'package:gestion_carrera/features/auth/domain/entities/usuario.dart';
import 'package:gestion_carrera/features/auth/domain/ports/auth_repository.dart';
import 'package:gestion_carrera/features/auth/presentation/auth_controller.dart';
import 'package:gestion_carrera/features/auth/presentation/login_page.dart';
import 'package:provider/provider.dart';

/// Simula Supabase: solo acepta la contraseña "123456".
class FakeAuthRepository implements AuthRepository {
  @override
  Future<Usuario> registrar({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Usuario> iniciarSesion({
    required String identificador,
    required String password,
  }) async {
    if (password != '123456') {
      throw const Failure('Usuario o contraseña incorrectos');
    }
    return const Usuario(
      id: '1',
      username: 'alvaro',
      nombre: 'Alvaro',
      email: 'a@correo.com',
    );
  }

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Usuario?> obtenerSesionActual() async => null;
}

AuthController _crearController() {
  final repo = FakeAuthRepository();
  return AuthController(
    RegistrarUsuario(repo),
    IniciarSesion(repo),
    CerrarSesion(repo),
    ObtenerSesionActual(repo),
  );
}

Future<void> _mostrarLogin(WidgetTester tester, AuthController auth) {
  return tester.pumpWidget(
    ChangeNotifierProvider<AuthController>.value(
      value: auth,
      child: const MaterialApp(home: LoginPage()),
    ),
  );
}

void main() {
  testWidgets('muestra error si los campos están vacíos', (tester) async {
    final auth = _crearController();
    await _mostrarLogin(tester, auth);

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Completa todos los campos'), findsOneWidget);
    expect(auth.usuario, isNull);
  });

  testWidgets('muestra error con credenciales incorrectas', (tester) async {
    final auth = _crearController();
    await _mostrarLogin(tester, auth);

    await tester.enterText(find.byType(TextField).at(0), 'alvaro');
    await tester.enterText(find.byType(TextField).at(1), 'clave_mala');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Usuario o contraseña incorrectos'), findsOneWidget);
    expect(auth.usuario, isNull);
  });

  testWidgets('inicia sesión con credenciales correctas', (tester) async {
    final auth = _crearController();
    await _mostrarLogin(tester, auth);

    await tester.enterText(find.byType(TextField).at(0), 'alvaro');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(auth.usuario?.username, 'alvaro');
  });
}