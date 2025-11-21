# 🗄️ Documentación de Base de Datos SQLite

## Introducción

Esta aplicación utiliza **SQLite** como sistema de gestión de base de datos relacional para almacenar todos los datos de inventario de forma local en el dispositivo.

## Archivo de Base de Datos

- **Nombre**: `inventario.db`
- **Ubicación en Android**: `/data/data/com.example.gestion_inventario/databases/inventario.db`
- **Motor**: SQLite 3.x
- **Librería**: sqflite (Flutter plugin para SQLite)

---

## 📊 Estructura de la Base de Datos

### Diagrama de Relaciones

```
┌─────────────────────────┐
│      PRODUCTOS          │
├─────────────────────────┤
│ id (PK)                 │
│ nombre                  │
│ descripcion             │
│ categoria               │
│ precioUnitario          │
│ stockActual             │
│ stockMinimo             │
│ codigoBarras            │
│ fechaCreacion           │
│ fechaActualizacion      │
└───────────┬─────────────┘
            │
            │ 1:N
            │
┌───────────▼─────────────┐
│     MOVIMIENTOS         │
├─────────────────────────┤
│ id (PK)                 │
│ productoId (FK)         │
│ tipoMovimiento          │
│ cantidad                │
│ motivo                  │
│ usuario                 │
│ fechaMovimiento         │
│ notas                   │
└─────────────────────────┘
```

---

## 📋 Tabla: productos

### Definición SQL

```sql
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
);
```

### Campos

| Campo | Tipo | Descripción | Restricciones |
|-------|------|-------------|---------------|
| `id` | INTEGER | Identificador único | PRIMARY KEY, AUTOINCREMENT |
| `nombre` | TEXT | Nombre del producto | NOT NULL |
| `descripcion` | TEXT | Descripción detallada | NULL permitido |
| `categoria` | TEXT | Categoría del producto | NULL permitido |
| `precioUnitario` | REAL | Precio por unidad | NOT NULL |
| `stockActual` | INTEGER | Cantidad en inventario | NOT NULL |
| `stockMinimo` | INTEGER | Stock mínimo alerta | DEFAULT 0 |
| `codigoBarras` | TEXT | Código de barras | NULL permitido |
| `fechaCreacion` | TEXT | Fecha de creación (ISO 8601) | NOT NULL |
| `fechaActualizacion` | TEXT | Fecha última modificación | NOT NULL |

### Índices

```sql
CREATE INDEX idx_producto_nombre ON productos(nombre);
CREATE INDEX idx_producto_categoria ON productos(categoria);
```

### Ejemplo de Datos

| id | nombre | categoria | precioUnitario | stockActual | stockMinimo |
|----|--------|-----------|----------------|-------------|-------------|
| 1 | Bolsas de Arroz | Alimentos | 30000.0 | 5 | 10 |
| 2 | Aceite 1L | Alimentos | 15000.0 | 20 | 5 |
| 3 | Laptop HP | Electrónica | 2500000.0 | 3 | 1 |

---

## 📋 Tabla: movimientos

### Definición SQL

```sql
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
);
```

### Campos

| Campo | Tipo | Descripción | Restricciones |
|-------|------|-------------|---------------|
| `id` | INTEGER | Identificador único | PRIMARY KEY, AUTOINCREMENT |
| `productoId` | INTEGER | ID del producto | FK → productos(id), NOT NULL |
| `tipoMovimiento` | TEXT | 'entrada' o 'salida' | NOT NULL |
| `cantidad` | INTEGER | Cantidad del movimiento | NOT NULL |
| `motivo` | TEXT | Razón del movimiento | NULL permitido |
| `usuario` | TEXT | Usuario que realizó | NULL permitido |
| `fechaMovimiento` | TEXT | Fecha del movimiento | NOT NULL |
| `notas` | TEXT | Notas adicionales | NULL permitido |

### Índices

```sql
CREATE INDEX idx_movimiento_producto ON movimientos(productoId);
CREATE INDEX idx_movimiento_fecha ON movimientos(fechaMovimiento);
```

### Ejemplo de Datos

