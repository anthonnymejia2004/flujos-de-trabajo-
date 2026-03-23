const { app, BrowserWindow, shell, dialog } = require('electron');
const path = require('path');
const fs = require('fs');
const { spawn } = require('child_process');
const crypto = require('crypto');

// Variables globales
let mainWindow;
let laravelServer;
let serverPort = 8080;
let isQuitting = false;

// Configuración de logging
const logPath = path.join(app.getPath('userData'), 'debug_log.txt');

function emergencyLog(level, message, error = null) {
  const timestamp = new Date().toISOString();
  const logEntry = `[${timestamp}] [${level}] ${message}${error ? ': ' + error.toString() : ''}\n`;
  
  try {
    fs.appendFileSync(logPath, logEntry);
  } catch (e) {
    console.error('Error writing to log:', e);
  }
  
  console.log(logEntry.trim());
}

// Función para generar APP_KEY
function generateAppKey() {
  return 'base64:' + crypto.randomBytes(32).toString('base64');
}

// Funciones para manejar rutas de usuario (AppData)
let userEnvPath;
let userStorageDir;
let userDbPath;
let userRouterPath;

// Función para asegurar el entorno en userData (AppKey, DB, Storage)
function prepareUserDataEnvironment() {
  try {
    const userDataPath = app.getPath('userData');
    let workingDir;
    
    if (app.isPackaged) {
      if (fs.existsSync(path.join(process.resourcesPath, 'app.asar.unpacked'))) {
        workingDir = path.join(process.resourcesPath, 'app.asar.unpacked');
      } else if (fs.existsSync(path.join(process.resourcesPath, 'app'))) {
        workingDir = path.join(process.resourcesPath, 'app');
      } else {
        workingDir = path.join(process.resourcesPath);
      }
    } else {
      workingDir = path.join(__dirname, '..');
    }
    
    emergencyLog('INFO', 'Preparando entorno de usuario en ' + userDataPath);
    
    userEnvPath = path.join(userDataPath, '.env');
    userStorageDir = path.join(userDataPath, 'storage');
    userBootstrapDir = path.join(userDataPath, 'bootstrap');
    const dbDir = path.join(userDataPath, 'database');
    userDbPath = path.join(dbDir, 'database.sqlite');
    userRouterPath = path.join(userDataPath, 'server.php');
    
    // 1. Crear directorios de Storage
    const dirsToCreate = [
      'app/public',
      'framework/cache/data',
      'framework/sessions',
      'framework/testing',
      'framework/views',
      'logs'
    ];
    for (const dir of dirsToCreate) {
      const fullPath = path.join(userStorageDir, dir);
      if (!fs.existsSync(fullPath)) fs.mkdirSync(fullPath, { recursive: true });
    }
    
    // 1.5 Crear directorio bootstrap/cache
    const cachePath = path.join(userBootstrapDir, 'cache');
    if (!fs.existsSync(cachePath)) fs.mkdirSync(cachePath, { recursive: true });
    
    // 2. Base de datos
    if (!fs.existsSync(dbDir)) fs.mkdirSync(dbDir, { recursive: true });
    if (!fs.existsSync(userDbPath)) {
      const originalDb = path.join(workingDir, 'database', 'database.sqlite');
      if (fs.existsSync(originalDb)) {
        fs.copyFileSync(originalDb, userDbPath);
        emergencyLog('INFO', 'Base de datos original copiada a userData');
      } else {
        fs.writeFileSync(userDbPath, '');
      }
    }
    
    // 3. Archivo .env
    const envExamplePath = path.join(workingDir, '.env.example');
    if (!fs.existsSync(userEnvPath)) {
      if (fs.existsSync(envExamplePath)) {
        fs.copyFileSync(envExamplePath, userEnvPath);
      } else {
        fs.writeFileSync(userEnvPath, `APP_NAME=Pharma-Sync\nAPP_ENV=production\nAPP_DEBUG=false\nAPP_URL=http://localhost:8000\nDB_CONNECTION=sqlite\n`);
      }
    }
    
    // Leer y asegurar APP_KEY y DB_DATABASE en el .env de userData
    let envContent = fs.readFileSync(userEnvPath, 'utf8');
    const appKeyRegex = /^APP_KEY=(.*)$/m;
    const match = envContent.match(appKeyRegex);
    
    if (!match || !match[1] || match[1].trim() === '') {
      emergencyLog('WARN', 'APP_KEY vacío, generando...');
      const newKey = generateAppKey();
      if (match) envContent = envContent.replace(appKeyRegex, `APP_KEY=${newKey}`);
      else envContent += `\nAPP_KEY=${newKey}\n`;
    }
    
    const normalizedDbPath = userDbPath.replace(/\\/g, '/');
    if (envContent.match(/^DB_DATABASE=(.*)$/m)) {
      envContent = envContent.replace(/^DB_DATABASE=(.*)$/m, `DB_DATABASE=${normalizedDbPath}`);
    } else {
      envContent += `\nDB_DATABASE=${normalizedDbPath}\n`;
    }
    
    fs.writeFileSync(userEnvPath, envContent);
    emergencyLog('INFO', 'Entorno de usuario preparado correctamente');
    
    // 4. Server router
    const publicPath = path.join(workingDir, 'public');
    const routerContent = `<?php
$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));
if ($uri !== '/' && file_exists('${publicPath.replace(/\\/g, '/')}'.$uri)) {
    return false;
}
require_once '${publicPath.replace(/\\/g, '/')}/index.php';
`;
    // Siempre regenerar server.php para que refleje el publicPath correcto 
    // (Útil si alternan entre Dev y Prod instalada)
    fs.writeFileSync(userRouterPath, routerContent);
    
  } catch (error) {
    emergencyLog('ERROR', 'Error preparando entorno de usuario', error);
  }
}

