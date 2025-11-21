import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/producto.dart';

class ProductoFormScreen extends StatefulWidget {
  final Producto? producto;

  const ProductoFormScreen({super.key, this.producto});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbHelper = DatabaseHelper.instance;
  
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _categoriaController;
  late TextEditingController _precioController;
  late TextEditingController _stockController;
  late TextEditingController _stockMinimoController;
  late TextEditingController _codigoBarrasController;
  
  bool _isLoading = false;
  List<String> _categoriasSugeridas = [];

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.producto?.nombre ?? '');
    _descripcionController = TextEditingController(text: widget.producto?.descripcion ?? '');
    _categoriaController = TextEditingController(text: widget.producto?.categoria ?? '');
    _precioController = TextEditingController(
      text: widget.producto?.precioUnitario.toString() ?? '',
    );
    _stockController = TextEditingController(
      text: widget.producto?.stockActual.toString() ?? '0',
    );
    _stockMinimoController = TextEditingController(
      text: widget.producto?.stockMinimo.toString() ?? '0',
    );
    _codigoBarrasController = TextEditingController(
      text: widget.producto?.codigoBarras ?? '',
    );
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    final categorias = await _dbHelper.getCategorias();
    setState(() {
      _categoriasSugeridas = categorias;
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _categoriaController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _stockMinimoController.dispose();
    _codigoBarrasController.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final producto = Producto(
        id: widget.producto?.id,
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim().isEmpty
            ? null
            : _descripcionController.text.trim(),
        categoria: _categoriaController.text.trim().isEmpty
            ? null
            : _categoriaController.text.trim(),
        precioUnitario: double.parse(_precioController.text),
        stockActual: int.parse(_stockController.text),
        stockMinimo: int.parse(_stockMinimoController.text),
        codigoBarras: _codigoBarrasController.text.trim().isEmpty
            ? null
            : _codigoBarrasController.text.trim(),
        fechaCreacion: widget.producto?.fechaCreacion,
      );

      if (widget.producto == null) {
        await _dbHelper.createProducto(producto);
      } else {
        await _dbHelper.updateProducto(producto);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.producto == null
                ? 'Producto creado exitosamente'
                : 'Producto actualizado exitosamente'),
          ),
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
        title: Text(widget.producto == null ? 'Nuevo Producto' : 'Editar Producto'),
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
                    // Título de sección
                    const Text(
                      'Información Básica',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Nombre
                    TextFormField(
                      controller: _nombreController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Nombre del producto',
                        hintText: 'Ej: Laptop HP',
                        prefixIcon: const Icon(Icons.shopping_bag_outlined, size: 20),
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El nombre es requerido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Descripción
                    TextFormField(
                      controller: _descripcionController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Descripción (opcional)',
                        hintText: 'Detalles del producto',
                        prefixIcon: const Icon(Icons.notes_outlined, size: 20),
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    // Categoría
                    Autocomplete<String>(
                      initialValue: TextEditingValue(text: _categoriaController.text),
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return _categoriasSugeridas;
                        }
                        return _categoriasSugeridas.where((String option) {
                          return option.toLowerCase().contains(
                                textEditingValue.text.toLowerCase(),
                              );
                        });
                      },
                      onSelected: (String selection) {
                        _categoriaController.text = selection;
                      },
                      fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          style: const TextStyle(fontSize: 15),
                          decoration: InputDecoration(
                            labelText: 'Categoría (opcional)',
                            hintText: 'Ej: Electrónica, Alimentos',
                            prefixIcon: const Icon(Icons.category_outlined, size: 20),
                            labelStyle: TextStyle(color: Colors.grey.shade600),
                          ),
                          onChanged: (value) => _categoriaController.text = value,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Precio y Stock',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Precio
                    TextFormField(
                      controller: _precioController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Precio unitario',
                        hintText: '30000',
                        prefixIcon: const Icon(Icons.monetization_on_outlined, size: 20),
                        prefixText: '\$ ',
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El precio es requerido';
                        }
                        final precio = double.tryParse(value);
                        if (precio == null || precio < 0) {
                          return 'Ingrese un precio válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Stock Actual y Mínimo
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _stockController,
                            style: const TextStyle(fontSize: 15),
                            decoration: InputDecoration(
                              labelText: 'Stock actual',
                              hintText: '0',
                              prefixIcon: const Icon(Icons.inventory_outlined, size: 20),
                              labelStyle: TextStyle(color: Colors.grey.shade600),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Requerido';
                              }
                              final stock = int.tryParse(value);
                              if (stock == null || stock < 0) {
                                return 'Inválido';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _stockMinimoController,
                            style: const TextStyle(fontSize: 15),
                            decoration: InputDecoration(
                              labelText: 'Stock mínimo',
                              hintText: '0',
                              prefixIcon: const Icon(Icons.warning_amber_outlined, size: 20),
                              labelStyle: TextStyle(color: Colors.grey.shade600),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final stock = int.tryParse(value);
                              if (stock == null || stock < 0) {
                                return 'Inválido';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Código de Barras
                    TextFormField(
                      controller: _codigoBarrasController,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Código de barras (opcional)',
                        hintText: '7701234567890',
                        prefixIcon: const Icon(Icons.qr_code_scanner_outlined, size: 20),
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Botón Guardar
                    ElevatedButton(
                      onPressed: _guardarProducto,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF2C3E50),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        widget.producto == null ? 'Crear Producto' : 'Guardar Cambios',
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

