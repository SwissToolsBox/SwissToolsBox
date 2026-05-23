# Swiss ToolsBox

> **Windows System Manager** — Outil de gestion système Windows moderne, open-source et gratuit.

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Platform](https://img.shields.io/badge/platform-Windows-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Electron](https://img.shields.io/badge/Electron-28-47848F)

---

## Présentation

Swiss ToolsBox est un outil de gestion système Windows complet, avec une interface moderne construite sur **Electron** et une logique système propulsée par **PowerShell**. Il centralise en un seul endroit tout ce dont vous avez besoin pour maintenir, optimiser et diagnostiquer votre PC Windows.

---

## Fonctionnalités

### Tableau de bord
- Score de santé global du système
- Monitoring CPU, RAM, températures en temps réel
- Alertes dépendances critiques manquantes
- Accès rapide aux fonctions principales

### Système
- Informations hardware complètes (CPU, RAM, GPU, BIOS)
- Graphiques en temps réel (60 secondes)
- Gestionnaire de processus avec kill intégré

### Réseau (6 sous-pages)
- Vue générale : IP locale/publique, DNS, statistiques trafic
- Diagnostic : Ping avancé, Traceroute, Whois
- DNS : Nslookup multi-types, benchmark DNS avec recommandation automatique
- WiFi : signal, canaux
- Scanner LAN : détection appareils avec hostname et fabricant
- Outils avancés : scan ports, reset réseau complet, export configuration

### Nettoyage
- Fichiers temporaires, corbeille, prefetch, thumbnails
- Cache Windows Update, logs Event Viewer
- Nettoyage navigateurs (Chrome, Firefox, Edge)
- Analyse WinSxS et compression DISM
- Top 20 fichiers les plus lourds

### Sécurité
- Firewall Windows (statut, activation/désactivation, règles)
- Windows Defender (statut, scan, MAJ définitions)
- Gestion Windows Update (pause, reprise, historique, KB)
- Audit services et connexions actives

### Benchmark
- Score CPU (calcul nombres premiers)
- Bande passante RAM (GB/s)
- Vitesse disque lecture/écriture (MB/s)

### Gaming
- Mode Safe / Balanced / Extreme avec badge de risque
- Tweaks réseau : Nagle Algorithm, buffers, priorité
- Tweaks système : GPU Hardware Scheduling, HPET, timer résolution
- Rollback automatique après chaque tweak (toast 10s)
- Profil complet en un clic

### Drivers
- Liste complète des pilotes installés
- Filtrage : tiers, non-signés, récents (30j)
- Export TXT et sauvegarde DISM

### Réparation
- SFC /scannow, DISM RestoreHealth/CheckHealth/ScanHealth
- ChkDsk (lecture + planifié au reboot)
- Reconstruction BCD et MBR (avec double confirmation)
- Reset GPO, Store, réseau complet

### Dépendances & Santé
- Scan parallèle de 9 composants : .NET 8/6, .NET FX 4.8, VC++ x64/x86, DirectX, WebView2, Java, Winget
- Score de santé global /100 avec jauge circulaire
- Réparation 1-clic via winget

### Logithèque (39 apps)
- 9 catégories : Capture, Navigateur, Média, Outils, Monitoring, Communication, Dev, Sécurité, Système
- Installation silencieuse groupée via winget
- Mise à jour globale (winget upgrade --all)
- 5 packs prédéfinis : Gaming, Dev, Bureau, Streaming, Creator

### Pré-installation
- Runtimes et frameworks en 1 clic
- Fonctionnalités Windows (Hyper-V, WSL 2, Sandbox, SSH)
- Profils groupés (Bureau, Gamer, Dev)

### Fresh Install
- Guide interactif 7 étapes après formatage
- Détection automatique du profil machine
- Workflow complet de A à Z

### SMART & Disques
- Santé, température, heures de fonctionnement
- Secteurs réalloués, erreurs lecture/écriture

### Backup & Restore
- Historique de tous les tweaks appliqués
- Rollback individuel ou global
- Export/Import profil JSON

---

## Installation

### Pré-requis
- Windows 10/11 64-bit
- [Node.js 18+](https://nodejs.org)

### Méthode simple
1. Téléchargez la dernière [Release](https://github.com/SwissToolsBox/SwissToolsBox/releases)
2. Lancez l'installeur `.exe` **ou** extrayez la version portable
3. Lancez `Swiss ToolsBox.exe`

### Depuis le code source
```bash
git clone https://github.com/SwissToolsBox/SwissToolsBox.git
cd SwissToolsBox
npm install
npm start
```

Ou double-cliquez sur `LANCER.bat` (installe automatiquement les dépendances).

---

## Architecture

```
SwissToolsBox/
├── src/
│   ├── main.js          # Electron main process (sécurisé)
│   ├── preload.js       # contextBridge IPC
│   ├── renderer.js      # Logique UI complète
│   ├── index.html       # Interface principale
│   ├── style/           # CSS design system
│   └── i18n/            # Traductions FR/EN
├── ps/
│   ├── shared/          # Helpers PowerShell réutilisables
│   └── modules/         # Un module PS par page
└── splash.html          # Écran de démarrage
```

**Stack :** Electron 28 + Vanilla JS + PowerShell 5.1 (JSON stdout)

---

## Sécurité

- `contextIsolation: true` et `sandbox: true` — pas de `nodeIntegration`
- Whitelist stricte des modules PowerShell autorisés
- Jamais d'`Invoke-Expression` ou d'input utilisateur brut dans les commandes
- Double confirmation sur toutes les actions dangereuses (BCD, MBR)
- Rollback disponible avant chaque modification de registre

> Swiss ToolsBox n'envoie aucune donnée sur Internet. Aucune télémétrie. 100% offline.

---

## Avertissement

Swiss ToolsBox est un outil de gestion système avancé. Certaines fonctionnalités modifient des paramètres Windows, suppriment des fichiers ou désinstallent des applications.

**Toute utilisation est sous votre entière responsabilité.** Créez un point de restauration système avant toute opération sensible.

---

## Contribuer

Les contributions sont les bienvenues !

1. Fork le repo
2. Créez une branche : `git checkout -b feature/ma-feature`
3. Committez : `git commit -m 'feat: ajout de ma feature'`
4. Push : `git push origin feature/ma-feature`
5. Ouvrez une Pull Request

---

## Licence

MIT — voir [LICENSE](LICENSE)

---

*Swiss ToolsBox — L'outil de maintenance Windows que vous méritez.*
