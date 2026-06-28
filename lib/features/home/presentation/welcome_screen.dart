import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../productos/presentation/producto_list_screen.dart';
import '../../productos/data/producto_repository.dart';
import '../../productos/domain/producto.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _cargando = true;
  List<Producto> _productos = [];
  double _valorTotal = 0;
  Map<String, double> _valorPorCategoria = {};
  List<Producto> _stockCritico = [];

  final moneda = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ');

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final repo = ProductoRepository();
    final productos = await repo.readAll();

    double total = 0;
    Map<String, double> categorias = {};
    List<Producto> critico = [];

    for (var p in productos) {
      final valor = p.precio * p.stock;
      total += valor;
      
      final catName = p.categoriaNombre ?? 'Otros';
      categorias[catName] = (categorias[catName] ?? 0) + valor;

      if (p.stock < 5) {
        critico.add(p);
      }
    }

    setState(() {
      _productos = productos;
      _valorTotal = total;
      _valorPorCategoria = categorias;
      _stockCritico = critico;
      _cargando = false;
    });
  }

  void _irAInventario() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) => const ProductoListScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const navy = Color(0xFF0A2A66);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2),
            tooltip: 'Ir al Inventario',
            onPressed: _irAInventario,
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarDatos,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Tarjetas Resumen
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          title: 'Total Productos',
                          value: '${_productos.length}',
                          icon: Icons.inventory_2_outlined,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _SummaryCard(
                          title: 'Valor Total',
                          value: moneda.format(_valorTotal),
                          icon: Icons.attach_money,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Gráfico
                  if (_valorTotal > 0) ...[
                    Text('Valor por Categoría', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Container(
                      height: 250,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))
                        ],
                      ),
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                          sections: _buildChartSections(),
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(child: Text('No hay productos en el inventario para mostrar gráficos.')),
                    ),
                  ],

                  const SizedBox(height: 30),

                  // Stock crítico
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Colors.red),
                      const SizedBox(width: 8),
                      Text('Stock Crítico (< 5)', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_stockCritico.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_outline, color: Colors.green),
                          SizedBox(width: 12),
                          Expanded(child: Text('¡Todo bien! No hay productos con stock crítico.', style: TextStyle(color: Colors.green))),
                        ],
                      ),
                    )
                  else
                    ..._stockCritico.map((p) => Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                                image: p.imagen.isNotEmpty
                                    ? DecorationImage(
                                        image: FileImage(File(p.imagen)),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: p.imagen.isEmpty ? const Icon(Icons.inventory_2, color: Colors.red) : null,
                            ),
                            title: Text(p.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Stock: ${p.stock}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            trailing: Text(moneda.format(p.precio)),
                          ),
                        )),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _irAInventario,
        icon: const Icon(Icons.arrow_forward),
        label: const Text('Ir al Inventario'),
      ),
    );
  }

  List<PieChartSectionData> _buildChartSections() {
    final colors = [
      Colors.blue.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.red.shade400,
      Colors.indigo.shade400,
    ];
    int colorIndex = 0;

    return _valorPorCategoria.entries.map((entry) {
      final porcentaje = (entry.value / _valorTotal) * 100;
      final color = colors[colorIndex % colors.length];
      colorIndex++;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${porcentaje.toStringAsFixed(1)}%\n${entry.key}',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
