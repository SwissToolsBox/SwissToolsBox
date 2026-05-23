param([string]$action = 'status', [string]$arg1 = '', [string]$arg2 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
. "$PSScriptRoot\..\shared\registry.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'status' {
        $fw   = (Get-NetFirewallProfile | Where-Object { $_.Enabled } | Measure-Object).Count
        $mpc  = Get-MpComputerStatus -EA SilentlyContinue
        $data = @{
            fw_enabled    = ($fw -gt 0)
            fw_profiles   = $fw
            def_enabled   = ($null -ne $mpc -and $mpc.AntivirusEnabled)
            def_updated   = if ($mpc) { $mpc.AntivirusSignatureLastUpdated } else { $null }
            rtprotection  = if ($mpc) { $mpc.RealTimeProtectionEnabled } else { $false }
        }
        $sw.Stop()
        Out-Json -data $data -success $true -module 'security' -action 'status' -duration $sw.ElapsedMilliseconds
    }

    'fw-enable' {
        Set-NetFirewallProfile -All -Enabled True
        $sw.Stop()
        Out-Json -data @{done=$true} -success $true -module 'security' -action 'fw-enable' -duration $sw.ElapsedMilliseconds
    }

    'fw-disable' {
        Set-NetFirewallProfile -All -Enabled False
        $sw.Stop()
        Out-Json -data @{done=$true; warning='Firewall desactive'} -success $true -module 'security' -action 'fw-disable' -duration $sw.ElapsedMilliseconds
    }

    'fw-rules' {
        $rules = Get-NetFirewallRule | Where-Object { $_.Enabled -eq 'True' } | Select-Object -First 50 |
                 ForEach-Object { @{name=$_.DisplayName; direction=$_.Direction.ToString(); action=$_.Action.ToString()} }
        $sw.Stop()
        Out-Json -data @{rules=@($rules)} -success $true -module 'security' -action 'fw-rules' -duration $sw.ElapsedMilliseconds
    }

    'defender-scan' {
        Start-Process 'MpCmdRun.exe' '-Scan -ScanType 1' -WindowStyle Hidden
        $sw.Stop()
        Out-Json -data @{started=$true} -success $true -module 'security' -action 'defender-scan' -duration $sw.ElapsedMilliseconds
    }

    'defender-update' {
        Start-Process 'MpCmdRun.exe' '-SignatureUpdate' -WindowStyle Hidden
        $sw.Stop()
        Out-Json -data @{started=$true} -success $true -module 'security' -action 'defender-update' -duration $sw.ElapsedMilliseconds
    }

    'startup' {
        $items = Get-CimInstance Win32_StartupCommand | ForEach-Object {
            @{name=$_.Name; command=$_.Command; location=$_.Location; user=$_.User}
        }
        $sw.Stop()
        Out-Json -data @{items=@($items)} -success $true -module 'security' -action 'startup' -duration $sw.ElapsedMilliseconds
    }

    'netstat' {
        $conns = & netstat -ano 2>&1 | Select-Object -Skip 4 | Select-Object -First 30 |
                 ForEach-Object { $_.Trim() }
        $sw.Stop()
        Out-Json -data @{connections=@($conns)} -success $true -module 'security' -action 'netstat' -duration $sw.ElapsedMilliseconds
    }

    'services-audit' {
        $suspicious = @('TeamViewer','AnyDesk','RemotePC','LogMeIn','GoToAssist')
        $services = Get-Service | Where-Object { $_.Status -eq 'Running' -and $_.StartType -eq 'Automatic' } |
                    Sort-Object DisplayName | Select-Object -First 50 | ForEach-Object {
                        @{
                            name    = $_.DisplayName
                            id      = $_.Name
                            status  = $_.Status.ToString()
                            suspect = ($suspicious -contains $_.Name)
                        }
                    }
        $sw.Stop()
        Out-Json -data @{services=@($services)} -success $true -module 'security' -action 'services-audit' -duration $sw.ElapsedMilliseconds
    }

    'kb-list' {
        $kbs = Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 30 |
               ForEach-Object { @{id=$_.HotFixID; desc=$_.Description; date=$_.InstalledOn} }
        $sw.Stop()
        Out-Json -data @{kbs=@($kbs)} -success $true -module 'security' -action 'kb-list' -duration $sw.ElapsedMilliseconds
    }

    'wu-pause' {
        Set-RegistryValue 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' 'NoAutoUpdate' 1 'DWord'
        $sw.Stop()
        Out-Json -data @{done=$true} -success $true -module 'security' -action 'wu-pause' -duration $sw.ElapsedMilliseconds
    }

    'wu-resume' {
        Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' 'NoAutoUpdate' 0 -Force -EA SilentlyContinue
        $sw.Stop()
        Out-Json -data @{done=$true} -success $true -module 'security' -action 'wu-resume' -duration $sw.ElapsedMilliseconds
    }

    # ── RDP ──────────────────────────────────────────────────────
    'rdp-status' {
        $ts   = Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -EA SilentlyContinue
        $rdp  = Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -EA SilentlyContinue
        $data = @{
            enabled = ($ts -and $ts.fDenyTSConnections -eq 0)
            port    = if ($rdp -and $rdp.PortNumber) { $rdp.PortNumber } else { 3389 }
            nla     = ($rdp -and $rdp.UserAuthenticationRequired -eq 1)
        }
        $sw.Stop()
        Out-Json -data $data -success $true -module 'security' -action 'rdp-status' -duration $sw.ElapsedMilliseconds
    }

    'rdp-enable' {
        Set-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' 'fDenyTSConnections' 0 -Force
        $null = netsh advfirewall firewall set rule group="Remote Desktop" new enable=Yes 2>&1
        $sw.Stop()
        Out-Json -data @{enabled=$true} -success $true -module 'security' -action 'rdp-enable' -duration $sw.ElapsedMilliseconds
    }

    'rdp-disable' {
        Set-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' 'fDenyTSConnections' 1 -Force
        $null = netsh advfirewall firewall set rule group="Remote Desktop" new enable=No 2>&1
        $sw.Stop()
        Out-Json -data @{enabled=$false} -success $true -module 'security' -action 'rdp-disable' -duration $sw.ElapsedMilliseconds
    }

    'rdp-port' {
        $newPort = [int]$arg1
        if ($newPort -lt 1 -or $newPort -gt 65535) { $newPort = 3389 }
        Set-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' 'PortNumber' $newPort -Type DWord -Force
        $null = netsh advfirewall firewall delete rule name="STB-RDP-Custom" 2>&1
        $null = netsh advfirewall firewall add rule name="STB-RDP-Custom" protocol=TCP dir=in localport=$newPort action=allow 2>&1
        $sw.Stop()
        Out-Json -data @{port=$newPort} -success $true -module 'security' -action 'rdp-port' -duration $sw.ElapsedMilliseconds
    }

    # ── FIREWALL PORTS ──────────────────────────────────────────
    'fw-open' {
        $port     = $arg1
        $proto    = if ($arg2) { $arg2.ToUpper() } else { 'TCP' }
        $ruleName = "STB-Allow-$proto-$port"
        $null = netsh advfirewall firewall delete rule name="$ruleName" 2>&1
        $null = netsh advfirewall firewall add rule name="$ruleName" protocol=$proto dir=in localport=$port action=allow 2>&1
        $sw.Stop()
        Out-Json -data @{port=$port; protocol=$proto; name=$ruleName; action='allow'} -success $true -module 'security' -action 'fw-open' -duration $sw.ElapsedMilliseconds
    }

    'fw-block' {
        $port     = $arg1
        $proto    = if ($arg2) { $arg2.ToUpper() } else { 'TCP' }
        $ruleName = "STB-Block-$proto-$port"
        $null = netsh advfirewall firewall delete rule name="$ruleName" 2>&1
        $null = netsh advfirewall firewall add rule name="$ruleName" protocol=$proto dir=in localport=$port action=block 2>&1
        $sw.Stop()
        Out-Json -data @{port=$port; protocol=$proto; name=$ruleName; action='block'} -success $true -module 'security' -action 'fw-block' -duration $sw.ElapsedMilliseconds
    }

    'fw-delete' {
        $port  = $arg1
        $proto = if ($arg2) { $arg2.ToUpper() } else { 'TCP' }
        $null = netsh advfirewall firewall delete rule name="STB-Allow-$proto-$port"  2>&1
        $null = netsh advfirewall firewall delete rule name="STB-Block-$proto-$port"  2>&1
        $sw.Stop()
        Out-Json -data @{port=$port; deleted=$true} -success $true -module 'security' -action 'fw-delete' -duration $sw.ElapsedMilliseconds
    }

    'fw-custom-rules' {
        $rules = @()
        $null = netsh advfirewall firewall show rule name="STB-*" 2>&1 | ForEach-Object {
            if ($_ -match '^Rule Name:\s+(.+)') { $cur = @{name=$matches[1].Trim()} }
            elseif ($_ -match '^LocalPort:\s+(.+)' -and $cur) { $cur.port = $matches[1].Trim() }
            elseif ($_ -match '^Protocol:\s+(.+)' -and $cur) { $cur.protocol = $matches[1].Trim() }
            elseif ($_ -match '^Action:\s+(.+)' -and $cur) { $cur.action = $matches[1].Trim(); $rules += $cur; $cur = $null }
        }
        $sw.Stop()
        Out-Json -data @{rules=@($rules)} -success $true -module 'security' -action 'fw-custom-rules' -duration $sw.ElapsedMilliseconds
    }
}
