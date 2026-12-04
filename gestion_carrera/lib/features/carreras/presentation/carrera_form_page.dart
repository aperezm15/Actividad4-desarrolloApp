import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../domain/entities/carrera.dart';
import 'carreras_controller.dart';

/// Sirve para crear (carrera == null) y para editar.
class CarreraFormPage extends StatefulWidget {
  final Carrera? carrera;
  const CarreraFormPage({super.key, this.carrera});

  @override
  State<CarreraFormPage> createState() => _CarreraFormPageState();
}

class _CarreraFormPageState extends State<CarreraFormPage> {
  late final _nombre = TextEditingController(text: widget.carrera?.nombre);
  late final _universidad = TextEditingController(
    text: widget.carrera?.universidad,
  );
  late final _titulo = TextEditingController(text: widget.carrera?.titulo);
  late final _area = TextEditingController(
    text: widget.carrera?.areaConocimiento,
  );
  late final _creditos = TextEditingController(
    text: widget.carrera?.numCreditos.toString(),
  );
  late final _asignaturas = TextEditingController(
    text: widget.carrera?.numAsignaturas.toString(),
  );
  late final _semestres = TextEditingController(
    text: widget.carrera?.numSemestres.toString(),
  );
  late final _valor = TextEditingController(
    text: widget.carrera?.valorSemestre.toStringAsFixed(0),
  );
  late final _perfiles = TextEditingController(text: widget.carrera?.perfiles);

  late String? _nivel = widget.carrera?.nivelFormacion;
  late bool _acreditada = widget.carrera?.esAcreditada ?? false;

  bool get _editando => widget.carrera != null;

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _universidad,
      _titulo,
      _area,
      _creditos,
      _asignaturas,
      _semestres,
      _valor,
      _perfiles,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CarrerasController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar carrera' : 'Nueva carrera'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _campo(_nombre, 'Nombre de la carrera'),
                _campo(_universidad, 'Universidad'),
                _campo(_titulo, 'Título que otorga'),
                _campo(_area, 'Área del conocimiento'),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: DropdownButtonFormField<String>(
                    initialValue: _nivel,
                    decoration: const InputDecoration(
                      labelText: 'Nivel de formación',
                      border: OutlineInputBorder(),
                    ),
                    items: nivelesFormacion
                        .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                        .toList(),
                    onChanged: (v) => setState(() => _nivel = v),
                  ),
                ),
                _campo(_creditos, 'Número de créditos', numerico: true),
                _campo(_asignaturas, 'Número de asignaturas', numerico: true),
                _campo(_semestres, 'Número de semestres', numerico: true),
                _campo(
                  _valor,
                  'Valor del semestre (COP, sin puntos)',
                  numerico: true,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('¿Es acreditada?'),
                  value: _acreditada,
                  onChanged: (v) => setState(() => _acreditada = v),
                ),
                const SizedBox(height: 8),
                _campo(_perfiles, 'Perfiles (opcional)', lineas: 3),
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
                        : Text(_editando ? 'Guardar cambios' : 'Crear carrera'),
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
    bool numerico = false,
    int lineas = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        maxLines: lineas,
        keyboardType: numerico ? TextInputType.number : null,
        inputFormatters: numerico
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final c = context.read<CarrerasController>();
    final perfiles = _perfiles.text.trim();

    final carrera = Carrera(
      id: widget.carrera?.id,
      nombre: _nombre.text.trim(),
      numCreditos: int.tryParse(_creditos.text) ?? 0,
      numAsignaturas: int.tryParse(_asignaturas.text) ?? 0,
      numSemestres: int.tryParse(_semestres.text) ?? 0,
      nivelFormacion: _nivel ?? '',
      titulo: _titulo.text.trim(),
      valorSemestre: double.tryParse(_valor.text) ?? -1, // vacío => inválido
      universidad: _universidad.text.trim(),
      esAcreditada: _acreditada,
      perfiles: perfiles.isEmpty ? null : perfiles,
      areaConocimiento: _area.text.trim(),
    );

    final ok = _editando ? await c.actualizar(carrera) : await c.crear(carrera);
    if (!ok || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_editando ? 'Carrera actualizada' : 'Carrera creada'),
      ),
    );
    Navigator.pop(context);
  }
}
