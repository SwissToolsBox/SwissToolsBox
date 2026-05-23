const { contextBridge, ipcRenderer } = require('electron')

contextBridge.exposeInMainWorld('api', {
  // PowerShell
  ps: {
    run:    (module, action, args) => ipcRenderer.invoke('ps:run', module, action, args || []),
    shared: (script, args)         => ipcRenderer.invoke('ps:shared', script, args || [])
  },
  // Config
  config: {
    get: (key)      => ipcRenderer.invoke('config:get', key),
    set: (key, val) => ipcRenderer.invoke('config:set', key, val),
    all: ()         => ipcRenderer.invoke('config:all')
  },
  // Fenetre
  win: {
    close: ()  => ipcRenderer.send('win:close'),
    min:   ()  => ipcRenderer.send('win:min'),
    max:   ()  => ipcRenderer.send('win:max'),
    onMaximized: (cb) => ipcRenderer.on('win:maximized', (e, val) => cb(val))
  },
  // Shell
  shell: {
    url:  (u) => ipcRenderer.send('shell:url', u),
    path: (p) => ipcRenderer.send('shell:path', p)
  },
  // App
  app: {
    version:   () => ipcRenderer.invoke('app:version'),
    logsPath:  () => ipcRenderer.invoke('app:logs-path')
  },
  // Dialog
  dialog: {
    confirm: (opts) => ipcRenderer.invoke('dialog:confirm', opts)
  },
  // Splash
  splash: {
    done:       (lang, theme, profile, skip) => ipcRenderer.send('splash:done', { lang, theme, profile, skip }),
    quit:       ()                            => ipcRenderer.send('splash:quit'),
    checkFirst: ()                            => ipcRenderer.invoke('splash:check-first')
  },
  // Events
  on: (event, cb) => ipcRenderer.on(event, (e, ...args) => cb(...args)),
  // Update
  update: {
    install: () => ipcRenderer.send('update:install')
  }
})
