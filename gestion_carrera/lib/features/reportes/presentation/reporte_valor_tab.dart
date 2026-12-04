import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formato.dart';
import 'reportes_controller.dart';

/// Reporte 1: carreras por universidad y rango de valor de semestre.
class ReporteValorTab extends StatefulWidget {
  const ReporteValorTab({super.key});

  @override
  State<ReporteValorTab> createState() => _ReporteValorTabState();
}

class _ReporteValorTabState extends State<ReporteValorTab>
    with AutomaticKeepAliveClientMixin {
  final _universidad = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();

  @override
  bool get wantKeepAlive => true; // conserva los filtros al cambiar de pestaña

  @override
  void dispose() {
    _universidad.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _generar() {
    context.read<ReportesController>().generarPorValor(
      universidad: _universidad.text,
      valorMin: double.tryParse(_min.text),
      valorMax: double.tryParse(_max.text),
    );
  }

  Widget _campoValor(TextEditingController c, String label) {
    return Expanded(
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.watch<ReportesController>();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Deja los campos vacíos para no aplicar ese filtro.'),
            const SizedBox(height: 16),
            TextField(
              controller: _universidad,
              decoration: const InputDecoration(
                labelText: 'Universidad (coincidencia parcial)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _campoValor(_min, 'Valor mínimo (COP)'),
                const SizedBox(width: 16),
                _campoValor(_max, 'Valor máximo (COP)'),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: c.cargandoValor ? null : _generar,
              icon: c.cargandoValor
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: const Text('Generar reporte'),
            ),
            if (c.errorValor != null) ...[
              const SizedBox(height: 12),
              Text(
                c.errorValor!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (c.valorGenerado) ...[
              const SizedBox(height: 24),
              Text(
                c.filasValor.isEmpty
                    ? 'No hay carreras con esos filtros'
                    : '${c.filasValor.length} carrera(s) encontrada(s)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...c.filasValor.map(
                (f) => Card(
                  child: ListTile(
                    isThreeLine: true,
                    leading: Icon(
                      f.esAcreditada ? Icons.verified : Icons.school_outlined,
                    ),
                    title: Text(f.nombre),
                    subtitle: Text(
                      '${f.universidad} · ${f.nivelFormacion}\n'
                      '${f.numSemestres} semestres · '
                      '${formatoPesos(f.valorSemestre)} por semestre\n'
                      'Costo total estimado: ${formatoPesos(f.costoTotal)}',
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
