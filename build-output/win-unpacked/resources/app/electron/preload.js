// Preload script para Electron - Configuración Corregida
// Compatible con nodeIntegration: true y contextIsolation: false

console.log('🚀 Pharma-Sync Preload iniciando...');

// Con contextIsolation: false, podemos usar window directamente
window.electronAPI = {
  platform: process.platform,
  version: process.versions.electron,
  isElectron: true,
  isDev: process.env.NODE_ENV === 'development'
};

// Hacer disponible información de Electron globalmente
window.isElectron = true;
window.electronVersion = process.versions.electron;

console.log('✅ Preload script cargado - APIs disponibles en window.electronAPI');
