import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../reportes/presentation/reportes_page.dart';

import '../../carreras/presentation/carreras_page.dart';
import '../../usuarios/presentation/usuarios_page.dart';
import 'auth_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthController>().usuario!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proyecto Carreras'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthController>().cerrarSesion(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bienvenido, ${usuario.nombre}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text('@${usuario.username} · ${usuario.email}'),
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.school),
                    title: const Text('Carreras'),
                    subtitle: const Text('Consultar, crear, editar y eliminar'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CarrerasPage()),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.people),
                    title: const Text('Usuarios'),
                    subtitle: const Text('Crear, editar y eliminar usuarios'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const UsuariosPage()),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.assessment),
                    title: const Text('Reportes'),
                    subtitle: const Text('Dos reportes parametrizados'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReportesPage()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
