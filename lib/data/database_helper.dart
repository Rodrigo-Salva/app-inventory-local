import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'productos.db';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _dbName);
    return openDatabase(
      path,
      version: 3,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    return db.execute('''
      CREATE TABLE ${ProductoFields.tableName} (
        ${ProductoFields.id} ${ProductoFields.idType},
        ${ProductoFields.codigo} TEXT NOT NULL UNIQUE,
        ${ProductoFields.nombre} ${ProductoFields.textType},
        ${ProductoFields.categoria} ${ProductoFields.textType},
        ${ProductoFields.precio} ${ProductoFields.realType},
        ${ProductoFields.stock} ${ProductoFields.intType},
        ${ProductoFields.descripcion} TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE ${ProductoFields.tableName} ADD COLUMN ${ProductoFields.descripcion} TEXT NOT NULL DEFAULT ''",
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE ${ProductoFields.tableName} ADD COLUMN ${ProductoFields.codigo} TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  Future<Producto> create(Producto producto) async {
    final db = await instance.database;
    final id = await db.insert(ProductoFields.tableName, producto.toJson()..remove(ProductoFields.id));
    return producto.copy(id: id);
  }

  Future<Producto> read(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      ProductoFields.tableName,
      columns: ProductoFields.values,
      where: '${ProductoFields.id} = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Producto.fromJson(maps.first);
    } else {
      throw Exception('Producto con id $id no encontrado');
    }
  }

  Future<List<Producto>> readAll() async {
    final db = await instance.database;
    const orderBy = '${ProductoFields.nombre} ASC';
    final result = await db.query(ProductoFields.tableName, orderBy: orderBy);
    return result.map(Producto.fromJson).toList();
  }

  Future<int> update(Producto producto) async {
    final db = await instance.database;
    return db.update(
      ProductoFields.tableName,
      producto.toJson(),
      where: '${ProductoFields.id} = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return db.delete(
      ProductoFields.tableName,
      where: '${ProductoFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
