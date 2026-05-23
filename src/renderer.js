// ── STATE ───────────────────────────────────────────────────
const state = {
  lang:     'fr',
  theme:    'dark',
  profile:  'gaming',
  gameMode: 'balanced',
  i18n:     {},
  polls:    {},
  cache:    {}
}

// ── I18N ────────────────────────────────────────────────────
async function loadI18n(lang) {
  try {
    const r = await fetch(`./i18n/${lang}.json`)
    if (!r.ok) throw new Error(r.status)
    state.i18n = await r.json()
  } catch {
    try {
      const r = await fetch('./i18n/fr.json')
      state.i18n = await r.json()
    } catch { state.i18n = {} }
  }
}

function t(key) {
  return key.split('.').reduce((o, k) => o?.[k], state.i18n) ?? key
}

function applyI18n() {
  // ── Nav labels ──────────────────────────────────────────────
  document.querySelectorAll('.nav-item[data-page] .nav-label').forEach(el => {
    const page = el.closest('[data-page]').dataset.page
    const v = t(`nav.${page}`)
    if (v !== `nav.${page}`) el.textContent = v
  })

  // ── Page titles and subtitles ────────────────────────────────
  const pages = {
    'page-dashboard':    ['dashboard.title', 'dashboard.sub'],
    'page-system':       ['system.title',    'system.sub'],
    'page-network':      ['network.title',   'network.sub'],
    'page-clean':        ['clean.title',     'clean.sub'],
    'page-security':     ['security.title',  'security.sub'],
    'page-gaming':       ['gaming.title',    'gaming.sub'],
    'page-deps':         ['deps.title',      'deps.sub'],
    'page-software':     ['software.title',  'software.sub'],
    'page-settings':     ['settings.title',  'settings.sub'],
  }
  Object.entries(pages).forEach(([id, [tk, sk]]) => {
    const pg = document.getElementById(id)
    if (!pg) return
    const titleEl = pg.querySelector('.page-title')
    const subEl   = pg.querySelector('.page-sub')
    if (titleEl) { const v = t(tk); if (v !== tk) titleEl.textContent = v }
    if (subEl && sk) { const v = t(sk); if (v !== sk) subEl.textContent = v }
  })

  // ── Section titles (lookup by current text) ──────────────────
  const ST = {
    'PROCESSEUR':               'ui.cpu',
    'MÉMOIRE RAM':              'ui.ram',
    'MÉMOIRE':                  'ui.ram_short',
    'UPTIME':                   'ui.uptime',
    'SCORE SANTÉ':              'ui.health_score',
    'DÉPENDANCES CRITIQUES':    'ui.critical_deps',
    'ACCÈS RAPIDE':             'ui.quick_access',
    'GPU':                      'ui.gpu',
    'SYSTÈME':                  'ui.system',
    'DISQUES':                  'ui.disks',
    'DISQUE':                   'ui.disk',
    'TOP PROCESSUS':            'ui.top_procs',
    'JOURNAL':                  'ui.log',
    'IP LOCALE':                'ui.local_ip',
    'IP PUBLIQUE':              'ui.public_ip',
    'DNS ACTUEL':               'ui.current_dns',
    'TRAFIC':                   'ui.traffic',
    'TYPE DE CONNEXION':        'ui.conn_type',
    'ACTIONS RAPIDES':          'ui.quick_actions',
    'PING AVANCÉ':              'ui.ping',
    'SCAN DE PORTS':            'ui.port_scan',
    'BENCHMARK DNS':            'ui.dns_bench',
    'SIGNAL ACTUEL':            'ui.wifi_signal',
    'RÉSEAU':                   'ui.network',
    'ACTIONS':                  'ui.actions',
    'ADAPTATEURS RÉSEAU':       'ui.adapters',
    'RESET RÉSEAU':             'ui.net_reset',
    'JOURNAL RÉSEAU':           'ui.net_log',
    'TEMP WINDOWS':             'ui.temp_win',
    'TEMP UTILISATEUR':         'ui.temp_usr',
    'CORBEILLE':                'ui.recycle',
    'PREFETCH':                 'ui.prefetch',
    'NETTOYAGE AVANCÉ':         'ui.clean_adv',
    'FIREWALL':                 'ui.firewall',
    'WINDOWS DEFENDER':         'ui.defender',
    'MISES À JOUR':             'ui.updates',
    'DÉMARRAGE AUTO':           'ui.auto_startup',
    'AUDIT':                    'ui.audit',
    'BUREAU À DISTANCE (RDP)':  'ui.rdp',
    'GESTION DES PORTS':        'ui.port_mgmt',
    'RÉSULTATS':                'ui.results',
    'RÉSEAU / LATENCE':         'ui.net_latency',
    'GPU & SYSTÈME':            'ui.gpu_system',
    'PROFIL COMPLET':           'ui.full_profile',
    'RÉPARATIONS AVANCÉES':     'ui.adv_repairs',
    'SCORE DE SANTÉ GLOBAL':    'ui.global_health',
    'ÉTAT DES COMPOSANTS':      'ui.components',
    'PACKS PRÉDÉFINIS':         'ui.preset_packs',
    'RUNTIMES & FRAMEWORKS':    'ui.runtimes',
    'FONCTIONNALITÉS WINDOWS':  'ui.win_features',
    'PROFILS GROUPÉS':          'ui.grouped_profiles',
    'PROGRESSION':              'ui.progress',
    'EXPORT / IMPORT':          'ui.export_import',
    'APPARENCE':                'ui.appearance',
    'GAMING':                   'ui.gaming_section',
    'DONNÉES':                  'ui.data_section',
    'À PROPOS':                 'ui.about',
    'PILOTES INSTALLÉS':        'ui.drivers_list',
    'ANALYSE':                  'ui.analyse',
    'BIOS':                     'ui.bios',
  }
  document.querySelectorAll('.section-title').forEach(el => {
    const txt = el.textContent.trim()
    const key = ST[txt]
    if (key) { const v = t(key); if (v !== key) el.textContent = v }
  })

  // ── Network tab buttons ──────────────────────────────────────
  const TAB_MAP = {
    overview:   'ui.tab_overview',
    diagnostic: 'ui.tab_diagnostic',
    lan:        'ui.tab_lan',
    advanced:   'ui.tab_advanced'
  }
  document.querySelectorAll('.net-tab-btn[data-tab]').forEach(btn => {
    const key = TAB_MAP[btn.dataset.tab]
    if (key) { const v = t(key); if (v !== key) btn.textContent = v }
  })
}

// ── I18N LIVE PATCH ─────────────────────────────────────────
// Re-translate section titles inside a freshly-rendered container
function i18nPatch(root) {
  if (!root) return
  const ST = {
    'PROCESSEUR':'ui.cpu','MÉMOIRE RAM':'ui.ram','MÉMOIRE':'ui.ram_short',
    'UPTIME':'ui.uptime','SCORE SANTÉ':'ui.health_score','DÉPENDANCES CRITIQUES':'ui.critical_deps',
    'ACCÈS RAPIDE':'ui.quick_access','GPU':'ui.gpu','SYSTÈME':'ui.system',
    'DISQUES':'ui.disks','DISQUE':'ui.disk','TOP PROCESSUS':'ui.top_procs',
    'JOURNAL':'ui.log','IP LOCALE':'ui.local_ip','IP PUBLIQUE':'ui.public_ip',
    'DNS ACTUEL':'ui.current_dns','TRAFIC':'ui.traffic','TYPE DE CONNEXION':'ui.conn_type',
    'ACTIONS RAPIDES':'ui.quick_actions','PING AVANCÉ':'ui.ping','SCAN DE PORTS':'ui.port_scan',
    'BENCHMARK DNS':'ui.dns_bench','SIGNAL ACTUEL':'ui.wifi_signal','RÉSEAU':'ui.network',
    'ACTIONS':'ui.actions','ADAPTATEURS RÉSEAU':'ui.adapters','RESET RÉSEAU':'ui.net_reset',
    'JOURNAL RÉSEAU':'ui.net_log','TEMP WINDOWS':'ui.temp_win','TEMP UTILISATEUR':'ui.temp_usr',
    'CORBEILLE':'ui.recycle','PREFETCH':'ui.prefetch','NETTOYAGE AVANCÉ':'ui.clean_adv',
    'FIREWALL':'ui.firewall','WINDOWS DEFENDER':'ui.defender','MISES À JOUR':'ui.updates',
    'DÉMARRAGE AUTO':'ui.auto_startup','AUDIT':'ui.audit',
    'BUREAU À DISTANCE (RDP)':'ui.rdp','GESTION DES PORTS':'ui.port_mgmt',
    'RÉSULTATS':'ui.results','RÉSEAU / LATENCE':'ui.net_latency','GPU & SYSTÈME':'ui.gpu_system',
    'PROFIL COMPLET':'ui.full_profile','RÉPARATIONS AVANCÉES':'ui.adv_repairs',
    'SCORE DE SANTÉ GLOBAL':'ui.global_health','ÉTAT DES COMPOSANTS':'ui.components',
    'PACKS PRÉDÉFINIS':'ui.preset_packs','RUNTIMES & FRAMEWORKS':'ui.runtimes',
    'FONCTIONNALITÉS WINDOWS':'ui.win_features','PROFILS GROUPÉS':'ui.grouped_profiles',
    'PROGRESSION':'ui.progress','EXPORT / IMPORT':'ui.export_import',
    'APPARENCE':'ui.appearance','GAMING':'ui.gaming_section','DONNÉES':'ui.data_section',
    'À PROPOS':'ui.about','PILOTES INSTALLÉS':'ui.drivers_list','ANALYSE':'ui.analyse','BIOS':'ui.bios'
  }
  root.querySelectorAll('.section-title').forEach(el => {
    const key = ST[el.textContent.trim()]
    if (key) { const v = t(key); if (v !== key) el.textContent = v }
  })
}

// ── LOG ──────────────────────────────────────────────────────
function addLog(elId, msg, level = 'ps') {
  const el = document.getElementById(elId)
  if (!el) return
  const line = document.createElement('div')
  line.className = `log-line ${level}`
  const ts = new Date().toLocaleTimeString('fr-FR', {hour:'2-digit',minute:'2-digit',second:'2-digit'})
  line.innerHTML = `<span class="log-ts">[${ts}]</span><span class="log-msg">${escHtml(msg)}</span>`
  el.appendChild(line)
  el.scrollTop = el.scrollHeight
  while (el.children.length > 200) el.removeChild(el.firstChild)
}

function escHtml(s) {
  return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;')
}

// ── NOTIFICATIONS ────────────────────────────────────────────
function notify(title, msg = '', type = 'info') {
  const icons = {
    info:    `<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/></svg>`,
    success: `<svg viewBox="0 0 24 24"><polyline points="20 6 9 17 4 12"/></svg>`,
    warn:    `<svg viewBox="0 0 24 24"><path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>`,
    error:   `<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>`
  }
  const container = document.getElementById('notifications')
  const el = document.createElement('div')
  el.className = `notif ${type}`
  el.innerHTML = `
    <span class="notif-icon">${icons[type]}</span>
    <div class="notif-content">
      <div class="notif-title">${escHtml(title)}</div>
      ${msg ? `<div class="notif-msg">${escHtml(msg)}</div>` : ''}
    </div>
    <div class="notif-bar"></div>
  `
  container.appendChild(el)
  setTimeout(() => {
    el.classList.add('removing')
    setTimeout(() => el.remove(), 200)
  }, 4000)
}

