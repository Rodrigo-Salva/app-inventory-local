import 'package:flutter/material.dart';

/// Mapa de iconos disponibles para asociar a una categoría.
const Map<String, IconData> iconosDisponibles = {
  'devices_other': Icons.devices_other,
  'local_grocery_store': Icons.local_grocery_store,
  'checkroom': Icons.checkroom,
  'chair': Icons.chair,
  'category': Icons.category,
  'toys': Icons.toys,
  'fastfood': Icons.fastfood,
  'sports_soccer': Icons.sports_soccer,
  'medical_services': Icons.medical_services,
  'school': Icons.school,
  'toys': Icons.toys,
  'menu_book': Icons.menu_book,
  'health_and_safety': Icons.health_and_safety,
  'pets': Icons.pets,
  'build': Icons.build,
  'directions_car': Icons.directions_car,
};

/// Nombres de columnas y tipos SQL centralizados: evita "magic strings"
/// repetidas entre el modelo y la capa de base de datos.
class ProductoFields {
  static const String tableName = 'productos';
  static const String id = 'id';
  static const String codigo = 'codigo';
  static const String nombre = 'nombre';
  static const String categoriaId = 'categoria_id';
  static const String precio = 'precio';
  static const String stock = 'stock';
  static const String descripcion = 'descripcion';
  static const String imagen = 'imagen';

  static const String categoriaNombre = 'categoria_nombre';
  static const String categoriaIcono = 'categoria_icono';

  static const String idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
  static const String textType = 'TEXT NOT NULL';
  static const String intType = 'INTEGER NOT NULL';
  static const String realType = 'REAL NOT NULL';
}

class Producto {
  final int? id;
  final String codigo;
  final String nombre;
  final int categoriaId;
  final double precio;
  final int stock;
  final String descripcion;
  final String imagen;

  // Propiedades unidas (JOIN) desde la tabla de categorías
  final String? categoriaNombre;
  final String? categoriaIcono;

  Producto({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.categoriaId,
    required this.precio,
    required this.stock,
    this.descripcion = '',
    this.imagen = '',
    this.categoriaNombre,
    this.categoriaIcono,
  });

  Producto copy({
    int? id,
    String? codigo,
    String? nombre,
    int? categoriaId,
    double? precio,
    int? stock,
    String? descripcion,
    String? imagen,
    String? categoriaNombre,
    String? categoriaIcono,
  }) =>
      Producto(
        id: id ?? this.id,
        codigo: codigo ?? this.codigo,
        nombre: nombre ?? this.nombre,
        categoriaId: categoriaId ?? this.categoriaId,
        precio: precio ?? this.precio,
        stock: stock ?? this.stock,
        descripcion: descripcion ?? this.descripcion,
        imagen: imagen ?? this.imagen,
        categoriaNombre: categoriaNombre ?? this.categoriaNombre,
        categoriaIcono: categoriaIcono ?? this.categoriaIcono,
      );

  Map<String, Object?> toJson() => {
        ProductoFields.id: id,
        ProductoFields.codigo: codigo,
        ProductoFields.nombre: nombre,
        ProductoFields.categoriaId: categoriaId,
        ProductoFields.precio: precio,
        ProductoFields.stock: stock,
        ProductoFields.descripcion: descripcion,
        ProductoFields.imagen: imagen,
      };

  static Producto fromJson(Map<String, Object?> json) => Producto(
        id: json[ProductoFields.id] as int?,
        codigo: json[ProductoFields.codigo] as String,
        nombre: json[ProductoFields.nombre] as String,
        categoriaId: json[ProductoFields.categoriaId] as int,
        precio: (json[ProductoFields.precio] as num).toDouble(),
        stock: json[ProductoFields.stock] as int,
        descripcion: json[ProductoFields.descripcion] as String? ?? '',
        imagen: json[ProductoFields.imagen] as String? ?? '',
        categoriaNombre: json[ProductoFields.categoriaNombre] as String?,
        categoriaIcono: json[ProductoFields.categoriaIcono] as String?,
      );

  IconData get icono {
    if (categoriaIcono == null) return Icons.category;
    return iconosDisponibles[categoriaIcono] ?? Icons.category;
  }
}
