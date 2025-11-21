# 📝 Respuesta a la Actividad: Base de Datos

## Pregunta: ¿La aplicación usa base de datos?

## ✅ RESPUESTA: SÍ, usa SQLite

---

## 🗄️ Base de Datos Implementada

### Sistema de Gestión de Base de Datos
- **Motor**: SQLite 3.x
- **Archivo**: `inventario.db`
- **Librería**: `sqflite` (paquete oficial de Flutter para SQLite)
- **Ubicación**: `/data/data/com.example.gestion_inventario/databases/`

---

## 📊 Estructura de la Base de Datos

### TABLAS CREADAS

#### 1. Tabla: `productos`
Almacena información de cada producto en el inventario.

```
┌─────────────────────────────────────────────────┐
│              TABLA: productos                   │
├──────────────────┬──────────┬──────────────────┤
│ Campo            │ Tipo     │ Descripción      │
├──────────────────┼──────────┼──────────────────┤
│ id               │ INTEGER  │ Clave primaria   │
│ nombre           │ TEXT     │ Nombre producto  │
│ descripcion      │ TEXT     │ Descripción      │
│ categoria        │ TEXT     │ Categoría        │
│ precioUnitario   │ REAL     │ Precio           │
│ stockActual      │ INTEGER  │ Stock disponible │
│ stockMinimo      │ INTEGER  │ Stock mínimo     │
│ codigoBarras     │ TEXT     │ Código barras    │
│ fechaCreacion    │ TEXT     │ Fecha creación   │
│ fechaActualizacion│ TEXT    │ Última actualiz. │
└──────────────────┴──────────┴──────────────────┘
```

#### 2. Tabla: `movimientos`
Registra todas las entradas y salidas de productos.

```
┌─────────────────────────────────────────────────┐
│             TABLA: movimientos                  │
├──────────────────┬──────────┬──────────────────┤
│ Campo            │ Tipo     │ Descripción      │
├──────────────────┼──────────┼──────────────────┤
│ id               │ INTEGER  │ Clave primaria   │
│ productoId       │ INTEGER  │ Clave foránea    │
│ tipoMovimiento   │ TEXT     │ entrada/salida   │
│ cantidad         │ INTEGER  │ Cantidad movida  │
│ motivo           │ TEXT     │ Razón            │
│ usuario          │ TEXT     │ Usuario          │
│ fechaMovimiento  │ TEXT     │ Fecha/hora       │
│ notas            │ TEXT     │ Notas extra      │
└──────────────────┴──────────┴──────────────────┘
```

---

## 🔗 Relación Entre Tablas

```
    productos (1)  ←─────  movimientos (N)
    
    Un producto puede tener muchos movimientos
    Cada movimiento pertenece a un producto
    
    FOREIGN KEY: movimientos.productoId → productos.id
```

---

## 💻 Código de la Base de Datos

### Ubicación del Código
📁 `lib/database/database_helper.dart`

### Creación de Tablas (SQL)

```dart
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
```

---

## 🔍 Operaciones de Base de Datos Implementadas

### 1. CREATE (Insertar)
```dart
// Insertar producto
Future<int> createProducto(Producto producto) async {
  final db = await database;
  return await db.insert('productos', producto.toMap());
}

// Insertar movimiento
Future<int> createMovimiento(Movimiento movimiento) async {
  final db = await database;
  return await db.insert('movimientos', movimiento.toMap());
}
```

### 2. READ (Consultar)
```dart
// Obtener todos los productos
Future<List<Producto>> getAllProductos() async {
  final db = await database;
  final maps = await db.query('productos', orderBy: 'nombre ASC');
  return maps.map((map) => Producto.fromMap(map)).toList();
}

// Buscar productos
Future<List<Producto>> searchProductos(String query) async {
  final db = await database;
  final maps = await db.query(
    'productos',
    where: 'nombre LIKE ? OR descripcion LIKE ?',
    whereArgs: ['%$query%', '%$query%'],
  );
  return maps.map((map) => Producto.fromMap(map)).toList();
}
```

### 3. UPDATE (Actualizar)
```dart
Future<int> updateProducto(Producto producto) async {
  final db = await database;
  return await db.update(
    'productos',
    producto.toMap(),
    where: 'id = ?',
    whereArgs: [producto.id],
  );
}
```

