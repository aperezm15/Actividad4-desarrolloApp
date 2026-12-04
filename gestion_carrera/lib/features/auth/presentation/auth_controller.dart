import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../application/cerrar_sesion.dart';
import '../application/iniciar_sesion.dart';
import '../application/obtener_sesion_actual.dart';
import '../application/registrar_usuario.dart';
import '../domain/entities/usuario.dart';

class AuthController extends ChangeNotifier {
  final RegistrarUsuario _registrar;
  final IniciarSesion _iniciarSesion;
  final CerrarSesion _cerrarSesion;
  final ObtenerSesionActual _obtenerSesion;

  AuthController(
    this._registrar,
    this._iniciarSesion,
    this._cerrarSesion,
    this._obtenerSesion,
  );

  Usuario? usuario;
  bool cargando = false;
  String? error;

  Future<void> cargarSesion() async {
    usuario = await _obtenerSesion();
    notifyListeners();
  }

  Future<bool> iniciarSesion(String identificador, String password) {
    return _ejecutar(() async {
      usuario = await _iniciarSesion(
        identificador: identificador,
        password: password,
      );
    });
  }

  Future<bool> registrar({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) {
    return _ejecutar(() async {
      await _registrar(
        username: username,
        nombre: nombre,
        email: email,
        password: password,
      );
    });
  }

  Future<void> cerrarSesion() async {
    await _cerrarSesion();
    usuario = null;
    notifyListeners();
  }

  void limpiarError() {
    error = null;
    notifyListeners();
  }

  Future<bool> _ejecutar(Future<void> Function() accion) async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      await accion();
      return true;
    } on Failure catch (e) {
      error = e.message;
      return false;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }
}
