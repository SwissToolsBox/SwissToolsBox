# Swiss ToolsBox

> **Windows System Manager** — A modern, open-source, and free all-in-one Windows system management tool.

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Electron](https://img.shields.io/badge/Electron-28-47848F)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1-blue)

---

## Overview

Swiss ToolsBox is a comprehensive Windows system management tool with a modern interface built on **Electron** and system logic powered by **PowerShell**. It brings everything you need to maintain, optimize, and diagnose your Windows PC into one single, beautiful application.

No bloatware. No telemetry. 100% offline.

---

## Features

### Dashboard
- Global system health score with circular gauge
- Real-time CPU, RAM, and temperature monitoring
- Missing critical dependency alerts
- Quick access shortcuts to all main tools

### System
- Full hardware information (CPU, RAM, GPU, BIOS)
- Live performance graphs (60-second window)
- Process manager with one-click kill

### Network *(6 sub-pages)*
| Tab | Content |
|-----|---------|
| **Overview** | Local/public IP, active DNS, traffic stats, connection type |
| **Diagnostic** | Advanced ping, traceroute, WHOIS lookup |
| **DNS** | Nslookup (multi-type), DNS benchmark with automatic best-server recommendation |
| **Wi-Fi** | Signal strength, channel, nearby networks |
| **LAN Scanner** | Device detection with hostname and manufacturer |
| **Advanced Tools** | Port scan, full network reset, configuration export |

### Cleanup
- Temporary files, recycle bin, prefetch, thumbnails
- Windows Update cache and Event Viewer logs
- Browser cache cleanup (Chrome, Firefox, Edge)
- WinSxS analysis and DISM compression
- Top 20 largest files finder

### Security
- Windows Firewall (status, enable/disable, rules management, open/block ports)
- Windows Defender (status, quick/full scan, definition update)
- Windows Update management (pause, resume, update history, KB lookup)
- Remote Desktop (RDP) status and configuration
- Active services audit and live connection monitoring

### Benchmark
- CPU score (prime number calculation)
- RAM bandwidth (GB/s)
- Disk read/write speed (MB/s)

### Gaming
- Three modes: **Safe / Balanced / Extreme** with risk badge
- Network tweaks: Nagle Algorithm, TCP buffers, priority tuning
- System tweaks: GPU Hardware Scheduling, HPET, timer resolution
- Automatic rollback after each tweak (10-second toast notification)
- Full profile apply in one click

### Drivers
- Complete list of all installed drivers
- Filters: third-party, unsigned, recently installed (last 30 days)
- Export to TXT and DISM driver backup

### Repair
- SFC /scannow, DISM RestoreHealth / CheckHealth / ScanHealth
- ChkDsk (live read + scheduled on reboot)
- BCD and MBR rebuild *(with double confirmation)*
- GPO reset, Windows Store reset, full network stack reset

### Dependencies & Health
- Parallel scan of 9 components: .NET 8/6, .NET Framework 4.8, VC++ x64/x86, DirectX, WebView2, Java, Winget
- Global health score /100 with circular gauge
- One-click repair via winget

### Software Library *(39 apps)*
- 9 categories: Capture, Browser, Media, Utilities, Monitoring, Communication, Dev, Security, System
- Silent batch installation via winget
- Global update (winget upgrade --all)
- 5 preset packs: Gaming, Dev, Office, Streaming, Creator

### Pre-Install
- Runtimes and frameworks in one click (.NET, VC++, WebView2, Java)
- Windows Features activation (Hyper-V, WSL 2, Sandbox, SSH)
- Grouped install profiles (Office, Gamer, Developer)

### Fresh Install
- Interactive 7-step guide for post-format setup
- Automatic machine profile detection
- Complete A-to-Z workflow

### SMART & Disks
- Drive health, temperature, and running hours
- Reallocated sectors, read/write error counts

### Backup & Restore
- Full history of all applied tweaks
- Individual or global rollback
- JSON profile export/import

---

## Installation

### Requirements
- Windows 10 / 11 (64-bit)
- [Node.js 18+](https://nodejs.org) *(only needed to run from source)*

### Easy method — Release
1. Download the latest [Release](https://github.com/SwissToolsBox/SwissToolsBox/releases)
2. Run the `.exe` installer **or** extract the portable version
3. Launch `Swiss ToolsBox.exe`

### From source
```bash
git clone https://github.com/SwissToolsBox/SwissToolsBox.git
cd SwissToolsBox
npm install
npm start
```

Or simply double-click `LANCER.bat` — it installs dependencies automatically and launches the app.

---

## Architecture

```
SwissToolsBox/
├── src/
│   ├── main.js          # Electron main process (hardened)
│   ├── preload.js       # contextBridge IPC bridge
│   ├── renderer.js      # Full UI logic (Vanilla JS)
│   ├── index.html       # Main interface
│   ├── style/           # CSS design system
│   └── i18n/            # Translations (EN / FR)
├── ps/
│   ├── shared/          # Reusable PowerShell helpers
│   └── modules/         # One PS module per page
├── splash.html          # Startup splash screen
└── LANCER.bat           # Quick-launch script
```

**Stack:** Electron 28 · Vanilla JS · PowerShell 5.1 (JSON stdout)

---

## Security Model

Swiss ToolsBox is built with security first:

- `contextIsolation: true` and `sandbox: true` — no `nodeIntegration`
- Strict allowlist of authorized PowerShell modules
- No `Invoke-Expression`, no raw user input injected into commands
- Double confirmation on all destructive actions (BCD rebuild, MBR write)
- Rollback available before every registry modification

> Swiss ToolsBox **never sends any data to the Internet**. No telemetry. No analytics. Fully offline.

---

## Disclaimer

Swiss ToolsBox is an advanced system management tool. Some features modify Windows settings, delete files, or uninstall applications.

**Use at your own risk.** Always create a system restore point before running sensitive operations.

---

## Contributing

Contributions are welcome!

1. Fork the repository
2. Create your branch: `git checkout -b feature/my-feature`
3. Commit your changes: `git commit -m 'feat: add my feature'`
4. Push to the branch: `git push origin feature/my-feature`
5. Open a Pull Request

---

## License

MIT — see [LICENSE](LICENSE)

---

*Swiss ToolsBox — The Windows maintenance tool you deserve.*
