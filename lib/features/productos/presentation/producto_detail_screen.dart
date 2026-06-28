import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/producto_repository.dart';
import '../../categorias/data/categoria_repository.dart';
import '../../movimientos/data/movimiento_repository.dart';
import '../domain/producto.dart';
import '../../movimientos/domain/movimiento.dart';
import 'producto_form_screen.dart';
import '../../movimientos/presentation/movimiento_dialog.dart';

class ProductoDetailScreen extends StatefulWidget {
  final Producto producto;

  const ProductoDetailScreen({super.key, required this.producto});

  @override
  State<ProductoDetailScreen> createState() => _ProductoDetailScreenState();
}

class _ProductoDetailScreenState extends State<ProductoDetailScreen> {
  late Producto _producto;
  List<Movimiento> _movimientos = [];
  bool _cargandoMovimientos = true;

  @override
  void initState() {
    super.initState();
    _producto = widget.producto;
    _cargarMovimientos();
  }

  Future<void> _cargarMovimientos() async {
    setState(() => _cargandoMovimientos = true);
    final movimientos = await MovimientoRepository().obtenerMovimientosPorProducto(_producto.id!);
    setState(() {
      _movimientos = movimientos;
      _cargandoMovimientos = false;
    });
  }

  Future<void> _registrarMovimiento(TipoMovimiento tipo) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => MovimientoDialog(tipo: tipo),
    );

    if (result != null) {
      final cantidad = result['cantidad'] as int;
      final nota = result['nota'] as String;

      if (tipo == TipoMovimiento.SALIDA && cantidad > _producto.stock) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No puedes sacar más stock del que tienes disponible')),
          );
        }
        return;
      }

      final mov = Movimiento(
        productoId: _producto.id!,
        tipo: tipo,
        cantidad: cantidad,
        fecha: DateTime.now(),
        nota: nota,
      );

      try {
        await MovimientoRepository().registrarMovimiento(mov);
        final recargado = await ProductoRepository().read(_producto.id!);
        setState(() => _producto = recargado);
        _cargarMovimientos();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _editar() async {
    final actualizado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProductoFormScreen(producto: _producto)),
    );
    if (actualizado == true) {
      final recargado = await ProductoRepository().read(_producto.id!);
      setState(() => _producto = recargado);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto actualizado')),
        );
      }
    }
  }

  Future<void> _eliminar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Eliminar producto',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
        ),
        content: Text(
          '¿Seguro que deseas eliminar "${_producto.nombre}"?\nSe borrará también su historial.',
          style: const TextStyle(color: Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: const Text('Cancelar', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Eliminar', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmado == true) {
      await ProductoRepository().delete(_producto.id!);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moneda = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ');
    final stockBajo = _producto.stock < 5;
    final stockColor = stockBajo ? const Color(0xFFE53935) : const Color(0xFF2E7D32);
    final dateFormat = DateFormat('dd/MM/yy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editar,
            tooltip: 'Editar',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _eliminar,
            tooltip: 'Eliminar',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F9),
                      borderRadius: BorderRadius.circular(24),
                      image: _producto.imagen.isNotEmpty 
                        ? DecorationImage(
                            image: FileImage(File(_producto.imagen)),
                            fit: BoxFit.cover,
                          )
                        : null,
                    ),
                    child: _producto.imagen.isEmpty 
                      ? Icon(_producto.icono, size: 48, color: theme.colorScheme.primary)
                      : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _producto.nombre,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_producto.codigo} · ${_producto.categoriaNombre ?? "Sin categoría"}',
                    style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _Dato(label: 'Precio unitario', value: moneda.format(_producto.precio)),
                      ),
                      Expanded(
                        child: _Dato(
                          label: 'Stock disponible',
                          value: '${_producto.stock} unidades',
                          color: stockColor,
                        ),
                      ),
                    ],
                  ),
                  if (_producto.descripcion.isNotEmpty) ...[
                    const Divider(height: 32),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Descripción', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _producto.descripcion,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _registrarMovimiento(TipoMovimiento.SALIDA),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red.shade100,
                            foregroundColor: Colors.red.shade800,
                          ),
                          icon: const Icon(Icons.remove_circle_outline),
                          label: const Text('Salida'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _registrarMovimiento(TipoMovimiento.ENTRADA),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.green.shade100,
                            foregroundColor: Colors.green.shade800,
                          ),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Entrada'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Historial de movimientos',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_cargandoMovimientos)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_movimientos.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Text('Aún no hay movimientos', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final mov = _movimientos[index];
                  final esEntrada = mov.tipo == TipoMovimiento.ENTRADA;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    leading: CircleAvatar(
                      backgroundColor: esEntrada ? Colors.green.shade50 : Colors.red.shade50,
                      child: Icon(
                        esEntrada ? Icons.arrow_downward : Icons.arrow_upward,
                        color: esEntrada ? Colors.green : Colors.red,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      esEntrada ? 'Entrada: +${mov.cantidad}' : 'Salida: -${mov.cantidad}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${dateFormat.format(mov.fecha)}${mov.nota.isNotEmpty ? '\n${mov.nota}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                    ),
                    isThreeLine: mov.nota.isNotEmpty,
                  );
                },
                childCount: _movimientos.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Dato({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
