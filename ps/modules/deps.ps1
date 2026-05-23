param([string]$action = 'scan', [string]$arg1 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

function Test-Dep {
    param([string]$id)
    switch ($id) {
        'dotnet8'  {
            try {
                $v = & dotnet --list-runtimes 2>&1 | Where-Object { $_ -match 'NETCore.App 8' } | Select-Object -First 1
                return @{ok=($null -ne $v -and $v -ne ''); version=if($v){($v -split ' ')[1]}else{'--'}; critical=$true}
            } catch { return @{ok=$false; version='--'; critical=$true} }
        }
        'dotnet6'  {
            try {
                $v = & dotnet --list-runtimes 2>&1 | Where-Object { $_ -match 'NETCore.App 6' } | Select-Object -First 1
                return @{ok=($null -ne $v -and $v -ne ''); version=if($v){($v -split ' ')[1]}else{'--'}; critical=$false}
            } catch { return @{ok=$false; version='--'; critical=$false} }
        }
        'netfx48'  {
            $k = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -EA SilentlyContinue
            $ok = ($null -ne $k) -and ($k.Release -ge 528040)
            return @{ok=$ok; version=if($ok){"4.8 ($($k.Release))"}else{'--'}; critical=$true}
        }
        'vcrx64'   {
            $ok = Test-Path 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64' -EA SilentlyContinue
            return @{ok=[bool]$ok; version=if($ok){'Installe'}else{'--'}; critical=$true}
        }
        'vcrx86'   {
            $ok = Test-Path 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x86' -EA SilentlyContinue
            return @{ok=[bool]$ok; version=if($ok){'Installe'}else{'--'}; critical=$true}
        }
        'directx'  {
            $dx = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\DirectX' -EA SilentlyContinue).Version
            return @{ok=($null -ne $dx); version=if($dx){$dx}else{'--'}; critical=$false}
        }
        'webview2' {
            $k = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
            $wv = Get-ItemProperty $k -EA SilentlyContinue
            if (-not $wv) { $wv = Get-ItemProperty 'HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}' -EA SilentlyContinue }
            return @{ok=($null -ne $wv); version=if($wv){$wv.pv}else{'--'}; critical=$false}
        }
        'java'     {
            try {
                $j = & java -version 2>&1 | Select-Object -First 1
                $ok = "$j" -match 'version'
                return @{ok=$ok; version=if($ok){("$j" -replace '.*"(.*)".*','$1')}else{'--'}; critical=$false}
            } catch { return @{ok=$false; version='--'; critical=$false} }
        }
        'winget'   {
            try {
                $wg = & winget --version 2>&1
                $ok = "$wg" -match 'v\d'
                return @{ok=$ok; version=if($ok){"$wg".Trim()}else{'--'}; critical=$true}
            } catch { return @{ok=$false; version='--'; critical=$true} }
        }
    }
    return @{ok=$false; version='--'; critical=$false}
}

$ALL_DEPS = @('dotnet8','dotnet6','netfx48','vcrx64','vcrx86','directx','webview2','java','winget')

switch ($action) {
    'scan' {
        $results = @{}
        foreach ($id in $ALL_DEPS) { $results[$id] = Test-Dep $id }
        $ok    = ($results.Values | Where-Object { $_.ok }).Count
        $total = $ALL_DEPS.Count
        $score = [math]::Round(($ok / $total) * 100)
        $sw.Stop()
        Out-Json -data @{deps=$results; score=$score; ok=$ok; total=$total} -success $true -module 'deps' -action 'scan' -duration $sw.ElapsedMilliseconds
    }

    'detect' {
        $id = $arg1
        $r  = Test-Dep $id
        $sw.Stop()
        Out-Json -data $r -success $true -module 'deps' -action "detect-$id" -duration $sw.ElapsedMilliseconds
    }

    'repair' {
        $id = $arg1
        $wingetIds = @{
            dotnet8  = 'Microsoft.DotNet.Runtime.8'
            dotnet6  = 'Microsoft.DotNet.Runtime.6'
            netfx48  = 'Microsoft.DotNet.Framework.DeveloperPack_4'
            vcrx64   = 'Microsoft.VCRedist.2015+.x64'
            vcrx86   = 'Microsoft.VCRedist.2015+.x86'
            webview2 = 'Microsoft.EdgeWebView2Runtime'
            java     = 'Oracle.JavaRuntimeEnvironment'
        }
        if ($wingetIds.ContainsKey($id)) {
            $out = & winget install --id $wingetIds[$id] --silent --accept-package-agreements --accept-source-agreements 2>&1 | Out-String
            $after = Test-Dep $id
            $sw.Stop()
            Out-Json -data @{id=$id; output=$out; result=$after} -success $after.ok -module 'deps' -action "repair-$id" -duration $sw.ElapsedMilliseconds
        } else {
            $sw.Stop()
            Out-Json -data @{error='Reparation automatique non disponible pour ce composant'} -success $false -module 'deps' -action "repair-$id" -duration $sw.ElapsedMilliseconds
        }
    }
}
