const fs = require('fs');
const path = require('path');

console.log('🔧 Aplicando corrección post-build...');

// Función para copiar directorio recursivamente
function copyDir(src, dest) {
  if (!fs.existsSync(dest)) {
    fs.mkdirSync(dest, { recursive: true });
  }
  
  const entries = fs.readdirSync(src, { withFileTypes: true });
  
  for (let entry of entries) {
    const srcPath = path.join(src, entry.name);
    const destPath = path.join(dest, entry.name);
    
    if (entry.isDirectory()) {
      copyDir(srcPath, destPath);
    } else {
      fs.copyFileSync(srcPath, destPath);
    }
  }
}

// Función para copiar archivo individual
function copyFile(src, dest) {
  if (fs.existsSync(src)) {
    fs.copyFileSync(src, dest);
    console.log(`✅ Copiado: ${src} -> ${dest}`);
  } else {
    console.log(`❌ No encontrado: ${src}`);
  }
}

try {
  const appDir = 'build-output/win-unpacked/resources/app';
  
  // Verificar que existe el directorio de destino
  if (!fs.existsSync(appDir)) {
    console.log('❌ Directorio de aplicación no encontrado');
    process.exit(1);
  }
  
  console.log('📁 Copiando directorios Laravel...');
  
  // Copiar directorios
  const dirs = ['app', 'bootstrap', 'config', 'database', 'public', 'resources', 'routes', 'storage', 'vendor'];
  
  for (const dir of dirs) {
    if (fs.existsSync(dir)) {
      console.log(`📂 Copiando ${dir}/...`);
      copyDir(dir, path.join(appDir, dir));
    }
  }
  
  console.log('📄 Copiando archivos individuales...');
  
  // Copiar archivos individuales
  const files = ['artisan', 'composer.json', 'composer.lock', '.env.example'];
  
  for (const file of files) {
    copyFile(file, path.join(appDir, file));
  }
  
  console.log('✅ Corrección aplicada exitosamente');
  console.log('🚀 El instalador ahora debería funcionar correctamente');
  
} catch (error) {
  console.error('❌ Error aplicando corrección:', error);
  process.exit(1);
}