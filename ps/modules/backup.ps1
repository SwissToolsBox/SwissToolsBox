param([string]$action = 'list', [string]$arg1 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

$HISTORY_FILE = "$env:APPDATA\SwissToolsBox\backup_history.json"

function Get-History {
    if (Test-Path $HISTORY_FILE) {
        try { return (Get-Content $HISTORY_FILE -Raw | ConvertFrom-Json) } catch {}
    }
    return @()
}

function Save-History($entries) {
    $dir = Split-Path $HISTORY_FILE
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $entries | ConvertTo-Json -Depth 5 | Set-Content $HISTORY_FILE -Encoding UTF8
}

switch ($action) {
    'list' {
        $entries = Get-History
        $sw.Stop()
        Out-Json -data @{entries=@($entries)} -success $true -module 'backup' -action 'list' -duration $sw.ElapsedMilliseconds
    }

    'add' {
        $entry = @{
            action = $arg1
            date   = (Get-Date -Format 'dd/MM/yyyy HH:mm')
        }
        $entries = @(Get-History) + $entry
        if ($entries.Count -gt 100) { $entries = $entries[-100..-1] }
        Save-History $entries
        $sw.Stop()
        Out-Json -data @{added=$true; entry=$entry} -success $true -module 'backup' -action 'add' -duration $sw.ElapsedMilliseconds
    }

    'clear' {
        Save-History @()
        $sw.Stop()
        Out-Json -data @{cleared=$true} -success $true -module 'backup' -action 'clear' -duration $sw.ElapsedMilliseconds
    }
}
