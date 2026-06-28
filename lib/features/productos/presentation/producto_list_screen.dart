import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';

import '../data/producto_repository.dart';
import '../../categorias/data/categoria_repository.dart';
import '../domain/producto.dart';
import '../widgets/producto_card.dart';
import 'producto_detail_screen.dart';
import 'producto_form_screen.dart';
import '../../categorias/presentation/categoria_list_screen.dart';

class ProductoListScreen extends StatefulWidget {
  const ProductoListScreen({super.key});

  @override
  State<ProductoListScreen> createState() => _ProductoListScreenState();
}

class _ProductoListScreenState extends State<ProductoListScreen> {
  List<Producto> _productos = [];
  String _busqueda = '';
  bool _cargando = true;
  late final TextEditingController _busquedaCtrl;

  @override
  void initState() {
    super.initState();
    _busquedaCtrl = TextEditingController();
    _cargarProductos();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  Future<void> _escanearBusqueda() async {
    final res = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SimpleBarcodeScannerPage(),
      ),
    );
    if (res is String && res != '-1' && res.isNotEmpty) {
      setState(() {
        _busqueda = res;
        _busquedaCtrl.text = res;
      });
    }
  }

  Future<void> _cargarProductos() async {
    setState(() => _cargando = true);
    final productos = await ProductoRepository().readAll();
    setState(() {
      _productos = productos;
      _cargando = false;
    });
  }

  List<Producto> get _filtrados {
    if (_busqueda.isEmpty) return _productos;
    final q = _busqueda.toLowerCase();
    return _productos
        .where((p) =>
            p.nombre.toLowerCase().contains(q) ||
            (p.categoriaNombre?.toLowerCase().contains(q) ?? false) ||
            p.codigo.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _abrirFormulario({Producto? producto}) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProductoFormScreen(producto: producto)),
    );
    if (resultado == true) {
      _cargarProductos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(producto == null ? 'Producto creado' : 'Producto actualizado')),
        );
      }
    }
  }

  Future<void> _abrirDetalle(Producto producto) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductoDetailScreen(producto: producto)),
    );
    _cargarProductos();
  }

  Future<void> _eliminar(Producto producto) async {
    await ProductoRepository().delete(producto.id!);
    _cargarProductos();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${producto.nombre}" eliminado')),
      );
    }
  }

  Future<bool> _confirmarEliminar(Producto producto) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar producto'),
        content: Text('¿Seguro que deseas eliminar "${producto.nombre}"?'),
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
    final productos = _filtrados;
    final stockTotal = _productos.fold<int>(0, (sum, p) => sum + p.stock);
    final valorTotal = _productos.fold<double>(0, (sum, p) => sum + p.precio * p.stock);
    final moneda = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.category_rounded),
            tooltip: 'Administrar Categorías',
            onPressed: () {
              // Navegaremos a CategoriaListScreen
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriaListScreen()));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Card(
              elevation: 0,
              color: theme.colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _Resumen(label: 'Productos', value: '${_productos.length}', isDark: true),
                    ),
                    Container(width: 1, height: 32, color: Colors.white24),
                    Expanded(
                      child: _Resumen(label: 'Stock', value: '$stockTotal', isDark: true),
                    ),
                    Container(width: 1, height: 32, color: Colors.white24),
                    Expanded(
                      child: _Resumen(label: 'Valor total', value: moneda.format(valorTotal), isDark: true),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _busquedaCtrl,
              onChanged: (v) => setState(() => _busqueda = v),
              decoration: InputDecoration(
                hintText: 'Buscar producto o código...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                filled: true,
                fillColor: const Color(0xFFF2F3F5),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_busqueda.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() {
                          _busqueda = '';
                          _busquedaCtrl.clear();
                        }),
                      ),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner, size: 20),
                      color: theme.colorScheme.primary,
                      onPressed: _escanearBusqueda,
                    ),
                  ],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _cargarProductos,
                    child: productos.isEmpty
                        ? _EstadoVacio(haybusqueda: _busqueda.isNotEmpty)
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 4, bottom: 96),
                            itemCount: productos.length,
                            itemBuilder: (context, index) {
                              final producto = productos[index];
                              return Dismissible(
                                key: ValueKey(producto.id),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) => _confirmarEliminar(producto),
                                onDismissed: (_) => _eliminar(producto),
                                background: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
                                ),
                                child: ProductoCard(
                                  producto: producto,
                                  onTap: () => _abrirDetalle(producto),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _Resumen({required this.label, required this.value, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? Colors.white70 : theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  final bool haybusqueda;

  const _EstadoVacio({required this.haybusqueda});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            haybusqueda ? Icons.search_off_rounded : Icons.inventory_2_outlined,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            haybusqueda ? 'Sin resultados' : 'Aún no hay productos',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            haybusqueda
                ? 'Intenta con otro nombre o código'
                : 'Toca "Nuevo producto" para crear el primero',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}
