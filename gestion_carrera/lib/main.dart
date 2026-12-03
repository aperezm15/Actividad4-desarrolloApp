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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();

  // Composición: puerto -> adaptador
  final authRepo = SupabaseAuthRepository(Supabase.instance.client);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthController(
        RegistrarUsuario(authRepo),
        IniciarSesion(authRepo),
        CerrarSesion(authRepo),
        ObtenerSesionActual(authRepo),
      )..cargarSesion(),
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