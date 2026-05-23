function Snapshot-Registry {
    param(
        [string]$path,
        [string]$name,
        [string]$module,
        [string]$action
    )
    try {
        $val = (Get-ItemProperty -Path $path -Name $name -EA Stop).$name
        return @{
            registry_path = $path
            value_name    = $name
            value_before  = $val
            module        = $module
            action        = $action
            timestamp     = (Get-Date -Format 'o')
        }
    } catch {
        return @{
            registry_path = $path
            value_name    = $name
            value_before  = $null
            module        = $module
            action        = $action
            timestamp     = (Get-Date -Format 'o')
        }
    }
}

function Set-RegistryValue {
    param(
        [string]$path,
        [string]$name,
        $value,
        [string]$type = 'DWord'
    )
    try {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
        return $true
    } catch { return $false }
}

function Restore-RegistryValue {
    param([hashtable]$snapshot)
    try {
        if ($null -eq $snapshot.value_before) {
            Remove-ItemProperty -Path $snapshot.registry_path -Name $snapshot.value_name -EA SilentlyContinue
        } else {
            Set-ItemProperty -Path $snapshot.registry_path -Name $snapshot.value_name -Value $snapshot.value_before -Force
        }
        return $true
    } catch { return $false }
}
