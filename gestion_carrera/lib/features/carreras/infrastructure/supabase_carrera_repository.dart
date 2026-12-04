import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../domain/entities/carrera.dart';
import '../domain/ports/carrera_repository.dart';

class SupabaseCarreraRepository implements CarreraRepository {
  final SupabaseClient _client;
  SupabaseCarreraRepository(this._client);

  @override
  Future<List<Carrera>> listar() => _proteger(() async {
        final data = await _client.from('carreras').select().order('nombre');
        return data.map<Carrera>(_aEntidad).toList();
      });

  @override
  Future<Carrera> crear(Carrera carrera) => _proteger(() async {
        final data = await _client
            .from('carreras')
            .insert(_aMapa(carrera)) // sin id: lo genera la base de datos
            .select()
            .single();
        return _aEntidad(data);
      });

  @override
  Future<Carrera> actualizar(Carrera carrera) => _proteger(() async {
        final data = await _client
            .from('carreras')
            .update(_aMapa(carrera))
            .eq('id', carrera.id!)
            .select()
            .single();
        return _aEntidad(data);
      });

  @override
  Future<void> eliminar(int id) => _proteger(() async {
        await _client.from('carreras').delete().eq('id', id);
      });

  /// Traduce los errores técnicos a Failure con mensajes para el usuario.
  Future<T> _proteger<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on PostgrestException catch (e) {
      throw Failure(_traducir(e));
    } catch (_) {
      throw const Failure('Error de conexión. Intenta de nuevo');
    }
  }

  Map<String, dynamic> _aMapa(Carrera c) => {
        'nombre': c.nombre,
        'num_creditos': c.numCreditos,
        'num_asignaturas': c.numAsignaturas,
        'num_semestres': c.numSemestres,
        'nivel_formacion': c.nivelFormacion,
        'titulo': c.titulo,
        'valor_semestre': c.valorSemestre,
        'universidad': c.universidad,
        'es_acreditada': c.esAcreditada,
        'perfiles': c.perfiles,
        'area_conocimiento': c.areaConocimiento,
      };

  Carrera _aEntidad(Map<String, dynamic> m) => Carrera(
        id: m['id'] as int,
        nombre: m['nombre'] as String,
        numCreditos: m['num_creditos'] as int,
        numAsignaturas: m['num_asignaturas'] as int,
        numSemestres: m['num_semestres'] as int,
        nivelFormacion: m['nivel_formacion'] as String,
        titulo: m['titulo'] as String,
        valorSemestre: (m['valor_semestre'] as num).toDouble(),
        universidad: m['universidad'] as String,
        esAcreditada: m['es_acreditada'] as bool,
        perfiles: m['perfiles'] as String?,
        areaConocimiento: m['area_conocimiento'] as String,
      );

  String _traducir(PostgrestException e) {
    if (e.code == '23514') {
      return 'Algún dato no cumple las reglas de la base de datos';
    }
    if (e.code == '42501') return 'No tienes permiso para esta acción';
    if (e.code == 'PGRST116') return 'La carrera ya no existe';
    return 'No se pudo completar la operación';
  }
}