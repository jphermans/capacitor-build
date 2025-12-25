const { app, BrowserWindow, ipcMain } = require('electron');
const path = require('path');
const { spawn, exec } = require('child_process');
const fs = require('fs');

let mainWindow;
let serverProcess;
const CONFIG_FILE = '.capacitor-build-config.json';

// Get project root (where the app is running from)
const getProjectRoot = () => {
    // In packaged app, use the user's selected directory or current directory
    return process.env.CAPACITOR_PROJECT_ROOT || process.cwd();
};

function createWindow() {
    mainWindow = new BrowserWindow({
        width: 1400,
        height: 900,
        minWidth: 1000,
        minHeight: 700,
        title: 'Capacitor Build Manager',
        icon: path.join(__dirname, 'assets', 'icon.png'),
        backgroundColor: '#0a0e27',
        webPreferences: {
            nodeIntegration: false,
            contextIsolation: true,
            preload: path.join(__dirname, 'preload.js')
        },
        titleBarStyle: 'hiddenInset',
        trafficLightPosition: { x: 15, y: 15 }
    });

    // Load the GUI
    mainWindow.loadFile('capacitor-build-gui.html');

    // Open DevTools in development
    if (process.env.NODE_ENV === 'development') {
        mainWindow.webContents.openDevTools();
    }

    mainWindow.on('closed', () => {
        mainWindow = null;
    });
}

// Start embedded server
function startServer() {
    return new Promise((resolve, reject) => {
        const serverPath = path.join(__dirname, 'capacitor-build-server.js');
        
        serverProcess = spawn('node', [serverPath], {
            cwd: getProjectRoot(),
            env: { ...process.env, PORT: '13333' } // Use different port for Electron
        });

        serverProcess.stdout.on('data', (data) => {
            console.log(`Server: ${data}`);
        });

        serverProcess.stderr.on('data', (data) => {
            console.error(`Server Error: ${data}`);
        });

        serverProcess.on('error', (error) => {
            console.error('Failed to start server:', error);
            reject(error);
        });

        // Give server time to start
        setTimeout(() => resolve(), 2000);
    });
}

// Stop server
function stopServer() {
    if (serverProcess) {
        serverProcess.kill();
        serverProcess = null;
    }
}

// IPC Handlers
ipcMain.handle('get-config', async () => {
    try {
        const configPath = path.join(getProjectRoot(), CONFIG_FILE);
        if (fs.existsSync(configPath)) {
            return JSON.parse(fs.readFileSync(configPath, 'utf8'));
        }
    } catch (error) {
        console.error('Error loading config:', error);
    }
    return null;
});

ipcMain.handle('save-config', async (event, config) => {
    try {
        const configPath = path.join(getProjectRoot(), CONFIG_FILE);
        fs.writeFileSync(configPath, JSON.stringify(config, null, 2));
        return { success: true };
    } catch (error) {
        console.error('Error saving config:', error);
        return { success: false, error: error.message };
    }
});

ipcMain.handle('execute-build', async (event, { platforms, buildCommand, autoOpen }) => {
    return new Promise((resolve) => {
        const scriptPath = path.join(__dirname, 'capacitor-build-advanced.sh');
        const args = [
            '--silent',
            '--platforms', platforms.join(','),
            '--build-cmd', buildCommand
        ];
        
        if (!autoOpen) {
            args.push('--no-open');
        }

        const buildProcess = spawn(scriptPath, args, {
            cwd: getProjectRoot(),
            shell: true
        });

        let output = '';

        buildProcess.stdout.on('data', (data) => {
            const message = data.toString();
            output += message;
            mainWindow.webContents.send('build-output', {
                type: 'info',
                message: message.trim()
            });
        });

        buildProcess.stderr.on('data', (data) => {
            const message = data.toString();
            output += message;
            mainWindow.webContents.send('build-output', {
                type: 'error',
                message: message.trim()
            });
        });

        buildProcess.on('close', (code) => {
            resolve({
                success: code === 0,
                output,
                exitCode: code
            });
        });
    });
});

ipcMain.handle('execute-sync', async (event, { platforms }) => {
    return new Promise((resolve) => {
        const tasks = platforms.map(platform => 
            () => new Promise((res, rej) => {
                exec(`npx cap sync ${platform}`, { 
                    cwd: getProjectRoot() 
                }, (error, stdout, stderr) => {
                    if (error) {
                        mainWindow.webContents.send('build-output', {
                            type: 'error',
                            message: `Failed to sync ${platform}: ${error.message}`
                        });
                        rej(error);
                    } else {
                        mainWindow.webContents.send('build-output', {
                            type: 'success',
                            message: `✓ ${platform} synced successfully`
                        });
                        res();
                    }
                });
            })
        );

        (async () => {
            try {
                for (const task of tasks) {
                    await task();
                }
                resolve({ success: true });
            } catch (error) {
                resolve({ success: false, error: error.message });
            }
        })();
    });
});

ipcMain.handle('get-project-root', () => {
    return getProjectRoot();
});

ipcMain.handle('select-project-directory', async () => {
    const { dialog } = require('electron');
    const result = await dialog.showOpenDialog(mainWindow, {
        properties: ['openDirectory'],
        title: 'Select Capacitor Project Directory'
    });
    
    if (!result.canceled && result.filePaths.length > 0) {
        process.env.CAPACITOR_PROJECT_ROOT = result.filePaths[0];
        return result.filePaths[0];
    }
    return null;
});

// App lifecycle
app.whenReady().then(async () => {
    await startServer();
    createWindow();
});

app.on('window-all-closed', () => {
    stopServer();
    if (process.platform !== 'darwin') {
        app.quit();
    }
});

app.on('activate', () => {
    if (mainWindow === null) {
        createWindow();
    }
});

app.on('before-quit', () => {
    stopServer();
});

// Handle uncaught exceptions
process.on('uncaughtException', (error) => {
    console.error('Uncaught Exception:', error);
});