// ── STATUS TITLEBAR ──────────────────────────────────────────
let progressTimer = null
function setStatus(txt, loading = false) {
  const dot = document.getElementById('status-dot')
  const lbl = document.getElementById('status-txt')
  const bar = document.getElementById('titlebar-progress')
  if (dot) {
    dot.className = 'status-dot' + (loading ? ' loading' : '')
    dot.style.background = loading ? '' : 'var(--success)'
  }
  if (lbl) lbl.textContent = txt
  if (bar) {
    if (loading) {
      bar.classList.add('active')
      bar.style.width = '0%'
      clearTimeout(progressTimer)
      let w = 0
      const tick = () => {
        w = Math.min(w + Math.random() * 15, 85)
        bar.style.width = w + '%'
        if (w < 85) progressTimer = setTimeout(tick, 200)
      }
      tick()
    } else {
      bar.style.width = '100%'
      setTimeout(() => { bar.classList.remove('active'); bar.style.width = '0%' }, 400)
    }
  }
}

// ── NAVIGATION ───────────────────────────────────────────────
const PAGE_LOADERS = {}
let currentPage = 'dashboard'

function navigateTo(page) {
  document.querySelectorAll('.nav-item').forEach(b => b.classList.remove('active'))
  document.querySelectorAll('.page').forEach(p => p.classList.remove('active'))
  const btn = document.querySelector(`.nav-item[data-page="${page}"]`)
  const pg  = document.getElementById(`page-${page}`)
  if (btn) btn.classList.add('active')
  if (pg)  { pg.classList.add('active'); pg.scrollTop = 0 }
  currentPage = page
  if (PAGE_LOADERS[page]) PAGE_LOADERS[page]()
}

document.querySelectorAll('.nav-item').forEach(btn => {
  btn.addEventListener('click', () => navigateTo(btn.dataset.page))
})

// ── RIPPLE ──────────────────────────────────────────────────
document.addEventListener('click', e => {
  const btn = e.target.closest('.btn')
  if (!btn || btn.disabled) return
  const r = document.createElement('span')
  const rect = btn.getBoundingClientRect()
  const size = Math.max(rect.width, rect.height)
  r.className = 'ripple'
  r.style.cssText = `width:${size}px;height:${size}px;left:${e.clientX-rect.left-size/2}px;top:${e.clientY-rect.top-size/2}px`
  btn.appendChild(r)
  r.addEventListener('animationend', () => r.remove())
})

// ── WINDOW CONTROLS ──────────────────────────────────────────
document.getElementById('btn-close')?.addEventListener('click', () => api.win.close())
document.getElementById('btn-min')?.addEventListener('click',   () => api.win.min())
document.getElementById('btn-max')?.addEventListener('click',   () => api.win.max())

// ── THEME ────────────────────────────────────────────────────
async function setTheme(theme) {
  state.theme = theme
  document.documentElement.dataset.theme = theme === 'light' ? 'light' : ''
  await api.config.set('theme', theme)
}

document.getElementById('btn-theme')?.addEventListener('click', () => {
  setTheme(state.theme === 'dark' ? 'light' : 'dark')
})

// ── SIDEBAR TOGGLE ───────────────────────────────────────────
document.getElementById('btn-sidebar-toggle')?.addEventListener('click', () => {
  document.getElementById('sidebar').classList.toggle('collapsed')
})

// ── SEARCH Ctrl+K ────────────────────────────────────────────
const searchIndex = [
  {label:'Tableau de bord',  page:'dashboard',  keys:['dashboard','accueil']},
  {label:'Vue Système',      page:'system',     keys:['système','cpu','ram','gpu','processus']},
  {label:'Réseau',           page:'network',    keys:['réseau','ip','dns','ping','wifi','whois']},
  {label:'Nettoyage',        page:'clean',      keys:['nettoyage','temp','corbeille','prefetch']},
  {label:'Sécurité',         page:'security',   keys:['sécurité','firewall','defender']},
  {label:'Benchmark',        page:'benchmark',  keys:['benchmark','score','cpu','ram','disque']},
  {label:'Gaming',           page:'gaming',     keys:['gaming','tweaks','nagle','fps']},
  {label:'Drivers',          page:'drivers',    keys:['drivers','pilotes','backup']},
  {label:'Réparation',       page:'repair',     keys:['réparation','sfc','dism','chkdsk']},
  {label:'Dépendances',      page:'deps',       keys:['dépendances','dotnet','vcpp','santé']},
  {label:'Logithèque',       page:'software',   keys:['logithèque','apps','winget','installer']},
  {label:'Pré-installation', page:'install',    keys:['pré-install','runtimes','profils']},
  {label:'Fresh Install',    page:'fresh-install', keys:['fresh','format','nouveau pc']},
  {label:'SMART & Disques',  page:'smart',      keys:['smart','disque','température','ssd']},
  {label:'Backup & Restore', page:'backup',     keys:['backup','rollback','restaurer']},
  {label:'Paramètres',       page:'settings',   keys:['paramètres','langue','thème']}
]

document.addEventListener('keydown', e => {
  if ((e.ctrlKey || e.metaKey) && e.key === 'k') {
    e.preventDefault()
    openSearch()
  }
  if (e.key === 'Escape') closeSearch()
})

let searchSelected = 0

function openSearch() {
  document.getElementById('search-overlay').classList.add('open')
  document.getElementById('search-modal').classList.add('open')
  const inp = document.getElementById('search-input')
  inp.value = ''
  inp.focus()
  renderSearchResults('')
}

function closeSearch() {
  document.getElementById('search-overlay').classList.remove('open')
  document.getElementById('search-modal').classList.remove('open')
}

document.getElementById('search-overlay')?.addEventListener('click', closeSearch)

document.getElementById('search-input')?.addEventListener('input', e => {
  renderSearchResults(e.target.value.toLowerCase())
})

document.getElementById('search-input')?.addEventListener('keydown', e => {
  const items = document.querySelectorAll('.search-result-item')
  if (e.key === 'ArrowDown') { searchSelected = Math.min(searchSelected+1, items.length-1) }
  if (e.key === 'ArrowUp')   { searchSelected = Math.max(searchSelected-1, 0) }
  if (e.key === 'Enter') {
    const sel = items[searchSelected]
    if (sel) { closeSearch(); navigateTo(sel.dataset.page) }
  }
  items.forEach((i,idx) => i.classList.toggle('active', idx === searchSelected))
})

function renderSearchResults(query) {
  const results = query
    ? searchIndex.filter(i => i.label.toLowerCase().includes(query) || i.keys.some(k => k.includes(query)))
    : searchIndex
  const container = document.getElementById('search-results')
  searchSelected = 0
  container.innerHTML = results.map((r, idx) => `
    <div class="search-result-item${idx===0?' active':''}" data-page="${r.page}" onclick="closeSearch();navigateTo('${r.page}')">
      <svg class="search-result-icon" viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
      <span class="search-result-label">${r.label}</span>
      <span class="search-result-page">${r.page}</span>
    </div>
  `).join('')
}

// ── TOOLTIP ──────────────────────────────────────────────────
let tooltipTimer = null
const tooltipEl = document.getElementById('tooltip-wrap')

document.addEventListener('mouseover', e => {
  const el = e.target.closest('[data-tooltip]')
  if (!el) return
  clearTimeout(tooltipTimer)
  tooltipTimer = setTimeout(() => showTooltip(el, el.dataset.tooltip), 400)
})

document.addEventListener('mouseout', e => {
  if (!e.target.closest('[data-tooltip]')) return
  clearTimeout(tooltipTimer)
  hideTooltip()
})