| id | productoId | tipoMovimiento | cantidad | motivo | fechaMovimiento |
|----|------------|----------------|----------|--------|-----------------|
| 1 | 1 | entrada | 300 | Compra proveedor | 2024-01-15T10:30:00 |
| 2 | 1 | salida | 295 | Venta cliente | 2024-01-20T14:15:00 |
| 3 | 2 | entrada | 50 | Reposición | 2024-01-18T09:00:00 |

---

## 🔧 Operaciones SQL Implementadas

### 1. CREATE (Insertar)

#### Insertar Producto
```sql
INSERT INTO productos 
  (nombre, descripcion, categoria, precioUnitario, stockActual, 
   stockMinimo, codigoBarras, fechaCreacion, fechaActualizacion)
VALUES 
  ('Bolsas de Arroz', 'Arroz de 50kg', 'Alimentos', 30000.0, 300, 
   10, NULL, '2024-01-15T10:30:00', '2024-01-15T10:30:00');
```

#### Insertar Movimiento
```sql
INSERT INTO movimientos 
  (productoId, tipoMovimiento, cantidad, motivo, usuario, 
   fechaMovimiento, notas)
VALUES 
  (1, 'entrada', 300, 'Compra inicial', 'Juan', 
   '2024-01-15T10:30:00', NULL);
```

### 2. READ (Consultar)

#### Obtener todos los productos
```sql
SELECT * FROM productos ORDER BY nombre ASC;
```

#### Buscar productos
```sql
SELECT * FROM productos 
WHERE nombre LIKE '%arroz%' 
   OR descripcion LIKE '%arroz%' 
   OR codigoBarras LIKE '%arroz%'
ORDER BY nombre ASC;
```

#### Productos con stock bajo
```sql
SELECT * FROM productos 
WHERE stockActual <= stockMinimo 
ORDER BY nombre ASC;
```

#### Movimientos de un producto
```sql
SELECT * FROM movimientos 
WHERE productoId = 1 
ORDER BY fechaMovimiento DESC;
```

#### Movimientos con información del producto (JOIN)
```sql
SELECT 
  m.*,
  p.nombre as productoNombre,
  p.categoria as productoCategoria
FROM movimientos m
INNER JOIN productos p ON m.productoId = p.id
ORDER BY m.fechaMovimiento DESC;
```

### 3. UPDATE (Actualizar)

#### Actualizar producto
```sql
UPDATE productos 
SET nombre = 'Arroz Premium',
    precioUnitario = 35000.0,
    fechaActualizacion = '2024-01-20T15:00:00'
WHERE id = 1;
```

#### Actualizar stock (después de un movimiento)
```sql
-- Para entrada
UPDATE productos 
SET stockActual = stockActual + 100
WHERE id = 1;

-- Para salida
UPDATE productos 
SET stockActual = stockActual - 50
WHERE id = 1;
```

### 4. DELETE (Eliminar)

#### Eliminar producto
```sql
DELETE FROM productos WHERE id = 1;
-- Nota: Esto también elimina los movimientos asociados (CASCADE)
```

#### Eliminar movimiento
```sql
DELETE FROM movimientos WHERE id = 1;
```

---

## 📈 Consultas de Estadísticas

### Total de productos
```sql
SELECT COUNT(*) FROM productos;
```

### Productos con stock bajo
```sql
SELECT COUNT(*) FROM productos 
WHERE stockActual <= stockMinimo;
```

### Valor total del inventario
```sql
SELECT SUM(stockActual * precioUnitario) as total 
FROM productos;
```

### Movimientos recientes (último mes)
```sql
SELECT COUNT(*) FROM movimientos 
WHERE fechaMovimiento > '2024-01-01T00:00:00';
```

### Categorías existentes
```sql
SELECT DISTINCT categoria 
FROM productos 
WHERE categoria IS NOT NULL 
ORDER BY categoria ASC;
```

---

## 🔐 Integridad Referencial

### Clave Foránea (Foreign Key)

La tabla `movimientos` tiene una relación con `productos`:

```sql
FOREIGN KEY (productoId) REFERENCES productos (id) ON DELETE CASCADE
```

