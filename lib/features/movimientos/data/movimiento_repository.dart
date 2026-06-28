import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../productos/domain/producto.dart';
import '../domain/movimiento.dart';

class MovimientoRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Registra un movimiento y actualiza el stock del producto en una sola transacción.
  Future<void> registrarMovimiento(Movimiento movimiento) async {
    final db = await _dbHelper.database;
    
    await db.transaction((txn) async {
      // 1. Obtener el stock actual
      final maps = await txn.query(
        ProductoFields.tableName,
        columns: [ProductoFields.stock],
        where: '${ProductoFields.id} = ?',
        whereArgs: [movimiento.productoId],
      );
      
      if (maps.isEmpty) {
        throw Exception('Producto no encontrado');
      }
      
      final stockActual = maps.first[ProductoFields.stock] as int;
      int nuevoStock = stockActual;
      
      if (movimiento.tipo == TipoMovimiento.ENTRADA) {
        nuevoStock += movimiento.cantidad;
      } else {
        nuevoStock -= movimiento.cantidad;
        if (nuevoStock < 0) {
          throw Exception('Stock insuficiente para realizar esta salida');
        }
      }
      
      // 2. Actualizar el stock
      await txn.update(
        ProductoFields.tableName,
        {ProductoFields.stock: nuevoStock},
        where: '${ProductoFields.id} = ?',
        whereArgs: [movimiento.productoId],
      );
      
      // 3. Insertar el movimiento
      await txn.insert(
        MovimientoFields.tableName,
        movimiento.toJson()..remove(MovimientoFields.id),
      );
    });
  }

  /// Obtiene todos los movimientos de un producto, ordenados por fecha descendente.
  Future<List<Movimiento>> obtenerMovimientosPorProducto(int productoId) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      MovimientoFields.tableName,
      where: '${MovimientoFields.productoId} = ?',
      whereArgs: [productoId],
      orderBy: '${MovimientoFields.fecha} DESC',
    );
    return result.map((json) => Movimiento.fromJson(json)).toList();
  }
}