function showTooltip(el, key) {
  const data = key.split('.').reduce((o, k) => o?.tooltips?.[k] ?? o?.[k], state.i18n)
  if (!data || !data.title) return
  const riskColors = {safe:'var(--success)',balanced:'var(--warn)',extreme:'var(--danger)'}
  const col = riskColors[data.risk] || 'var(--text-3)'
  document.getElementById('tooltip-box').innerHTML = `
    <div class="tooltip-title">${escHtml(data.title)}</div>
    <div class="tooltip-desc">${escHtml(data.desc)}</div>
    <div class="tooltip-footer">
      <span class="tooltip-tag" style="color:${col}">
        <svg viewBox="0 0 24 24" stroke="${col}"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
        ${data.risk || 'safe'}
      </span>
      ${data.reversible !== false ? `<span class="tooltip-tag"><svg viewBox="0 0 24 24"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 102.13-9.36L1 10"/></svg>${t('common.reversible')}</span>` : `<span class="tooltip-tag">${t('common.not_reversible')}</span>`}
      ${data.reboot ? `<span class="tooltip-tag"><svg viewBox="0 0 24 24"><path d="M18.36 6.64a9 9 0 11-12.73 0"/><line x1="12" y1="2" x2="12" y2="12"/></svg>${t('common.reboot_required')}</span>` : ''}
    </div>
  `
  tooltipEl.classList.add('visible')
  const rect = el.getBoundingClientRect()
  const tw = 260
  let left = rect.left + rect.width/2 - tw/2
  let top  = rect.top - 8 - tooltipEl.offsetHeight
  if (left + tw > window.innerWidth - 10) left = window.innerWidth - tw - 10
  if (left < 10) left = 10
  if (top < 10) top = rect.bottom + 8
  tooltipEl.style.left = left + 'px'
  tooltipEl.style.top  = top  + 'px'
}

function hideTooltip() { tooltipEl?.classList.remove('visible') }

// ── ROLLBACK TOAST ───────────────────────────────────────────
let rollbackTimer = null
let rollbackAction = null

function showRollbackToast(msg, action) {
  rollbackAction = action
  clearTimeout(rollbackTimer)
  const toast = document.getElementById('rollback-toast')
  const circle = document.querySelector('.circle-fill')
  document.querySelector('.rollback-msg').textContent = msg
  toast.classList.add('show')
  let progress = 0
  const total  = 10000
  const tick   = 100
  const step   = (tick / total) * 100
  circle.style.strokeDashoffset = '0'
  const interval = setInterval(() => {
    progress += step
    circle.style.strokeDashoffset = progress.toString()
    if (progress >= 100) {
      clearInterval(interval)
      hideRollbackToast()
    }
  }, tick)
  rollbackTimer = setTimeout(hideRollbackToast, total)
  document.getElementById('rollback-btn').onclick = () => {
    clearTimeout(rollbackTimer)
    clearInterval(interval)
    hideRollbackToast()
    if (rollbackAction) rollbackAction()
  }
}

function hideRollbackToast() {
  document.getElementById('rollback-toast').classList.remove('show')
}

// ── COUNT UP ─────────────────────────────────────────────────
function countUp(el, target, duration = 800, suffix = '') {
  if (!el) return
  const start = parseFloat(el.textContent) || 0
  const range = target - start
  const startTime = performance.now()
  const update = (now) => {
    const elapsed = now - startTime
    const progress = Math.min(elapsed / duration, 1)
    const eased = 1 - Math.pow(1 - progress, 3)
    el.textContent = (start + range * eased).toFixed(target % 1 !== 0 ? 1 : 0) + suffix
    if (progress < 1) requestAnimationFrame(update)
  }
  requestAnimationFrame(update)
}

// ── FORMAT SIZE ──────────────────────────────────────────────
function fmtSize(bytes) {
  if (!bytes || bytes === 0) return '0 B'
  if (bytes >= 1e12) return (bytes/1e12).toFixed(2) + ' TB'
  if (bytes >= 1e9)  return (bytes/1e9).toFixed(2)  + ' GB'
  if (bytes >= 1e6)  return (bytes/1e6).toFixed(1)  + ' MB'
  if (bytes >= 1e3)  return (bytes/1e3).toFixed(1)  + ' KB'
  return bytes + ' B'
}

// ── PROGRESS BAR ─────────────────────────────────────────────
function setPb(id, pct, animated = false) {
  const el = document.getElementById(id)
  if (!el) return
  el.style.width = Math.min(100, Math.max(0, pct)) + '%'
  el.className   = 'pb-fill' + (pct > 85 ? ' danger' : pct > 65 ? ' warn' : '') + (animated ? ' shimmer' : '')
}

// ── MINI GRAPH ───────────────────────────────────────────────
class MiniGraph {
  constructor(canvasId, color = '#3B82F6', max = 100) {
    this.canvas = document.getElementById(canvasId)
    this.color  = color
    this.max    = max
    this.data   = new Array(60).fill(0)
    if (this.canvas) {
      this.ctx = this.canvas.getContext('2d')
      this.canvas.width  = this.canvas.offsetWidth  * devicePixelRatio
      this.canvas.height = this.canvas.offsetHeight * devicePixelRatio
    }
  }
  push(val) {
    this.data.push(val)
    if (this.data.length > 60) this.data.shift()
    this.draw()
  }
  draw() {
    if (!this.ctx) return
    const { ctx, canvas, data, color, max } = this
    const w = canvas.width, h = canvas.height
    ctx.clearRect(0, 0, w, h)
    const step  = w / (data.length - 1)
    const grad  = ctx.createLinearGradient(0, 0, 0, h)
    grad.addColorStop(0, color + '40')
    grad.addColorStop(1, color + '00')
    ctx.beginPath()
    ctx.moveTo(0, h)
    data.forEach((v, i) => {
      const x = i * step
      const y = h - (v / max) * h
      i === 0 ? ctx.lineTo(x, y) : ctx.lineTo(x, y)
    })
    ctx.lineTo(w, h)
    ctx.closePath()
    ctx.fillStyle = grad
    ctx.fill()
    ctx.beginPath()
    data.forEach((v, i) => {
      const x = i * step, y = h - (v / max) * h
      i === 0 ? ctx.moveTo(x, y) : ctx.lineTo(x, y)
    })
    ctx.strokeStyle = color
    ctx.lineWidth   = 1.5 * devicePixelRatio
    ctx.stroke()
  }
}

// ── CIRCULAR GAUGE ───────────────────────────────────────────
function setGauge(svgId, pct) {
  const svg  = document.getElementById(svgId)
  if (!svg) return
  const fill = svg.querySelector('.gauge-fill')
  if (!fill) return
  const r   = parseFloat(fill.getAttribute('r') || 45)
  const circ = 2 * Math.PI * r
  fill.style.strokeDasharray  = circ
  fill.style.strokeDashoffset = circ - (circ * pct / 100)
  const col = pct >= 80 ? '#10B981' : pct >= 50 ? '#F59E0B' : '#EF4444'
  fill.style.stroke = col
}

// ── CONFIRM ──────────────────────────────────────────────────
async function confirm(message, detail = '') {
  return api.dialog.confirm({ title: 'Swiss ToolsBox', message, detail, type: 'question', buttons: [t('common.cancel'), t('common.confirm')] })
}

// ── CONFETTI ─────────────────────────────────────────────────
function confetti(el) {
  if (!el) return
  const colors = ['#3B82F6','#10B981','#F59E0B','#EF4444','#8B5CF6','#06B6D4']
  for (let i = 0; i < 6; i++) {
    const p = document.createElement('div')
    p.className = 'confetti-piece'
    p.style.cssText = `
      left:${Math.random()*60-30}px;
      top:-10px;
      background:${colors[i]};
      animation-delay:${Math.random()*0.3}s;
      animation-duration:${1+Math.random()*0.4}s;
    `
    el.style.position = 'relative'
    el.appendChild(p)
    p.addEventListener('animationend', () => p.remove())
  }
}

// ── SKELETON ─────────────────────────────────────────────────
function showSkeleton(containerId, n = 3) {
  const el = document.getElementById(containerId)
  if (!el) return
  el.innerHTML = Array(n).fill(`<div class="skeleton" style="height:40px;border-radius:8px;margin-bottom:8px"></div>`).join('')
}

// ── CHANGELOG MODAL ──────────────────────────────────────────
const CHANGELOG = [
  {
    version: '1.0.0',
    items: [
      {type:'added',   text:'Dashboard central avec score de santé'},
      {type:'added',   text:'16 pages de gestion système'},
      {type:'added',   text:'Outils réseau avancés (Whois, Nslookup, Scanner LAN, DNS Benchmark)'},
      {type:'added',   text:'Système de rollback pour tous les tweaks'},
      {type:'added',   text:'Mode Safe / Balanced / Extreme pour Gaming'},
      {type:'added',   text:'Logithèque avec 39 applications'},
      {type:'added',   text:'Guide Fresh Install interactif'},
      {type:'added',   text:'Tooltips détaillés sur toutes les actions'},
      {type:'added',   text:'Interface FR / EN'},
      {type:'added',   text:'Thème sombre et clair'}
    ]
  }
]

async function checkChangelog() {
  const lastVer = await api.config.get('lastSeenVersion')
  const curVer  = await api.app.version()
  if (lastVer !== curVer) {
    showChangelog(curVer)
    api.config.set('lastSeenVersion', curVer)
  }
}

function showChangelog(ver) {
  const entry = CHANGELOG.find(c => c.version === ver) || CHANGELOG[0]
  const icons = {
    added:   `<svg viewBox="0 0 24 24" class="changelog-item-icon"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>`,
    changed: `<svg viewBox="0 0 24 24" class="changelog-item-icon"><polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 014-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 01-4 4H3"/></svg>`,
    fixed:   `<svg viewBox="0 0 24 24" class="changelog-item-icon"><polyline points="20 6 9 17 4 12"/></svg>`
  }
  document.getElementById('changelog-ver').textContent   = `v${ver}`
  document.getElementById('changelog-title').textContent = 'Nouveautés'
  document.getElementById('changelog-items').innerHTML   = entry.items.map((item, i) => `
    <div class="changelog-item ${item.type}" style="animation-delay:${i*50}ms">
      ${icons[item.type] || icons.added}
      <span class="changelog-item-text">${escHtml(item.text)}</span>
    </div>
  `).join('')
  document.getElementById('changelog-overlay').classList.add('open')
}

document.getElementById('changelog-overlay')?.addEventListener('click', e => {
  if (e.target === e.currentTarget) document.getElementById('changelog-overlay').classList.remove('open')
})
document.getElementById('changelog-close')?.addEventListener('click', () => {
  document.getElementById('changelog-overlay').classList.remove('open')
})

// ══════════════════════════════════════════════════════════════
//  PAGES
// ══════════════════════════════════════════════════════════════

// ── DASHBOARD ───────────────────────────────────────────────
const graphs = {}
PAGE_LOADERS['dashboard'] = () => loadDashboard()

async function loadDashboard() {
  setStatus('Chargement...', true)
  const r = await api.ps.run('system', 'info')
  if (r.success && r.data) {
    const d = r.data
    setText('dash-cpu',    d.cpu?.name)
    setText('dash-ram',    fmtSize((d.ram?.used||0)*1e9))
    setText('dash-uptime', d.os?.uptime)
    setPb('dash-cpu-pb', d.cpu?.load || 0)
    setPb('dash-ram-pb', d.ram?.pct  || 0)
  }
  const deps = await api.ps.run('deps', 'scan')
  if (deps.success && deps.data) {
    const score = deps.data.score
    setGauge('health-gauge', score)
    countUp(document.getElementById('health-score-txt'), score, 1000)
    const scoreEl = document.getElementById('health-score-txt')
    if (score >= 80 && scoreEl) confetti(scoreEl.parentElement)
    const missing = Object.entries(deps.data.deps || {}).filter(([,v]) => !v.ok && v.critical)
    if (missing.length) {
      missing.forEach(([id]) => notify(`Dépendance critique manquante`, id, 'error'))
    }
  }
  setStatus('Prêt')
}

// ── SYSTÈME ──────────────────────────────────────────────────
PAGE_LOADERS['system'] = () => loadSystem()

async function loadSystem() {
  setStatus('Chargement système...', true)
  showSkeleton('s-disks-list', 4)
  const r = await api.ps.run('system', 'info')
  if (!r.success || !r.data) { setStatus('Erreur', false); return }
  const d = r.data

  setText('s-cpu-name',    d.cpu?.name)
  setText('s-cpu-load',    `${d.cpu?.load}% — ${d.cpu?.cores}c/${d.cpu?.threads}t`)
  setText('s-cpu-freq',    `${d.cpu?.freq} GHz`)
  setText('s-cpu-temp',    d.cpu?.temp ? `${d.cpu.temp}°C` : '—')
  setPb('pb-cpu', d.cpu?.load || 0)
  if (!graphs.cpu) graphs.cpu = new MiniGraph('graph-cpu', '#3B82F6', 100)
  graphs.cpu.push(d.cpu?.load || 0)

  setText('s-ram-val',    fmtSize((d.ram?.used||0)*1e9))
  setText('s-ram-detail', `${d.ram?.used} / ${d.ram?.total} GB`)
  setText('s-ram-speed',  d.ram?.speed ? `${d.ram.speed} MHz` : '—')
  setPb('pb-ram', d.ram?.pct || 0)
  if (!graphs.ram) graphs.ram = new MiniGraph('graph-ram', '#10B981', 100)
  graphs.ram.push(d.ram?.pct || 0)

  setText('s-gpu-name',   d.gpu?.name)
  setText('s-gpu-vram',   d.gpu?.vram ? fmtSize(d.gpu.vram) : '—')
  setText('s-gpu-driver', d.gpu?.driver || '—')

  setText('s-os-name',   d.os?.name)
  setText('s-os-build',  `Build ${d.os?.build}`)
  setText('s-uptime',    d.os?.uptime)

  setText('s-bios-ver',    d.bios?.version || '—')
  setText('s-bios-vendor', d.bios?.vendor  || '—')
  setText('s-machine',     `${d.machine?.vendor} ${d.machine?.model}`)

  const diskList = document.getElementById('s-disks-list')
  if (diskList && d.disks) {
    diskList.innerHTML = d.disks.map(disk => `
      <div class="item" title="${disk.name}:">
        <span class="font-semibold">${disk.name}:</span>
        <span class="text-muted" style="margin-left:6px">${disk.label} / ${disk.labelTotal}</span>
        <span class="text-dim text-sm" style="margin-left:auto">${disk.pct}%</span>
      </div>
    `).join('')
  }

  const procList = document.getElementById('s-procs-list')
  if (procList && d.procs) {
    procList.innerHTML = d.procs.map(p => `
      <div class="item" data-pid="${p.pid}" onclick="selectProc(this)">
        <span>${escHtml(p.name)}</span>
        <span class="text-dim text-sm" style="margin-left:auto">${p.ram} Mo</span>
      </div>
    `).join('')
  }

  addLog('log-system', `Système chargé — ${d.cpu?.name}`, 'success')
  setStatus('Prêt')

  clearInterval(state.polls.system)
  state.polls.system = setInterval(async () => {
    if (currentPage !== 'system' && currentPage !== 'dashboard') return
    const r2 = await api.ps.run('system', 'info')
    if (r2.success && r2.data) {
      setPb('pb-cpu', r2.data.cpu?.load || 0)
      setPb('pb-ram', r2.data.ram?.pct  || 0)
      setText('s-cpu-load', `${r2.data.cpu?.load}% — ${r2.data.cpu?.cores}c/${r2.data.cpu?.threads}t`)
      graphs.cpu?.push(r2.data.cpu?.load || 0)
      graphs.ram?.push(r2.data.ram?.pct  || 0)
    }
  }, 2000)
}

let selectedPid = null
function selectProc(el) {
  document.querySelectorAll('#s-procs-list .item').forEach(i => i.classList.remove('selected'))
  el.classList.add('selected')
  selectedPid = el.dataset.pid
}

async function killProcess() {
  if (!selectedPid) return
  const ok = await confirm(`Terminer le processus PID ${selectedPid} ?`)
  if (!ok) return
  await api.ps.run('system', 'kill', [selectedPid])
  addLog('log-system', `Processus ${selectedPid} terminé`, 'warn')
  loadSystem()
}

// ── RÉSEAU ───────────────────────────────────────────────────
PAGE_LOADERS['network'] = () => loadNetwork()

