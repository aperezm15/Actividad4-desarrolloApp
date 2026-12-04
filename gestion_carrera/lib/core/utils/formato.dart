/// 4200000 -> "$ 4.200.000"
String formatoPesos(double valor) {
  final entero = valor.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < entero.length; i++) {
    if (i > 0 && (entero.length - i) % 3 == 0) buf.write('.');
    buf.write(entero[i]);
  }
  return '\$ $buf';
}
