function Format-Size {
    param([long]$bytes)
    if (-not $bytes -or $bytes -eq 0) { return '0 B' }
    if ($bytes -ge 1TB) { return '{0:N2} TB' -f ($bytes/1TB) }
    if ($bytes -ge 1GB) { return '{0:N2} GB' -f ($bytes/1GB) }
    if ($bytes -ge 1MB) { return '{0:N1} MB' -f ($bytes/1MB) }
    if ($bytes -ge 1KB) { return '{0:N1} KB' -f ($bytes/1KB) }
    return "$bytes B"
}

function Get-FolderSize {
    param([string]$path)
    if (-not (Test-Path $path -EA SilentlyContinue)) { return 0 }
    try { (Get-ChildItem $path -Recurse -EA SilentlyContinue | Measure-Object -Property Length -Sum).Sum } catch { 0 }
}

function Clean-Directory {
    param([string]$path)
    $freed = 0; $count = 0
    if (-not (Test-Path $path -EA SilentlyContinue)) { return @{count=0;freed=0} }
    Get-ChildItem $path -EA SilentlyContinue | ForEach-Object {
        try {
            $size = if ($_.PSIsContainer) {
                (Get-ChildItem $_.FullName -Recurse -EA SilentlyContinue | Measure-Object Length -Sum).Sum
            } else { $_.Length }
            Remove-Item $_.FullName -Recurse -Force -EA SilentlyContinue
            $freed += $size; $count++
        } catch {}
    }
    return @{count=$count; freed=$freed}
}

function Out-Json {
    param($data, [bool]$success = $true, [string]$module = '', [string]$action = '', [long]$duration = 0)
    @{
        success   = $success
        code      = if ($success) { 0 } else { 1 }
        data      = $data
        module    = $module
        action    = $action
        duration  = $duration
        timestamp = (Get-Date -Format 'o')
    } | ConvertTo-Json -Depth 10 -Compress
}
