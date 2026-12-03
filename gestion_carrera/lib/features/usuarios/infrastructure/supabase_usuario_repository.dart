import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../auth/domain/entities/usuario.dart';
import '../domain/ports/usuario_repository.dart';

class SupabaseUsuarioRepository implements UsuarioRepository {
  final SupabaseClient _client;
  SupabaseUsuarioRepository(this._client);

  @override
  Future<List<Usuario>> listar() async {
    try {
      final data = await _client.from('usuarios').select().order('nombre');
      return data.map<Usuario>(_aEntidad).toList();
    } on PostgrestException catch (e) {
      throw Failure(_traducir(e));
    } catch (_) {
      throw const Failure('Error de conexión. Intenta de nuevo');
    }
  }

  @override
  Future<Usuario> actualizar({
    required String id,
    required String username,
    required String nombre,
  }) async {
    try {
      final data = await _client
          .from('usuarios')
          .update({'username': username, 'nombre': nombre})
          .eq('id', id)
          .select()
          .single();
      return _aEntidad(data);
    } on PostgrestException catch (e) {
      throw Failure(_traducir(e));
    } catch (_) {
      throw const Failure('Error de conexión. Intenta de nuevo');
    }
  }

  @override
  Future<void> eliminar(String id) async {
    try {
      await _client.rpc('eliminar_usuario', params: {'p_id': id});
    } on PostgrestException catch (e) {
      throw Failure(_traducir(e));
    } catch (_) {
      throw const Failure('Error de conexión. Intenta de nuevo');
    }
  }

  Usuario _aEntidad(Map<String, dynamic> m) => Usuario(
        id: m['id'] as String,
        username: m['username'] as String,
        nombre: m['nombre'] as String,
        email: m['email'] as String,
      );

  String _traducir(PostgrestException e) {
    if (e.code == '23505') return 'Ese nombre de usuario ya está en uso';
    if (e.code == 'P0001') return e.message; // mensajes de raise exception
    if (e.code == 'PGRST116') {
      return 'No tienes permiso o el usuario ya no existe';
    }
    return 'No se pudo completar la operación';
  }
}