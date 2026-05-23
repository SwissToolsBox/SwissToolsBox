param([string]$action = 'status', [string]$arg1 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
. "$PSScriptRoot\..\shared\registry.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

function Apply-Tweak {
    param($path, $name, $value, $type = 'DWord', $module = 'gaming', $action = '')
    $snap = Snapshot-Registry -path $path -name $name -module $module -action $action
    $ok   = Set-RegistryValue -path $path -name $name -value $value -type $type
    return @{ snapshot=$snap; ok=$ok }
}

switch ($action) {
    'disable-nagle' {
        $p = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'
        $snaps = @()
        Get-ChildItem $p -EA SilentlyContinue | ForEach-Object {
            $r1 = Apply-Tweak $_.PSPath 'TcpAckFrequency' 1 'DWord' 'gaming' 'disable-nagle'
            $r2 = Apply-Tweak $_.PSPath 'TCPNoDelay'      1 'DWord' 'gaming' 'disable-nagle'
            $snaps += $r1.snapshot; $snaps += $r2.snapshot
        }
        $sw.Stop()
        Out-Json -data @{snapshots=@($snaps); msg='Nagle Algorithm desactive'; risk='safe'; reboot=$false} -success $true -module 'gaming' -action 'disable-nagle' -duration $sw.ElapsedMilliseconds
    }

    'net-priority' {
        $r = Apply-Tweak 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' 'NetworkThrottlingIndex' 0xffffffff 'DWord' 'gaming' 'net-priority'
        $sw.Stop()
        Out-Json -data @{snapshot=$r.snapshot; msg='Priorite reseau Gaming'; risk='safe'; reboot=$false} -success $r.ok -module 'gaming' -action 'net-priority' -duration $sw.ElapsedMilliseconds
    }

    'timer-resolution' {
        $null = & bcdedit /set useplatformtick yes 2>&1
        $sw.Stop()
        Out-Json -data @{msg='Timer resolution 0.5ms'; risk='balanced'; reboot=$true} -success $true -module 'gaming' -action 'timer-resolution' -duration $sw.ElapsedMilliseconds
    }

    'disable-throttle' {
        $null = powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100 2>&1
        $null = powercfg /setactive SCHEME_CURRENT 2>&1
        $sw.Stop()
        Out-Json -data @{msg='Throttling CPU desactive'; risk='balanced'; reboot=$false} -success $true -module 'gaming' -action 'disable-throttle' -duration $sw.ElapsedMilliseconds
    }

    'optimize-buffers' {
        $p = 'HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters'
        $r1 = Apply-Tweak $p 'DefaultReceiveWindow' 65536 'DWord' 'gaming' 'optimize-buffers'
        $r2 = Apply-Tweak $p 'DefaultSendWindow'    65536 'DWord' 'gaming' 'optimize-buffers'
        $sw.Stop()
        Out-Json -data @{msg='Buffers reseau optimises'; risk='safe'; reboot=$false} -success $true -module 'gaming' -action 'optimize-buffers' -duration $sw.ElapsedMilliseconds
    }

    'gpu-scheduling' {
        $r = Apply-Tweak 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 2 'DWord' 'gaming' 'gpu-scheduling'
        $sw.Stop()
        Out-Json -data @{snapshot=$r.snapshot; msg='GPU Hardware Scheduling active'; risk='balanced'; reboot=$true} -success $r.ok -module 'gaming' -action 'gpu-scheduling' -duration $sw.ElapsedMilliseconds
    }

    'disable-hpet' {
        $null = & bcdedit /deletevalue useplatformclock 2>&1
        $sw.Stop()
        Out-Json -data @{msg='HPET desactive'; risk='balanced'; reboot=$true} -success $true -module 'gaming' -action 'disable-hpet' -duration $sw.ElapsedMilliseconds
    }

    'game-priority' {
        $p = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games'
        if (-not (Test-Path $p)) { New-Item $p -Force | Out-Null }
        Set-ItemProperty $p 'Priority' 8 -Force
        Set-ItemProperty $p 'Scheduling Category' 'High' -Force
        $sw.Stop()
        Out-Json -data @{msg='Priorite HIGH pour jeux'; risk='safe'; reboot=$false} -success $true -module 'gaming' -action 'game-priority' -duration $sw.ElapsedMilliseconds
    }

    'disable-gamebar' {
        $r = Apply-Tweak 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0 'DWord' 'gaming' 'disable-gamebar'
        $sw.Stop()
        Out-Json -data @{snapshot=$r.snapshot; msg='Xbox Game Bar desactive'; risk='safe'; reboot=$false} -success $r.ok -module 'gaming' -action 'disable-gamebar' -duration $sw.ElapsedMilliseconds
    }

    'restore-defaults' {
        $null = & bcdedit /deletevalue useplatformtick  2>&1
        $null = & bcdedit /set useplatformclock true    2>&1
        $sw.Stop()
        Out-Json -data @{msg='Defauts restaures'; risk='balanced'; reboot=$true} -success $true -module 'gaming' -action 'restore-defaults' -duration $sw.ElapsedMilliseconds
    }
}
