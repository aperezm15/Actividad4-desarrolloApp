import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/domain/entities/usuario.dart';
import '../../auth/presentation/auth_controller.dart';
import 'usuario_form_page.dart';
import 'usuarios_controller.dart';

class UsuariosPage extends StatefulWidget {
  const UsuariosPage({super.key});

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsuariosController>().cargar();
    });
  }

  void _abrirForm([Usuario? usuario]) {
    context.read<UsuariosController>().limpiarError();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UsuarioFormPage(usuario: usuario)),
    );
  }

  Future<void> _eliminar(Usuario u, String miId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Text(
          '¿Seguro que deseas eliminar a ${u.nombre} (@${u.username})? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    final c = context.read<UsuariosController>();
    final ok = await c.eliminar(id: u.id, idSesionActual: miId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Usuario eliminado' : (c.error ?? 'No se pudo eliminar'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<UsuariosController>();
    final miId = context.watch<AuthController>().usuario?.id;

    Widget cuerpo;
    if (c.cargando && c.usuarios.isEmpty) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (c.usuarios.isEmpty) {
      cuerpo = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(c.error ?? 'No hay usuarios registrados'),
            TextButton(onPressed: c.cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    } else {
      cuerpo = RefreshIndicator(
        onRefresh: () async {
          await c.cargar();
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: c.usuarios.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final u = c.usuarios[i];
            final soyYo = u.id == miId;
            return ListTile(
              leading: CircleAvatar(
                child: Text(
                  u.nombre.isNotEmpty ? u.nombre[0].toUpperCase() : '?',
                ),
              ),
              title: Text(soyYo ? '${u.nombre} (tú)' : u.nombre),
              subtitle: Text('@${u.username} · ${u.email}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Editar',
                    icon: const Icon(Icons.edit),
                    onPressed: () => _abrirForm(u),
                  ),
                  IconButton(
                    tooltip: 'Eliminar',
                    icon: const Icon(Icons.delete),
                    onPressed: soyYo || miId == null
                        ? null
                        : () => _eliminar(u, miId),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirForm(),
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo usuario'),
      ),
      body: cuerpo,
    );
  }
}
