import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formato.dart';
import '../domain/entities/carrera.dart';
import 'carrera_form_page.dart';
import 'carreras_controller.dart';

class CarrerasPage extends StatefulWidget {
  const CarrerasPage({super.key});

  @override
  State<CarrerasPage> createState() => _CarrerasPageState();
}

class _CarrerasPageState extends State<CarrerasPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarrerasController>().cargar();
    });
  }

  void _abrirForm([Carrera? carrera]) {
    context.read<CarrerasController>().limpiarError();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CarreraFormPage(carrera: carrera)),
    );
  }

  Widget _fila(String titulo, String valor) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.labelMedium),
        Text(valor),
      ],
    ),
  );

  void _verDetalle(Carrera c) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c.nombre),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fila('Universidad', c.universidad),
              _fila('Nivel de formación', c.nivelFormacion),
              _fila('Título que otorga', c.titulo),
              _fila('Área del conocimiento', c.areaConocimiento),
              _fila('Créditos', '${c.numCreditos}'),
              _fila('Asignaturas', '${c.numAsignaturas}'),
              _fila('Semestres', '${c.numSemestres}'),
              _fila('Valor del semestre', formatoPesos(c.valorSemestre)),
              _fila('Acreditada', c.esAcreditada ? 'Sí' : 'No'),
              _fila(
                'Perfiles',
                (c.perfiles == null || c.perfiles!.isEmpty)
                    ? 'Sin información'
                    : c.perfiles!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminar(Carrera carrera) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar carrera'),
        content: Text(
          '¿Seguro que deseas eliminar "${carrera.nombre}" '
          'de ${carrera.universidad}? Esta acción no se puede deshacer.',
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

    final c = context.read<CarrerasController>();
    final ok = await c.eliminar(carrera.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Carrera eliminada' : (c.error ?? 'No se pudo eliminar'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CarrerasController>();
    final lista = c.carrerasFiltradas;

    Widget cuerpo;
    if (c.cargando && c.carreras.isEmpty) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (c.carreras.isEmpty) {
      cuerpo = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(c.error ?? 'No hay carreras registradas'),
            TextButton(onPressed: c.cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    } else if (lista.isEmpty) {
      cuerpo = const Center(child: Text('Sin resultados para tu búsqueda'));
    } else {
      cuerpo = RefreshIndicator(
        onRefresh: () async {
          await c.cargar();
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: lista.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final carrera = lista[i];
            return ListTile(
              isThreeLine: true,
              onTap: () => _verDetalle(carrera),
              leading: Icon(
                carrera.esAcreditada ? Icons.verified : Icons.school_outlined,
              ),
              title: Text(carrera.nombre),
              subtitle: Text(
                '${carrera.universidad} · ${carrera.nivelFormacion}\n'
                '${carrera.numSemestres} semestres · ${carrera.numCreditos} créditos · '
                '${carrera.numAsignaturas} asignaturas\n'
                '${formatoPesos(carrera.valorSemestre)} por semestre · '
                '${carrera.esAcreditada ? 'Acreditada' : 'No acreditada'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Editar',
                    icon: const Icon(Icons.edit),
                    onPressed: () => _abrirForm(carrera),
                  ),
                  IconButton(
                    tooltip: 'Eliminar',
                    icon: const Icon(Icons.delete),
                    onPressed: () => _eliminar(carrera),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Carreras')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva carrera'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: context.read<CarrerasController>().filtrar,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Buscar por nombre, universidad o área',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: cuerpo),
        ],
      ),
    );
  }
}
