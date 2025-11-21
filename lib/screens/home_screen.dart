import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/producto.dart';
import 'producto_form_screen.dart';
import 'producto_detalle_screen.dart';
import 'movimientos_screen.dart';
import 'estadisticas_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Producto> _productos = [];
  List<Producto> _productosFiltrados = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _categoriaFiltro;
  bool _soloStockBajo = false;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos() async {
    setState(() => _isLoading = true);
    
    try {
      List<Producto> productos;
      
      if (_soloStockBajo) {
        productos = await _dbHelper.getProductosStockBajo();
      } else if (_categoriaFiltro != null && _categoriaFiltro!.isNotEmpty) {
        productos = await _dbHelper.getProductosPorCategoria(_categoriaFiltro!);
      } else if (_searchQuery.isNotEmpty) {
        productos = await _dbHelper.searchProductos(_searchQuery);
      } else {
        productos = await _dbHelper.getAllProductos();
      }
      
      setState(() {
        _productos = productos;
        _productosFiltrados = productos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar productos: $e')),
        );
      }
    }
  }

  void _buscarProductos(String query) {
    setState(() {
      _searchQuery = query;
    });
    _cargarProductos();
  }

  Future<void> _eliminarProducto(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Está seguro de eliminar "${producto.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _dbHelper.deleteProducto(producto.id!);
      _cargarProductos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto eliminado')),
        );
      }
    }
  }

  Future<void> _mostrarFiltros() async {
    final categorias = await _dbHelper.getCategorias();
    
    if (!mounted) return;
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtros',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Solo stock bajo'),
              value: _soloStockBajo,
              onChanged: (value) {
                setState(() => _soloStockBajo = value);
                Navigator.pop(context);
                _cargarProductos();
              },
            ),
            const Divider(),
            const Text('Categorías:', style: TextStyle(fontWeight: FontWeight.bold)),
            ListTile(
              title: const Text('Todas'),
              leading: Radio<String?>(
                value: null,
                groupValue: _categoriaFiltro,
                onChanged: (value) {
                  setState(() => _categoriaFiltro = value);
                  Navigator.pop(context);
                  _cargarProductos();
                },
              ),
            ),
            ...categorias.map((categoria) => ListTile(
              title: Text(categoria),
              leading: Radio<String?>(
                value: categoria,
                groupValue: _categoriaFiltro,
                onChanged: (value) {
                  setState(() => _categoriaFiltro = value);
                  Navigator.pop(context);
                  _cargarProductos();
                },
              ),
            )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _mostrarFiltros,
            tooltip: 'Filtros',
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EstadisticasScreen()),
              );
            },
            tooltip: 'Estadísticas',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MovimientosScreen()),
              );
            },
            tooltip: 'Historial de movimientos',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _buscarProductos('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: _buscarProductos,
            ),
          ),
          if (_categoriaFiltro != null || _soloStockBajo)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Wrap(
                spacing: 8,
                children: [
                  if (_categoriaFiltro != null)
                    Chip(
                      label: Text('Categoría: $_categoriaFiltro'),
                      onDeleted: () {
                        setState(() => _categoriaFiltro = null);
                        _cargarProductos();
                      },
                    ),
                  if (_soloStockBajo)
                    Chip(
                      label: const Text('Stock bajo'),
                      onDeleted: () {
                        setState(() => _soloStockBajo = false);
                        _cargarProductos();
                      },
                    ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _productosFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No hay productos',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Agrega tu primer producto',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarProductos,
                        child: ListView.builder(
                          itemCount: _productosFiltrados.length,
                          itemBuilder: (context, index) {
                            final producto = _productosFiltrados[index];
                            return _buildProductoCard(producto);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProductoFormScreen(),
            ),
          );
          _cargarProductos();
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildProductoCard(Producto producto) {
    final currencyFormat = NumberFormat.currency(
      symbol: '\$ ',
      decimalDigits: 0,
      locale: 'es_CO',
    );
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductoDetalleScreen(producto: producto),
            ),
          );
          _cargarProductos();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Ícono del producto
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: producto.stockBajo 
                      ? Colors.red.withOpacity(0.1)
                      : const Color(0xFF2C3E50).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  producto.stockBajo ? Icons.warning_amber : Icons.inventory_2_outlined,
                  color: producto.stockBajo ? Colors.red : const Color(0xFF2C3E50),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Información del producto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (producto.categoria != null)
                      Text(
                        producto.categoria!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: producto.stockBajo 
                                ? Colors.red.withOpacity(0.1)
                                : Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Stock: ${producto.stockActual}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: producto.stockBajo ? Colors.red : Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          currencyFormat.format(producto.precioUnitario),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Botón de opciones
              PopupMenuButton(
                icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'editar',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'eliminar',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        SizedBox(width: 12),
                        Text('Eliminar', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {
                  switch (value) {
                    case 'editar':
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductoFormScreen(producto: producto),
                        ),
                      );
                      _cargarProductos();
                      break;
                    case 'eliminar':
                      _eliminarProducto(producto);
                      break;
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