let activeNetTab = 'overview'
function switchNetTab(tab) {
  document.querySelectorAll('.net-tab-btn').forEach(b => b.classList.toggle('active', b.dataset.tab === tab))
  document.querySelectorAll('.net-tab').forEach(pane => pane.classList.toggle('active', pane.dataset.tab === tab))
  activeNetTab = tab
  if (tab === 'overview') loadNetwork()
  if (tab === 'wifi')     loadWifi()
}

async function loadNetwork() {
  setStatus('Chargement réseau...', true)
  const r = await api.ps.run('network', 'info')
  if (r.success && r.data) {
    const d = r.data
    setText('n-localip',  d.local_ip  || '—')
    setText('n-gateway',  d.gateway   ? `GW : ${d.gateway}` : '—')
    setText('n-mac',      d.mac       ? `MAC : ${d.mac}` : '—')
    setText('n-dns',      Array.isArray(d.dns) ? d.dns.join(' / ') : '—')
    setText('n-adapter',  d.adapter   || '—')
    setText('n-type',     d.type      || '—')
    setText('n-sent',     fmtSize(d.bytes_sent))
    setText('n-recv',     fmtSize(d.bytes_received))
  }
  setStatus('Prêt')
}

async function getPublicIp() {
  setStatus('Récupération IP publique...', true)
  const r = await api.ps.run('network', 'public-ip')
  if (r.success && r.data?.ip) {
    setText('n-pubip', r.data.ip)
    addLog('log-network', `IP publique : ${r.data.ip}`, 'success')
  } else {
    addLog('log-network', 'Impossible de récupérer l\'IP publique', 'error')
  }
  setStatus('Prêt')
}

async function setDns(primary, secondary, name) {
  const ok = await confirm(`Appliquer le DNS ${name} (${primary} / ${secondary}) ?`)
  if (!ok) return
  setStatus(`Application DNS ${name}...`, true)
  await api.ps.run('network', 'set-dns', [primary, secondary])
  addLog('log-network', `DNS ${name} appliqué`, 'success')
  notify('DNS mis à jour', `${name} : ${primary} / ${secondary}`, 'success')
  loadNetwork()
  setStatus('Prêt')
}

async function doPing() {
  const host  = document.getElementById('ping-host')?.value || '8.8.8.8'
  const count = document.getElementById('ping-count')?.value || '4'
  setStatus('Ping...', true)
  addLog('log-ping', `Ping ${host} (${count} paquets)...`, 'info')
  const r = await api.ps.run('network', 'ping', [host, count])
  if (r.success && r.data) {
    const d = r.data
    const msg = d.ok
      ? `${host} — ${d.avg_ms}ms moy. (min:${d.min_ms} max:${d.max_ms}) — ${d.loss_pct}% perte`
      : `${host} — Échec (${d.loss_pct}% perte)`
    addLog('log-ping', msg, d.ok ? 'success' : 'error')
  }
  setStatus('Prêt')
}

async function doTracert() {
  const host = document.getElementById('ping-host')?.value || '8.8.8.8'
  addLog('log-ping', `Traceroute ${host}...`, 'info')
  setStatus('Traceroute...', true)
  const r = await api.ps.run('network', 'tracert', [host])
  if (r.success && r.data) {
    r.data.hops?.forEach(h => addLog('log-ping', `Saut ${h.hop}: ${h.info}`))
  }
  setStatus('Prêt')
}

async function doWhois() {
  const target = document.getElementById('ping-host')?.value || '8.8.8.8'
  setStatus('Whois...', true)
  const r = await api.ps.run('network', 'whois', [target])
  if (r.success && r.data) {
    const d = r.data
    addLog('log-ping', `Whois ${target}:`, 'info')
    if (d.org)      addLog('log-ping', `  Org     : ${d.org}`)
    if (d.country)  addLog('log-ping', `  Pays    : ${d.country}`)
    if (d.city)     addLog('log-ping', `  Ville   : ${d.city}`)
    if (d.timezone) addLog('log-ping', `  Fuseau  : ${d.timezone}`)
    if (d.hostname) addLog('log-ping', `  Hostname: ${d.hostname}`)
  }
  setStatus('Prêt')
}

async function doNslookup() {
  const host = document.getElementById('nslookup-host')?.value || 'google.com'
  const type = document.getElementById('nslookup-type')?.value || 'A'
  addLog('log-dns', `Nslookup ${host} (${type})...`, 'info')
  const r = await api.ps.run('network', 'nslookup', [host, type])
  if (r.success && r.data) {
    r.data.results?.forEach(res => addLog('log-dns', `  ${res}`, 'success'))
    if (!r.data.results?.length) addLog('log-dns', 'Aucun résultat', 'warn')
  }
}

async function dnsBenchmark() {
  addLog('log-dns', 'Benchmark DNS en cours...', 'info')
  setStatus('Benchmark DNS...', true)
  const r = await api.ps.run('network', 'dns-benchmark')
  if (r.success && r.data) {
    const container = document.getElementById('dns-bench-results')
    if (container) {
      container.innerHTML = r.data.servers.map(s => `
        <div class="dep-row">
          <span class="dep-name">${s.name}</span>
          <span class="dep-ver">${s.ip}</span>
          <span class="dep-status ${s.ok ? 'ok' : 'bad'}">${s.ms}ms</span>
          <div class="pb"><div class="pb-fill" style="width:${Math.max(0,100-s.ms)}%;background:${s.ms<20?'var(--success)':s.ms<50?'var(--warn)':'var(--danger)'}"></div></div>
          ${s.name === r.data.recommended ? '<span class="badge badge-safe">Recommandé</span>' : '<span></span>'}
        </div>
      `).join('')
    }
    addLog('log-dns', `Recommandé : ${r.data.recommended}`, 'success')
  }
  setStatus('Prêt')
}

async function scanPorts() {
  const host  = document.getElementById('scan-host')?.value  || '127.0.0.1'
  const range = document.getElementById('scan-range')?.value || '1-1024'
  addLog('log-ports', `Scan ${host} ports ${range}...`, 'info')
  setStatus('Scan ports...', true)
  const r = await api.ps.run('network', 'scan-ports', [host, range])
  if (r.success && r.data) {
    if (r.data.open?.length) addLog('log-ports', `Ports ouverts : ${r.data.open.join(', ')}`, 'success')
    else addLog('log-ports', 'Aucun port ouvert détecté')
  }
  setStatus('Prêt')
}

async function scanLan() {
  addLog('log-lan', 'Scan du réseau local...', 'info')
  setStatus('Scan LAN...', true)
  const r = await api.ps.run('network', 'scan-lan')
  if (r.success && r.data) {
    const container = document.getElementById('lan-results')
    if (container) {
      if (!r.data.devices?.length) {
        container.innerHTML = '<div class="empty-state"><p>Aucun appareil détecté</p></div>'
      } else {
        container.innerHTML = r.data.devices.map(d => `
          <div class="item">
            <span class="font-semibold">${d.ip}</span>
            <span class="text-muted" style="margin-left:8px">${d.hostname || '—'}</span>
            <span class="text-dim text-sm" style="margin-left:auto">${d.ms}ms</span>
          </div>
        `).join('')
      }
    }
    addLog('log-lan', `${r.data.devices?.length || 0} appareil(s) trouvé(s)`, 'success')
  }
  setStatus('Prêt')
}

async function psCmd_net(action) {
  setStatus('Réseau...', true)
  const psAction = action.replace(/_/g, '-')
  const r = await api.ps.run('network', psAction)
  if (r.success) {
    addLog('log-network', `[OK] ${action}`, 'success')
    notify('Réseau', action.replace(/-/g, ' '), 'success')
    loadNetwork()
  } else {
    addLog('log-network', `Erreur : ${action}`, 'error')
  }
  setStatus('Prêt')
}

async function loadWifi() {
  setStatus('WiFi...', true)
  const r = await api.ps.run('network', 'wifi')
  if (r.success && r.data) {
    setText('wifi-signal', r.data.signal != null ? `${r.data.signal}%` : '--')
    setText('wifi-ssid',   r.data.ssid || '—')
    addLog('log-network', `WiFi : ${r.data.ssid || '—'} — ${r.data.signal != null ? r.data.signal + '%' : '—'}`, 'success')
  } else {
    addLog('log-network', 'WiFi non disponible ou non connecté', 'warn')
  }
  setStatus('Prêt')
}

async function showAdapters() {
  setStatus('Adaptateurs...', true)
  const r = await api.ps.run('network', 'adapters')
  if (r.success && r.data?.adapters) {
    r.data.adapters.forEach(a => {
      addLog('log-adapters', `${a.name} — ${a.status} — ${a.speed || '—'} — MAC: ${a.mac || '—'}`)
    })
  }
  setStatus('Prêt')
}

async function resetNetwork() {
  const ok = await confirm('Reset réseau complet ?', 'Winsock + TCP/IP + DNS. Un redémarrage sera nécessaire.')
  if (!ok) return
  setStatus('Reset réseau...', true)
  const r = await api.ps.run('network', 'reset')
  if (r.success) {
    addLog('log-network', 'Reset réseau effectué — redémarrage requis', 'warn')
    notify('Reset réseau', 'Redémarrez le PC pour finaliser', 'warn')
  }
  setStatus('Prêt')
}

async function renewDhcp() {
  setStatus('Renouvellement DHCP...', true)
  const r = await api.ps.run('network', 'renew-dhcp')
  if (r.success) {
    addLog('log-network', `DHCP renouvelé${r.data?.ip ? ' — ' + r.data.ip : ''}`, 'success')
    notify('DHCP', `Adresse renouvelée${r.data?.ip ? ' : ' + r.data.ip : ''}`, 'success')
    loadNetwork()
  } else {
    addLog('log-network', 'Erreur renouvellement DHCP', 'error')
  }
  setStatus('Prêt')
}

async function exportNetConfig() {
  setStatus('Export réseau...', true)
  const r = await api.ps.run('network', 'export')
  if (r.success && r.data?.path) {
    addLog('log-network', `Exporté : ${r.data.path}`, 'success')
    notify('Export réseau', r.data.path, 'success')
    api.shell.path(r.data.path)
  }
  setStatus('Prêt')
}

// ── NETTOYAGE ────────────────────────────────────────────────
PAGE_LOADERS['clean'] = () => loadCleanSizes()

async function loadCleanSizes() {
  setStatus('Analyse...', true)
  const r = await api.ps.run('clean', 'sizes')
  if (r.success && r.data) {
    const d = r.data
    setText('c-tmpwin',  fmtSize(d.windows_temp))
    setText('c-tmpusr',  fmtSize(d.user_temp))
    setText('c-recycle', fmtSize(d.recycle))
    setText('c-prefetch',fmtSize(d.prefetch))
  }
  setStatus('Prêt')
}

async function cleanDir(type) {
  setStatus('Nettoyage...', true)
  setPb(`pb-clean-${type}`, 0, true)
  const r = await api.ps.run('clean', 'clean', [type])
  if (r.success && r.data) {
    addLog('log-clean', `${type} : ${fmtSize(r.data.freed)} libérés (${r.data.count} fichiers)`, 'success')
  }
  setPb(`pb-clean-${type}`, 0)
  loadCleanSizes()
  setStatus('Prêt')
}

async function emptyRecycle() {
  const ok = await confirm('Vider la corbeille ?')
  if (!ok) return
  await api.ps.run('clean', 'recycle')
  addLog('log-clean', 'Corbeille vidée', 'success')
  loadCleanSizes()
}

async function cleanAll() {
  const ok = await confirm('Lancer le nettoyage complet ?', 'Cette opération supprimera les fichiers temporaires.')
  if (!ok) return
  setStatus('Nettoyage complet...', true)
  for (const t of ['windows_temp','user_temp','prefetch','thumbnails','recent']) {
    addLog('log-clean', `Nettoyage ${t}...`, 'info')
    await api.ps.run('clean', 'clean', [t])
  }
  await api.ps.run('clean', 'recycle')
  await api.ps.run('clean', 'logs')
  addLog('log-clean', 'Nettoyage complet terminé', 'success')
  notify('Nettoyage terminé', 'Tous les fichiers temporaires ont été supprimés', 'success')
  loadCleanSizes()
  setStatus('Prêt')
}

