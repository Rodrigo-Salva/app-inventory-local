import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/producto.dart';

class ProductoFormScreen extends StatefulWidget {
  final Producto? producto;

  const ProductoFormScreen({super.key, this.producto});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _descripcionCtrl;
  late String _categoria;
  late String _codigo;
  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _precioCtrl = TextEditingController(text: p != null ? p.precio.toString() : '');
    _stockCtrl = TextEditingController(text: p != null ? p.stock.toString() : '');
    _descripcionCtrl = TextEditingController(text: p?.descripcion ?? '');
    _categoria = p?.categoria ?? categorias.first;
    _codigo = p?.codigo ?? CodigoGenerator.generar();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final producto = Producto(
      id: widget.producto?.id,
      codigo: _codigo,
      nombre: _nombreCtrl.text.trim(),
      categoria: _categoria,
      precio: double.parse(_precioCtrl.text.trim()),
      stock: int.parse(_stockCtrl.text.trim()),
      descripcion: _descripcionCtrl.text.trim(),
    );

    if (_esEdicion) {
      await DatabaseHelper.instance.update(producto);
    } else {
      await DatabaseHelper.instance.create(producto);
    }

    if (mounted) Navigator.pop(context, true);
  }

  InputDecoration _decoracion({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(iconosPorCategoria[_categoria] ?? Icons.category, color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Código', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                      Text(
                        _codigo,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_esEdicion)
                  IconButton(
                    tooltip: 'Generar otro código',
                    icon: const Icon(Icons.refresh),
                    onPressed: () => setState(() => _codigo = CodigoGenerator.generar()),
                  ),
              ],
            ),
            const Divider(height: 32),
            TextFormField(
              controller: _nombreCtrl,
              decoration: _decoracion(label: 'Nombre', icon: Icons.label_outline),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el nombre' : null,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              decoration: _decoracion(label: 'Categoría', icon: Icons.category_outlined),
              items: categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _categoria = v ?? _categoria),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _precioCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: _decoracion(label: 'Precio', icon: Icons.attach_money),
                    validator: (v) {
                      final value = double.tryParse(v?.trim() ?? '');
                      if (value == null || value <= 0) return 'Inválido';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: TextFormField(
                    controller: _stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _decoracion(label: 'Stock', icon: Icons.inventory_2_outlined),
                    validator: (v) {
                      final value = int.tryParse(v?.trim() ?? '');
                      if (value == null || value < 0) return 'Inválido';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descripcionCtrl,
              maxLines: 3,
              decoration: _decoracion(label: 'Descripción (opcional)', icon: Icons.description_outlined),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Icon(Icons.check, size: 22),
                label: Text(_esEdicion ? 'Guardar cambios' : 'Crear producto', style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
