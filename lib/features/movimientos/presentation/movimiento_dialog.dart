import 'package:flutter/material.dart';
import '../domain/movimiento.dart';

class MovimientoDialog extends StatefulWidget {
  final TipoMovimiento tipo;

  const MovimientoDialog({super.key, required this.tipo});

  @override
  State<MovimientoDialog> createState() => _MovimientoDialogState();
}

class _MovimientoDialogState extends State<MovimientoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadCtrl = TextEditingController();
  final _notaCtrl = TextEditingController();

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    _notaCtrl.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, {
        'cantidad': int.parse(_cantidadCtrl.text.trim()),
        'nota': _notaCtrl.text.trim(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEntrada = widget.tipo == TipoMovimiento.ENTRADA;
    final color = esEntrada ? Colors.green : Colors.red;
    final title = esEntrada ? 'Registrar Entrada' : 'Registrar Salida';
    final icon = esEntrada ? Icons.add_circle_outline : Icons.remove_circle_outline;

    return AlertDialog(
      title: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(title),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _cantidadCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Cantidad',
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: (v) {
                final value = int.tryParse(v?.trim() ?? '');
                if (value == null || value <= 0) return 'Cantidad inválida';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notaCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Motivo o Nota (Opcional)',
                prefixIcon: Icon(Icons.notes),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: color),
          onPressed: _guardar,
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
