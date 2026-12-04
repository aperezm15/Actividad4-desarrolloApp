 import '../entities/carrera.dart';

abstract class CarreraRepository {
  Future<List<Carrera>> listar();
  Future<Carrera> crear(Carrera carrera);
  Future<Carrera> actualizar(Carrera carrera);
  Future<void> eliminar(int id);
}