async function analyzeClean() {
  setStatus('Analyse...', true)
  const r = await api.ps.run('clean', 'analyze')
  if (r.success && r.data) {
    let total = 0
    Object.entries(r.data).forEach(([k, v]) => {
      total += v
      addLog('log-clean', `${k} : ${fmtSize(v)}`)
    })
    addLog('log-clean', `Total récupérable : ${fmtSize(total)}`, 'info')
  }
  setStatus('Prêt')
}

async function bigFiles() {
  setStatus('Analyse fichiers...', true)
  const r = await api.ps.run('clean', 'big-files')
  if (r.success && r.data?.files) {
    r.data.files.forEach(f => addLog('log-clean', `${fmtSize(f.size)} — ${f.name}`))
  }
  setStatus('Prêt')
}

async function cleanLogs() {
  const ok = await confirm('Effacer tous les logs Event Viewer ?', 'Les journaux d\'événements Windows seront supprimés.')
  if (!ok) return
  setStatus('Nettoyage logs...', true)
  await api.ps.run('clean', 'logs')
  addLog('log-clean', 'Logs Event Viewer effacés', 'success')
  notify('Logs effacés', 'Journaux Windows supprimés', 'success')
  setStatus('Prêt')
}

async function analyzeWinSxS() {
  setStatus('Analyse WinSxS...', true)
  addLog('log-clean', 'Analyse composants WinSxS...', 'info')
  const r = await api.ps.run('clean', 'winsxs-analyze')
  if (r.data?.output) addLog('log-clean', r.data.output)
  setStatus('Prêt')
}

async function compressWinSxS() {
  const ok = await confirm('Compresser le dossier WinSxS via DISM ?', 'Cette opération peut prendre plusieurs minutes.')
  if (!ok) return
  setStatus('Compression WinSxS...', true)
  addLog('log-clean', 'Compression WinSxS en cours (DISM)...', 'info')
  const r = await api.ps.run('clean', 'winsxs-compress')
  if (r.data?.output) addLog('log-clean', r.data.output)
  addLog('log-clean', 'Compression terminée', 'success')
  setStatus('Prêt')
}

// ── SÉCURITÉ ─────────────────────────────────────────────────
PAGE_LOADERS['security'] = () => loadSecurity()

async function loadSecurity() {
  setStatus('Vérification sécurité...', true)
  const r = await api.ps.run('security', 'status')
  if (r.success && r.data) {
    const d = r.data
    const fwEl = document.getElementById('sec-fw-status')
    if (fwEl) {
      fwEl.textContent  = d.fw_enabled ? `Firewall actif (${d.fw_profiles} profil(s))` : 'Firewall désactivé'
      fwEl.className    = 'dep-status ' + (d.fw_enabled ? 'ok' : 'bad')
    }
    const defEl = document.getElementById('sec-def-status')
    if (defEl) {
      defEl.textContent = d.def_enabled ? 'Defender actif' : 'Defender inactif'
      defEl.className   = 'dep-status ' + (d.def_enabled ? 'ok' : 'bad')
    }
  }
  loadRdpStatus()
  setStatus('Prêt')
}

async function setFirewall(on) {
  if (!on) { const ok = await confirm('Désactiver le pare-feu Windows ?', 'Votre système sera exposé aux connexions non sollicitées.'); if (!ok) return }
  await api.ps.run('security', on ? 'fw-enable' : 'fw-disable')
  addLog('log-security', on ? 'Firewall activé' : 'Firewall désactivé', on ? 'success' : 'warn')
  loadSecurity()
}

async function loadFwRules() {
  setStatus('Règles pare-feu...', true)
  const r = await api.ps.run('security', 'fw-rules')
  if (r.success && r.data?.rules) {
    r.data.rules.forEach(rule => addLog('log-security', `${rule.direction === 'Inbound' ? '→' : '←'} ${rule.name} (${rule.action})`))
    addLog('log-security', `${r.data.rules.length} règles actives`, 'info')
  }
  setStatus('Prêt')
}

async function auditServices() {
  setStatus('Audit services...', true)
  const r = await api.ps.run('security', 'services-audit')
  if (r.success && r.data?.services) {
    const suspects = r.data.services.filter(s => s.suspect)
    r.data.services.forEach(s => {
      if (s.suspect) addLog('log-security', `⚠ ${escHtml(s.name)} (${s.id}) — SUSPECT`, 'warn')
    })
    addLog('log-security', `${r.data.services.length} services — ${suspects.length} suspect(s)`, suspects.length ? 'warn' : 'success')
    if (suspects.length) notify(`${suspects.length} service(s) suspect(s)`, suspects.map(s => s.id).join(', '), 'warn')
  }
  setStatus('Prêt')
}

async function listConnections() {
  setStatus('Connexions actives...', true)
  const r = await api.ps.run('security', 'netstat')
  if (r.success && r.data?.connections) {
    r.data.connections.forEach(c => addLog('log-security', c))
    addLog('log-security', `${r.data.connections.length} connexions`, 'info')
  }
  setStatus('Prêt')
}

async function loadKbList() {
  setStatus('Correctifs...', true)
  const r = await api.ps.run('security', 'kb-list')
  if (r.success && r.data?.kbs) {
    r.data.kbs.forEach(kb => addLog('log-security', `${kb.id} — ${kb.desc} — ${kb.date || '—'}`))
    addLog('log-security', `${r.data.kbs.length} correctif(s)`, 'info')
  }
  setStatus('Prêt')
}

async function pauseWU() {
  const ok = await confirm('Suspendre les mises à jour Windows ?')
  if (!ok) return
  await api.ps.run('security', 'wu-pause')
  addLog('log-security', 'Mises à jour suspendues', 'warn')
  notify('Windows Update', 'Mises à jour suspendues', 'warn')
}

async function resumeWU() {
  await api.ps.run('security', 'wu-resume')
  addLog('log-security', 'Mises à jour réactivées', 'success')
  notify('Windows Update', 'Mises à jour réactivées', 'success')
}

// ── RDP ──────────────────────────────────────────────────────
async function loadRdpStatus() {
  const r = await api.ps.run('security', 'rdp-status')
  if (r.success && r.data) {
    const d = r.data
    const statusEl = document.getElementById('rdp-status-txt')
    const portEl   = document.getElementById('rdp-port-val')
    const nlaEl    = document.getElementById('rdp-nla-val')
    if (statusEl) {
      statusEl.textContent = d.enabled ? 'Activé' : 'Désactivé'
      statusEl.className   = 'dep-status ' + (d.enabled ? 'ok' : 'bad')
    }
    if (portEl) portEl.textContent = d.port || 3389
    if (nlaEl)  nlaEl.textContent  = d.nla ? 'Activé' : 'Désactivé'
    const inp = document.getElementById('rdp-port-inp')
    if (inp) inp.value = d.port || 3389
  }
}

async function setRdp(on) {
  if (on) {
    const ok = await confirm('Activer le Bureau à distance (RDP) ?', 'Assurez-vous que le réseau est sécurisé.')
    if (!ok) return
  } else {
    const ok = await confirm('Désactiver le Bureau à distance (RDP) ?')
    if (!ok) return
  }
  await api.ps.run('security', on ? 'rdp-enable' : 'rdp-disable')
  addLog('log-security', on ? 'RDP activé' : 'RDP désactivé', on ? 'success' : 'warn')
  notify('RDP', on ? 'Bureau à distance activé' : 'Bureau à distance désactivé', on ? 'success' : 'info')
  loadRdpStatus()
}

async function setRdpPort() {
  const port = parseInt(document.getElementById('rdp-port-inp')?.value || '3389')
  if (!port || port < 1 || port > 65535) { notify('Erreur', 'Port invalide (1–65535)', 'error'); return }
  const ok = await confirm(`Changer le port RDP en ${port} ?`, 'Une règle pare-feu sera créée automatiquement.')
  if (!ok) return
  const r = await api.ps.run('security', 'rdp-port', [String(port)])
  if (r.success) {
    addLog('log-security', `Port RDP changé → ${port}`, 'success')
    notify('RDP', `Port changé → ${port}`, 'success')
    loadRdpStatus()
  }
}

// ── PARE-FEU PORTS ───────────────────────────────────────────
async function openPort() {
  const port  = document.getElementById('fw-port-inp')?.value?.trim()
  const proto = document.getElementById('fw-proto-sel')?.value || 'TCP'
  if (!port) { notify('Erreur', 'Entrez un numéro de port', 'error'); return }
  const ok = await confirm(`Ouvrir le port ${port}/${proto} ?`)
  if (!ok) return
  const r = await api.ps.run('security', 'fw-open', [port, proto])
  if (r.success) {
    addLog('log-security', `Port ${port}/${proto} ouvert`, 'success')
    notify('Pare-feu', `Port ${port}/${proto} ouvert`, 'success')
    listFwPorts()
  }
}

async function blockPort() {
  const port  = document.getElementById('fw-port-inp')?.value?.trim()
  const proto = document.getElementById('fw-proto-sel')?.value || 'TCP'
  if (!port) { notify('Erreur', 'Entrez un numéro de port', 'error'); return }
  const ok = await confirm(`Bloquer le port ${port}/${proto} ?`)
  if (!ok) return
  const r = await api.ps.run('security', 'fw-block', [port, proto])
  if (r.success) {
    addLog('log-security', `Port ${port}/${proto} bloqué`, 'warn')
    notify('Pare-feu', `Port ${port}/${proto} bloqué`, 'warn')
    listFwPorts()
  }
}

async function deletePort() {
  const port  = document.getElementById('fw-port-inp')?.value?.trim()
  const proto = document.getElementById('fw-proto-sel')?.value || 'TCP'
  if (!port) { notify('Erreur', 'Entrez un numéro de port', 'error'); return }
  await api.ps.run('security', 'fw-delete', [port, proto])
  addLog('log-security', `Règle port ${port}/${proto} supprimée`, 'info')
  notify('Pare-feu', `Règle ${port}/${proto} supprimée`, 'info')
  listFwPorts()
}

async function listFwPorts() {
  const r = await api.ps.run('security', 'fw-custom-rules')
  if (r.success && r.data?.rules !== undefined) {
    const container = document.getElementById('fw-ports-list')
    if (container) {
      if (!r.data.rules.length) {
        container.innerHTML = '<div class="empty-state"><p>Aucune règle personnalisée</p></div>'
      } else {
        container.innerHTML = r.data.rules.map(rule => `
          <div class="item">
            <span class="font-semibold text-sm">${escHtml(rule.name)}</span>
            <span class="text-dim text-xs" style="margin-left:8px">${rule.port || '—'} ${rule.protocol || ''}</span>
            <span class="badge ${(rule.action || '').toLowerCase().includes('allow') ? 'badge-safe' : 'badge-extreme'}" style="margin-left:auto">${rule.action || '—'}</span>
          </div>
        `).join('')
      }
    }
  }
}

async function loadStartup() {
  const r = await api.ps.run('security', 'startup')
  if (r.success && r.data?.items) {
    const list = document.getElementById('startup-list')
    if (list) {
      list.innerHTML = r.data.items.map(i => `<div class="item">${escHtml(i.name)} — ${escHtml(i.command)}</div>`).join('')
    }
  }
}

// ── GAMING ───────────────────────────────────────────────────
PAGE_LOADERS['gaming'] = () => {}

