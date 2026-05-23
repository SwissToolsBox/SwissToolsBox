const { app, BrowserWindow, ipcMain, shell, dialog } = require('electron')
const { autoUpdater } = require('electron-updater')
const log = require('electron-log')
const path = require('path')
const { spawn } = require('child_process')
const Store = require('electron-store')

const store = new Store()
const isDev = process.argv.includes('--dev')

let mainWin = null
let splashWin = null

log.transports.file.level = 'info'
autoUpdater.logger = log

// ── PS ROOT ─────────────────────────────────────────────────
const PS_ROOT = app.isPackaged
  ? path.join(process.resourcesPath, 'ps')
  : path.join(__dirname, '..', 'ps')

// ── RUN POWERSHELL ───────────────────────────────────────────
function runPS(scriptPath, args = []) {
  return new Promise((resolve) => {
    const fullPath = path.join(PS_ROOT, scriptPath)
    const proc = spawn('powershell.exe', [
      '-ExecutionPolicy', 'Bypass',
      '-NonInteractive',
      '-NoProfile',
      '-File', fullPath,
      ...args.map(String)
    ])
    let out = '', err = ''
    proc.stdout.on('data', d => { out += d.toString() })
    proc.stderr.on('data', d => { err += d.toString() })
    proc.on('close', (code) => {
      const ts = new Date().toISOString()
      try {
        const parsed = JSON.parse(out.trim())
        resolve({ success: parsed.success !== false, code, data: parsed.data ?? parsed, stderr: err, timestamp: ts })
      } catch {
        resolve({ success: out.trim() !== '', code, data: null, raw: out.trim(), stderr: err, timestamp: ts })
      }
    })
    proc.on('error', (e) => {
      resolve({ success: false, code: -1, data: null, error: e.message, timestamp: new Date().toISOString() })
    })
  })
}

// ── WHITELIST IPC ────────────────────────────────────────────
const ALLOWED_MODULES = [
  'system', 'network', 'clean', 'security',
  'gaming', 'drivers', 'repair', 'deps',
  'software', 'smart', 'backup', 'benchmark'
]

// ── IPC HANDLERS ─────────────────────────────────────────────
ipcMain.handle('ps:run', async (e, module, action, args = []) => {
  if (!ALLOWED_MODULES.includes(module)) {
    return { success: false, error: 'Module non autorise' }
  }
  const scriptPath = `modules/${module}.ps1`
  return runPS(scriptPath, [action, ...args])
})

ipcMain.handle('ps:shared', async (e, script, args = []) => {
  return runPS(`shared/${script}.ps1`, args)
})

ipcMain.handle('config:get', (e, key) => store.get(key))
ipcMain.handle('config:set', (e, key, val) => { store.set(key, val); return true })
ipcMain.handle('config:all', () => store.store)

ipcMain.on('win:close',   () => mainWin?.close())
ipcMain.on('win:min',     () => mainWin?.minimize())
ipcMain.on('win:max',     () => {
  if (mainWin?.isMaximized()) mainWin.unmaximize()
  else mainWin?.maximize()
})

ipcMain.on('shell:url',   (e, url)  => shell.openExternal(url))
ipcMain.on('shell:path',  (e, p)    => shell.openPath(p))

ipcMain.handle('splash:check-first', () => !store.get('disclaimerAccepted', false))

ipcMain.on('splash:done', (e, prefs) => {
  if (prefs) {
    if (prefs.lang)    store.set('lang',    prefs.lang)
    if (prefs.theme)   store.set('theme',   prefs.theme)
    if (prefs.profile) store.set('profile', prefs.profile)
    if (prefs.skip)    store.set('disclaimerAccepted', true)
  }
  createMain()
})
ipcMain.on('splash:quit', () => app.quit())

ipcMain.handle('app:version', () => app.getVersion())
ipcMain.handle('app:logs-path', () => log.transports.file.getFile().path)

ipcMain.handle('dialog:confirm', async (e, opts) => {
  const result = await dialog.showMessageBox(mainWin, {
    type: opts.type || 'question',
    buttons: opts.buttons || ['Annuler', 'Confirmer'],
    defaultId: 1,
    cancelId: 0,
    title: opts.title || 'Confirmation',
    message: opts.message || '',
    detail: opts.detail || ''
  })
  return result.response === 1
})

// ── SPLASH ───────────────────────────────────────────────────
function createSplash() {
  splashWin = new BrowserWindow({
    width: 560,
    height: 680,
    frame: false,
    transparent: false,
    resizable: false,
    center: true,
    show: false,
    backgroundColor: '#0F1117',
    webPreferences: {
      contextIsolation: true,
      sandbox: true,
      nodeIntegration: false,
      preload: path.join(__dirname, 'preload.js')
    }
  })
  splashWin.loadFile(path.join(__dirname, '..', 'splash.html'))
  splashWin.once('ready-to-show', () => splashWin.show())
  // Fallback sécurité : si bloqué après 20s, ouvre quand même
  setTimeout(() => { if (!mainWin) createMain() }, 20000)
}

// ── MAIN WINDOW ──────────────────────────────────────────────
function createMain() {
  mainWin = new BrowserWindow({
    width: 1280,
    height: 800,
    minWidth: 1000,
    minHeight: 680,
    frame: false,
    show: false,
    center: true,
    backgroundColor: '#0F1117',
    webPreferences: {
      contextIsolation: true,
      sandbox: true,
      nodeIntegration: false,
      preload: path.join(__dirname, 'preload.js')
    }
  })

  mainWin.loadFile(path.join(__dirname, 'index.html'))

  mainWin.once('ready-to-show', () => {
    if (splashWin && !splashWin.isDestroyed()) {
      splashWin.close()
      splashWin = null
    }
    mainWin.show()
    if (!isDev) checkForUpdates()
  })

  mainWin.on('maximize',   () => mainWin.webContents.send('win:maximized', true))
  mainWin.on('unmaximize', () => mainWin.webContents.send('win:maximized', false))
}

// ── AUTO UPDATE ──────────────────────────────────────────────
function checkForUpdates() {
  autoUpdater.checkForUpdatesAndNotify()
  autoUpdater.on('update-available', (info) => {
    mainWin?.webContents.send('update:available', info)
  })
  autoUpdater.on('update-downloaded', (info) => {
    mainWin?.webContents.send('update:downloaded', info)
  })
}

ipcMain.on('update:install', () => autoUpdater.quitAndInstall())

// ── APP LIFECYCLE ────────────────────────────────────────────
app.whenReady().then(createSplash)
app.on('window-all-closed', () => app.quit())
app.on('web-contents-created', (e, contents) => {
  contents.on('will-navigate', (e) => e.preventDefault())
  contents.setWindowOpenHandler(() => ({ action: 'deny' }))
})
