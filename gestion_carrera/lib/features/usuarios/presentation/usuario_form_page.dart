import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/domain/entities/usuario.dart';
import '../../auth/presentation/auth_controller.dart';
import 'usuarios_controller.dart';

/// Sirve para crear (usuario == null) y para editar.
class UsuarioFormPage extends StatefulWidget {
  final Usuario? usuario;
  const UsuarioFormPage({super.key, this.usuario});

  @override
  State<UsuarioFormPage> createState() => _UsuarioFormPageState();
}

class _UsuarioFormPageState extends State<UsuarioFormPage> {
  late final _username = TextEditingController(text: widget.usuario?.username);
  late final _nombre = TextEditingController(text: widget.usuario?.nombre);
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool get _editando => widget.usuario != null;

  @override
  void dispose() {
    _username.dispose();
    _nombre.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<UsuariosController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar usuario' : 'Nuevo usuario'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _campo(_username, 'Usuario'),
                _campo(_nombre, 'Nombre completo'),
                if (_editando)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: TextFormField(
                      initialValue: widget.usuario!.email,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico (no editable)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  )
                else ...[
                  _campo(
                    _email,
                    'Correo electrónico',
                    tipo: TextInputType.emailAddress,
                  ),
                  _campo(_password, 'Contraseña', oculto: true),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Se enviará un correo de activación al nuevo usuario.',
                    ),
                  ),
                ],
                if (c.error != null) ...[
                  Text(
                    c.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: c.cargando ? null : _guardar,
                    child: c.cargando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_editando ? 'Guardar cambios' : 'Crear usuario'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _campo(
    TextEditingController c,
    String label, {
    bool oculto = false,
    TextInputType? tipo,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        obscureText: oculto,
        keyboardType: tipo,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final c = context.read<UsuariosController>();
    final auth = context.read<AuthController>();
    final bool ok;

    if (_editando) {
      ok = await c.actualizar(
        id: widget.usuario!.id,
        username: _username.text,
        nombre: _nombre.text,
      );
      // Si editó su propio perfil, refrescamos los datos de la sesión
      if (ok && widget.usuario!.id == auth.usuario?.id) {
        await auth.cargarSesion();
      }
    } else {
      ok = await c.crear(
        username: _username.text,
        nombre: _nombre.text,
        email: _email.text,
        password: _password.text,
      );
    }

    if (!ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _editando
              ? 'Usuario actualizado'
              : 'Usuario creado. Se envió un correo de activación',
        ),
      ),
    );
    Navigator.pop(context);
  }
}
