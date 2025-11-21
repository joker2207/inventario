# 🎨 Cómo Cambiar el Logo/Ícono de la Aplicación

## Introducción

Por defecto, Flutter muestra su logo azul como ícono de la aplicación. Aquí te explico cómo cambiarlo por un logo personalizado.

---

## 📱 Opción 1: Usar flutter_launcher_icons (Recomendado)

Esta es la forma más fácil y rápida.

### Paso 1: Agregar la dependencia

Abre `pubspec.yaml` y agrega al final:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  flutter_launcher_icons: ^0.13.1  # ← Agregar esta línea

flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/icon/app_icon.png"  # Ruta de tu logo
```

### Paso 2: Crear la carpeta y agregar tu logo

1. Crea una carpeta llamada `assets` en la raíz del proyecto (al lado de `lib/`)
2. Dentro de `assets`, crea otra carpeta llamada `icon`
3. Coloca tu logo en PNG dentro: `assets/icon/app_icon.png`

**Requisitos del logo:**
- Formato: PNG
- Tamaño mínimo: 512x512 píxeles
- Recomendado: 1024x1024 píxeles
- Fondo: Preferiblemente transparente

### Paso 3: Generar los íconos

Ejecuta este comando en la terminal:

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

### Paso 4: Listo

Desinstala la app de tu teléfono y vuélvela a instalar:

```bash
flutter run
```

---

## 📱 Opción 2: Manual (Sin paquetes adicionales)

Si prefieres hacerlo manualmente:

### Para Android

1. **Genera diferentes tamaños del ícono:**
   - mipmap-mdpi: 48x48 px
   - mipmap-hdpi: 72x72 px
   - mipmap-xhdpi: 96x96 px
   - mipmap-xxhdpi: 144x144 px
   - mipmap-xxxhdpi: 192x192 px

2. **Ubica las carpetas:**
   ```
   android/app/src/main/res/
   ├── mipmap-mdpi/
   ├── mipmap-hdpi/
   ├── mipmap-xhdpi/
   ├── mipmap-xxhdpi/
   └── mipmap-xxxhdpi/
   ```

3. **Reemplaza los archivos:**
   - En cada carpeta, reemplaza `ic_launcher.png` con tu logo del tamaño correspondiente

---

## 🌐 Herramientas Online para Generar Íconos

Si necesitas redimensionar tu logo a todos los tamaños:

1. **Android Asset Studio**
   - https://romannurik.github.io/AndroidAssetStudio/
   - Sube tu logo y genera todos los tamaños automáticamente

2. **App Icon Generator**
   - https://appicon.co/
   - Genera íconos para Android e iOS

3. **Icon Kitchen**
   - https://icon.kitchen/
   - Herramienta especializada en íconos de Android

---

## 🎨 Consejos para el Logo

### Diseño

✅ **Buenas prácticas:**
- Usa un diseño simple y reconocible
- Colores sólidos y contrastantes
- Evita texto pequeño (difícil de leer en tamaños pequeños)
- Mantén un borde interno (no uses toda la imagen)
- Usa formas geométricas simples

❌ **Evita:**
- Demasiados detalles
- Gradientes complejos
- Texto largo
- Imágenes fotográficas complejas

### Ejemplo de Logo Minimalista para Inventario

Puedes usar:
- 📦 Un ícono de caja simplificado
- 📊 Un gráfico de barras estilizado
- 📋 Una lista con checkmarks
- 🏪 Una silueta de tienda

---

## 💡 Recomendación para Tu App

Para una app de inventario con diseño minimalista, te recomiendo:

**Colores:**
- Fondo: #2C3E50 (gris oscuro - mismo que tu tema)
- Ícono: Blanco o #3498DB (azul claro)

**Diseño:**
- Un ícono simple de una caja o paquete
- Estilo outline (contorno) en lugar de relleno
- Bordes redondeados

---

## 🖼️ Dónde Conseguir Íconos Gratuitos

1. **Flaticon** - https://www.flaticon.com/
   - Busca "inventory", "box", "package"
   - Descarga en PNG 512x512

2. **Icons8** - https://icons8.com/
   - Gran variedad de estilos
   - Descarga gratis en baja resolución

3. **Material Icons** - https://fonts.google.com/icons
   - Íconos de Material Design
   - Perfectos para el estilo de tu app

---

## ✅ Verificar que Funcionó

Después de cambiar el ícono:

1. Desinstala la app de tu teléfono
2. Ejecuta `flutter clean`
3. Ejecuta `flutter run`
4. Verifica en el drawer de aplicaciones de tu teléfono

**Nota:** Si solo recompilas sin desinstalar, puede que siga mostrando el ícono anterior en caché.

---

## 🔧 Solución de Problemas

### El ícono sigue siendo el de Flutter

**Solución:**
1. Desinstala completamente la app del teléfono
2. Ejecuta: `flutter clean`
3. Ejecuta: `flutter pub get`
4. Vuelve a instalar: `flutter run`

### El ícono se ve pixelado

**Solución:**
- Usa un logo de al menos 1024x1024 píxeles
- Asegúrate de que sea PNG de alta calidad
- Vuelve a generar los íconos

### El ícono tiene fondo blanco no deseado

**Solución:**
- Usa un PNG con fondo transparente
- Edita la imagen en una herramienta como:
  - GIMP (gratis)
  - Photoshop
  - Remove.bg (online, gratis)

---

## 📝 Ejemplo Completo

### 1. Agregar a pubspec.yaml

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/icon/app_icon.png"
  adaptive_icon_background: "#2C3E50"
  adaptive_icon_foreground: "assets/icon/app_icon.png"
```

### 2. Estructura de carpetas

```
gestion_inventario/
├── android/
├── lib/
├── assets/
│   └── icon/
│       └── app_icon.png  ← Tu logo aquí (1024x1024 px)
├── pubspec.yaml
└── README.md
```

### 3. Comandos

```bash
flutter pub get
flutter pub run flutter_launcher_icons
flutter clean
flutter run
```

---

## 🎨 Logo Sugerido para Tu App

Para mantener consistencia con el diseño minimalista que implementamos:

**Características:**
- Color principal: #2C3E50 (gris oscuro)
- Estilo: Outline/lineal
- Forma: Caja o paquete simplificado
- Fondo: Transparente o blanco

**Busca en Flaticon:**
- "inventory icon minimal"
- "box outline icon"
- "warehouse simple icon"

---

¡Con esto tendrás tu logo personalizado en la app! 🎉

