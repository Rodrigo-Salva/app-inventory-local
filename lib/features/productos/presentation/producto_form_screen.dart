import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';

import '../data/producto_repository.dart';
import '../../categorias/data/categoria_repository.dart';
import '../../movimientos/data/movimiento_repository.dart';
import '../../../core/utils/codigo_generator.dart';
import '../domain/producto.dart';
import '../../categorias/domain/categoria.dart';
import '../../movimientos/domain/movimiento.dart';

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
  
  int? _categoriaId;
  late String _codigo;
  String _imagen = '';
  
  bool _guardando = false;
  bool _cargandoCategorias = true;
  List<Categoria> _categorias = [];
  
  final ImagePicker _picker = ImagePicker();

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _precioCtrl = TextEditingController(text: p != null ? p.precio.toString() : '');
    _stockCtrl = TextEditingController(text: p != null ? p.stock.toString() : '');
    _descripcionCtrl = TextEditingController(text: p?.descripcion ?? '');
    _categoriaId = p?.categoriaId;
    _codigo = p?.codigo ?? CodigoGenerator.generar();
    _imagen = p?.imagen ?? '';
    
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    final categorias = await CategoriaRepository().readAll();
    setState(() {
      _categorias = categorias;
      _cargandoCategorias = false;
      if (_categoriaId == null && categorias.isNotEmpty) {
        _categoriaId = categorias.first.id;
      }
    });
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 70);
      if (pickedFile != null) {
        // Guardar la imagen localmente
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(pickedFile.path)}';
        final savedImage = await File(pickedFile.path).copy(p.join(appDir.path, fileName));
        
        setState(() {
          _imagen = savedImage.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al seleccionar imagen: $e')),
        );
      }
    }
  }

  void _mostrarOpcionesImagen() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar Foto'),
              onTap: () {
                Navigator.pop(ctx);
                _seleccionarImagen(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la Galería'),
              onTap: () {
                Navigator.pop(ctx);
                _seleccionarImagen(ImageSource.gallery);
              },
            ),
            if (_imagen.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Quitar Foto', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _imagen = '');
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoriaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una categoría')),
      );
      return;
    }

    setState(() => _guardando = true);

    final stockIngresado = int.parse(_stockCtrl.text.trim());

    if (_esEdicion) {
      final producto = Producto(
        id: widget.producto?.id,
        codigo: _codigo,
        nombre: _nombreCtrl.text.trim(),
        categoriaId: _categoriaId!,
        precio: double.parse(_precioCtrl.text.trim()),
        stock: widget.producto!.stock, 
        descripcion: _descripcionCtrl.text.trim(),
        imagen: _imagen,
      );
      await ProductoRepository().update(producto);
    } else {
      final producto = Producto(
        codigo: _codigo,
        nombre: _nombreCtrl.text.trim(),
        categoriaId: _categoriaId!,
        precio: double.parse(_precioCtrl.text.trim()),
        stock: 0, 
        descripcion: _descripcionCtrl.text.trim(),
        imagen: _imagen,
      );
      final prodGuardado = await ProductoRepository().create(producto);

      if (stockIngresado > 0) {
        final mov = Movimiento(
          productoId: prodGuardado.id!,
          tipo: TipoMovimiento.ENTRADA,
          cantidad: stockIngresado,
          fecha: DateTime.now(),
          nota: 'Stock inicial',
        );
        await MovimientoRepository().registrarMovimiento(mov);
      }
    }

    if (mounted) Navigator.pop(context, true);
  }

  InputDecoration _decoracion({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
    );
  }

  Future<void> _escanearCodigo() async {
    final res = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SimpleBarcodeScannerPage(),
      ),
    );
    if (res is String && res != '-1' && res.isNotEmpty) {
      setState(() {
        _codigo = res;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: _cargandoCategorias 
        ? const Center(child: CircularProgressIndicator())
        : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Center(
              child: GestureDetector(
                onTap: _mostrarOpcionesImagen,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                    image: _imagen.isNotEmpty 
                      ? DecorationImage(
                          image: FileImage(File(_imagen)),
                          fit: BoxFit.cover,
                        )
                      : null,
                  ),
                  child: _imagen.isEmpty 
                    ? Icon(Icons.add_a_photo, size: 40, color: theme.colorScheme.onPrimaryContainer)
                    : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _mostrarOpcionesImagen,
                child: Text(_imagen.isEmpty ? 'Añadir Foto' : 'Cambiar Foto'),
              ),
            ),
            const Divider(height: 32),
            Row(
              children: [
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
                if (!_esEdicion) ...[
                  IconButton(
                    tooltip: 'Escanear código',
                    icon: const Icon(Icons.qr_code_scanner),
                    color: theme.colorScheme.primary,
                    onPressed: _escanearCodigo,
                  ),
                  IconButton(
                    tooltip: 'Generar código aleatorio',
                    icon: const Icon(Icons.refresh),
                    onPressed: () => setState(() => _codigo = CodigoGenerator.generar()),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nombreCtrl,
              decoration: _decoracion(label: 'Nombre', icon: Icons.label_outline),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el nombre' : null,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<int>(
              value: _categoriaId,
              decoration: _decoracion(label: 'Categoría', icon: Icons.category_outlined),
              items: _categorias.map((c) => DropdownMenuItem(
                value: c.id, 
                child: Text(c.nombre),
              )).toList(),
              onChanged: (v) => setState(() => _categoriaId = v),
              validator: (v) => v == null ? 'Requerido' : null,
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
                    readOnly: _esEdicion,
                    decoration: _decoracion(label: 'Stock', icon: Icons.inventory_2_outlined).copyWith(
                      helperText: _esEdicion ? 'Usar historial' : null,
                    ),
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
