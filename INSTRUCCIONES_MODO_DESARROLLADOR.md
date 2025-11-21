# Cómo Habilitar el Modo de Desarrollador en Windows

## ¿Por qué es necesario?

Flutter necesita crear enlaces simbólicos (symlinks) cuando usa plugins nativos como SQLite. El Modo de Desarrollador permite esto en Windows.

## Pasos Detallados

### Windows 11:
1. Presiona `Win + I` para abrir Configuración
2. Ve a **"Privacidad y seguridad"**
3. Haz clic en **"Para desarrolladores"**
4. Activa el interruptor **"Modo de desarrollador"**
5. Acepta el mensaje de advertencia
6. **REINICIA tu computadora**

### Windows 10:
1. Presiona `Win + I` para abrir Configuración
2. Ve a **"Actualización y seguridad"**
3. Haz clic en **"Para desarrolladores"** en el panel izquierdo
4. Selecciona **"Modo de desarrollador"**
5. Acepta el mensaje de advertencia
6. **REINICIA tu computadora**

## Verificación

Después de reiniciar, abre PowerShell o CMD y ejecuta:

```bash
cd C:\Users\pc\Documents\gestion_inventario
flutter clean
flutter pub get
flutter run -d windows
```

## ¿Es seguro?

Sí, el Modo de Desarrollador es seguro. Solo habilita características adicionales para desarrolladores:
- Soporte para enlaces simbólicos
- Instalación de aplicaciones no certificadas
- Acceso al portal de dispositivos de Windows

## Alternativa (Sin Modo de Desarrollador)

Si no puedes habilitar el Modo de Desarrollador por restricciones corporativas o de seguridad, puedes:

1. **Ejecutar en Android/iOS** en lugar de Windows
2. **Usar una base de datos alternativa** (como Hive) que no requiera plugins nativos
3. **Ejecutar Flutter en WSL2** (Windows Subsystem for Linux)

## Contacto

Si tienes problemas, avísame y puedo:
- Modificar la app para usar una base de datos alternativa
- Ayudarte a configurar la app para Android/iOS

