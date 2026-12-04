import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'features/auth/application/cerrar_sesion.dart';
import 'features/auth/application/iniciar_sesion.dart';
import 'features/auth/application/obtener_sesion_actual.dart';
import 'features/auth/application/registrar_usuario.dart';
import 'features/auth/infrastructure/supabase_auth_repository.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/home_page.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/carreras/application/actualizar_carrera.dart';
import 'features/carreras/application/crear_carrera.dart';
import 'features/carreras/application/eliminar_carrera.dart';
import 'features/carreras/application/listar_carreras.dart';
import 'features/carreras/infrastructure/supabase_carrera_repository.dart';
import 'features/carreras/presentation/carreras_controller.dart';
import 'features/reportes/application/generar_reporte_carreras_por_valor.dart';
import 'features/reportes/application/generar_reporte_resumen_universidades.dart';
import 'features/reportes/infrastructure/supabase_reporte_repository.dart';
import 'features/reportes/presentation/reportes_controller.dart';
import 'features/usuarios/application/actualizar_usuario.dart';
import 'features/usuarios/application/eliminar_usuario.dart';
import 'features/usuarios/application/listar_usuarios.dart';
import 'features/usuarios/infrastructure/supabase_usuario_repository.dart';
import 'features/usuarios/presentation/usuarios_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();

  // Composición: puerto -> adaptador
  final client = Supabase.instance.client;
  final authRepo = SupabaseAuthRepository(client);
  final usuarioRepo = SupabaseUsuarioRepository(client);
  final carreraRepo = SupabaseCarreraRepository(client);
  final reporteRepo = SupabaseReporteRepository(client);
  final registrar = RegistrarUsuario(authRepo);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthController(
            registrar,
            IniciarSesion(authRepo),
            CerrarSesion(authRepo),
            ObtenerSesionActual(authRepo),
          )..cargarSesion(),
        ),
        ChangeNotifierProvider(
          create: (_) => UsuariosController(
            ListarUsuarios(usuarioRepo),
            registrar,
            ActualizarUsuario(usuarioRepo),
            EliminarUsuario(usuarioRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CarrerasController(
            ListarCarreras(carreraRepo),
            CrearCarrera(carreraRepo),
            ActualizarCarrera(carreraRepo),
            EliminarCarrera(carreraRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportesController(
            GenerarReporteCarrerasPorValor(reporteRepo),
            GenerarReporteResumenUniversidades(reporteRepo),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Proyecto Carreras',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const AuthGate(),
    );
  }
}

/// Muestra Login o Home según haya sesión.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthController>().usuario;
    return usuario == null ? const LoginPage() : const HomePage();
  }
}
