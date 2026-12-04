import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formato.dart';
import '../../carreras/domain/entities/carrera.dart';
import 'reportes_controller.dart';

/// Reporte 2: resumen por universidad según nivel y acreditación.
class ReporteResumenTab extends StatefulWidget {
  const ReporteResumenTab({super.key});

  @override
  State<ReporteResumenTab> createState() => _ReporteResumenTabState();
}

class _ReporteResumenTabState extends State<ReporteResumenTab>
    with AutomaticKeepAliveClientMixin {
  static const _todos = 'Todos';
  static const _opcionesAcreditacion = [
    'Todas',
    'Acreditadas',
    'No acreditadas',
  ];

  String _nivel = _todos;
  String _acreditacion = 'Todas';

  @override
  bool get wantKeepAlive => true;

  void _generar() {
    context.read<ReportesController>().generarResumen(
      nivel: _nivel == _todos ? null : _nivel,
      acreditada: switch (_acreditacion) {
        'Acreditadas' => true,
        'No acreditadas' => false,
        _ => null,
      },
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
            DropdownButtonFormField<String>(
              initialValue: _nivel,
              decoration: const InputDecoration(
                labelText: 'Nivel de formación',
                border: OutlineInputBorder(),
              ),
              items: [
                _todos,
                ...nivelesFormacion,
              ].map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
              onChanged: (v) => setState(() => _nivel = v ?? _todos),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _acreditacion,
              decoration: const InputDecoration(
                labelText: 'Acreditación',
                border: OutlineInputBorder(),
              ),
              items: _opcionesAcreditacion
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: (v) => setState(() => _acreditacion = v ?? 'Todas'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: c.cargandoResumen ? null : _generar,
              icon: c.cargandoResumen
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.bar_chart),
              label: const Text('Generar reporte'),
            ),
            if (c.errorResumen != null) ...[
              const SizedBox(height: 12),
              Text(
                c.errorResumen!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (c.resumenGenerado) ...[
              const SizedBox(height: 24),
              if (c.filasResumen.isEmpty)
                const Text('No hay carreras con esos filtros')
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Universidad')),
                      DataColumn(label: Text('Carreras'), numeric: true),
                      DataColumn(label: Text('Valor promedio'), numeric: true),
                      DataColumn(label: Text('Mínimo'), numeric: true),
                      DataColumn(label: Text('Máximo'), numeric: true),
                      DataColumn(label: Text('Créditos prom.'), numeric: true),
                    ],
                    rows: c.filasResumen
                        .map(
                          (r) => DataRow(
                            cells: [
                              DataCell(Text(r.universidad)),
                              DataCell(Text('${r.totalCarreras}')),
                              DataCell(
                                Text(formatoPesos(r.promedioValorSemestre)),
                              ),
                              DataCell(Text(formatoPesos(r.valorMinimo))),
                              DataCell(Text(formatoPesos(r.valorMaximo))),
                              DataCell(
                                Text(r.promedioCreditos.toStringAsFixed(1)),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
