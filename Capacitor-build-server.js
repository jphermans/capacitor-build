#!/usr/bin/env node

/**
 * Capacitor Build Manager - Backend Server
 * Provides REST API for the GUI to execute build commands
 * Author: JP
 */

const http = require('http');
const fs = require('fs');
const path = require('path');
const { exec, spawn } = require('child_process');
const os = require('os');

const PORT = process.env.PORT || 3333;
const CONFIG_FILE = '.capacitor-build-config.json';

// ANSI color codes
const colors = {
    reset: '\x1b[0m',
    bright: '\x1b[1m',
    red: '\x1b[31m',
    green: '\x1b[32m',
    yellow: '\x1b[33m',
    blue: '\x1b[34m',
    cyan: '\x1b[36m'
};

function log(message, color = 'reset') {
    console.log(`${colors[color]}${message}${colors.reset}`);
}

// CORS headers
function setCORSHeaders(res) {
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
}

// Load configuration
function loadConfig() {
    try {
        if (fs.existsSync(CONFIG_FILE)) {
            return JSON.parse(fs.readFileSync(CONFIG_FILE, 'utf8'));
        }
    } catch (error) {
        log(`Error loading config: ${error.message}`, 'red');
    }
    return null;
}

// Save configuration
function saveConfig(config) {
    try {
        fs.writeFileSync(CONFIG_FILE, JSON.stringify(config, null, 2));
        return true;
    } catch (error) {
        log(`Error saving config: ${error.message}`, 'red');
        return false;
    }
}

// Execute build command
function executeBuild(platforms, buildCommand, autoOpen, onProgress, onComplete) {
    const scriptPath = path.join(__dirname, 'capacitor-build-advanced.sh');
    
    // Check if script exists
    if (!fs.existsSync(scriptPath)) {
        onComplete({
            success: false,
            error: 'Build script not found. Please ensure capacitor-build-advanced.sh is in the same directory.'
        });
        return;
    }
    
    // Build command arguments
    const args = [
        '--silent',
        '--platforms', platforms.join(','),
        '--build-cmd', buildCommand
    ];
    
    if (!autoOpen) {
        args.push('--no-open');
    }
    
    onProgress({ type: 'info', message: `Executing: ${scriptPath} ${args.join(' ')}` });
    
    // Execute the script
    const child = spawn(scriptPath, args, {
        cwd: process.cwd(),
        env: { ...process.env, SILENT: 'false' },
        shell: true
    });
    
    let output = '';
    let hasError = false;
    
    child.stdout.on('data', (data) => {
        const message = data.toString().trim();
        if (message) {
            output += message + '\n';
            
            // Parse output for progress updates
            if (message.includes('✓') || message.includes('success')) {
                onProgress({ type: 'success', message });
            } else if (message.includes('⚠') || message.includes('warning')) {
                onProgress({ type: 'warning', message });
            } else if (message.includes('ℹ') || message.includes('info')) {
                onProgress({ type: 'info', message });
            } else {
                onProgress({ type: 'info', message });
            }
        }
    });
    
    child.stderr.on('data', (data) => {
        const message = data.toString().trim();
        if (message) {
            output += message + '\n';
            hasError = true;
            onProgress({ type: 'error', message });
        }
    });
    
    child.on('close', (code) => {
        onComplete({
            success: code === 0,
            output,
            exitCode: code
        });
    });
    
    child.on('error', (error) => {
        onComplete({
            success: false,
            error: error.message
        });
    });
}

// Execute sync command
function executeSync(platforms, onProgress, onComplete) {
    const tasks = platforms.map(platform => 
        () => new Promise((resolve, reject) => {
            onProgress({ type: 'info', message: `Syncing ${platform}...` });
            
            exec(`npx cap sync ${platform}`, (error, stdout, stderr) => {
                if (error) {
                    onProgress({ type: 'error', message: `Failed to sync ${platform}: ${error.message}` });
                    reject(error);
                } else {
                    onProgress({ type: 'success', message: `✓ ${platform} synced successfully` });
                    resolve();
                }
            });
        })
    );
    
    // Execute tasks sequentially
    (async () => {
        try {
            for (const task of tasks) {
                await task();
            }
            onComplete({ success: true });
        } catch (error) {
            onComplete({ success: false, error: error.message });
        }
    })();
}

