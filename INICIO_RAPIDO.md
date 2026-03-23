# 🚀 INICIO RÁPIDO - PHARMA-SYNC

## Para hacer un build AHORA MISMO:

### Opción 1: Build Automatizado (Recomendado)

```bash
build-completo.bat
```

Esto hace TODO automáticamente:
- ✅ Verifica prerequisitos
- ✅ Limpia builds anteriores
- ✅ Actualiza dependencias
- ✅ Compila assets
- ✅ Genera instalador

### Opción 2: Solo Verificar

```bash
verificar-build.bat
```

Verifica que todo esté listo sin hacer el build.

### Opción 3: Build Manual

```bash
# 1. Verificar
verificar-build.bat

# 2. Limpiar
rmdir /s /q build-output

# 3. Dependencias
composer install --no-dev
npm install

# 4. Build
npm run build
npm run electron:build
```

---

## El instalador estará en:

```
build-output\Pharma-Sync-Portable.exe
```

---

## Para probar:

1. Ejecutar el instalador
2. Instalar en cualquier carpeta
3. Abrir la aplicación
4. ✅ Debe funcionar sin error 500

---

## Si hay problemas:

Revisar el log:
```
C:\Users\[TU_USUARIO]\AppData\Roaming\Pharma-Sync\debug_log.txt
```

Buscar:
- "APP_KEY generado exitosamente" ✅
- "Error" o "FATAL" ❌

---

## Documentación completa:

- `CHECKLIST_BUILD_COMPLETO.md` - Checklist detallado
- `SOLUCION_ERROR_500.md` - Explicación de la solución
- `CAMBIOS_IMPLEMENTADOS.md` - Resumen de cambios
- `README.md` - Documentación general

---

## ¿Qué se arregló?

El error 500 se debía a que Laravel necesita un `APP_KEY` en el `.env`.

Ahora el `electron/main.js` genera automáticamente el `APP_KEY` si falta.

Resultado: ✅ La app funciona en cualquier PC sin configuración manual.
