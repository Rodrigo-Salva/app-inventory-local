import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/categorias/domain/categoria.dart';
import '../../features/productos/domain/producto.dart';
import '../../features/movimientos/domain/movimiento.dart';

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
      version: 6,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // Activar llaves foráneas
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${CategoriaFields.tableName} (
        ${CategoriaFields.id} ${CategoriaFields.idType},
        ${CategoriaFields.nombre} ${CategoriaFields.textType},
        ${CategoriaFields.icono} ${CategoriaFields.textType}
      )
    ''');

    await _insertDefaultCategorias(db);

    await db.execute('''
      CREATE TABLE ${ProductoFields.tableName} (
        ${ProductoFields.id} ${ProductoFields.idType},
        ${ProductoFields.codigo} TEXT NOT NULL UNIQUE,
        ${ProductoFields.nombre} ${ProductoFields.textType},
        ${ProductoFields.categoriaId} ${ProductoFields.intType},
        ${ProductoFields.precio} ${ProductoFields.realType},
        ${ProductoFields.stock} ${ProductoFields.intType},
        ${ProductoFields.descripcion} TEXT NOT NULL DEFAULT '',
        ${ProductoFields.imagen} TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (${ProductoFields.categoriaId}) REFERENCES ${CategoriaFields.tableName} (${CategoriaFields.id}) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${MovimientoFields.tableName} (
        ${MovimientoFields.id} ${MovimientoFields.idType},
        ${MovimientoFields.productoId} ${MovimientoFields.intType},
        ${MovimientoFields.tipo} ${MovimientoFields.textType},
        ${MovimientoFields.cantidad} ${MovimientoFields.intType},
        ${MovimientoFields.fecha} ${MovimientoFields.textType},
        ${MovimientoFields.nota} TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (${MovimientoFields.productoId}) REFERENCES ${ProductoFields.tableName} (${ProductoFields.id}) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _insertDefaultCategorias(Database db) async {
    final defaults = [
      {'nombre': 'Electrónica', 'icono': 'devices_other'},
      {'nombre': 'Alimentos', 'icono': 'local_grocery_store'},
      {'nombre': 'Ropa', 'icono': 'checkroom'},
      {'nombre': 'Hogar', 'icono': 'chair'},
      {'nombre': 'Otros', 'icono': 'category'},
    ];
    for (var c in defaults) {
      await db.insert(CategoriaFields.tableName, c);
    }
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
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE ${CategoriaFields.tableName} (
          ${CategoriaFields.id} ${CategoriaFields.idType},
          ${CategoriaFields.nombre} ${CategoriaFields.textType},
          ${CategoriaFields.icono} ${CategoriaFields.textType}
        )
      ''');
      
      await _insertDefaultCategorias(db);

      // Migramos agregando el categoriaId
      await db.execute(
        "ALTER TABLE ${ProductoFields.tableName} ADD COLUMN ${ProductoFields.categoriaId} INTEGER NOT NULL DEFAULT 5",
      );
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE ${MovimientoFields.tableName} (
          ${MovimientoFields.id} ${MovimientoFields.idType},
          ${MovimientoFields.productoId} ${MovimientoFields.intType},
          ${MovimientoFields.tipo} ${MovimientoFields.textType},
          ${MovimientoFields.cantidad} ${MovimientoFields.intType},
          ${MovimientoFields.fecha} ${MovimientoFields.textType},
          ${MovimientoFields.nota} TEXT NOT NULL DEFAULT '',
          FOREIGN KEY (${MovimientoFields.productoId}) REFERENCES ${ProductoFields.tableName} (${ProductoFields.id}) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 6) {
      await db.execute(
        "ALTER TABLE ${ProductoFields.tableName} ADD COLUMN ${ProductoFields.imagen} TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  // --- CRUD PRODUCTOS ---

  Future<Producto> create(Producto producto) async {
    final db = await instance.database;
    final id = await db.insert(ProductoFields.tableName, producto.toJson()..remove(ProductoFields.id));
    return producto.copy(id: id);
  }

  Future<Producto> read(int id) async {
    final db = await instance.database;
    final maps = await db.rawQuery('''
      SELECT p.*, c.${CategoriaFields.nombre} AS ${ProductoFields.categoriaNombre}, 
             c.${CategoriaFields.icono} AS ${ProductoFields.categoriaIcono}
      FROM ${ProductoFields.tableName} p
      LEFT JOIN ${CategoriaFields.tableName} c ON p.${ProductoFields.categoriaId} = c.${CategoriaFields.id}
      WHERE p.${ProductoFields.id} = ?
    ''', [id]);

    if (maps.isNotEmpty) {
      return Producto.fromJson(maps.first);
    } else {
      throw Exception('Producto con id $id no encontrado');
    }
  }

  Future<List<Producto>> readAll() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT p.*, c.${CategoriaFields.nombre} AS ${ProductoFields.categoriaNombre}, 
             c.${CategoriaFields.icono} AS ${ProductoFields.categoriaIcono}
      FROM ${ProductoFields.tableName} p
      LEFT JOIN ${CategoriaFields.tableName} c ON p.${ProductoFields.categoriaId} = c.${CategoriaFields.id}
      ORDER BY p.${ProductoFields.nombre} ASC
    ''');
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

  // --- CRUD CATEGORIAS ---

  Future<Categoria> createCategoria(Categoria categoria) async {
    final db = await instance.database;
    final id = await db.insert(CategoriaFields.tableName, categoria.toJson()..remove(CategoriaFields.id));
    return categoria.copy(id: id);
  }

  Future<List<Categoria>> readAllCategorias() async {
    final db = await instance.database;
    final result = await db.query(CategoriaFields.tableName, orderBy: '${CategoriaFields.nombre} ASC');
    return result.map(Categoria.fromJson).toList();
  }

  Future<int> deleteCategoria(int id) async {
    final db = await instance.database;
    try {
      return await db.delete(
        CategoriaFields.tableName,
        where: '${CategoriaFields.id} = ?',
        whereArgs: [id],
      );
    } catch (e) {
      // Puede lanzar error por RESTRICT en foreign key si hay productos usándola
      rethrow;
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
