import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/producto.dart';
import '../models/movimiento.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventario.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabla de productos
    await db.execute('''
      CREATE TABLE productos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        categoria TEXT,
        precioUnitario REAL NOT NULL,
        stockActual INTEGER NOT NULL,
        stockMinimo INTEGER DEFAULT 0,
        codigoBarras TEXT,
        fechaCreacion TEXT NOT NULL,
        fechaActualizacion TEXT NOT NULL
      )
    ''');

    // Tabla de movimientos
    await db.execute('''
      CREATE TABLE movimientos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productoId INTEGER NOT NULL,
        tipoMovimiento TEXT NOT NULL,
        cantidad INTEGER NOT NULL,
        motivo TEXT,
        usuario TEXT,
        fechaMovimiento TEXT NOT NULL,
        notas TEXT,
        FOREIGN KEY (productoId) REFERENCES productos (id) ON DELETE CASCADE
      )
    ''');

    // Crear índices para mejorar el rendimiento
    await db.execute('CREATE INDEX idx_producto_nombre ON productos(nombre)');
    await db.execute('CREATE INDEX idx_producto_categoria ON productos(categoria)');
    await db.execute('CREATE INDEX idx_movimiento_producto ON movimientos(productoId)');
    await db.execute('CREATE INDEX idx_movimiento_fecha ON movimientos(fechaMovimiento)');
  }

  // OPERACIONES CRUD PARA PRODUCTOS

  Future<int> createProducto(Producto producto) async {
    final db = await database;
    return await db.insert('productos', producto.toMap());
  }

  Future<Producto?> getProducto(int id) async {
    final db = await database;
    final maps = await db.query(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Producto.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Producto>> getAllProductos() async {
    final db = await database;
    final maps = await db.query('productos', orderBy: 'nombre ASC');
    return maps.map((map) => Producto.fromMap(map)).toList();
  }

  Future<List<Producto>> searchProductos(String query) async {
    final db = await database;
    final maps = await db.query(
      'productos',
      where: 'nombre LIKE ? OR descripcion LIKE ? OR codigoBarras LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'nombre ASC',
    );
    return maps.map((map) => Producto.fromMap(map)).toList();
  }

  Future<List<Producto>> getProductosPorCategoria(String categoria) async {
    final db = await database;
    final maps = await db.query(
      'productos',
      where: 'categoria = ?',
      whereArgs: [categoria],
      orderBy: 'nombre ASC',
    );
    return maps.map((map) => Producto.fromMap(map)).toList();
  }

  Future<List<Producto>> getProductosStockBajo() async {
    final db = await database;
    final maps = await db.rawQuery(
      'SELECT * FROM productos WHERE stockActual <= stockMinimo ORDER BY nombre ASC',
    );
    return maps.map((map) => Producto.fromMap(map)).toList();
  }

  Future<int> updateProducto(Producto producto) async {
    final db = await database;
    producto.fechaActualizacion = DateTime.now();
    return await db.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> deleteProducto(int id) async {
    final db = await database;
    return await db.delete(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // OPERACIONES CRUD PARA MOVIMIENTOS

  Future<int> createMovimiento(Movimiento movimiento) async {
    final db = await database;
    
    // Insertar el movimiento
    final movimientoId = await db.insert('movimientos', movimiento.toMap());

    // Actualizar el stock del producto
    final producto = await getProducto(movimiento.productoId);
    if (producto != null) {
      if (movimiento.tipoMovimiento == 'entrada') {
        producto.stockActual += movimiento.cantidad;
      } else if (movimiento.tipoMovimiento == 'salida') {
        producto.stockActual -= movimiento.cantidad;
      }
      await updateProducto(producto);
    }

    return movimientoId;
  }

  Future<List<Movimiento>> getMovimientosPorProducto(int productoId) async {
    final db = await database;
    final maps = await db.query(
      'movimientos',
      where: 'productoId = ?',
      whereArgs: [productoId],
      orderBy: 'fechaMovimiento DESC',
    );
    return maps.map((map) => Movimiento.fromMap(map)).toList();
  }

  Future<List<Movimiento>> getAllMovimientos() async {
    final db = await database;
    final maps = await db.query('movimientos', orderBy: 'fechaMovimiento DESC');
    return maps.map((map) => Movimiento.fromMap(map)).toList();
  }

  Future<List<Map<String, dynamic>>> getMovimientosConProducto() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        m.*,
        p.nombre as productoNombre,
        p.categoria as productoCategoria
      FROM movimientos m
      INNER JOIN productos p ON m.productoId = p.id
      ORDER BY m.fechaMovimiento DESC
    ''');
  }

  Future<int> deleteMovimiento(int id) async {
    final db = await database;
    return await db.delete(
      'movimientos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ESTADÍSTICAS Y REPORTES

  Future<Map<String, dynamic>> getEstadisticas() async {
    final db = await database;
    
    // Total de productos
    final totalProductos = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM productos')
    ) ?? 0;

    // Total de productos con stock bajo
    final stockBajo = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM productos WHERE stockActual <= stockMinimo')
    ) ?? 0;

    // Valor total del inventario
    final valorTotal = await db.rawQuery(
      'SELECT SUM(stockActual * precioUnitario) as total FROM productos'
    );
    final valorInventario = valorTotal.first['total'] ?? 0.0;

    // Total de movimientos en el último mes
    final fechaLimite = DateTime.now().subtract(const Duration(days: 30)).toIso8601String();
    final movimientosRecientes = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM movimientos WHERE fechaMovimiento > ?',
        [fechaLimite]
      )
    ) ?? 0;

    return {
      'totalProductos': totalProductos,
      'productosStockBajo': stockBajo,
      'valorInventario': valorInventario,
      'movimientosRecientes': movimientosRecientes,
    };
  }

  Future<List<String>> getCategorias() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT categoria FROM productos WHERE categoria IS NOT NULL ORDER BY categoria ASC'
    );
    return result.map((map) => map['categoria'] as String).toList();
  }

  // Cerrar la base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