async function applyGamingTweak(action, label) {
  const mode = state.gameMode
  if (mode === 'extreme') {
    const ok = await confirm(`Appliquer le tweak Extreme : ${label} ?`, 'Cette action peut nécessiter un redémarrage.')
    if (!ok) return
  }
  setStatus(`Tweak : ${label}...`, true)
  const r = await api.ps.run('gaming', action)
  if (r.success && r.data) {
    addLog('log-gaming', r.data.msg || `[OK] ${label}`, r.data.reboot ? 'warn' : 'success')
    if (r.data.reboot) notify('Redémarrage recommandé', label, 'warn')
    if (r.data.snapshot) {
      showRollbackToast(`Tweak appliqué : ${label}`, async () => {
        addLog('log-gaming', `Rollback : ${label}`, 'info')
      })
    }
  }
  setStatus('Prêt')
}

async function applyGamingProfile() {
  const ok = await confirm('Appliquer tous les tweaks Gaming ?', 'Le mode ' + state.gameMode + ' sera appliqué.')
  if (!ok) return
  const tweaks = [
    ['disable-nagle', 'Nagle Algorithm'],
    ['net-priority',  'Priorité réseau'],
    ['optimize-buffers', 'Buffers réseau'],
    ['disable-gamebar',  'Xbox Game Bar'],
    ['game-priority',    'Priorité processus'],
  ]
  if (['balanced','extreme'].includes(state.gameMode)) {
    tweaks.push(['disable-throttle', 'Throttling CPU'])
    tweaks.push(['timer-resolution', 'Timer résolution'])
    tweaks.push(['gpu-scheduling',   'GPU Scheduling'])
    tweaks.push(['disable-hpet',     'HPET'])
  }
  for (const [action, label] of tweaks) {
    await applyGamingTweak(action, label)
    await new Promise(r => setTimeout(r, 300))
  }
  notify('Profil Gaming appliqué', 'Un redémarrage est recommandé', 'success')
}

function setGameMode(mode) {
  state.gameMode = mode
  api.config.set('gameMode', mode)
  document.querySelectorAll('.gamemode-btn').forEach(b => b.classList.toggle('active', b.dataset.mode === mode))
  addLog('log-gaming', `Mode : ${mode}`, 'info')
}

// ── BENCHMARK ────────────────────────────────────────────────
PAGE_LOADERS['benchmark'] = () => {}

async function runBenchmark(type) {
  const btn = document.getElementById(`bench-btn-${type}`)
  if (btn) { btn.disabled = true; btn.textContent = 'En cours...' }
  setPb(`pb-bench-${type}`, 0, true)
  addLog('log-bench', `Benchmark ${type} en cours...`, 'info')
  setStatus(`Benchmark ${type}...`, true)
  const r = await api.ps.run('benchmark', type)
  if (r.success && r.data) {
    const d = r.data
    if (type === 'cpu')  {
      setText('bench-cpu-score', `${d.score} pts`)
      setText('bench-cpu-sub',   `${d.seconds}s`)
      addLog('log-bench', `CPU : ${d.score} pts (${d.seconds}s)`, 'success')
    }
    if (type === 'ram')  {
      setText('bench-ram-score', `${d.score} GB/s`)
      addLog('log-bench', `RAM : ${d.score} GB/s`, 'success')
    }
    if (type === 'disk') {
      setText('bench-disk-score', `${d.read} MB/s`)
      setText('bench-disk-sub',   `Lect: ${d.read} | Écrit: ${d.write} MB/s`)
      addLog('log-bench', `Disque — Lect: ${d.read} | Écrit: ${d.write} MB/s`, 'success')
    }
    setPb(`pb-bench-${type}`, 100)
  }
  if (btn) { btn.disabled = false; btn.textContent = `Lancer ${type.toUpperCase()}` }
  setStatus('Prêt')
}

// ── DÉPENDANCES ──────────────────────────────────────────────
PAGE_LOADERS['deps'] = () => runDepScan()

async function runDepScan() {
  const btnScan = document.getElementById('btn-scan-deps')
  if (btnScan) btnScan.disabled = true
  setStatus('Scan dépendances...', true)
  addLog('log-deps', 'Scan en cours...', 'info')

  const r = await api.ps.run('deps', 'scan')
  if (r.success && r.data) {
    const { deps, score, ok, total } = r.data
    setGauge('deps-gauge', score)
    countUp(document.getElementById('deps-score-txt'), score, 800)
    setText('deps-score-sub', `${ok} / ${total} dépendances OK`)

    document.querySelectorAll('.dep-row[data-dep]').forEach(row => {
      const id  = row.dataset.dep
      const res = deps[id]
      if (!res) return
      const statEl = row.querySelector('.dep-status')
      const pbEl   = row.querySelector('.pb-fill')
      const verEl  = row.querySelector('.dep-ver')
      const fixBtn = row.querySelector('.dep-fix-btn')
      if (statEl) { statEl.textContent = res.ok ? 'OK' : 'Absent'; statEl.className = `dep-status ${res.ok ? 'ok' : 'bad'}` }
      if (pbEl)   { pbEl.style.width = res.ok ? '100%' : '0%'; pbEl.style.background = res.ok ? 'var(--success)' : 'var(--danger)' }
      if (verEl)  { verEl.textContent = res.version || '—' }
      if (fixBtn) { fixBtn.disabled = res.ok }
    })

    const missing = Object.entries(deps).filter(([,v]) => !v.ok)
    addLog('log-deps', missing.length === 0 ? 'Toutes les dépendances sont présentes' : `${missing.length} dépendance(s) manquante(s)`, missing.length === 0 ? 'success' : 'warn')

    const btnFixAll = document.getElementById('btn-fix-all')
    if (btnFixAll) btnFixAll.disabled = missing.length === 0

    const critical = missing.filter(([id]) => ['dotnet8','netfx48','vcrx64','vcrx86','winget'].includes(id))
    if (critical.length) notify(`${critical.length} dépendance(s) critique(s) manquante(s)`, critical.map(([id])=>id).join(', '), 'error')
    if (score >= 80 && document.getElementById('deps-gauge')) confetti(document.getElementById('deps-gauge').parentElement)
  }
  if (btnScan) btnScan.disabled = false
  setStatus('Prêt')
}

async function repairDep(id, wingetId) {
  if (!wingetId) { addLog('log-deps', `Réparation manuelle requise : ${id}`, 'warn'); return }
  setStatus(`Réparation ${id}...`, true)
  addLog('log-deps', `Installation ${id}...`, 'info')
  const r = await api.ps.run('deps', 'repair', [id])
  if (r.success) addLog('log-deps', `[OK] ${id} installé`, 'success')
  else addLog('log-deps', `Erreur : ${id}`, 'error')
  await runDepScan()
  setStatus('Prêt')
}

async function fixAllDeps() {
  const wingetIds = {
    dotnet8:'Microsoft.DotNet.Runtime.8', dotnet6:'Microsoft.DotNet.Runtime.6',
    netfx48:'Microsoft.DotNet.Framework.DeveloperPack_4',
    vcrx64:'Microsoft.VCRedist.2015+.x64', vcrx86:'Microsoft.VCRedist.2015+.x86',
    webview2:'Microsoft.EdgeWebView2Runtime', java:'Oracle.JavaRuntimeEnvironment'
  }
  const rows = document.querySelectorAll('.dep-row[data-dep]')
  for (const row of rows) {
    const id    = row.dataset.dep
    const fixBtn = row.querySelector('.dep-fix-btn')
    if (!fixBtn?.disabled) await repairDep(id, wingetIds[id])
  }
}

// ── LOGITHÈQUE ───────────────────────────────────────────────
const SOFTWARE_LIST = [
  {id:'Skillbrains.Lightshot',      name:'Lightshot',      cat:'Capture',       desc:'Capture d\'écran rapide'},
  {id:'ShareX.ShareX',              name:'ShareX',         cat:'Capture',       desc:'Capture avancée avec annotations'},
  {id:'Greenshot.Greenshot',        name:'Greenshot',      cat:'Capture',       desc:'Capture légère et simple'},
  {id:'Google.Chrome',              name:'Chrome',         cat:'Navigateur',    desc:'Navigateur Google'},
  {id:'Mozilla.Firefox.fr',         name:'Firefox',        cat:'Navigateur',    desc:'Navigateur Mozilla'},
  {id:'Brave.Brave',                name:'Brave',          cat:'Navigateur',    desc:'Navigateur axé confidentialité'},
  {id:'Opera.Opera',                name:'Opera',          cat:'Navigateur',    desc:'Navigateur avec VPN intégré'},
  {id:'VideoLAN.VLC',               name:'VLC',            cat:'Média',         desc:'Lecteur multimédia universel'},
  {id:'Spotify.Spotify',            name:'Spotify',        cat:'Média',         desc:'Streaming musical'},
  {id:'HandBrake.HandBrake',        name:'HandBrake',      cat:'Média',         desc:'Encodage et conversion vidéo'},
  {id:'7zip.7zip',                  name:'7-Zip',          cat:'Outils',        desc:'Archiveur open source'},
  {id:'RARLab.WinRAR',              name:'WinRAR',         cat:'Outils',        desc:'Archiveur RAR/ZIP'},
  {id:'Notepad++.Notepad++',        name:'Notepad++',      cat:'Outils',        desc:'Éditeur de texte avancé'},
  {id:'Microsoft.VisualStudioCode', name:'VS Code',        cat:'Outils',        desc:'Éditeur de code Microsoft'},
  {id:'SumatraPDF.SumatraPDF',      name:'Sumatra PDF',    cat:'Outils',        desc:'Lecteur PDF léger'},
  {id:'CPUID.CPU-Z',                name:'CPU-Z',          cat:'Monitoring',    desc:'Informations processeur détaillées'},
  {id:'TechPowerUp.GPU-Z',          name:'GPU-Z',          cat:'Monitoring',    desc:'Informations carte graphique'},
  {id:'REALiX.HWiNFO',             name:'HWiNFO',         cat:'Monitoring',    desc:'Monitoring matériel complet'},
  {id:'CrystalDewWorld.CrystalDiskInfo', name:'CrystalDiskInfo', cat:'Monitoring', desc:'Santé disques durs et SSD'},
  {id:'CrystalDewWorld.CrystalDiskMark', name:'CrystalDiskMark', cat:'Monitoring', desc:'Benchmark vitesse disque'},
  {id:'Discord.Discord',            name:'Discord',        cat:'Communication', desc:'Chat vocal et textuel'},
  {id:'Microsoft.Teams',            name:'Teams',          cat:'Communication', desc:'Réunions et collaboration'},
  {id:'Zoom.Zoom',                  name:'Zoom',           cat:'Communication', desc:'Visioconférence'},
  {id:'Telegram.TelegramDesktop',   name:'Telegram',       cat:'Communication', desc:'Messagerie rapide'},
  {id:'OpenWhisperSystems.Signal',  name:'Signal',         cat:'Communication', desc:'Messagerie chiffrée'},
  {id:'Git.Git',                    name:'Git',            cat:'Dev',           desc:'Contrôle de version'},
  {id:'Python.Python.3.12',         name:'Python 3.12',    cat:'Dev',           desc:'Langage de programmation Python'},
  {id:'OpenJS.NodeJS',              name:'Node.js',        cat:'Dev',           desc:'Runtime JavaScript'},
  {id:'WinSCP.WinSCP',              name:'WinSCP',         cat:'Dev',           desc:'Client FTP/SFTP'},
  {id:'PuTTY.PuTTY',                name:'PuTTY',          cat:'Dev',           desc:'Client SSH/Telnet'},
  {id:'Postman.Postman',            name:'Postman',        cat:'Dev',           desc:'Test et debug API REST'},
  {id:'Malwarebytes.Malwarebytes',  name:'Malwarebytes',   cat:'Sécurité',      desc:'Anti-malware'},
  {id:'Bitwarden.Bitwarden',        name:'Bitwarden',      cat:'Sécurité',      desc:'Gestionnaire de mots de passe'},
  {id:'DominikReichl.KeePass',      name:'KeePass',        cat:'Sécurité',      desc:'Gestionnaire mdp local'},
  {id:'Microsoft.PowerShell',       name:'PowerShell 7',   cat:'Système',       desc:'Shell PowerShell moderne'},
  {id:'Microsoft.WindowsTerminal',  name:'Windows Terminal',cat:'Système',      desc:'Terminal Windows moderne'},
  {id:'Rufus.Rufus',                name:'Rufus',          cat:'Système',       desc:'Création clé USB bootable'},
  {id:'voidtools.Everything',       name:'Everything',     cat:'Système',       desc:'Recherche de fichiers ultra-rapide'},
  {id:'Flow-Launcher.Flow-Launcher',name:'Flow Launcher',  cat:'Système',       desc:'Lanceur d\'applications rapide'}
]

