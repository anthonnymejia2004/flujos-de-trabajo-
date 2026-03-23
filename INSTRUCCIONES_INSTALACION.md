# 📦 Instrucciones de Instalación - Pharma-Sync

## 🎯 Instalador Listo

Tu aplicación Electron ha sido construida exitosamente con todos los cambios CSS corregidos.

## 📍 Ubicación del Instalador

```
📁 pharma-sync/
  └── 📁 dist-electron/
      └── 📄 Pharma-Sync Setup 1.0.0.exe  (559.86 MB)
```

## 🚀 Pasos para Instalar

### Opción 1: Instalación Completa (Recomendado)

1. **Abre la carpeta del instalador**:
   ```
   Navega a: C:\Users\USUARIO\pharma-sync\dist-electron\
   ```

2. **Ejecuta el instalador**:
   - Doble clic en: `Pharma-Sync Setup 1.0.0.exe`
   - Si Windows Defender pregunta, haz clic en "Más información" → "Ejecutar de todas formas"

3. **Sigue el asistente**:
   - ✅ Acepta los términos
   - ✅ Elige la ubicación (por defecto: `C:\Program Files\Pharma-Sync\`)
   - ✅ Marca "Crear acceso directo en el escritorio"
   - ✅ Marca "Crear acceso directo en el menú inicio"
   - ✅ Haz clic en "Instalar"

4. **Inicia la aplicación**:
   - Desde el acceso directo del escritorio, o
   - Desde el menú inicio → Pharma-Sync

### Opción 2: Ejecución Directa (Sin Instalación)

Si prefieres ejecutar sin instalar:

1. **Navega a**:
   ```
   C:\Users\USUARIO\pharma-sync\dist-electron\win-unpacked\
   ```

2. **Ejecuta**:
   ```
   Pharma-Sync.exe
   ```

## ✨ Primer Inicio

Al iniciar la aplicación por primera vez:

1. **Espera unos segundos** mientras se inicia el servidor Laravel
2. **Verás en la consola** (si ejecutas desde terminal):
   ```
   🚀 Iniciando servidor Laravel...
   ✅ Servidor Laravel está listo
   📱 Cargando aplicación desde: http://127.0.0.1:8000
   ✅ Aplicación cargada correctamente
   ```
3. **La ventana se abrirá** mostrando el login de Pharma-Sync

## 🔐 Credenciales de Acceso

Usa las credenciales que ya tienes configuradas en tu base de datos.

Si necesitas crear un usuario nuevo, puedes hacerlo desde la aplicación web o ejecutando:
```bash
php artisan tinker
User::create(['name' => 'Admin', 'email' => 'admin@pharma.com', 'password' => bcrypt('password')]);
```

## ✅ Verificación de Estilos

Una vez dentro, verifica que:

- ✅ **Dashboard**: Tarjetas con fondo blanco y gradientes de colores
- ✅ **Menú lateral**: Fondo blanco con elementos bien alineados
- ✅ **Modo claro**: Todo con fondos claros
- ✅ **Modo oscuro**: Cambia a fondos oscuros (si lo activas desde configuración)

## 🎨 Cambiar Tema

Para cambiar entre modo claro y oscuro:

1. Ve a **Configuración** (ícono de engranaje en el menú)
2. Busca la opción **"Tema"**
3. Selecciona:
   - **Light** - Modo claro (fondos blancos)
   - **Dark** - Modo oscuro (fondos oscuros)

## 📊 Características Incluidas

Esta versión incluye:

- ✅ **Dashboard** con métricas en tiempo real
- ✅ **Inventario** completo con gestión de productos
- ✅ **Ventas** con historial y reportes
- ✅ **Reportes** detallados
- ✅ **Configuración** personalizable
- ✅ **Gestión de usuarios**
- ✅ **Notificaciones** de stock bajo y productos por vencer
- ✅ **Modo claro/oscuro** funcionando correctamente

## 🔧 Solución de Problemas

### La aplicación no inicia

**Problema**: Al hacer doble clic no pasa nada

**Solución**:
1. Verifica que el puerto 8000 no esté en uso
2. Cierra cualquier instancia de `php artisan serve`
3. Ejecuta como administrador

### Los estilos se ven oscuros en modo claro

**Problema**: Las tarjetas están oscuras cuando deberían ser blancas

**Solución**:
1. Cierra completamente la aplicación
2. Presiona `Ctrl + Shift + R` para limpiar caché
3. O elimina la caché manualmente: `%APPDATA%\Pharma-Sync\Cache\`

### Error "Puerto 8000 en uso"

**Problema**: El servidor no puede iniciar

**Solución**:
1. Abre PowerShell como administrador
2. Ejecuta: `Get-Process -Name php | Stop-Process -Force`
3. Reinicia la aplicación

## 📦 Distribución

Si quieres compartir la aplicación con otros:

1. **Comparte el instalador**:
   ```
   Pharma-Sync Setup 1.0.0.exe (559.86 MB)
   ```

2. **Requisitos para otros usuarios**:
   - Windows 10 o superior (64-bit)
   - 1 GB de espacio libre
   - 4 GB de RAM (recomendado)

3. **No necesitan instalar**:
   - ❌ PHP
   - ❌ Composer
   - ❌ Node.js
   - ❌ Base de datos
   - ✅ Todo está incluido en la aplicación

## 🎉 ¡Listo!

Tu aplicación Pharma-Sync está lista para usar con todos los estilos CSS corregidos.

---

**Versión**: 1.0.0
**Fecha**: 19 de febrero de 2026
**Tamaño**: 559.86 MB
**Estado**: ✅ LISTO PARA USAR
