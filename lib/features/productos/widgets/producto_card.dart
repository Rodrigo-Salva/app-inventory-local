import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/producto.dart';

class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onTap;

  const ProductoCard({super.key, required this.producto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moneda = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F9), // Light background for icon
                borderRadius: BorderRadius.circular(12),
                image: producto.imagen.isNotEmpty 
                  ? DecorationImage(
                      image: FileImage(File(producto.imagen)),
                      fit: BoxFit.cover,
                    )
                  : null,
              ),
              child: producto.imagen.isEmpty 
                ? Icon(producto.icono, size: 24, color: theme.colorScheme.primary)
                : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${producto.stock} u. · ${moneda.format(producto.precio)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