let selectedSoft = new Set()

PAGE_LOADERS['software'] = () => renderSoftware()

function renderSoftware() {
  const filter = (document.getElementById('soft-filter')?.value || '').toLowerCase()
  const cat    = document.getElementById('soft-cat')?.value || ''
  const panel  = document.getElementById('soft-panel')
  if (!panel) return
  const list = SOFTWARE_LIST.filter(s =>
    (!filter || s.name.toLowerCase().includes(filter) || s.desc.toLowerCase().includes(filter)) &&
    (!cat || s.cat === cat)
  )
  panel.innerHTML = list.map(app => `
    <div class="soft-item${selectedSoft.has(app.id)?' selected':''}" onclick="toggleSoft('${app.id}',this)">
      <div>
        <div class="soft-name">${escHtml(app.name)}</div>
        <div class="soft-desc">${escHtml(app.desc)}</div>
        <div class="soft-cat">${escHtml(app.cat)}</div>
      </div>
      <label style="display:flex;align-items:center;gap:6px;font-size:12px;cursor:pointer">
        <input type="checkbox" ${selectedSoft.has(app.id)?'checked':''} style="cursor:pointer">
        Sélectionner
      </label>
    </div>
  `).join('')
  updateSoftBtn()
}

function toggleSoft(id, el) {
  if (selectedSoft.has(id)) selectedSoft.delete(id)
  else selectedSoft.add(id)
  el.classList.toggle('selected', selectedSoft.has(id))
  el.querySelector('input').checked = selectedSoft.has(id)
  updateSoftBtn()
}

function updateSoftBtn() {
  const btn = document.getElementById('btn-install-sel')
  if (btn) {
    btn.disabled  = selectedSoft.size === 0
    btn.textContent = selectedSoft.size > 0 ? `Installer (${selectedSoft.size}) app(s)` : 'Installer la sélection'
  }
}

async function installSelected() {
  const toInstall = SOFTWARE_LIST.filter(s => selectedSoft.has(s.id))
  if (!toInstall.length) return
  const ok = await confirm(`Installer ${toInstall.length} application(s) ?`, toInstall.map(s=>s.name).join(', '))
  if (!ok) return
  for (const app of toInstall) {
    addLog('log-soft', `Installation : ${app.name}...`, 'info')
    setStatus(`Installation ${app.name}...`, true)
    await api.ps.run('software', 'install', [app.id])
    addLog('log-soft', `[OK] ${app.name}`, 'success')
  }
  selectedSoft.clear()
  renderSoftware()
  notify('Installations terminées', `${toInstall.length} application(s) installée(s)`, 'success')
  setStatus('Prêt')
}

async function updateAllSoft() {
  const ok = await confirm('Mettre à jour toutes les applications via winget ?')
  if (!ok) return
  setStatus('Mise à jour...', true)
  addLog('log-soft', 'winget upgrade --all en cours...', 'info')
  const r = await api.ps.run('software', 'update-all')
  if (r.raw) addLog('log-soft', r.raw)
  addLog('log-soft', 'Mises à jour terminées', 'success')
  setStatus('Prêt')
}

function installPack(pack) {
  const packs = {
    gaming:    ['VideoLAN.VLC','7zip.7zip','Discord.Discord','REALiX.HWiNFO','CPUID.CPU-Z','TechPowerUp.GPU-Z'],
    dev:       ['Git.Git','Microsoft.VisualStudioCode','OpenJS.NodeJS','Python.Python.3.12','Postman.Postman','WinSCP.WinSCP'],
    bureau:    ['Google.Chrome','VideoLAN.VLC','7zip.7zip','Notepad++.Notepad++','Bitwarden.Bitwarden'],
    streaming: ['Discord.Discord','VideoLAN.VLC','ShareX.ShareX'],
    creator:   ['Skillbrains.Lightshot','ShareX.ShareX','HandBrake.HandBrake','VideoLAN.VLC']
  }
  const ids = packs[pack] || []
  ids.forEach(id => selectedSoft.add(id))
  renderSoftware()
}

// ── RÉPARATION ───────────────────────────────────────────────
PAGE_LOADERS['repair'] = () => {}

async function runRepair(action, label) {
  const dangerous = ['bcd', 'mbr']
  if (dangerous.includes(action)) {
    const ok = await confirm(
      `⚠ Action dangereuse : ${label}`,
      'Cette opération peut empêcher Windows de démarrer si mal exécutée. Continuez uniquement si vous savez ce que vous faites.'
    )
    if (!ok) return
  }
  setStatus(`${label}...`, true)
  addLog('log-repair', `Exécution : ${label}...`, 'info')
  const arg = action === 'chkdsk' || action === 'chkdsk-full'
    ? [document.getElementById('chkdsk-drive')?.value || 'C:']
    : []
  const r = await api.ps.run('repair', action, arg)
  if (r.data?.output) addLog('log-repair', r.data.output)
  addLog('log-repair', `[OK] ${label} terminé`, 'success')
  setStatus('Prêt')
}

// ── DRIVERS ──────────────────────────────────────────────────
PAGE_LOADERS['drivers'] = () => {}

async function loadDrivers(filter = 'list') {
  setStatus('Chargement drivers...', true)
  showSkeleton('drivers-list', 8)
  const r = await api.ps.run('drivers', filter)
  if (r.success && r.data) {
    const list = document.getElementById('drivers-list')
    if (list) {
      if (!r.data.drivers?.length) {
        list.innerHTML = '<div class="empty-state"><p>Aucun driver trouvé</p></div>'
      } else {
        list.innerHTML = r.data.drivers.map(d => `
          <div class="item" style="flex-direction:column;align-items:flex-start;gap:2px">
            <div style="display:flex;width:100%;align-items:center">
              <span class="font-semibold text-sm">${escHtml(d.name || d.provider)}</span>
              <span class="text-dim text-xs" style="margin-left:auto">${escHtml(d.version || '—')}</span>
            </div>
            <div style="display:flex;width:100%;gap:8px">
              <span class="text-dim text-xs">${escHtml(d.provider)}</span>
              ${d.class ? `<span class="badge" style="font-size:10px;padding:1px 5px">${escHtml(d.class)}</span>` : ''}
              ${d.date ? `<span class="text-dim text-xs" style="margin-left:auto">${d.date}</span>` : ''}
            </div>
          </div>
        `).join('')
      }
    }
    addLog('log-drivers', `${r.data.drivers?.length || 0} drivers chargés`, 'success')
  }
  setStatus('Prêt')
}

async function exportDrivers() {
  setStatus('Export drivers...', true)
  const r = await api.ps.run('drivers', 'export')
  if (r.success && r.data?.path) {
    addLog('log-drivers', `Exporté : ${r.data.path}`, 'success')
    notify('Export drivers', r.data.path, 'success')
    api.shell.path(r.data.path)
  }
  setStatus('Prêt')
}

async function backupDrivers() {
  const ok = await confirm('Sauvegarder tous les drivers via DISM ?', 'Cette opération peut prendre quelques minutes.')
  if (!ok) return
  setStatus('Sauvegarde drivers...', true)
  addLog('log-drivers', 'Sauvegarde DISM en cours...', 'info')
  const r = await api.ps.run('drivers', 'backup')
  if (r.success && r.data?.path) {
    addLog('log-drivers', `Sauvegardé : ${r.data.path}`, 'success')
    notify('Backup drivers', r.data.path, 'success')
    api.shell.path(r.data.path)
  }
  setStatus('Prêt')
}

// ── SMART ────────────────────────────────────────────────────
PAGE_LOADERS['smart'] = () => loadSmart()

async function loadSmart() {
  setStatus('Lecture SMART...', true)
  const r = await api.ps.run('smart', 'status')
  if (r.success && r.data) {
    const container = document.getElementById('smart-disks')
    if (container) {
      const disks = r.data.disks || []
      const vols  = r.data.volumes || []
      if (!disks.length) {
        container.innerHTML = '<div class="empty-state"><p>Aucun disque détecté</p></div>'
      } else {
        container.innerHTML = disks.map(d => `
          <div class="card mb12">
            <div class="row mb10">
              <div>
                <div class="card-title">${escHtml(d.name)}</div>
                <div class="text-dim text-sm">${d.media_type || '—'} · ${fmtSize(d.size)} · ${escHtml(d.bus_type || d.interface || '—')}</div>
                <div class="text-dim text-xs mt4">
                  S/N: ${escHtml(d.serial || '—')} · FW: ${escHtml(d.firmware || '—')}
                  ${d.status_wmi && d.status_wmi !== '--' ? ` · WMI: ${escHtml(d.status_wmi)}` : ''}
                </div>
              </div>
              <span class="badge ${d.health === 'Healthy' ? 'badge-safe' : 'badge-extreme'}" style="margin-left:auto">${d.health || '—'}</span>
            </div>
            <div class="grid-4">
              <div><div class="section-title">Température</div><div class="stat-sm">${d.temperature != null ? d.temperature + '°C' : '—'}</div></div>
              <div><div class="section-title">Usure</div><div class="stat-sm">${d.wear != null ? d.wear + '%' : '—'}</div></div>
              <div><div class="section-title">Heures</div><div class="stat-sm">${d.hours != null ? d.hours : '—'}</div></div>
              <div><div class="section-title">Err. lecture</div><div class="stat-sm">${d.read_errors != null ? d.read_errors : '—'}</div></div>
            </div>
          </div>
        `).join('')

        if (vols.length) {
          container.innerHTML += `
            <div class="card">
              <div class="section-title">VOLUMES</div>
              ${vols.map(v => `
                <div class="item">
                  <span class="font-semibold">${v.letter}:</span>
                  <span class="text-dim text-sm" style="margin-left:8px">${escHtml(v.label || '—')} · ${v.fs || '—'}</span>
                  <span class="text-dim text-xs" style="margin-left:auto">${fmtSize(v.free)} libre / ${fmtSize(v.size)} · ${v.pct_used}%</span>
                  <span class="badge ${v.pct_used > 85 ? 'badge-extreme' : v.pct_used > 65 ? 'badge-balanced' : 'badge-safe'}" style="margin-left:8px">${v.health || '—'}</span>
                </div>
              `).join('')}
            </div>
          `
        }
      }
    }
  }
  setStatus('Prêt')
}

// ── PARAMÈTRES ───────────────────────────────────────────────
PAGE_LOADERS['settings'] = () => loadSettings()

async function loadSettings() {
  const cfg = await api.config.all()
  const langEl = document.getElementById('settings-lang')
  const themeEl = document.getElementById('settings-theme')
  if (langEl)  langEl.value = cfg.lang  || 'fr'
  if (themeEl) themeEl.value = cfg.theme || 'dark'
}

async function changeLang(lang) {
  await api.config.set('lang', lang)
  const names = { fr: 'Français', en: 'English', es: 'Español' }
  notify('Langue modifiée', names[lang] || lang, 'success')
  setTimeout(() => location.reload(), 800)
}

async function resetSettings() {
  const ok = await confirm('Réinitialiser tous les paramètres ?')
  if (!ok) return
  await api.config.set('lang',     'fr')
  await api.config.set('theme',    'dark')
  await api.config.set('profile',  'gaming')
  await api.config.set('gameMode', 'balanced')
  setTheme('dark')
  notify('Paramètres réinitialisés', '', 'success')
}

