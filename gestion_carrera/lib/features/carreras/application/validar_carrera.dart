import '../../../core/errors/failure.dart';
import '../domain/entities/carrera.dart';

/// Reglas de negocio compartidas por crear y actualizar.
void validarCarrera(Carrera c) {
  if (c.nombre.trim().isEmpty) {
    throw const Failure('El nombre es obligatorio');
  }
  if (c.universidad.trim().isEmpty) {
    throw const Failure('La universidad es obligatoria');
  }
  if (c.titulo.trim().isEmpty) {
    throw const Failure('El título que otorga es obligatorio');
  }
  if (c.areaConocimiento.trim().isEmpty) {
    throw const Failure('El área del conocimiento es obligatoria');
  }
  if (!nivelesFormacion.contains(c.nivelFormacion)) {
    throw const Failure('Selecciona un nivel de formación válido');
  }
  if (c.numCreditos <= 0) {
    throw const Failure('El número de créditos debe ser mayor que 0');
  }
  if (c.numAsignaturas <= 0) {
    throw const Failure('El número de asignaturas debe ser mayor que 0');
  }
  if (c.numSemestres <= 0) {
    throw const Failure('El número de semestres debe ser mayor que 0');
  }
  if (c.valorSemestre < 0) {
    throw const Failure(
      'El valor del semestre es obligatorio y no puede ser negativo',
    );
  }
}
