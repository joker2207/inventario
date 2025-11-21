import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';

class MovimientosScreen extends StatefulWidget {
  const MovimientosScreen({super.key});

  @override
  State<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends State<MovimientosScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> _movimientos = [];
  bool _isLoading = true;
  String? _filtroTipo;

  @override
  void initState() {
    super.initState();
    _cargarMovimientos();
  }

  Future<void> _cargarMovimientos() async {
    setState(() => _isLoading = true);
    
    try {
      final movimientos = await _dbHelper.getMovimientosConProducto();
      
      // Aplicar filtro si existe
      List<Map<String, dynamic>> movimientosFiltrados = movimientos;
      if (_filtroTipo != null) {
        movimientosFiltrados = movimientos
            .where((m) => m['tipoMovimiento'] == _filtroTipo)
            .toList();
      }
      
      setState(() {
        _movimientos = movimientosFiltrados;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar movimientos: $e')),
        );
      }
    }
  }

  void _aplicarFiltro(String? tipo) {
    setState(() {
      _filtroTipo = tipo;
    });
    _cargarMovimientos();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Movimientos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrar',
            onSelected: _aplicarFiltro,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('Todos'),
              ),
              const PopupMenuItem(
                value: 'entrada',
                child: Row(
                  children: [
                    Icon(Icons.arrow_downward, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Solo Entradas'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'salida',
                child: Row(
                  children: [
                    Icon(Icons.arrow_upward, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Solo Salidas'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_filtroTipo != null)
            Container(
              padding: const EdgeInsets.all(8),
              child: Chip(
                label: Text('Filtro: ${_filtroTipo == 'entrada' ? 'Entradas' : 'Salidas'}'),
                onDeleted: () => _aplicarFiltro(null),
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _movimientos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No hay movimientos registrados',
                              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarMovimientos,
                        child: ListView.builder(
                          itemCount: _movimientos.length,
                          itemBuilder: (context, index) {
                            final movimiento = _movimientos[index];
                            final esEntrada = movimiento['tipoMovimiento'] == 'entrada';
                            
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: esEntrada ? Colors.green : Colors.red,
                                  child: Icon(
                                    esEntrada ? Icons.arrow_downward : Icons.arrow_upward,
                                    color: Colors.white,
                                  ),
                                ),
                                title: Text(
                                  movimiento['productoNombre'],
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${esEntrada ? 'Entrada' : 'Salida'}: ${movimiento['cantidad']} unidades',
                                    ),
                                    Text(dateFormat.format(
                                        DateTime.parse(movimiento['fechaMovimiento']))),
                                    if (movimiento['motivo'] != null)
                                      Text('Motivo: ${movimiento['motivo']}'),
                                    if (movimiento['usuario'] != null)
                                      Text('Usuario: ${movimiento['usuario']}'),
                                  ],
                                ),
                                isThreeLine: true,
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (movimiento['productoCategoria'] != null)
                                      Chip(
                                        label: Text(
                                          movimiento['productoCategoria'],
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

