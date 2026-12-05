'use strict';

const { app, BrowserWindow, Menu, shell, dialog, session } = require('electron');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const WEB_ROOT = path.join(__dirname, 'app-web');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.ico': 'image/x-icon',
  '.tsv': 'text/tab-separated-values; charset=utf-8',
  '.csv': 'text/csv; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8',
  '.webmanifest': 'application/manifest+json',
};

let server = null;
let baseUrl = '';
let lastSaveDir = '';

function startLocalServer() {
  return new Promise((resolve, reject) => {
    const srv = http.createServer((req, res) => {
      try {
        const urlObj = new URL(req.url || '/', 'http://127.0.0.1');
        let relPath = decodeURIComponent(urlObj.pathname);
        if (relPath === '/' || relPath === '') relPath = '/index.html';
        const resolved = path.resolve(WEB_ROOT, '.' + relPath);
        if (!resolved.startsWith(WEB_ROOT)) {
          res.writeHead(403);
          res.end('Forbidden');
          return;
        }
        fs.readFile(resolved, (err, data) => {
          if (err) {
            res.writeHead(404);
            res.end('Not found');
            return;
          }
          const ext = path.extname(resolved).toLowerCase();
          res.writeHead(200, {
            'Content-Type': MIME[ext] || 'application/octet-stream',
            'Cache-Control': ext === '.wasm' ? 'public, max-age=86400' : 'no-cache',
          });
          res.end(data);
        });
      } catch (e) {
        res.writeHead(500);
        res.end('Internal error');
      }
    });
    srv.on('error', reject);
    srv.listen(0, '127.0.0.1', () => {
      const addr = srv.address();
      server = srv;
      baseUrl = `http://127.0.0.1:${addr.port}`;
      resolve(baseUrl);
    });
  });
}

function buildMenu() {
  const isMac = process.platform === 'darwin';
  const template = [
    ...(isMac ? [{
      label: app.name,
      submenu: [
        { role: 'about' },
        { type: 'separator' },
        { role: 'hide' },
        { role: 'hideOthers' },
        { role: 'unhide' },
        { type: 'separator' },
        { role: 'quit' },
      ],
    }] : []),
    {
      label: 'File',
      submenu: [
        { label: 'New Window', accelerator: 'CmdOrCtrl+N', click: () => createWindow() },
        { type: 'separator' },
        isMac ? { role: 'close' } : { role: 'quit' },
      ],
    },
    {
      label: 'Edit',
      submenu: [
        { role: 'undo' },
        { role: 'redo' },
        { type: 'separator' },
        { role: 'cut' },
        { role: 'copy' },
        { role: 'paste' },
        { role: 'selectAll' },
      ],
    },
    {
      label: 'View',
      submenu: [
        { role: 'reload' },
        { role: 'forceReload' },
        { type: 'separator' },
        { role: 'resetZoom' },
        { role: 'zoomIn' },
        { role: 'zoomOut' },
        { type: 'separator' },
        { role: 'togglefullscreen' },
        { type: 'separator' },
        { role: 'toggleDevTools' },
      ],
    },
    {
      label: 'Help',
      submenu: [
        {
          label: 'Chemva on GitHub',
          click: () => shell.openExternal('https://github.com/yangsong0626/chemva'),
        },
        {
          label: 'Report an Issue',
          click: () => shell.openExternal('https://github.com/yangsong0626/chemva/issues'),
        },
      ],
    },
  ];
  Menu.setApplicationMenu(Menu.buildFromTemplate(template));
}

function createWindow() {
  const win = new BrowserWindow({
    width: 1380,
    height: 880,
    minWidth: 960,
    minHeight: 640,
    title: 'Chemva',
    backgroundColor: '#f6f7f9',
    icon: path.join(WEB_ROOT, 'icon-512.png'),
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  });

  // Identify desktop app so index.html displays offline desktop badge and skips SW registration
  const ua = `${win.webContents.getUserAgent()} ChemvaDesktop/${app.getVersion()}`;
  win.webContents.setUserAgent(ua);

  // Open external links (DOI, ChEMBL, GitHub) in the user's system browser
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith(baseUrl)) return { action: 'allow' };
    if (/^https?:\/\//i.test(url)) shell.openExternal(url);
    return { action: 'deny' };
  });
  win.webContents.on('will-navigate', (event, url) => {
    if (!url.startsWith(baseUrl)) {
      event.preventDefault();
      if (/^https?:\/\//i.test(url)) shell.openExternal(url);
    }
  });

  win.loadURL(`${baseUrl}/index.html`);
  return win;
}

app.whenReady().then(async () => {
  await startLocalServer();
  buildMenu();

  // Native Save dialog when exporting PPTX, PNG, or CSV
  session.defaultSession.on('will-download', (event, item) => {
    const filename = item.getFilename() || 'chemva-export';
    const defaultDir = lastSaveDir || app.getPath('downloads');
    const ext = path.extname(filename).replace('.', '').toLowerCase();
    const filterMap = {
      pptx: [{ name: 'PowerPoint Presentation', extensions: ['pptx'] }],
      png: [{ name: 'PNG Image', extensions: ['png'] }],
      csv: [{ name: 'CSV File', extensions: ['csv'] }],
    };
    const win = BrowserWindow.getFocusedWindow();
    const chosen = dialog.showSaveDialogSync(win, {
      defaultPath: path.join(defaultDir, filename),
      filters: filterMap[ext] || [{ name: 'All Files', extensions: ['*'] }],
    });
    if (!chosen) {
      item.cancel();
      return;
    }
    lastSaveDir = path.dirname(chosen);
    item.setSavePath(chosen);
  });

  createWindow();

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});

app.on('before-quit', () => {
  if (server) {
    try { server.close(); } catch (e) {}
  }
});
