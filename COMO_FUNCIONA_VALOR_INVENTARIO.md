# 💰 Cómo Funciona el Valor del Inventario

## Concepto Básico

El **Valor del Inventario** representa el valor monetario total de todos los productos que tienes en stock.

## Fórmula

### Para un producto individual:
```
Valor del Producto = Stock Actual × Precio Unitario
```

### Para el inventario completo:
```
Valor Total del Inventario = Suma de (Stock Actual × Precio Unitario) de TODOS los productos
```

## Ejemplo Paso a Paso

### Paso 1: Agregar Productos

Supongamos que agregas estos productos:

| ID | Producto | Stock Inicial | Precio Unitario | Valor |
|----|----------|---------------|-----------------|-------|
| 1  | Laptop HP | 10 | $800.00 | $8,000.00 |
| 2  | Mouse Logitech | 50 | $25.00 | $1,250.00 |
| 3  | Teclado Mecánico | 30 | $75.00 | $2,250.00 |

**Valor Total del Inventario = $11,500.00**

### Paso 2: Registrar una ENTRADA

Recibes 20 Laptops más:
- **Antes**: 10 laptops × $800 = $8,000
- **Movimiento**: +20 laptops (ENTRADA)
- **Después**: 30 laptops × $800 = $24,000

**Nuevo Valor Total = $24,000 + $1,250 + $2,250 = $27,500.00**

### Paso 3: Registrar una SALIDA (Venta)

Vendes 5 Teclados:
- **Antes**: 30 teclados × $75 = $2,250
- **Movimiento**: -5 teclados (SALIDA)
- **Después**: 25 teclados × $75 = $1,875

**Nuevo Valor Total = $24,000 + $1,250 + $1,875 = $27,125.00**

## 📱 Dónde Ver el Valor del Inventario

### 1. En la Pantalla de Estadísticas
- Toca el ícono de **gráfico de barras** 📊 en la pantalla principal
- Verás una tarjeta con "Valor Inventario"
- Muestra el valor total actualizado en tiempo real

### 2. En el Detalle de Cada Producto
- Toca cualquier producto de la lista
- Verás "Valor en inventario" que muestra:
  ```
  Stock Actual × Precio Unitario = Valor del Producto
  ```

## Cálculo Automático

El sistema calcula automáticamente el valor cuando:

✅ **Agregas un producto nuevo**
```
Laptop: 10 unidades × $800 = $8,000
```

✅ **Registras una entrada**
```
Antes: 10 × $800 = $8,000
Entrada: +5 unidades
Después: 15 × $800 = $12,000
Incremento: +$4,000
```

✅ **Registras una salida**
```
Antes: 15 × $800 = $12,000
Salida: -3 unidades
Después: 12 × $800 = $9,600
Decremento: -$2,400
```

✅ **Editas el precio de un producto**
```
Antes: 12 laptops × $800 = $9,600
Cambio de precio: $800 → $850
Después: 12 laptops × $850 = $10,200
Incremento: +$600
```

## Ejemplo Completo de Flujo

### Estado Inicial (Sin Productos)
**Valor Total: $0.00**

### Agregar Producto #1: Laptop
- Nombre: Laptop HP
- Stock: 5
- Precio: $800
- **Valor: $4,000**

**Valor Total del Inventario: $4,000.00**

### Agregar Producto #2: Mouse
- Nombre: Mouse
- Stock: 20
- Precio: $15
- **Valor: $300**

**Valor Total del Inventario: $4,300.00**

### Entrada de Laptops (+3)
- Stock antes: 5
- Entrada: +3
- Stock después: 8
- **Valor Laptop: 8 × $800 = $6,400**

**Valor Total del Inventario: $6,700.00**

### Salida de Mouses (-5)
- Stock antes: 20
- Salida: -5
- Stock después: 15
- **Valor Mouse: 15 × $15 = $225**

**Valor Total del Inventario: $6,625.00**

## 🔍 Verificar el Cálculo

Puedes verificar manualmente:

1. Ve a la **pantalla principal**
2. Anota el **stock** y **precio** de cada producto
3. Multiplica: Stock × Precio para cada producto
4. Suma todos los valores
5. Compara con el valor mostrado en **Estadísticas**

## Casos Especiales

### ¿Qué pasa si el stock es 0?
```
Stock: 0 × $500 = $0
No aporta al valor del inventario
```

### ¿Qué pasa si elimino un producto?
```
El valor de ese producto se resta del total automáticamente
```

### ¿Se considera el costo de compra o precio de venta?
```
La app usa el "Precio Unitario" que tú defines.
Puedes usarlo como:
- Costo de adquisición
- Precio de venta
- Valor promedio
```

## 💡 Consejos

1. **Usa el Precio de Costo**: Para calcular tu inversión real en inventario
2. **Usa el Precio de Venta**: Para saber el valor potencial de tu inventario
3. **Mantén actualizado**: Actualiza los precios regularmente
4. **Revisa en Estadísticas**: Monitorea cómo cambia el valor con el tiempo

## SQL Técnico (Para desarrolladores)

La consulta que calcula el valor total es:

```sql
SELECT SUM(stockActual * precioUnitario) as total 
FROM productos
```

Esta consulta:
1. Multiplica `stockActual × precioUnitario` para cada producto
2. Suma todos los resultados
3. Retorna el total

---

**Nota**: Todos los cálculos se actualizan en tiempo real y se guardan en la base de datos SQLite local.

