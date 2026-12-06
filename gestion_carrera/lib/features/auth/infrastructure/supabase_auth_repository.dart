import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../domain/entities/usuario.dart';
import '../domain/ports/auth_repository.dart';

/// Adaptador: implementa el puerto usando Supabase.
class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;
  SupabaseAuthRepository(this._client);

  @override
  Future<Usuario> registrar({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      // username y nombre viajan como metadata; el trigger llena public.usuarios
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username, 'nombre': nombre},
        // En móvil, el enlace del correo abre la app; en web usa la Site URL
        emailRedirectTo: kIsWeb ? null : 'io.supabase.carreras://login-callback/',
      );
      final user = res.user;
      if (user == null) throw const Failure('No se pudo crear el usuario');

      // Si no hay confirmación de correo, Supabase abre sesión: la cerramos
      if (res.session != null) await _client.auth.signOut();
      return Usuario(
        id: user.id,
        username: username,
        nombre: nombre,
        email: email,
      );
    } on AuthException catch (e) {
      throw Failure(_traducir(e.message));
    } on Failure {
      rethrow;
    } catch (_) {
      throw const Failure('Error de conexión. Intenta de nuevo');
    }
  }

  @override
  Future<Usuario> iniciarSesion({
    required String identificador,
    required String password,
  }) async {
    try {
      var email = identificador;
      if (!identificador.contains('@')) {
        final res = await _client.rpc(
          'email_por_username',
          params: {'p_username': identificador},
        );
        if (res == null) {
          throw const Failure('Usuario o contraseña incorrectos');
        }
        email = res as String;
      }

      final auth = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = auth.user;
      if (user == null) throw const Failure('No se pudo iniciar sesión');
      return await _cargarPerfil(user.id);
    } on AuthException catch (e) {
      throw Failure(_traducir(e.message));
    } on Failure {
      rethrow;
    } catch (_) {
      throw const Failure('Error de conexión. Intenta de nuevo');
    }
  }

  @override
  Future<void> cerrarSesion() => _client.auth.signOut();

  @override
  Future<Usuario?> obtenerSesionActual() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    try {
      return await _cargarPerfil(user.id);
    } catch (_) {
      return null;
    }
  }

  Future<Usuario> _cargarPerfil(String id) async {
    final data = await _client.from('usuarios').select().eq('id', id).single();
    return Usuario(
      id: data['id'] as String,
      username: data['username'] as String,
      nombre: data['nombre'] as String,
      email: data['email'] as String,
    );
  }

  String _traducir(String mensaje) {
    final m = mensaje.toLowerCase();
    if (m.contains('invalid login credentials')) {
      return 'Usuario o contraseña incorrectos';
    }
    if (m.contains('already registered') || m.contains('database error')) {
      return 'El usuario o el correo ya están registrados';
    }
    if (m.contains('email not confirmed')) {
      return 'Debes confirmar tu correo antes de iniciar sesión';
    }
    if (m.contains('password')) {
      return 'La contraseña no cumple los requisitos';
    }
    return mensaje;
  }
}