import '../../../core/database/database_helper.dart';
import '../domain/producto.dart';

class ProductoRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Producto> create(Producto producto) async {
    return _dbHelper.create(producto);
  }

  Future<Producto> read(int id) async {
    return _dbHelper.read(id);
  }

  Future<List<Producto>> readAll() async {
    return _dbHelper.readAll();
  }

  Future<int> update(Producto producto) async {
    return _dbHelper.update(producto);
  }

  Future<int> delete(int id) async {
    return _dbHelper.delete(id);
  }
}
