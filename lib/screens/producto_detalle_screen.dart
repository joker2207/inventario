import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/producto.dart';
import '../models/movimiento.dart';
import 'movimiento_form_screen.dart';

class ProductoDetalleScreen extends StatefulWidget {
  final Producto producto;

  const ProductoDetalleScreen({super.key, required this.producto});

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  late Producto _producto;
  List<Movimiento> _movimientos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _producto = widget.producto;
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _isLoading = true);
    
    try {
      final producto = await _dbHelper.getProducto(_producto.id!);
      final movimientos = await _dbHelper.getMovimientosPorProducto(_producto.id!);
      
      setState(() {
        if (producto != null) _producto = producto;
        _movimientos = movimientos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar datos: $e')),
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
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(_producto.nombre),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MovimientoFormScreen(producto: _producto),
                ),
              );
              _cargarDatos();
            },
            tooltip: 'Registrar movimiento',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarDatos,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Información del producto
                    Card(
                      margin: const EdgeInsets.all(16),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _producto.stockBajo ? Icons.warning : Icons.inventory_2,
                                  size: 48,
                                  color: _producto.stockBajo ? Colors.red : Colors.green,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _producto.nombre,
                                        style: Theme.of(context).textTheme.headlineSmall,
                                      ),
                                      if (_producto.categoria != null)
                                        Text(
                                          _producto.categoria!,
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: Colors.grey[600],
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            if (_producto.descripcion != null) ...[
                              Text(
                                _producto.descripcion!,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 16),
                            ],
                            _buildInfoRow('Stock actual:', '${_producto.stockActual}',
                                color: _producto.stockBajo ? Colors.red : null),
                            _buildInfoRow('Stock mínimo:', '${_producto.stockMinimo}'),
                            _buildInfoRow(
                                'Precio unitario:', currencyFormat.format(_producto.precioUnitario)),
                            _buildInfoRow('Valor en inventario:',
                                currencyFormat.format(_producto.valorInventario),
                                isBold: true),
                            if (_producto.codigoBarras != null)
                              _buildInfoRow('Código de barras:', _producto.codigoBarras!),
                            const SizedBox(height: 8),
                            Text(
                              'Última actualización: ${dateFormat.format(_producto.fechaActualizacion)}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Historial de movimientos
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Historial de Movimientos',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${_movimientos.length} movimientos',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (_movimientos.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.history, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No hay movimientos registrados',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _movimientos.length,
                        itemBuilder: (context, index) {
                          final movimiento = _movimientos[index];
                          return _buildMovimientoCard(movimiento, dateFormat);
                        },
                      ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MovimientoFormScreen(producto: _producto),
            ),
          );
          _cargarDatos();
        },
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Nuevo Movimiento'),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
              fontSize: isBold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovimientoCard(Movimiento movimiento, DateFormat dateFormat) {
    final esEntrada = movimiento.tipoMovimiento == 'entrada';
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: esEntrada ? Colors.green : Colors.red,
          child: Icon(
            esEntrada ? Icons.arrow_downward : Icons.arrow_upward,
            color: Colors.white,
          ),
        ),
        title: Text(
          '${esEntrada ? 'Entrada' : 'Salida'}: ${movimiento.cantidad} unidades',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateFormat.format(movimiento.fechaMovimiento)),
            if (movimiento.motivo != null) Text('Motivo: ${movimiento.motivo}'),
            if (movimiento.usuario != null) Text('Usuario: ${movimiento.usuario}'),
            if (movimiento.notas != null) Text('Notas: ${movimiento.notas}'),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}