// Create HTTP server
const server = http.createServer((req, res) => {
    setCORSHeaders(res);
    
    // Handle OPTIONS for CORS
    if (req.method === 'OPTIONS') {
        res.writeHead(200);
        res.end();
        return;
    }
    
    // Parse URL
    const url = new URL(req.url, `http://${req.headers.host}`);
    
    // Routes
    if (req.method === 'GET' && url.pathname === '/') {
        // Serve the GUI
        const htmlPath = path.join(__dirname, 'capacitor-build-gui.html');
        if (fs.existsSync(htmlPath)) {
            res.writeHead(200, { 'Content-Type': 'text/html' });
            fs.createReadStream(htmlPath).pipe(res);
        } else {
            res.writeHead(404, { 'Content-Type': 'text/plain' });
            res.end('GUI file not found');
        }
    }
    else if (req.method === 'GET' && url.pathname === '/api/config') {
        // Get configuration
        const config = loadConfig();
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ success: true, config }));
    }
    else if (req.method === 'POST' && url.pathname === '/api/config') {
        // Save configuration
        let body = '';
        req.on('data', chunk => body += chunk);
        req.on('end', () => {
            try {
                const config = JSON.parse(body);
                const success = saveConfig(config);
                res.writeHead(200, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ success }));
            } catch (error) {
                res.writeHead(400, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ success: false, error: error.message }));
            }
        });
    }
    else if (req.method === 'POST' && url.pathname === '/api/build') {
        // Execute build
        let body = '';
        req.on('data', chunk => body += chunk);
        req.on('end', () => {
            try {
                const { platforms, buildCommand, autoOpen } = JSON.parse(body);
                
                res.writeHead(200, { 'Content-Type': 'text/event-stream' });
                res.write('data: ' + JSON.stringify({ type: 'start' }) + '\n\n');
                
                executeBuild(
                    platforms,
                    buildCommand,
                    autoOpen,
                    (progress) => {
                        res.write('data: ' + JSON.stringify(progress) + '\n\n');
                    },
                    (result) => {
                        res.write('data: ' + JSON.stringify({ type: 'complete', ...result }) + '\n\n');
                        res.end();
                    }
                );
            } catch (error) {
                res.writeHead(400, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ success: false, error: error.message }));
            }
        });
    }
    else if (req.method === 'POST' && url.pathname === '/api/sync') {
        // Execute sync
        let body = '';
        req.on('data', chunk => body += chunk);
        req.on('end', () => {
            try {
                const { platforms } = JSON.parse(body);
                
                res.writeHead(200, { 'Content-Type': 'text/event-stream' });
                res.write('data: ' + JSON.stringify({ type: 'start' }) + '\n\n');
                
                executeSync(
                    platforms,
                    (progress) => {
                        res.write('data: ' + JSON.stringify(progress) + '\n\n');
                    },
                    (result) => {
                        res.write('data: ' + JSON.stringify({ type: 'complete', ...result }) + '\n\n');
                        res.end();
                    }
                );
            } catch (error) {
                res.writeHead(400, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ success: false, error: error.message }));
            }
        });
    }
    else if (req.method === 'GET' && url.pathname === '/api/health') {
        // Health check
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ 
            success: true, 
            version: '2.0.0',
            cwd: process.cwd(),
            platform: os.platform()
        }));
    }
    else {
        res.writeHead(404, { 'Content-Type': 'text/plain' });
        res.end('Not found');
    }
});

// Start server
server.listen(PORT, () => {
    log('═'.repeat(60), 'cyan');
    log(`  Capacitor Build Manager Server`, 'bright');
    log('═'.repeat(60), 'cyan');
    log(`  🚀 Server running at: ${colors.green}http://localhost:${PORT}${colors.reset}`);
    log(`  📁 Working directory: ${colors.yellow}${process.cwd()}${colors.reset}`);
    log(`  💻 Platform: ${colors.yellow}${os.platform()}${colors.reset}`);
    log('═'.repeat(60), 'cyan');
    log('');
    log(`  Open your browser and navigate to: ${colors.green}http://localhost:${PORT}${colors.reset}`, 'bright');
    log('');
    log(`  Press ${colors.red}Ctrl+C${colors.reset} to stop the server`);
    log('');
});

// Handle shutdown
process.on('SIGINT', () => {
    log('\n\nShutting down server...', 'yellow');
    server.close(() => {
        log('Server stopped', 'green');
        process.exit(0);
    });
});

process.on('SIGTERM', () => {
    log('\n\nShutting down server...', 'yellow');
    server.close(() => {
        log('Server stopped', 'green');
        process.exit(0);
    });
});