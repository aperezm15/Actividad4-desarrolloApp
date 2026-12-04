import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_carrera/core/errors/failure.dart';
import 'package:gestion_carrera/features/reportes/application/generar_reporte_carreras_por_valor.dart';
import 'package:gestion_carrera/features/reportes/application/generar_reporte_resumen_universidades.dart';
import 'package:gestion_carrera/features/reportes/domain/entities/carrera_reporte.dart';
import 'package:gestion_carrera/features/reportes/domain/entities/resumen_universidad.dart';
import 'package:gestion_carrera/features/reportes/domain/ports/reporte_repository.dart';

/// Guarda los parámetros que recibe para poder verificarlos.
class FakeReporteRepository implements ReporteRepository {
  String? universidad;
  double? valorMin;
  double? valorMax;
  String? nivel;
  bool? acreditada;

  @override
  Future<List<CarreraReporte>> carrerasPorValor({
    String? universidad,
    required double valorMin,
    double? valorMax,
  }) async {
    this.universidad = universidad;
    this.valorMin = valorMin;
    this.valorMax = valorMax;
    return [];
  }

  @override
  Future<List<ResumenUniversidad>> resumenPorUniversidad({
    String? nivel,
    bool? acreditada,
  }) async {
    this.nivel = nivel;
    this.acreditada = acreditada;
    return [];
  }
}

void main() {
  late FakeReporteRepository repo;
  setUp(() => repo = FakeReporteRepository());

  group('Reporte por valor', () {
    test('normaliza universidad vacía y usa mínimo 0 por defecto', () async {
      await GenerarReporteCarrerasPorValor(repo)(
        universidad: '   ',
        valorMax: 9000000,
      );
      expect(repo.universidad, isNull);
      expect(repo.valorMin, 0);
      expect(repo.valorMax, 9000000);
    });

    test('rechaza máximo menor que el mínimo', () {
      expect(
        () => GenerarReporteCarrerasPorValor(repo)(
          valorMin: 9000000,
          valorMax: 1000000,
        ),
        throwsA(isA<Failure>()),
      );
    });

    test('rechaza valores negativos', () {
      expect(
        () => GenerarReporteCarrerasPorValor(repo)(valorMin: -1),
        throwsA(isA<Failure>()),
      );
    });
  });

  group('Reporte resumen', () {
    test('acepta filtros vacíos', () async {
      await GenerarReporteResumenUniversidades(repo)();
      expect(repo.nivel, isNull);
      expect(repo.acreditada, isNull);
    });

    test('pasa nivel y acreditación al repositorio', () async {
      await GenerarReporteResumenUniversidades(repo)(
        nivel: 'Pregrado',
        acreditada: true,
      );
      expect(repo.nivel, 'Pregrado');
      expect(repo.acreditada, true);
    });

    test('rechaza un nivel inválido', () {
      expect(
        () => GenerarReporteResumenUniversidades(repo)(nivel: 'Bachillerato'),
        throwsA(isA<Failure>()),
      );
    });
  });
}
