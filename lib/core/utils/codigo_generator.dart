class CodigoGenerator {
  static String generar() {
    final marcaTiempo = DateTime.now().millisecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    final sufijo = marcaTiempo.substring(marcaTiempo.length - 5);
    return 'PRD-$sufijo';
  }
}
