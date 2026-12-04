/// Error de negocio con un mensaje apto para mostrar al usuario.
class Failure implements Exception {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}
