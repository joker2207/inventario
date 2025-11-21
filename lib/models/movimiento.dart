class Movimiento {
  int? id;
  int productoId;
  String tipoMovimiento; // 'entrada' o 'salida'
  int cantidad;
  String? motivo;
  String? usuario;
  DateTime fechaMovimiento;
  String? notas;

  Movimiento({
    this.id,
    required this.productoId,
    required this.tipoMovimiento,
    required this.cantidad,
    this.motivo,
    this.usuario,
    DateTime? fechaMovimiento,
    this.notas,
  }) : fechaMovimiento = fechaMovimiento ?? DateTime.now();

  // Convertir de Map a Movimiento
  factory Movimiento.fromMap(Map<String, dynamic> map) {
    return Movimiento(
      id: map['id'],
      productoId: map['productoId'],
      tipoMovimiento: map['tipoMovimiento'],
      cantidad: map['cantidad'],
      motivo: map['motivo'],
      usuario: map['usuario'],
      fechaMovimiento: DateTime.parse(map['fechaMovimiento']),
      notas: map['notas'],
    );
  }

  // Convertir de Movimiento a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productoId': productoId,
      'tipoMovimiento': tipoMovimiento,
      'cantidad': cantidad,
      'motivo': motivo,
      'usuario': usuario,
      'fechaMovimiento': fechaMovimiento.toIso8601String(),
      'notas': notas,
    };
  }

  // Verificar si es entrada
  bool get esEntrada => tipoMovimiento == 'entrada';

  // Verificar si es salida
  bool get esSalida => tipoMovimiento == 'salida';
}

