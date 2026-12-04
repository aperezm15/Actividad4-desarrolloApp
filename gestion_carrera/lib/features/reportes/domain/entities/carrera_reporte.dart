/// Fila del reporte 1.
class CarreraReporte {
  final int id;
  final String nombre;
  final String universidad;
  final String nivelFormacion;
  final int numSemestres;
  final double valorSemestre;
  final double costoTotal;
  final bool esAcreditada;

  const CarreraReporte({
    required this.id,
    required this.nombre,
    required this.universidad,
    required this.nivelFormacion,
    required this.numSemestres,
    required this.valorSemestre,
    required this.costoTotal,
    required this.esAcreditada,
  });
}
