const { contextBridge, ipcRenderer } = require('electron');

// Expose protected methods to renderer process
contextBridge.exposeInMainWorld('electronAPI', {
    // Configuration
    getConfig: () => ipcRenderer.invoke('get-config'),
    saveConfig: (config) => ipcRenderer.invoke('save-config', config),
    
    // Build operations
    executeBuild: (params) => ipcRenderer.invoke('execute-build', params),
    executeSync: (params) => ipcRenderer.invoke('execute-sync', params),
    
    // Build output listener
    onBuildOutput: (callback) => {
        ipcRenderer.on('build-output', (event, data) => callback(data));
    },
    
    // Project management
    getProjectRoot: () => ipcRenderer.invoke('get-project-root'),
    selectProjectDirectory: () => ipcRenderer.invoke('select-project-directory'),
    
    // Platform detection
    platform: process.platform,
    isElectron: true
});

// Notify renderer that Electron APIs are ready
window.addEventListener('DOMContentLoaded', () => {
    console.log('Electron APIs loaded');
});
