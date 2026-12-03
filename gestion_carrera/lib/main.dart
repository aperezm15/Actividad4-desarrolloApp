import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de Carreras',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const ConexionTestPage(),
    );
  }
}

// Pantalla temporal para probar la conexión (la borramos en la Fase 2)
class ConexionTestPage extends StatelessWidget {
  const ConexionTestPage({super.key});

  Future<String> _probar() async {
    try {
      await Supabase.instance.client.from('carreras').select().limit(1);
      return 'Conexión con Supabase OK ✅';
    } catch (e) {
      return 'Error: $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FutureBuilder<String>(
          future: _probar(),
          builder: (context, snap) =>
              Text(snap.data ?? 'Conectando...', textAlign: TextAlign.center),
        ),
      ),
    );
  }
}