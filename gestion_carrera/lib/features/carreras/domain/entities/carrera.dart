/// Niveles permitidos 
const nivelesFormacion = [
  'Técnico',
  'Tecnólogo',
  'Pregrado',
  'Especialización',
  'Maestría',
  'Doctorado',
];

class Carrera {
  final int? id; // null mientras no se ha guardado
  final String nombre;
  final int numCreditos;
  final int numAsignaturas;
  final int numSemestres;
  final String nivelFormacion;
  final String titulo;
  final double valorSemestre;
  final String universidad;
  final bool esAcreditada;
  final String? perfiles;
  final String areaConocimiento;

  const Carrera({
    this.id,
    required this.nombre,
    required this.numCreditos,
    required this.numAsignaturas,
    required this.numSemestres,
    required this.nivelFormacion,
    required this.titulo,
    required this.valorSemestre,
    required this.universidad,
    required this.esAcreditada,
    this.perfiles,
    required this.areaConocimiento,
  });
}