# ✅ CHECKLIST COMPLETO - BUILD PHARMA-SYNC

## 📋 ANTES DE CADA BUILD

### 1. Verificar PHP
```bash
php/php.exe --version
```
- Debe mostrar PHP 8.x
- Si falla, reinstalar PHP en carpeta `php/`

### 2. Verificar php.ini
Abrir `php/php.ini` y verificar que estas extensiones estén DESCOMENTADAS (sin `;`):
```ini
extension=pdo_sqlite
extension=sqlite3
extension=mbstring
extension=openssl
extension=fileinfo
```

### 3. Verificar archivos Laravel
- ✅ `.env.example` existe en la raíz
- ✅ `vendor/` actualizado: `composer install --no-dev`
- ✅ `database/database.sqlite` existe
- ✅ `artisan` existe en la raíz

### 4. Verificar archivos Electron
- ✅ `electron/main.js` es la versión con generación de APP_KEY
- ✅ `electron/preload.js` existe
- ✅ `electron-builder.yml` configurado correctamente

### 5. Limpiar builds anteriores
```bash
npm run clean
# O manualmente:
rmdir /s /q dist-electron
rmdir /s /q build-output
```

### 6. Ejecutar build
```bash
npm run build:win
```

---

## 🔍 VERIFICACIÓN POST-BUILD

### 1. Verificar estructura del instalador
El instalador debe contener:
```
resources/
├── app.asar.unpacked/
│   ├── app/
│   ├── bootstrap/
│   ├── config/
│   ├── database/
│   │   └── database.sqlite
│   ├── public/
│   ├── resources/
│   ├── routes/
│   ├── storage/
│   ├── vendor/
│   ├── artisan
│   ├── composer.json
│   └── .env.example
└── php/
    ├── php.exe
    ├── php.ini
    └── ext/
```

### 2. Probar instalador en PC limpia
- Instalar en `C:\Program Files\Pharma-Sync\`
- Ejecutar aplicación
- Verificar que NO muestre error 500

---

## 🐛 DEBUGGING EN CASO DE ERROR

### Si la app muestra error 500:

1. **Verificar log de debug:**
   ```
   C:\Users\[USUARIO]\AppData\Roaming\Pharma-Sync\debug_log.txt
   ```

2. **Verificar que APP_KEY se generó:**
   - Buscar en el log: "APP_KEY generado exitosamente"
   - Si no aparece, el main.js no tiene la función

3. **Verificar .env manualmente:**
   ```
   C:\Program Files\Pharma-Sync\resources\app.asar.unpacked\.env
   ```
   - Debe tener: `APP_KEY=base64:...`

4. **Verificar permisos:**
   - La carpeta `storage/` debe tener permisos de escritura
   - La carpeta `database/` debe tener permisos de escritura

### Si PHP no arranca:

1. **Verificar que php.exe existe:**
   ```
   C:\Program Files\Pharma-Sync\resources\php\php.exe
   ```

2. **Probar PHP manualmente:**
   ```bash
   cd "C:\Program Files\Pharma-Sync\resources\php"
   php.exe --version
   ```

3. **Verificar extensiones:**
   ```bash
   php.exe -m | findstr sqlite
   ```
   - Debe mostrar: `pdo_sqlite` y `sqlite3`

---

## 📝 NOTAS IMPORTANTES

### APP_KEY
- El `main.js` NUEVO genera automáticamente el APP_KEY si falta
- Esto evita el error 500 en instalaciones limpias
- El APP_KEY se genera en el primer arranque

### Base de datos
- `database.sqlite` se copia vacío desde el build
- Los seeders NO se ejecutan automáticamente
- El usuario debe crear el primer usuario admin manualmente

### Logs
- Todos los errores se guardan en: `%APPDATA%\Pharma-Sync\debug_log.txt`
- Este log es CRÍTICO para debugging en PCs de usuarios

---

## 🚀 COMANDOS RÁPIDOS

```bash
# Build completo limpio
npm run clean && npm run build:win

# Build portable (sin instalador)
npm run build:portable

# Verificar PHP local
php/php.exe --version

# Actualizar dependencias
composer install --no-dev
npm install
```

---

## ✅ CHECKLIST FINAL ANTES DE DISTRIBUIR

- [ ] Build ejecutado sin errores
- [ ] Instalador probado en PC limpia
- [ ] App abre sin error 500
- [ ] Login funciona correctamente
- [ ] Base de datos se crea correctamente
- [ ] Log de debug se genera en %APPDATA%
- [ ] PHP arranca correctamente
- [ ] Todas las rutas funcionan
- [ ] CSS se carga correctamente (zoom 70%)
- [ ] Ventana se muestra con tamaño correcto

---

## 📞 SOPORTE

Si después de seguir este checklist sigues teniendo problemas:

1. Revisar `debug_log.txt` en `%APPDATA%\Pharma-Sync\`
2. Verificar que `main.js` tiene la función `ensureAppKey()`
3. Verificar que `.env.example` existe en el build
4. Verificar permisos de escritura en carpetas `storage/` y `database/`
