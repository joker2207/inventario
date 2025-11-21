class Producto {
  int? id;
  String nombre;
  String? descripcion;
  String? categoria;
  double precioUnitario;
  int stockActual;
  int stockMinimo;
  String? codigoBarras;
  DateTime fechaCreacion;
  DateTime fechaActualizacion;

  Producto({
    this.id,
    required this.nombre,
    this.descripcion,
    this.categoria,
    required this.precioUnitario,
    required this.stockActual,
    this.stockMinimo = 0,
    this.codigoBarras,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  })  : fechaCreacion = fechaCreacion ?? DateTime.now(),
        fechaActualizacion = fechaActualizacion ?? DateTime.now();

  // Convertir de Map a Producto
  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      categoria: map['categoria'],
      precioUnitario: map['precioUnitario'],
      stockActual: map['stockActual'],
      stockMinimo: map['stockMinimo'] ?? 0,
      codigoBarras: map['codigoBarras'],
      fechaCreacion: DateTime.parse(map['fechaCreacion']),
      fechaActualizacion: DateTime.parse(map['fechaActualizacion']),
    );
  }

  // Convertir de Producto a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'precioUnitario': precioUnitario,
      'stockActual': stockActual,
      'stockMinimo': stockMinimo,
      'codigoBarras': codigoBarras,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  // Verificar si el stock está bajo
  bool get stockBajo => stockActual <= stockMinimo;

  // Calcular valor del inventario
  double get valorInventario => stockActual * precioUnitario;
}

