# ============================================================
#  Helpers.ps1 -- Fonctions communes Swiss ToolsBox
# ============================================================

# -- FindControl (remplace FindName, stable apres Show) ------
function FC($n) { $script:Win.FindName($n) }

# -- Logger RichTextBox --------------------------------------
function Add-Log {
    param($tb, [string]$msg, [string]$color = "#374151")
    if (-not $tb) { return }
    $ts = Get-Date -Format "HH:mm:ss"
    $tb.Dispatcher.Invoke([action]{
        $run = [System.Windows.Documents.Run]::new()
        $run.Text = "[$ts] $msg`n"
        try { $run.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($color) } catch {}
        $para = [System.Windows.Documents.Paragraph]::new()
        $para.Margin = [System.Windows.Thickness]::new(0)
        $para.Inlines.Add($run)
        $tb.Document.Blocks.Add($para)
        $tb.ScrollToEnd()
    })
}

# -- Tache background (thread separe) ------------------------
function Run-BG {
    param([scriptblock]$block)
    [System.Threading.Tasks.Task]::Run([System.Action]$block) | Out-Null
}

# -- Dispatcher Invoke depuis thread BG ----------------------
function UI {
    param([scriptblock]$block)
    $script:Win.Dispatcher.Invoke([action]$block)
}

# -- Format taille -------------------------------------------
function Format-Size($bytes) {
    if (-not $bytes -or $bytes -eq 0) { return "0 B" }
    if ($bytes -ge 1GB) { return "{0:N2} GB" -f ($bytes / 1GB) }
    if ($bytes -ge 1MB) { return "{0:N1} MB" -f ($bytes / 1MB) }
    if ($bytes -ge 1KB) { return "{0:N1} KB" -f ($bytes / 1KB) }
    return "$bytes B"
}

# -- Taille dossier ------------------------------------------
function Get-FolderSize($path) {
    if (-not (Test-Path $path -EA SilentlyContinue)) { return 0 }
    try { (Get-ChildItem $path -Recurse -EA SilentlyContinue | Measure-Object -Property Length -Sum).Sum } catch { 0 }
}

# -- Nettoyer dossier ----------------------------------------
function Clean-Dir($path) {
    $freed = 0
    $count = 0
    if (-not (Test-Path $path -EA SilentlyContinue)) { return @{Count=0;Freed=0} }
    Get-ChildItem $path -EA SilentlyContinue | ForEach-Object {
        try {
            $size = if ($_.PSIsContainer) { (Get-ChildItem $_.FullName -Recurse -EA SilentlyContinue | Measure-Object Length -Sum).Sum } else { $_.Length }
            Remove-Item $_.FullName -Recurse -Force -EA SilentlyContinue
            $freed += $size; $count++
        } catch {}
    }
    return @{Count=$count; Freed=$freed}
}

# -- Lancer commande admin ------------------------------------
function Run-AdminCmd($exe, $args, $logName) {
    Run-BG {
        $tb = FC($logName)
        Add-Log $tb "Execution : $exe $args" "#2563EB"
        $out = & $exe $args.Split(' ') 2>&1
        $out | ForEach-Object { Add-Log $tb $_.ToString() }
        Add-Log $tb "[OK] Termine" "#059669"
    }
}

# -- Lire/ecrire registre preferences ------------------------
$script:RegPath = "HKCU:\SOFTWARE\SwissToolsBox"

function Get-Pref($key, $default = $null) {
    try {
        $val = (Get-ItemProperty -Path $script:RegPath -Name $key -EA Stop).$key
        return $val
    } catch { return $default }
}

function Set-Pref($key, $value) {
    if (-not (Test-Path $script:RegPath)) { New-Item -Path $script:RegPath -Force | Out-Null }
    Set-ItemProperty -Path $script:RegPath -Name $key -Value $value -Force
}

# -- Winget install -------------------------------------------
function Install-WithWinget($id, $logCtrl) {
    Run-BG {
        $tb = FC($logCtrl)
        Add-Log $tb "Installation : $id ..." "#2563EB"
        $out = & winget install --id $id --silent --accept-package-agreements --accept-source-agreements 2>&1
        $out | ForEach-Object { Add-Log $tb $_.ToString() }
        Add-Log $tb "[OK] $id -- termine" "#059669"
    }
}

# -- Verifier si app installee via winget --------------------
function Test-WingetInstalled($id) {
    try {
        $result = & winget list --id $id 2>&1 | Out-String
        return $result -match $id
    } catch { return $false }
}
