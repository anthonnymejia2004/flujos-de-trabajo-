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

// Función para asegurar que existe APP_KEY
function ensureAppKey() {
  try {
    let workingDir;
    
    if (app.isPackaged) {
      workingDir = path.join(process.resourcesPath, 'app.asar.unpacked');
    } else {
      workingDir = path.join(__dirname, '..');
    }
    
    const envPath = path.join(workingDir, '.env');
    const envExamplePath = path.join(workingDir, '.env.example');
    
    emergencyLog('INFO', 'Verificando APP_KEY...');
    
    // Si no existe .env, copiar desde .env.example
    if (!fs.existsSync(envPath)) {
      if (fs.existsSync(envExamplePath)) {
        emergencyLog('INFO', 'Copiando .env.example a .env');
        fs.copyFileSync(envExamplePath, envPath);
      } else {
        emergencyLog('WARN', '.env.example no encontrado, creando .env básico');
        const basicEnv = `APP_NAME=Pharma-Sync
APP_ENV=production
APP_DEBUG=false
APP_URL=http://localhost:8000
DB_CONNECTION=sqlite
DB_DATABASE=database/database.sqlite
`;
        fs.writeFileSync(envPath, basicEnv);
      }
    }
    
    // Leer .env
    let envContent = fs.readFileSync(envPath, 'utf8');
    
    // Verificar si APP_KEY está vacío o no existe
    const appKeyRegex = /^APP_KEY=(.*)$/m;
    const match = envContent.match(appKeyRegex);
    
    if (!match || !match[1] || match[1].trim() === '') {
      emergencyLog('WARN', 'APP_KEY vacío o inexistente, generando nuevo...');
      const newKey = generateAppKey();
      
      if (match) {
        // Reemplazar línea existente
        envContent = envContent.replace(appKeyRegex, `APP_KEY=${newKey}`);
      } else {
        // Agregar nueva línea
        envContent += `\nAPP_KEY=${newKey}\n`;
      }
      
      fs.writeFileSync(envPath, envContent);
      emergencyLog('INFO', `APP_KEY generado exitosamente: ${newKey.substring(0, 20)}...`);
    } else {
      emergencyLog('INFO', 'APP_KEY ya existe y es válido');
    }
    
  } catch (error) {
    emergencyLog('ERROR', 'Error verificando/generando APP_KEY', error);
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
        workingDir = path.join(process.resourcesPath, 'app.asar.unpacked');
        phpPath = path.join(process.resourcesPath, 'php', 'php.exe');
      } else {
        workingDir = path.join(__dirname, '..');
        phpPath = path.join(__dirname, '..', 'php', 'php.exe');
      }
      
      emergencyLog('INFO', `Directorio de trabajo: ${workingDir}`);
      emergencyLog('INFO', `Ruta PHP: ${phpPath}`);
      
      // Verificar que PHP existe
      if (!fs.existsSync(phpPath)) {
        throw new Error(`PHP no encontrado en: ${phpPath}`);
      }
      
      // Encontrar puerto libre
      serverPort = await findFreePort(8080);
      emergencyLog('INFO', `Usando puerto: ${serverPort}`);
      
      // Iniciar servidor Laravel usando PHP built-in server
      const publicPath = path.join(workingDir, 'public');
      const args = ['-S', `127.0.0.1:${serverPort}`, '-t', publicPath, path.join(publicPath, 'index.php')];
      
      emergencyLog('INFO', `Ejecutando: ${phpPath} ${args.join(' ')}`);
      
      laravelServer = spawn(phpPath, args, {
        cwd: workingDir,
        stdio: ['pipe', 'pipe', 'pipe']
      });
      
      laravelServer.stdout.on('data', (data) => {
        const output = data.toString();
        emergencyLog('LARAVEL', output.trim());
        
        if (output.includes('started') || output.includes('Development Server')) {
          emergencyLog('INFO', 'Servidor Laravel iniciado exitosamente');
          resolve();
        }
      });
      
      laravelServer.stderr.on('data', (data) => {
        emergencyLog('LARAVEL-ERROR', data.toString().trim());
      });
      
      laravelServer.on('error', (error) => {
        emergencyLog('ERROR', 'Error iniciando servidor Laravel', error);
        reject(error);
      });
      
      laravelServer.on('close', (code) => {
        emergencyLog('INFO', `Servidor Laravel cerrado con código: ${code}`);
      });
      
      // Timeout de 10 segundos
      setTimeout(() => {
        emergencyLog('INFO', 'Asumiendo que el servidor está listo (timeout)');
        resolve();
      }, 10000);
      
    } catch (error) {
      emergencyLog('ERROR', 'Error en startLaravelServer', error);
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
  
  // Configurar CSP para permitir estilos inline
  mainWindow.webContents.session.webRequest.onHeadersReceived((details, callback) => {
    callback({
      responseHeaders: {
        ...details.responseHeaders,
        'Content-Security-Policy': [
          "default-src 'self' 'unsafe-inline' 'unsafe-eval' data: blob:; " +
          "style-src 'self' 'unsafe-inline'; " +
          "script-src 'self' 'unsafe-inline' 'unsafe-eval'; " +
          "img-src 'self' data: blob:; " +
          "font-src 'self' data:;"
        ]
      }
    });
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
    
    // Paso 0: Verificar/Generar APP_KEY
    emergencyLog('INFO', 'PASO 0: Verificando APP_KEY...');
    ensureAppKey();
    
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