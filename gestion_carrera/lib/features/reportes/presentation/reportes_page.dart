import 'package:flutter/material.dart';

import 'reporte_resumen_tab.dart';
import 'reporte_valor_tab.dart';

class ReportesPage extends StatelessWidget {
  const ReportesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reportes'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Por valor de semestre'),
              Tab(text: 'Resumen por universidad'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [ReporteValorTab(), ReporteResumenTab()],
        ),
      ),
    );
  }
}