// Función para encontrar puerto libre
function findFreePort(startPort = 8000) {
  return new Promise((resolve) => {
    const net = require('net');
    const server = net.createServer();
    
    server.listen(startPort, () => {
      const port = server.address().port;
      server.close(() => resolve(port));
    });
    
    server.on('error', () => {
      resolve(findFreePort(startPort + 1));
    });
  });
}

// Función para iniciar servidor Laravel
async function startLaravelServer() {
  return new Promise(async (resolve, reject) => {
    try {
      let workingDir;
      let phpPath;
      
      if (app.isPackaged) {
        if (fs.existsSync(path.join(process.resourcesPath, 'app.asar.unpacked'))) {
          workingDir = path.join(process.resourcesPath, 'app.asar.unpacked');
          phpPath = path.join(process.resourcesPath, 'app.asar.unpacked', 'php', 'php.exe');
          if (!fs.existsSync(phpPath)) phpPath = path.join(process.resourcesPath, 'php', 'php.exe');
        } else if (fs.existsSync(path.join(process.resourcesPath, 'app'))) {
          workingDir = path.join(process.resourcesPath, 'app');
          phpPath = path.join(process.resourcesPath, 'app', 'php', 'php.exe');
        } else {
          workingDir = path.join(process.resourcesPath);
          phpPath = path.join(process.resourcesPath, 'php', 'php.exe');
        }
      } else {
        workingDir = path.join(__dirname, '..');
        phpPath = path.join(__dirname, '..', 'php', 'php.exe');
      }
      
      emergencyLog('INFO', `Directorio de trabajo Base: ${workingDir}`);
      
      if (!fs.existsSync(phpPath)) throw new Error(`PHP no encontrado en: ${phpPath}`);
      
      serverPort = await findFreePort(8080);
      emergencyLog('INFO', `Usando puerto Laravel: ${serverPort}`);
      
      const publicPath = path.join(workingDir, 'public');
      const args = ['-S', `127.0.0.1:${serverPort}`, '-t', publicPath, userRouterPath];
      
      emergencyLog('INFO', `Lanzando Laravel PHP`);
      
      laravelServer = spawn(phpPath, args, {
        cwd: app.getPath('userData'), // Working dir is set to userData inside PHP Process
        env: {
          ...process.env,
          APP_ENV_PATH: userEnvPath,
          APP_STORAGE_PATH: userStorageDir,
          APP_BOOTSTRAP_PATH: userBootstrapDir,
          DB_DATABASE: userDbPath.replace(/\\/g, '/')
        },
        stdio: ['pipe', 'pipe', 'pipe']
      });
      
      laravelServer.stdout.on('data', (data) => {
        const output = data.toString();
        emergencyLog('LARAVEL', output.trim());
        if (output.includes('started') || output.includes('Development Server')) resolve();
      });
      
      laravelServer.stderr.on('data', (data) => {
        emergencyLog('LARAVEL-ERROR', data.toString().trim());
      });
      
      laravelServer.on('error', (error) => reject(error));
      
      setTimeout(() => resolve(), 10000);
      
    } catch (error) {
      reject(error);
    }
  });
}

