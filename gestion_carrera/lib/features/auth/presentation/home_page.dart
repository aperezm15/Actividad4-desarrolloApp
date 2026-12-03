import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Bienvenido, ${usuario.nombre}',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('@${usuario.username} · ${usuario.email}'),
            const SizedBox(height: 24),
            const Text('Aquí irá el CRUD de carreras (Fase 3)'),
          ],
        ),
      ),
    );
  }
}