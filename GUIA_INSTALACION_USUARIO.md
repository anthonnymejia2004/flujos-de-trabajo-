# 📦 GUÍA DE INSTALACIÓN - PHARMA-SYNC

## 🎯 Para Usuarios Finales

### Requisitos del Sistema
- Windows 10 o superior (64-bit)
- 4 GB de RAM mínimo
- 500 MB de espacio libre en disco
- **NO necesitas instalar PHP, Composer, o Node.js**

### Instalación

1. **Descargar el instalador**
   - Archivo: `Pharma-Sync-Portable.exe`
   - Tamaño: ~150-200 MB

2. **Ejecutar instalador**
   - Doble clic en `Pharma-Sync-Portable.exe`
   - Elegir carpeta de instalación (recomendado: `C:\Program Files\Pharma-Sync`)
   - Esperar a que termine la instalación

3. **Primer arranque**
   - La aplicación se configurará automáticamente
   - Generará la clave de seguridad necesaria
   - Creará la base de datos inicial

4. **Crear usuario administrador**
   - En el primer arranque, crea tu usuario administrador
   - Guarda bien las credenciales

### Solución de Problemas

#### Si la aplicación no abre:
1. Revisa el log de errores en:
   ```
   C:\Users\[TU_USUARIO]\AppData\Roaming\Pharma-Sync\debug_log.txt
   ```

2. Verifica que tienes permisos de administrador

3. Desactiva temporalmente el antivirus

#### Si aparece "Error 500":
- La aplicación se está configurando automáticamente
- Espera 30 segundos y recarga la página
- Si persiste, revisa el log de errores

#### Si la interfaz se ve mal:
- Usa Ctrl + 0 para resetear el zoom
- La aplicación está optimizada para zoom 70%

### Desinstalación
1. Cierra la aplicación completamente
2. Elimina la carpeta de instalación
3. Elimina la carpeta de datos: `%APPDATA%\Pharma-Sync`

---

## 🛠️ Para Desarrolladores

### Requisitos de Desarrollo
- Node.js 18+ 
- PHP 8.2+
- Composer
- Git

### Preparar Entorno de Desarrollo

1. **Clonar repositorio**
   ```bash
   git clone [URL_REPOSITORIO]
   cd pharma-sync
   ```

2. **Descargar PHP Runtime**
   ```bash
   descargar-php.bat
   ```
   - Sigue las instrucciones para descargar PHP 8.2
   - El script configurará automáticamente php.ini

3. **Instalar dependencias**
   ```bash
   composer install
   npm install
   ```

4. **Configurar entorno**
   ```bash
   cp .env.example .env
   php artisan key:generate
   php artisan migrate
   ```

5. **Desarrollo**
   ```bash
   # Terminal 1: Servidor Laravel
   php artisan serve
   
   # Terminal 2: Vite dev server
   npm run dev
   
   # Terminal 3: Electron dev
   npm run electron:dev
   ```

### Crear Build de Producción

1. **Build automatizado (recomendado)**
   ```bash
   build-final.bat
   ```

2. **Build manual**
   ```bash
   npm run build
   npm run electron:build
   ```

3. **Verificar build**
   - Instalador en: `build-output\Pharma-Sync-Portable.exe`
   - Probar en PC limpia sin PHP/Node.js

### Estructura del Proyecto

```
pharma-sync/
├── app/                    # Código Laravel
├── electron/               # Código Electron
│   ├── main.js            # Proceso principal
│   ├── preload.js         # Script de preload
│   └── assets/            # Iconos y recursos
├── php/                   # Runtime PHP (no en git)
├── public/                # Assets públicos
├── resources/             # Vistas y assets fuente
├── build-output/          # Instaladores generados
├── package.json           # Configuración Node.js/Electron
├── composer.json          # Configuración PHP/Laravel
└── vite.config.js         # Configuración Vite
```

### Scripts Disponibles

| Script | Descripción |
|--------|-------------|
| `descargar-php.bat` | Descarga y configura PHP runtime |
| `build-final.bat` | Build completo automatizado |
| `verificar-build.bat` | Verifica prerequisitos |
| `npm run dev` | Servidor de desarrollo Vite |
| `npm run build` | Build de producción Vite |
| `npm run electron:dev` | Electron en modo desarrollo |
| `npm run electron:build` | Build de Electron |

### Debugging

1. **Logs de Electron**
   - Ubicación: `%APPDATA%\Pharma-Sync\debug_log.txt`
   - Contiene todos los eventos de inicialización

2. **Logs de Laravel**
   - Ubicación: `storage/logs/laravel.log`
   - Errores del backend

3. **DevTools**
   - En desarrollo: F12 abre DevTools
   - En producción: Ctrl+Shift+I

### Distribución

1. **Crear instalador**
   ```bash
   build-final.bat
   ```

2. **Probar en PC limpia**
   - Instalar en máquina sin PHP/Node.js
   - Verificar funcionamiento completo
   - Revisar logs de errores

3. **Distribuir**
   - Subir `Pharma-Sync-Portable.exe` a servidor
   - Proporcionar `GUIA_INSTALACION_USUARIO.md`
   - Documentar versión y cambios

---

## 📞 Soporte

### Para Usuarios
- Revisa el log: `%APPDATA%\Pharma-Sync\debug_log.txt`
- Contacta al administrador del sistema

### Para Desarrolladores
- Revisa documentación en `/docs`
- Consulta logs de desarrollo
- Verifica configuración de entorno

---

**Versión:** 1.0.0  
**Fecha:** Febrero 2026  
**Compatibilidad:** Windows 10/11 x64