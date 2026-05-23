param([string]$action = 'check-installed', [string]$arg1 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'check-installed' {
        $id = $arg1
        try {
            $out = & winget list --id $id 2>&1 | Out-String
            $installed = $out -match $id
            $version   = if ($installed -and $out -match '(\d+\.\d+[\.\d]*)') { $matches[1] } else { $null }
            $sw.Stop()
            Out-Json -data @{id=$id; installed=$installed; version=$version} -success $true -module 'software' -action 'check-installed' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{id=$id; installed=$false} -success $true -module 'software' -action 'check-installed' -duration $sw.ElapsedMilliseconds
        }
    }

    'install' {
        $id  = $arg1
        $out = & winget install --id $id --silent --accept-package-agreements --accept-source-agreements 2>&1 | Out-String
        $ok  = $LASTEXITCODE -eq 0
        $sw.Stop()
        Out-Json -data @{id=$id; output=$out; installed=$ok} -success $ok -module 'software' -action 'install' -duration $sw.ElapsedMilliseconds
    }

    'update-all' {
        $out = & winget upgrade --all --silent --accept-package-agreements --accept-source-agreements 2>&1 | Out-String
        $sw.Stop()
        Out-Json -data @{output=$out} -success $true -module 'software' -action 'update-all' -duration $sw.ElapsedMilliseconds
    }

    'check-updates' {
        $out = & winget upgrade 2>&1 | Out-String
        $sw.Stop()
        Out-Json -data @{output=$out} -success $true -module 'software' -action 'check-updates' -duration $sw.ElapsedMilliseconds
    }

    'installed-apps' {
        $apps = Get-Package -EA SilentlyContinue | Sort-Object Name | Select-Object -First 100 |
                ForEach-Object { @{name=$_.Name; version=$_.Version; provider=$_.ProviderName} }
        $sw.Stop()
        Out-Json -data @{apps=@($apps)} -success $true -module 'software' -action 'installed-apps' -duration $sw.ElapsedMilliseconds
    }
}
