import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  Map<String, dynamic>? _estadisticas;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarEstadisticas();
  }

  Future<void> _cargarEstadisticas() async {
    setState(() => _isLoading = true);
    
    try {
      final stats = await _dbHelper.getEstadisticas();
      setState(() {
        _estadisticas = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar estadísticas: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: '\$ ',
      decimalDigits: 0,
      locale: 'es_CO',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _estadisticas == null
              ? const Center(child: Text('No se pudieron cargar las estadísticas'))
              : RefreshIndicator(
                  onRefresh: _cargarEstadisticas,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Resumen general
                        Text(
                          'Resumen General',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          children: [
                            _buildStatCard(
                              'Total Productos',
                              '${_estadisticas!['totalProductos']}',
                              Icons.inventory_2,
                              Colors.blue,
                            ),
                            _buildStatCard(
                              'Stock Bajo',
                              '${_estadisticas!['productosStockBajo']}',
                              Icons.warning,
                              Colors.orange,
                            ),
                            _buildStatCard(
                              'Valor Inventario',
                              currencyFormat.format(_estadisticas!['valorInventario']),
                              Icons.attach_money,
                              Colors.green,
                              isLarge: true,
                            ),
                            _buildStatCard(
                              'Movimientos (30 días)',
                              '${_estadisticas!['movimientosRecientes']}',
                              Icons.swap_horiz,
                              Colors.purple,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Información adicional
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Información Adicional',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const Divider(height: 24),
                                _buildInfoRow(
                                  Icons.trending_up,
                                  'Productos activos',
                                  '${_estadisticas!['totalProductos']}',
                                  Colors.blue,
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow(
                                  Icons.warning_amber,
                                  'Productos con stock bajo',
                                  '${_estadisticas!['productosStockBajo']}',
                                  Colors.orange,
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow(
                                  Icons.money,
                                  'Valor total del inventario',
                                  currencyFormat.format(_estadisticas!['valorInventario']),
                                  Colors.green,
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow(
                                  Icons.history,
                                  'Movimientos recientes',
                                  '${_estadisticas!['movimientosRecientes']} en los últimos 30 días',
                                  Colors.purple,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Alertas
                        if (_estadisticas!['productosStockBajo'] > 0)
                          Card(
                            color: Colors.orange[50],
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning, color: Colors.orange, size: 32),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Alerta de Stock',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          'Hay ${_estadisticas!['productosStockBajo']} producto(s) con stock bajo.',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    bool isLarge = false,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: isLarge ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

