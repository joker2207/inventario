# Gestión de Inventario

Una aplicación móvil completa para gestionar el inventario de productos de un pequeño negocio, desarrollada con Flutter y SQLite.

## 🎯 Características

- **Gestión de Productos**: Crear, editar, eliminar y visualizar productos
- **Control de Stock**: Registro de entradas y salidas de productos
- **Búsqueda Rápida**: Buscar productos por nombre, descripción o código de barras
- **Filtros**: Filtrar por categoría y stock bajo
- **Historial de Movimientos**: Ver todos los movimientos de entrada y salida
- **Estadísticas**: Dashboard con información clave del inventario
- **Alertas de Stock**: Notificaciones de productos con stock bajo
- **Funcionamiento Offline**: Todos los datos se almacenan localmente en SQLite

## 📱 Pantallas

1. **Pantalla Principal**: Lista de todos los productos con búsqueda y filtros
2. **Detalle de Producto**: Información completa y historial de movimientos
3. **Formulario de Producto**: Agregar o editar productos
4. **Registro de Movimientos**: Registrar entradas y salidas de stock
5. **Historial de Movimientos**: Ver todos los movimientos del inventario
6. **Estadísticas**: Dashboard con métricas clave

## 🗄️ Base de Datos

La aplicación utiliza SQLite para almacenamiento local con dos tablas principales:

- **Productos**: Información de cada producto (nombre, descripción, categoría, precio, stock)
- **Movimientos**: Registro de entradas y salidas de productos

## 🚀 Instalación

1. Asegúrate de tener Flutter instalado en tu sistema
2. Clona este repositorio
3. Instala las dependencias:

```bash
flutter pub get
```

4. Ejecuta la aplicación:

```bash
flutter run
```

## 📦 Dependencias

- `sqflite`: Base de datos SQLite para Flutter
- `path_provider`: Acceso a directorios del sistema
- `path`: Manipulación de rutas de archivos
- `intl`: Formateo de fechas y números

## 💡 Uso

### Agregar un Producto

1. Presiona el botón "Nuevo Producto" en la pantalla principal
2. Completa la información del producto (nombre, categoría, precio, stock)
3. Guarda el producto

### Registrar un Movimiento

1. Toca un producto en la lista
2. Presiona "Nuevo Movimiento"
3. Selecciona el tipo (Entrada o Salida)
4. Ingresa la cantidad y detalles opcionales
5. Registra el movimiento

### Buscar Productos

- Usa la barra de búsqueda en la pantalla principal
- Aplica filtros por categoría o stock bajo
- Los resultados se actualizan en tiempo real

## 🏗️ Estructura del Proyecto

```
lib/
├── main.dart                    # Punto de entrada de la aplicación
├── models/                      # Modelos de datos
│   ├── producto.dart
│   └── movimiento.dart
├── database/                    # Gestión de base de datos
│   └── database_helper.dart
└── screens/                     # Pantallas de la aplicación
    ├── home_screen.dart
    ├── producto_form_screen.dart
    ├── producto_detalle_screen.dart
    ├── movimiento_form_screen.dart
    ├── movimientos_screen.dart
    └── estadisticas_screen.dart
```

## 🔒 Características de Seguridad

- Validación de datos en formularios
- Verificación de stock antes de salidas
- Confirmación antes de eliminar productos
- Actualización automática del stock con cada movimiento

## 📊 Funcionalidades Avanzadas

- **Auto-completado**: Sugerencias de categorías existentes
- **Estadísticas en tiempo real**: Valor del inventario, productos con stock bajo, etc.
- **Refresh to reload**: Desliza hacia abajo para actualizar las listas
- **Interfaz intuitiva**: Diseño moderno con Material Design 3

## 🛠️ Tecnologías

- **Flutter**: Framework de desarrollo multiplataforma
- **Dart**: Lenguaje de programación
- **SQLite**: Base de datos local
- **Material Design 3**: Sistema de diseño de Google

## 📝 Licencia

Este proyecto es de código abierto y está disponible para uso libre.

## 👥 Contribuciones

Las contribuciones son bienvenidas. Si deseas mejorar la aplicación:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📞 Soporte

Si tienes preguntas o encuentras algún problema, por favor abre un issue en el repositorio.

---

Desarrollado con ❤️ usando Flutter
