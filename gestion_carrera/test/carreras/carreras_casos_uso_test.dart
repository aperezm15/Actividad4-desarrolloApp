import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_carrera/core/errors/failure.dart';
import 'package:gestion_carrera/features/carreras/application/actualizar_carrera.dart';
import 'package:gestion_carrera/features/carreras/application/crear_carrera.dart';
import 'package:gestion_carrera/features/carreras/domain/entities/carrera.dart';
import 'package:gestion_carrera/features/carreras/domain/ports/carrera_repository.dart';

class FakeCarreraRepository implements CarreraRepository {
  final guardadas = <Carrera>[];

  @override
  Future<List<Carrera>> listar() async => guardadas;

  @override
  Future<Carrera> crear(Carrera c) async {
    guardadas.add(c);
    return c;
  }

  @override
  Future<Carrera> actualizar(Carrera c) async => c;

  @override
  Future<void> eliminar(int id) async {}
}

Carrera _carrera({
  int? id,
  int creditos = 170,
  String nivel = 'Pregrado',
  double valor = 4200000,
}) =>
    Carrera(
      id: id,
      nombre: 'Ingeniería de Software',
      numCreditos: creditos,
      numAsignaturas: 56,
      numSemestres: 10,
      nivelFormacion: nivel,
      titulo: 'Ingeniero de Software',
      valorSemestre: valor,
      universidad: 'Universidad Caribe',
      esAcreditada: true,
      areaConocimiento: 'Ingeniería, arquitectura, urbanismo y afines',
    );

void main() {
  late FakeCarreraRepository repo;
  setUp(() => repo = FakeCarreraRepository());

  test('crea una carrera válida', () async {
    await CrearCarrera(repo)(_carrera());
    expect(repo.guardadas.length, 1);
  });

  test('rechaza créditos en cero', () {
    expect(() => CrearCarrera(repo)(_carrera(creditos: 0)),
        throwsA(isA<Failure>()));
  });

  test('rechaza nivel de formación inválido', () {
    expect(() => CrearCarrera(repo)(_carrera(nivel: 'Bachillerato')),
        throwsA(isA<Failure>()));
  });

  test('rechaza valor de semestre negativo', () {
    expect(() => CrearCarrera(repo)(_carrera(valor: -1)),
        throwsA(isA<Failure>()));
  });

  test('actualizar exige identificador', () {
    expect(() => ActualizarCarrera(repo)(_carrera()),
        throwsA(isA<Failure>()));
  });

  test('actualiza una carrera existente', () async {
    final c = await ActualizarCarrera(repo)(_carrera(id: 1));
    expect(c.id, 1);
  });
}