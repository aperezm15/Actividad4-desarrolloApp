import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../application/actualizar_carrera.dart';
import '../application/crear_carrera.dart';
import '../application/eliminar_carrera.dart';
import '../application/listar_carreras.dart';
import '../domain/entities/carrera.dart';

class CarrerasController extends ChangeNotifier {
  final ListarCarreras _listar;
  final CrearCarrera _crear;
  final ActualizarCarrera _actualizar;
  final EliminarCarrera _eliminar;

  CarrerasController(
    this._listar,
    this._crear,
    this._actualizar,
    this._eliminar,
  );

  List<Carrera> carreras = [];
  String filtro = '';
  bool cargando = false;
  String? error;

  List<Carrera> get carrerasFiltradas {
    final q = filtro.trim().toLowerCase();
    if (q.isEmpty) return carreras;
    return carreras
        .where((c) =>
            c.nombre.toLowerCase().contains(q) ||
            c.universidad.toLowerCase().contains(q) ||
            c.areaConocimiento.toLowerCase().contains(q))
        .toList();
  }

  void filtrar(String texto) {
    filtro = texto;
    notifyListeners();
  }

  Future<bool> cargar() => _ejecutar(() async {
        carreras = await _listar();
      });

  Future<bool> crear(Carrera carrera) => _ejecutar(() async {
        await _crear(carrera);
        carreras = await _listar();
      });

  Future<bool> actualizar(Carrera carrera) => _ejecutar(() async {
        await _actualizar(carrera);
        carreras = await _listar();
      });

  Future<bool> eliminar(int id) => _ejecutar(() async {
        await _eliminar(id);
        carreras = await _listar();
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