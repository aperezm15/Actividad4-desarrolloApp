import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../../auth/application/registrar_usuario.dart';
import '../../auth/domain/entities/usuario.dart';
import '../application/actualizar_usuario.dart';
import '../application/eliminar_usuario.dart';
import '../application/listar_usuarios.dart';

class UsuariosController extends ChangeNotifier {
  final ListarUsuarios _listar;
  final RegistrarUsuario _registrar;
  final ActualizarUsuario _actualizar;
  final EliminarUsuario _eliminar;

  UsuariosController(
    this._listar,
    this._registrar,
    this._actualizar,
    this._eliminar,
  );

  List<Usuario> usuarios = [];
  bool cargando = false;
  String? error;

  Future<bool> cargar() => _ejecutar(() async {
        usuarios = await _listar();
      });

  Future<bool> crear({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) =>
      _ejecutar(() async {
        await _registrar(
          username: username,
          nombre: nombre,
          email: email,
          password: password,
        );
        usuarios = await _listar();
      });

  Future<bool> actualizar({
    required String id,
    required String username,
    required String nombre,
  }) =>
      _ejecutar(() async {
        await _actualizar(id: id, username: username, nombre: nombre);
        usuarios = await _listar();
      });

  Future<bool> eliminar({
    required String id,
    required String idSesionActual,
  }) =>
      _ejecutar(() async {
        await _eliminar(id: id, idSesionActual: idSesionActual);
        usuarios = await _listar();
      });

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