class MovimientoFields {
  static const String tableName = 'movimientos';
  static const String id = 'id';
  static const String productoId = 'producto_id';
  static const String tipo = 'tipo';
  static const String cantidad = 'cantidad';
  static const String fecha = 'fecha';
  static const String nota = 'nota';

  static const String idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
  static const String intType = 'INTEGER NOT NULL';
  static const String textType = 'TEXT NOT NULL';
}

enum TipoMovimiento { ENTRADA, SALIDA }

class Movimiento {
  final int? id;
  final int productoId;
  final TipoMovimiento tipo;
  final int cantidad;
  final DateTime fecha;
  final String nota;

  Movimiento({
    this.id,
    required this.productoId,
    required this.tipo,
    required this.cantidad,
    required this.fecha,
    this.nota = '',
  });

  Movimiento copy({
    int? id,
    int? productoId,
    TipoMovimiento? tipo,
    int? cantidad,
    DateTime? fecha,
    String? nota,
  }) {
    return Movimiento(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      tipo: tipo ?? this.tipo,
      cantidad: cantidad ?? this.cantidad,
      fecha: fecha ?? this.fecha,
      nota: nota ?? this.nota,
    );
  }

  Map<String, Object?> toJson() => {
        MovimientoFields.id: id,
        MovimientoFields.productoId: productoId,
        MovimientoFields.tipo: tipo.name,
        MovimientoFields.cantidad: cantidad,
        MovimientoFields.fecha: fecha.toIso8601String(),
        MovimientoFields.nota: nota,
      };

  static Movimiento fromJson(Map<String, Object?> json) => Movimiento(
        id: json[MovimientoFields.id] as int?,
        productoId: json[MovimientoFields.productoId] as int,
        tipo: TipoMovimiento.values.firstWhere((e) => e.name == json[MovimientoFields.tipo] as String),
        cantidad: json[MovimientoFields.cantidad] as int,
        fecha: DateTime.parse(json[MovimientoFields.fecha] as String),
        nota: json[MovimientoFields.nota] as String? ?? '',
      );
}