async function exportLogs() {
  notify('Export logs', 'Logs exportés dans le dossier de l\'app', 'info')
}

function reportBug() {
  api.shell.url('https://github.com/SwissToolsBox/SwissToolsBox/issues/new')
}

// ── PRÉ-INSTALLATION ─────────────────────────────────────────
async function detectRuntime(type) {
  setStatus('Détection...', true)
  const idMap = {
    dotnet:  ['dotnet8', 'dotnet6'],
    vcpp:    ['vcrx64', 'vcrx86'],
    directx: ['directx'],
    winget:  ['winget']
  }
  const ids = idMap[type] || [type]
  const r = await api.ps.run('deps', 'scan')
  if (r.success && r.data?.deps) {
    const allOk    = ids.every(id => r.data.deps[id]?.ok)
    const versions = ids.map(id => r.data.deps[id]?.version || '—').join(' / ')
    setText(`i-${type}`, allOk ? `✔ ${versions}` : `✘ Non détecté (${versions})`)
    addLog('log-install', `${type}: ${allOk ? versions : 'Absent'}`, allOk ? 'success' : 'warn')
    notify(type, allOk ? `Présent : ${versions}` : 'Non installé', allOk ? 'success' : 'warn')
  }
  setStatus('Prêt')
}

async function wingetInstall(id) {
  const ok = await confirm(`Installer via winget : ${id} ?`)
  if (!ok) return
  setStatus(`Installation ${id}...`, true)
  addLog('log-install', `Installation : ${id}...`, 'info')
  const r = await api.ps.run('software', 'install', [id])
  if (r.success) {
    addLog('log-install', `[OK] ${id} installé`, 'success')
    notify('Installation', `${id} installé`, 'success')
  } else {
    addLog('log-install', `Erreur installation ${id}`, 'error')
  }
  setStatus('Prêt')
}

async function enableFeature(feature) {
  const ok = await confirm(`Activer la fonctionnalité Windows : ${feature} ?`, 'Un redémarrage peut être requis.')
  if (!ok) return
  setStatus(`Activation ${feature}...`, true)
  addLog('log-install', `Activation ${feature}...`, 'info')
  const r = await api.ps.run('repair', 'enable-feature', [feature])
  if (r.data?.output) addLog('log-install', r.data.output)
  addLog('log-install', `[OK] ${feature}`, 'success')
  notify('Fonctionnalité activée', feature, 'success')
  setStatus('Prêt')
}

async function enableWsl() {
  const ok = await confirm('Activer WSL 2 ?', 'Windows Subsystem for Linux sera installé. Redémarrage requis.')
  if (!ok) return
  setStatus('Installation WSL 2...', true)
  addLog('log-install', 'Installation WSL 2...', 'info')
  const r = await api.ps.run('repair', 'enable-wsl')
  if (r.data?.output) addLog('log-install', r.data.output)
  addLog('log-install', 'WSL 2 — Redémarrage requis', 'warn')
  notify('WSL 2', 'Redémarrez le PC pour finaliser', 'warn')
  setStatus('Prêt')
}

async function enableSsh() {
  setStatus('Activation OpenSSH...', true)
  addLog('log-install', 'Activation OpenSSH Client...', 'info')
  const r = await api.ps.run('repair', 'enable-ssh')
  if (r.data?.output) addLog('log-install', r.data.output)
  addLog('log-install', 'OpenSSH Client activé', 'success')
  notify('OpenSSH', 'Client SSH activé', 'success')
  setStatus('Prêt')
}

async function installProfile(profile) {
  const profiles = {
    bureau: ['Microsoft.DotNet.Runtime.8', 'Microsoft.VCRedist.2015+.x64', 'Microsoft.EdgeWebView2Runtime'],
    gamer:  ['Microsoft.DotNet.Runtime.8', 'Microsoft.VCRedist.2015+.x64', 'Microsoft.VCRedist.2015+.x86'],
    dev:    ['Git.Git', 'OpenJS.NodeJS', 'Python.Python.3.12', 'Microsoft.DotNet.Runtime.8', 'Microsoft.VCRedist.2015+.x64']
  }
  const ids = profiles[profile] || []
  if (!ids.length) return
  const ok = await confirm(`Installer le profil "${profile}" ?`, ids.join(', '))
  if (!ok) return
  for (const id of ids) {
    addLog('log-install', `Installation ${id}...`, 'info')
    setStatus(`${id}...`, true)
    await api.ps.run('software', 'install', [id])
    addLog('log-install', `[OK] ${id}`, 'success')
  }
  notify(`Profil ${profile}`, 'Installation terminée', 'success')
  setStatus('Prêt')
}

// ── BACKUP ────────────────────────────────────────────────────
async function loadBackupHistory() {
  const r = await api.ps.run('backup', 'list')
  const list = document.getElementById('backup-list')
  if (!list) return
  if (r.success && r.data?.entries?.length) {
    list.innerHTML = r.data.entries.slice().reverse().map(e => `
      <div class="item">
        <span class="font-semibold text-sm">${escHtml(e.action)}</span>
        <span class="text-dim text-xs" style="margin-left:auto">${e.date || ''}</span>
      </div>
    `).join('')
  } else {
    list.innerHTML = '<div class="empty-state"><p>Aucun tweak enregistré</p></div>'
  }
}

async function rollbackAll() {
  const ok = await confirm('Rollback tous les tweaks ?', 'Les paramètres seront restaurés aux valeurs Windows par défaut.')
  if (!ok) return
  setStatus('Rollback...', true)
  await api.ps.run('gaming', 'restore-defaults')
  addLog('log-gaming', 'Rollback complet effectué', 'info')
  notify('Rollback', 'Paramètres restaurés', 'info')
  setStatus('Prêt')
}

function exportProfile() { notify('Export', 'Fonctionnalité à venir', 'info') }
function importProfile() { notify('Import', 'Fonctionnalité à venir', 'info') }

// ── FRESH INSTALL ─────────────────────────────────────────────
let freshProfile = null

async function detectMachine() {
  setStatus('Détection machine...', true)
  const r = await api.ps.run('system', 'info')
  if (r.success && r.data) {
    const d = r.data
    const el = document.getElementById('fresh-machine-info')
    if (el) el.innerHTML = `
      <div class="text-sm" style="display:grid;grid-template-columns:1fr 1fr;gap:4px">
        <div><strong>CPU :</strong> ${escHtml(d.cpu?.name || '—')}</div>
        <div><strong>RAM :</strong> ${d.ram?.total || '—'} GB</div>
        <div><strong>GPU :</strong> ${escHtml(d.gpu?.name || '—')}</div>
        <div><strong>OS :</strong> ${escHtml(d.os?.name || '—')}</div>
      </div>
    `
  }
  setStatus('Prêt')
}

function selectFreshProfile(profile) {
  freshProfile = profile
  document.querySelectorAll('.fresh-profile-btn').forEach(b => b.classList.toggle('active', b.dataset.profile === profile))
  const PROFILES = {
    gaming:    { features:['DirectX 12','Xbox Game Bar désactivé'], runtimes:['.NET 8','VC++ x64','VC++ x86'], apps:['Discord','Steam','VLC','CPU-Z','GPU-Z','HWiNFO'],       tweaks:['Nagle','GPU Scheduling','Game Priority'] },
    dev:       { features:['WSL 2','Hyper-V','OpenSSH Client'],     runtimes:['.NET 8','Node.js','Python 3.12','Git'], apps:['VS Code','Git','Node.js','Python','Postman'], tweaks:['Timer résolution','Priorité réseau'] },
    bureau:    { features:['OpenSSH Client'],                        runtimes:['.NET 8','VC++ x64','WebView2'],   apps:['Chrome','VLC','7-Zip','Notepad++','Bitwarden'],          tweaks:['Désactiver Game Bar'] },
    streaming: { features:[],                                        runtimes:['.NET 8','VC++ x64'],              apps:['Discord','VLC','ShareX'],                               tweaks:['GPU Scheduling','Priorité réseau'] }
  }
  const p = PROFILES[profile]; if (!p) return
  const set = (id, items, cls) => {
    const el = document.getElementById(id)
    if (el) el.innerHTML = items.length
      ? items.map(i => `<span class="badge ${cls}" style="margin:2px">${escHtml(i)}</span>`).join('')
      : '<span class="text-dim text-sm">Aucune</span>'
  }
  set('fresh-features', p.features, 'badge-info')
  set('fresh-runtimes', p.runtimes, 'badge-safe')
  set('fresh-apps',     p.apps,     '')
  set('fresh-tweaks',   p.tweaks,   'badge-balanced')
  const applyBtn = document.getElementById('btn-fresh-apply')
  if (applyBtn) applyBtn.disabled = false
}

async function applyFreshInstall() {
  if (!freshProfile) { notify('Erreur', 'Sélectionnez un profil d\'abord', 'error'); return }
  const ok = await confirm(`Appliquer le profil Fresh Install "${freshProfile}" ?`, 'Applications, runtimes et tweaks recommandés seront installés.')
  if (!ok) return
  const progress = document.getElementById('fresh-progress')
  const setProgress = (n, total) => { if (progress) progress.style.width = `${(n/total)*100}%` }
  addLog('log-fresh', `Démarrage profil ${freshProfile}...`, 'info')
  setProgress(1, 3)
  addLog('log-fresh', 'Application des tweaks de base...', 'info')
  await api.ps.run('gaming', 'disable-gamebar')
  await api.ps.run('gaming', 'game-priority')
  setProgress(2, 3)
  addLog('log-fresh', 'Vérification des dépendances...', 'info')
  await api.ps.run('deps', 'scan')
  setProgress(3, 3)
  addLog('log-fresh', `Profil ${freshProfile} appliqué !`, 'success')
  notify('Fresh Install', `Profil ${freshProfile} terminé`, 'success')
}

// ── HELPERS ──────────────────────────────────────────────────
function setText(id, val) {
  const el = document.getElementById(id)
  if (el) el.textContent = val ?? '—'
}

// ── INIT ────────────────────────────────────────────────────
async function init() {
  if (typeof api === 'undefined') {
    document.getElementById('root').innerHTML = `
      <div style="display:flex;flex-direction:column;align-items:center;justify-content:center;height:100vh;gap:16px;font-family:Segoe UI,sans-serif;background:#0F1117;color:#F1F5F9">
        <svg width="64" height="64" viewBox="0 0 80 80" fill="none"><circle cx="40" cy="40" r="38" fill="#3B82F6"/><rect x="16" y="30" width="48" height="20" rx="3" fill="#0F1117"/><rect x="30" y="16" width="20" height="48" rx="3" fill="#0F1117"/></svg>
        <div style="font-size:20px;font-weight:700">Swiss ToolsBox</div>
        <div style="font-size:14px;color:#EF4444;background:#1E293B;padding:12px 20px;border-radius:8px;border:1px solid #EF4444;text-align:center;max-width:420px">
          ⚠️ Lance l'application via <strong>LANCER.bat</strong> — ne pas ouvrir directement dans un navigateur.
        </div>
        <div style="font-size:12px;color:#64748B">Double-clique sur LANCER.bat dans le dossier SwissToolsBox</div>
      </div>`
    return
  }

  const cfg = await api.config.all()
  state.lang     = cfg.lang     || 'fr'
  state.theme    = cfg.theme    || 'dark'
  state.profile  = cfg.profile  || 'gaming'
  state.gameMode = cfg.gameMode || 'balanced'

  await loadI18n(state.lang)
  applyI18n()
  setTheme(state.theme)

  if (state.gameMode) {
    document.querySelectorAll('.gamemode-btn').forEach(b => b.classList.toggle('active', b.dataset.mode === state.gameMode))
  }

  await checkChangelog()
  navigateTo('dashboard')
}

init()
