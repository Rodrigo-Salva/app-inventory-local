import 'package:flutter/material.dart';

class CategoriaFields {
  static const String tableName = 'categorias';

  static const String idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
  static const String textType = 'TEXT NOT NULL';

  static const String id = 'id';
  static const String nombre = 'nombre';
  static const String icono = 'icono';

  static const List<String> values = [
    id,
    nombre,
    icono,
  ];
}

class Categoria {
  final int? id;
  final String nombre;
  final String icono; // Guardamos un identificador del icono (ej. 'category')

  const Categoria({
    this.id,
    required this.nombre,
    required this.icono,
  });

  Categoria copy({
    int? id,
    String? nombre,
    String? icono,
  }) {
    return Categoria(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      icono: icono ?? this.icono,
    );
  }

  Map<String, Object?> toJson() {
    return {
      CategoriaFields.id: id,
      CategoriaFields.nombre: nombre,
      CategoriaFields.icono: icono,
    };
  }

  factory Categoria.fromJson(Map<String, Object?> json) {
    return Categoria(
      id: json[CategoriaFields.id] as int?,
      nombre: json[CategoriaFields.nombre] as String,
      icono: json[CategoriaFields.icono] as String,
    );
  }
}
