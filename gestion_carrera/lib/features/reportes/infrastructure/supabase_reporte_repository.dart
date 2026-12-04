import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../domain/entities/carrera_reporte.dart';
import '../domain/entities/resumen_universidad.dart';
import '../domain/ports/reporte_repository.dart';

class SupabaseReporteRepository implements ReporteRepository {
  final SupabaseClient _client;
  SupabaseReporteRepository(this._client);

  @override
  Future<List<CarreraReporte>> carrerasPorValor({
    String? universidad,
    required double valorMin,
    double? valorMax,
  }) =>
      _proteger(() async {
        final data = await _client.rpc('reporte_carreras_por_universidad',
            params: {
              'p_universidad': universidad,
              'p_valor_min': valorMin,
              'p_valor_max': valorMax,
            });
        return (data as List)
            .map((e) => _aCarreraReporte(e as Map<String, dynamic>))
            .toList();
      });

  @override
  Future<List<ResumenUniversidad>> resumenPorUniversidad({
    String? nivel,
    bool? acreditada,
  }) =>
      _proteger(() async {
        final data = await _client.rpc('reporte_resumen_por_universidad',
            params: {
              'p_nivel': nivel,
              'p_acreditada': acreditada,
            });
        return (data as List)
            .map((e) => _aResumen(e as Map<String, dynamic>))
            .toList();
      });

  Future<T> _proteger<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on PostgrestException catch (e) {
      throw Failure(_traducir(e));
    } catch (_) {
      throw const Failure('Error de conexión. Intenta de nuevo');
    }
  }

  CarreraReporte _aCarreraReporte(Map<String, dynamic> m) => CarreraReporte(
        id: m['id'] as int,
        nombre: m['nombre'] as String,
        universidad: m['universidad'] as String,
        nivelFormacion: m['nivel_formacion'] as String,
        numSemestres: m['num_semestres'] as int,
        valorSemestre: (m['valor_semestre'] as num).toDouble(),
        costoTotal: (m['costo_total'] as num).toDouble(),
        esAcreditada: m['es_acreditada'] as bool,
      );

  ResumenUniversidad _aResumen(Map<String, dynamic> m) => ResumenUniversidad(
        universidad: m['universidad'] as String,
        totalCarreras: (m['total_carreras'] as num).toInt(),
        promedioValorSemestre:
            (m['promedio_valor_semestre'] as num).toDouble(),
        valorMinimo: (m['valor_minimo'] as num).toDouble(),
        valorMaximo: (m['valor_maximo'] as num).toDouble(),
        promedioCreditos: (m['promedio_creditos'] as num).toDouble(),
      );

  String _traducir(PostgrestException e) {
    if (e.code == 'PGRST202') {
      return 'El reporte no existe en la base de datos. '
          'Ejecuta el SQL de la Fase 5 en Supabase';
    }
    if (e.code == '42501') return 'No tienes permiso para ver este reporte';
    return 'No se pudo generar el reporte';
  }
}