// Función para crear ventana principal
function createMainWindow() {
  emergencyLog('INFO', 'Creando ventana principal...');
  
  mainWindow = new BrowserWindow({
    width: 1400,
    height: 900,
    minWidth: 1200,
    minHeight: 800,
    webPreferences: {
      nodeIntegration: true,
      contextIsolation: false,
      enableRemoteModule: true,
      webSecurity: false,
      preload: path.join(__dirname, 'preload.js')
    },
    icon: path.join(__dirname, 'assets', 'icon.png'),
    show: false,
    titleBarStyle: 'default'
  });
  
  // Configurar CSP CSP ELIMINADO para usar webSecurity: false de forma nativa
  
  mainWindow.webContents.on('console-message', (event, level, message, line, sourceId) => {
      emergencyLog('BROWSER', `${level}: ${message} (${sourceId}:${line})`);
  });
  
  // Cargar aplicación
  const appUrl = `http://127.0.0.1:${serverPort}`;
  emergencyLog('INFO', `Cargando aplicación desde: ${appUrl}`);
  
  mainWindow.loadURL(appUrl);
  
  // Mostrar ventana cuando esté lista
  mainWindow.once('ready-to-show', () => {
    emergencyLog('INFO', 'Ventana lista, mostrando...');
    mainWindow.show();
    
    // Aplicar zoom del 70% para mejor visualización
    mainWindow.webContents.setZoomFactor(0.7);
  });
  
  // Manejar enlaces externos
  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    shell.openExternal(url);
    return { action: 'deny' };
  });
  
  // Eventos de ventana
  mainWindow.on('closed', () => {
    mainWindow = null;
  });
  
  mainWindow.on('close', (event) => {
    if (!isQuitting) {
      event.preventDefault();
      mainWindow.hide();
    }
  });
}

// Función principal de inicialización
async function initializeApp() {
  try {
    emergencyLog('INFO', '=== INICIANDO PHARMA-SYNC ===');
    
    // Paso 0: Preparar entorno de usuario (Database, Storage, Env)
    emergencyLog('INFO', 'PASO 0: Preparando entorno de usuario...');
    prepareUserDataEnvironment();
    
    // Paso 1: Iniciar servidor Laravel
    emergencyLog('INFO', 'PASO 1: Iniciando servidor Laravel...');
    await startLaravelServer();
    
    // Paso 2: Crear ventana principal
    emergencyLog('INFO', 'PASO 2: Creando ventana principal...');
    createMainWindow();
    
    emergencyLog('INFO', '=== PHARMA-SYNC INICIADO EXITOSAMENTE ===');
    
  } catch (error) {
    emergencyLog('ERROR', 'Error en inicialización', error);
    
    dialog.showErrorBox(
      'Error de Inicialización',
      `No se pudo iniciar Pharma-Sync:\n\n${error.message}\n\nRevisa el log en: ${logPath}`
    );
    
    app.quit();
  }
}

// Eventos de aplicación
app.whenReady().then(() => {
  initializeApp();
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') {
    isQuitting = true;
    app.quit();
  }
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) {
    createMainWindow();
  } else if (mainWindow) {
    mainWindow.show();
  }
});

app.on('before-quit', () => {
  isQuitting = true;
  
  if (laravelServer) {
    emergencyLog('INFO', 'Cerrando servidor Laravel...');
    laravelServer.kill();
  }
});

// Manejar errores no capturados
process.on('uncaughtException', (error) => {
  emergencyLog('ERROR', 'Excepción no capturada', error);
});

process.on('unhandledRejection', (reason, promise) => {
  emergencyLog('ERROR', 'Promesa rechazada no manejada', reason);
});