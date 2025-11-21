import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/producto.dart';
import '../models/movimiento.dart';

class MovimientoFormScreen extends StatefulWidget {
  final Producto producto;

  const MovimientoFormScreen({super.key, required this.producto});

  @override
  State<MovimientoFormScreen> createState() => _MovimientoFormScreenState();
}

class _MovimientoFormScreenState extends State<MovimientoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbHelper = DatabaseHelper.instance;
  
  late TextEditingController _cantidadController;
  late TextEditingController _motivoController;
  late TextEditingController _usuarioController;
  late TextEditingController _notasController;
  
  String _tipoMovimiento = 'entrada';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cantidadController = TextEditingController();
    _motivoController = TextEditingController();
    _usuarioController = TextEditingController();
    _notasController = TextEditingController();
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _motivoController.dispose();
    _usuarioController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _guardarMovimiento() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final cantidad = int.parse(_cantidadController.text);
      
      // Verificar que no se intente sacar más de lo que hay
      if (_tipoMovimiento == 'salida' && cantidad > widget.producto.stockActual) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No hay suficiente stock disponible'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final movimiento = Movimiento(
        productoId: widget.producto.id!,
        tipoMovimiento: _tipoMovimiento,
        cantidad: cantidad,
        motivo: _motivoController.text.trim().isEmpty
            ? null
            : _motivoController.text.trim(),
        usuario: _usuarioController.text.trim().isEmpty
            ? null
            : _usuarioController.text.trim(),
        notas: _notasController.text.trim().isEmpty
            ? null
            : _notasController.text.trim(),
      );

      await _dbHelper.createMovimiento(movimiento);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movimiento registrado exitosamente')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Registrar Movimiento'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Información del producto
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2C3E50).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.inventory_2_outlined,
                                  color: Color(0xFF2C3E50),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.producto.nombre,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Stock actual: ${widget.producto.stockActual}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Tipo de movimiento
                    const Text(
                      'Tipo de Movimiento',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      style: SegmentedButton.styleFrom(
                        backgroundColor: Colors.white,
                        selectedBackgroundColor: const Color(0xFF2C3E50),
                        selectedForegroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: 'entrada',
                          label: Text('Entrada'),
                          icon: Icon(Icons.add_circle_outline),
                        ),
                        ButtonSegment(
                          value: 'salida',
                          label: Text('Salida'),
                          icon: Icon(Icons.remove_circle_outline),
                        ),
                      ],
                      selected: {_tipoMovimiento},
                      onSelectionChanged: (Set<String> selection) {
                        setState(() {
                          _tipoMovimiento = selection.first;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Detalles',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Cantidad
                    TextFormField(
                      controller: _cantidadController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Cantidad',
                        hintText: '0',
                        prefixIcon: Icon(
                          _tipoMovimiento == 'entrada' 
                              ? Icons.add_circle_outline 
                              : Icons.remove_circle_outline,
                          color: _tipoMovimiento == 'entrada' 
                              ? Colors.green 
                              : Colors.red,
                          size: 20,
                        ),
                        helperText: _tipoMovimiento == 'salida'
                            ? 'Disponible: ${widget.producto.stockActual}'
                            : null,
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La cantidad es requerida';
                        }
                        final cantidad = int.tryParse(value);
                        if (cantidad == null || cantidad <= 0) {
                          return 'Ingrese una cantidad válida';
                        }
                        if (_tipoMovimiento == 'salida' && cantidad > widget.producto.stockActual) {
                          return 'No hay suficiente stock (disponible: ${widget.producto.stockActual})';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Motivo
                    TextFormField(
                      controller: _motivoController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Motivo (opcional)',
                        hintText: 'Ej: Compra, Venta, Devolución',
                        prefixIcon: const Icon(Icons.label_outline, size: 20),
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Usuario
                    TextFormField(
                      controller: _usuarioController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Usuario (opcional)',
                        hintText: 'Persona que realizó el movimiento',
                        prefixIcon: const Icon(Icons.person_outline, size: 20),
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Notas
                    TextFormField(
                      controller: _notasController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Notas adicionales (opcional)',
                        hintText: 'Información extra del movimiento',
                        prefixIcon: const Icon(Icons.notes_outlined, size: 20),
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32),
                    // Botón guardar
                    ElevatedButton(
                      onPressed: _guardarMovimiento,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: _tipoMovimiento == 'entrada'
                            ? Colors.green
                            : Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _tipoMovimiento == 'entrada' 
                            ? 'Registrar Entrada' 
                            : 'Registrar Salida',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }
}

