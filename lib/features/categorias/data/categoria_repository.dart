import '../../../core/database/database_helper.dart';
import '../domain/categoria.dart';

class CategoriaRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Categoria> create(Categoria categoria) async {
    return _dbHelper.createCategoria(categoria);
  }

  Future<List<Categoria>> readAll() async {
    return _dbHelper.readAllCategorias();
  }

  Future<int> delete(int id) async {
    return _dbHelper.deleteCategoria(id);
  }
}
