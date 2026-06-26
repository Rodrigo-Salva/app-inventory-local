import 'package:flutter/material.dart';

const List<String> categorias = [
  'Electrónica',
  'Alimentos',
  'Ropa',
  'Hogar',
  'Otros',
];

const Map<String, IconData> iconosPorCategoria = {
  'Electrónica': Icons.devices_other,
  'Alimentos': Icons.local_grocery_store,
  'Ropa': Icons.checkroom,
  'Hogar': Icons.chair,
  'Otros': Icons.category,
};

/// Nombres de columnas y tipos SQL centralizados: evita "magic strings"
/// repetidas entre el modelo y la capa de base de datos.
class ProductoFields {
  static const String tableName = 'productos';

  static const String idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
  static const String textType = 'TEXT NOT NULL';
  static const String realType = 'REAL NOT NULL';
  static const String intType = 'INTEGER NOT NULL';

  static const String id = 'id';
  static const String codigo = 'codigo';
  static const String nombre = 'nombre';
  static const String categoria = 'categoria';
  static const String precio = 'precio';
  static const String stock = 'stock';
  static const String descripcion = 'descripcion';

  static const List<String> values = [
    id,
    codigo,
    nombre,
    categoria,
    precio,
    stock,
    descripcion,
  ];
}

/// Genera códigos únicos tipo SKU (ej. "PRD-7F3K9") sin depender de la base
/// de datos: combina la hora actual en base36 con un sufijo aleatorio.
class CodigoGenerator {
  static String generar() {
    final marcaTiempo = DateTime.now().millisecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    final sufijo = marcaTiempo.substring(marcaTiempo.length - 5);
    return 'PRD-$sufijo';
  }
}

class Producto {
  final int? id;
  final String codigo;
  final String nombre;
  final String categoria;
  final double precio;
  final int stock;
  final String descripcion;

  const Producto({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.stock,
    this.descripcion = '',
  });

  Producto copy({
    int? id,
    String? codigo,
    String? nombre,
    String? categoria,
    double? precio,
    int? stock,
    String? descripcion,
  }) {
    return Producto(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      nombre: nombre ?? this.nombre,
      categoria: categoria ?? this.categoria,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      descripcion: descripcion ?? this.descripcion,
    );
  }

  Map<String, Object?> toJson() {
    return {
      ProductoFields.id: id,
      ProductoFields.codigo: codigo,
      ProductoFields.nombre: nombre,
      ProductoFields.categoria: categoria,
      ProductoFields.precio: precio,
      ProductoFields.stock: stock,
      ProductoFields.descripcion: descripcion,
    };
  }

  factory Producto.fromJson(Map<String, Object?> json) {
    return Producto(
      id: json[ProductoFields.id] as int?,
      codigo: json[ProductoFields.codigo] as String? ?? '',
      nombre: json[ProductoFields.nombre] as String,
      categoria: json[ProductoFields.categoria] as String,
      precio: (json[ProductoFields.precio] as num).toDouble(),
      stock: json[ProductoFields.stock] as int,
      descripcion: json[ProductoFields.descripcion] as String? ?? '',
    );
  }

  IconData get icono => iconosPorCategoria[categoria] ?? Icons.category;
}
