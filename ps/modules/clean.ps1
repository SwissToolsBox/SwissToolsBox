param([string]$action = 'sizes', [string]$arg1 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

$PATHS = @{
    windows_temp   = "$env:windir\Temp"
    user_temp      = $env:TEMP
    prefetch       = "$env:windir\Prefetch"
    thumbnails     = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
    recent         = "$env:APPDATA\Microsoft\Windows\Recent"
    windows_update = "$env:windir\SoftwareDistribution\Download"
    chrome_cache   = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
    firefox_cache  = "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles"
    edge_cache     = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
}

switch ($action) {
    'sizes' {
        $data = @{}
        foreach ($k in $PATHS.Keys) { $data[$k] = Get-FolderSize $PATHS[$k] }
        try {
            $rb = (New-Object -ComObject Shell.Application).Namespace(0xA).Items() |
                  Measure-Object -Property Size -Sum -EA SilentlyContinue
            $data['recycle'] = $rb.Sum
        } catch { $data['recycle'] = 0 }
        $sw.Stop()
        Out-Json -data $data -success $true -module 'clean' -action 'sizes' -duration $sw.ElapsedMilliseconds
    }

    'clean' {
        $type = $arg1
        if ($type -eq 'windows_update') {
            Stop-Service wuauserv -Force -EA SilentlyContinue
            $r = Clean-Directory $PATHS[$type]
            Start-Service wuauserv -EA SilentlyContinue
        } elseif ($PATHS.ContainsKey($type)) {
            $r = Clean-Directory $PATHS[$type]
        } else { $r = @{count=0;freed=0} }
        $sw.Stop()
        Out-Json -data $r -success $true -module 'clean' -action "clean-$type" -duration $sw.ElapsedMilliseconds
    }

    'recycle' {
        Clear-RecycleBin -Force -EA SilentlyContinue
        $sw.Stop()
        Out-Json -data @{done=$true} -success $true -module 'clean' -action 'recycle' -duration $sw.ElapsedMilliseconds
    }

    'analyze' {
        $data = @{}
        foreach ($k in $PATHS.Keys) { $data[$k] = Get-FolderSize $PATHS[$k] }
        $sw.Stop()
        Out-Json -data $data -success $true -module 'clean' -action 'analyze' -duration $sw.ElapsedMilliseconds
    }

    'big-files' {
        $items = Get-ChildItem "$env:USERPROFILE" -Recurse -File -EA SilentlyContinue |
                 Sort-Object Length -Descending | Select-Object -First 20 |
                 ForEach-Object { @{name=$_.Name; path=$_.FullName; size=$_.Length} }
        $sw.Stop()
        Out-Json -data @{files=@($items)} -success $true -module 'clean' -action 'big-files' -duration $sw.ElapsedMilliseconds
    }

    'logs' {
        wevtutil el 2>$null | ForEach-Object { $null = & wevtutil cl "$_" 2>&1 }
        $sw.Stop()
        Out-Json -data @{done=$true} -success $true -module 'clean' -action 'logs' -duration $sw.ElapsedMilliseconds
    }

    'winsxs-analyze' {
        $out = & dism /Online /Cleanup-Image /AnalyzeComponentStore 2>&1 | Out-String
        $sw.Stop()
        Out-Json -data @{output=$out} -success $true -module 'clean' -action 'winsxs-analyze' -duration $sw.ElapsedMilliseconds
    }

    'winsxs-compress' {
        $out = & dism /Online /Cleanup-Image /StartComponentCleanup 2>&1 | Out-String
        $sw.Stop()
        Out-Json -data @{output=$out} -success $true -module 'clean' -action 'winsxs-compress' -duration $sw.ElapsedMilliseconds
    }
}