**Comportamiento:**
- Cada movimiento **debe** estar asociado a un producto existente
- Si se elimina un producto, todos sus movimientos se eliminan automáticamente (`CASCADE`)

---

## 💾 Gestión de la Base de Datos

### Clase DatabaseHelper

La clase `DatabaseHelper` en `lib/database/database_helper.dart` implementa el patrón **Singleton** para gestionar la conexión a la base de datos:

```dart
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventario.db');
    return _database!;
  }
}
```

### Métodos Principales

| Método | Descripción | SQL |
|--------|-------------|-----|
| `createProducto()` | Inserta producto | INSERT |
| `getProducto()` | Obtiene por ID | SELECT WHERE |
| `getAllProductos()` | Lista todos | SELECT |
| `searchProductos()` | Búsqueda | SELECT LIKE |
| `updateProducto()` | Actualiza | UPDATE |
| `deleteProducto()` | Elimina | DELETE |
| `createMovimiento()` | Registra movimiento | INSERT + UPDATE |
| `getMovimientos()` | Lista movimientos | SELECT |
| `getEstadisticas()` | Calcula stats | SUM, COUNT |

---

## 🔍 Cómo Acceder a la Base de Datos (Para Verificación)

### Opción 1: Android Studio Database Inspector

1. Abre **Android Studio**
2. Ve a **View** → **Tool Windows** → **App Inspection**
3. Selecciona tu app en el dispositivo
4. Ve a la pestaña **Database Inspector**
5. Explora las tablas `productos` y `movimientos`

### Opción 2: ADB (Android Debug Bridge)

```bash
# Conectar al dispositivo
adb shell

# Acceder a la base de datos
cd /data/data/com.example.gestion_inventario/databases/
sqlite3 inventario.db

# Comandos SQLite
.tables                    # Ver tablas
.schema productos          # Ver estructura
SELECT * FROM productos;   # Ver datos
```

### Opción 3: Extraer la base de datos

```bash
adb pull /data/data/com.example.gestion_inventario/databases/inventario.db
```

Luego abrirla con cualquier visor SQLite:
- DB Browser for SQLite
- SQLiteStudio
- DBeaver

---

## 📊 Ejemplo de Transacción Completa

Cuando registras un movimiento de **salida de 295 bolsas**:

### Paso 1: Insertar movimiento
```sql
INSERT INTO movimientos 
  (productoId, tipoMovimiento, cantidad, motivo, fechaMovimiento)
VALUES 
  (1, 'salida', 295, 'Venta', '2024-01-20T14:15:00');
```

### Paso 2: Actualizar stock
```sql
UPDATE productos 
SET stockActual = stockActual - 295,
    fechaActualizacion = '2024-01-20T14:15:00'
WHERE id = 1;
```

### Resultado en la base de datos:

**Tabla productos:**
| id | nombre | stockActual | precioUnitario |
|----|--------|-------------|----------------|
| 1 | Bolsas de Arroz | 5 | 30000.0 |

**Tabla movimientos:**
| id | productoId | tipoMovimiento | cantidad | fechaMovimiento |
|----|------------|----------------|----------|-----------------|
| 1 | 1 | entrada | 300 | 2024-01-15T10:30:00 |
| 2 | 1 | salida | 295 | 2024-01-20T14:15:00 |

---

## ✅ Ventajas de Usar SQLite

1. **Relacional**: Soporta relaciones entre tablas
2. **SQL Completo**: Soporte para JOIN, índices, transacciones
3. **Sin servidor**: No requiere conexión a internet
4. **Rápido**: Ideal para aplicaciones móviles
5. **Confiable**: Usado por millones de aplicaciones
6. **ACID**: Garantiza integridad de datos

---

## 📝 Conclusión

La aplicación implementa una **base de datos SQLite completa y profesional** que:

✅ Almacena datos de forma persistente  
✅ Usa relaciones entre tablas (FK)  
✅ Tiene índices para optimizar consultas  
✅ Implementa operaciones CRUD completas  
✅ Garantiza integridad referencial  
✅ Funciona offline sin internet  

**Tu aplicación SÍ cumple con el requisito de usar base de datos.**