### 4. DELETE (Eliminar)
```dart
Future<int> deleteProducto(int id) async {
  final db = await database;
  return await db.delete(
    'productos',
    where: 'id = ?',
    whereArgs: [id],
  );
}
```

### 5. Consultas Complejas (JOIN, SUM, COUNT)
```dart
// Consulta con JOIN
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

// Estadísticas con agregaciones
Future<Map<String, dynamic>> getEstadisticas() async {
  final db = await database;
  
  // Valor total del inventario
  final valorTotal = await db.rawQuery(
    'SELECT SUM(stockActual * precioUnitario) as total FROM productos'
  );
  
  return {
    'valorInventario': valorTotal.first['total'] ?? 0.0,
  };
}
```

---

## 📊 Ejemplo de Datos en la Base de Datos

### Tabla: productos (después de tu prueba)

| id | nombre | categoria | precioUnitario | stockActual | stockMinimo |
|----|--------|-----------|----------------|-------------|-------------|
| 1 | Bolsas de Arroz | Alimentos | 30000.0 | 5 | 10 |

### Tabla: movimientos (después de tu prueba)

| id | productoId | tipoMovimiento | cantidad | motivo | fechaMovimiento |
|----|------------|----------------|----------|--------|-----------------|
| 1 | 1 | entrada | 300 | Compra inicial | 2024-01-20 10:30:00 |
| 2 | 1 | salida | 295 | Venta | 2024-01-20 14:15:00 |

---

## ✅ Características de la Base de Datos

### Cumple con todos los requisitos:

✅ **Persistencia**: Los datos se guardan permanentemente  
✅ **Relacional**: Usa tablas relacionadas con claves foráneas  
✅ **SQL**: Lenguaje SQL estándar para consultas  
✅ **CRUD Completo**: Create, Read, Update, Delete  
✅ **Índices**: Para optimizar búsquedas  
✅ **Transacciones**: Garantiza integridad de datos  
✅ **Offline**: Funciona sin conexión a internet  

---

## 🔍 Cómo Verificar que la Base de Datos Existe

### Método 1: Android Studio Database Inspector

1. Abre **Android Studio**
2. Conecta tu dispositivo
3. Ve a **View** → **Tool Windows** → **App Inspection**
4. Selecciona **Database Inspector**
5. Verás las tablas `productos` y `movimientos`

### Método 2: Usar los datos en la app

1. Abre la app
2. Agrega un producto
3. Cierra la app completamente
4. Vuelve a abrir la app
5. **El producto sigue ahí** ← Esto demuestra que está en una base de datos

### Método 3: ADB (Avanzado)

```bash
# Conectar al dispositivo
adb shell

# Navegar a la base de datos
cd /data/data/com.example.gestion_inventario/databases/

# Listar archivos
ls -la

# Verás: inventario.db
```

---

## 📦 Dependencias Usadas

En el archivo `pubspec.yaml`:

```yaml
dependencies:
  sqflite: ^2.3.0          # Motor SQLite
  path_provider: ^2.1.1     # Para rutas de archivos
  path: ^1.8.3              # Manejo de paths
```

---

## 🎯 Conclusión

**La aplicación SÍ usa una base de datos SQLite completa y profesional.**

### Evidencia:

1. ✅ Archivo de base de datos: `inventario.db`
2. ✅ 2 tablas relacionadas: `productos` y `movimientos`
3. ✅ Operaciones CRUD implementadas
4. ✅ Consultas SQL avanzadas (JOIN, SUM, COUNT)
5. ✅ Integridad referencial (Foreign Keys)
6. ✅ Los datos persisten entre sesiones
7. ✅ Código en: `lib/database/database_helper.dart`

### Archivos Relacionados:

- 📁 `lib/database/database_helper.dart` - Gestión de la BD
- 📁 `lib/models/producto.dart` - Modelo de datos
- 📁 `lib/models/movimiento.dart` - Modelo de datos
- 📄 `DOCUMENTACION_BASE_DATOS.md` - Documentación completa

---

**Cumple 100% con el requisito de usar base de datos para gestionar el inventario.**

