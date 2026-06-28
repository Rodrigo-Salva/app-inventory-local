import 'package:flutter/material.dart';

import '../data/categoria_repository.dart';
import '../domain/categoria.dart';
import '../../productos/domain/producto.dart'; // Para obtener iconosDisponibles
import 'categoria_form_screen.dart';

class CategoriaListScreen extends StatefulWidget {
  const CategoriaListScreen({super.key});

  @override
  State<CategoriaListScreen> createState() => _CategoriaListScreenState();
}

class _CategoriaListScreenState extends State<CategoriaListScreen> {
  List<Categoria> _categorias = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    setState(() => _cargando = true);
    final categorias = await CategoriaRepository().readAll();
    setState(() {
      _categorias = categorias;
      _cargando = false;
    });
  }

  Future<void> _abrirFormulario({Categoria? categoria}) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CategoriaFormScreen(categoria: categoria)),
    );
    if (resultado == true) {
      _cargarCategorias();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(categoria == null ? 'Categoría creada' : 'Categoría actualizada')),
        );
      }
    }
  }

  Future<void> _eliminar(Categoria categoria) async {
    try {
      await CategoriaRepository().delete(categoria.id!);
      _cargarCategorias();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${categoria.nombre}" eliminada')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se puede eliminar porque hay productos asociados.'), backgroundColor: Colors.red),
        );
      }
      _cargarCategorias(); // Recargar para deshacer el dismiss
    }
  }

  Future<bool> _confirmarEliminar(Categoria categoria) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar categoría'),
        content: Text('¿Seguro que deseas eliminar "${categoria.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    return confirmado ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _categorias.isEmpty
              ? const Center(child: Text('No hay categorías'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _categorias.length,
                  itemBuilder: (context, index) {
                    final categoria = _categorias[index];
                    final iconoData = iconosDisponibles[categoria.icono] ?? Icons.category;
                    
                    return Dismissible(
                      key: ValueKey(categoria.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => _confirmarEliminar(categoria),
                      onDismissed: (_) => _eliminar(categoria),
                      background: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(iconoData, color: theme.colorScheme.onPrimaryContainer),
                        ),
                        title: Text(categoria.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                        onTap: () => _abrirFormulario(categoria: categoria),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva categoría'),
      ),
    );
  }
}
