# ============================================================
#  Network.ps1
# ============================================================
function Load-Network {
    Run-BG {
        $adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
        $ip = (Get-NetIPAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4 -EA SilentlyContinue).IPAddress
        $gw = (Get-NetRoute -InterfaceIndex $adapter.InterfaceIndex -DestinationPrefix "0.0.0.0/0" -EA SilentlyContinue).NextHop
        $mac = $adapter.MacAddress
        $dns = (Get-DnsClientServerAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4 -EA SilentlyContinue).ServerAddresses -join ", "
        UI {
            FC("N_LocalIp").Text  = if ($ip)  { $ip }  else { "N/A" }
            FC("N_Gateway").Text  = if ($gw)  { "GW : $gw" }  else { "" }
            FC("N_Mac").Text      = if ($mac) { "MAC : $mac" } else { "" }
            FC("N_Dns").Text      = if ($dns) { $dns } else { "N/A" }
        }
        Add-Log (FC("Log_Ping")) "Reseau charge -- IP : $ip" "#059669"
    }
}

function Set-DNS($p, $s, $name) {
    Run-BG {
        $adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }
        foreach ($a in $adapters) {
            Set-DnsClientServerAddress -InterfaceIndex $a.InterfaceIndex -ServerAddresses @($p, $s) -EA SilentlyContinue
        }
        Add-Log (FC("Log_Ping")) "[OK] DNS $name applique ($p / $s)" "#059669"
        Load-Network
    }
}

function Wire-Network {
    FC("N_Network").Add_Click({ Load-Network })
    FC("GetPublicIp").Add_Click({
        Run-BG {
            try {
                $pub = (Invoke-RestMethod "https://api.ipify.org?format=json" -TimeoutSec 5).ip
                UI { FC("N_PublicIp").Text = $pub }
                Add-Log (FC("Log_Ping")) "IP publique : $pub" "#059669"
            } catch { Add-Log (FC("Log_Ping")) "Impossible de recuperer l'IP publique" "#DC2626" }
        }
    })
    FC("DnsGoogle").Add_Click({ Set-DNS "8.8.8.8"        "8.8.4.4"       "Google" })
    FC("DnsCF").Add_Click({     Set-DNS "1.1.1.1"        "1.0.0.1"       "Cloudflare" })
    FC("DnsOpenDNS").Add_Click({Set-DNS "208.67.222.222" "208.67.220.220" "OpenDNS" })
    FC("FlushDns").Add_Click({  Clear-DnsClientCache; Add-Log (FC("Log_Ping")) "[OK] Cache DNS vide" "#059669" })
    FC("RenewDhcp").Add_Click({
        Run-BG {
            $iface = (Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1).Name
            ipconfig /release "$iface" 2>$null; ipconfig /renew "$iface" 2>$null
            Add-Log (FC("Log_Ping")) "[OK] DHCP renouvele" "#059669"
            Load-Network
        }
    })
    FC("DoPing").Add_Click({
        Run-BG {
            $h = FC("TxtHost").Text
            $r = Test-Connection $h -Count 4 -EA SilentlyContinue
            if ($r) {
                $avg = [math]::Round(($r.ResponseTime | Measure-Object -Average).Average)
                Add-Log (FC("Log_Ping")) "Ping $h -- $avg ms (4 paquets)" "#059669"
            } else { Add-Log (FC("Log_Ping")) "Ping $h -- Echec" "#DC2626" }
        }
    })
    FC("DoTracert").Add_Click({ Start-Process "cmd" "/k tracert $((FC('TxtHost')).Text)" })
    FC("DoWhois").Add_Click({
        Run-BG {
            $h = FC("TxtHost").Text
            try {
                $r = Invoke-RestMethod "https://ipinfo.io/$h/json" -TimeoutSec 5
                $info = "Host : $h`nOrg  : $($r.org)`nPays : $($r.country)`nVille: $($r.city)"
                Add-Log (FC("Log_Ping")) $info "#374151"
            } catch { Add-Log (FC("Log_Ping")) "Whois $h -- Echec" "#DC2626" }
        }
    })
    FC("ScanPorts").Add_Click({
        Run-BG {
            $h = FC("TxtScanHost").Text
            $range = FC("TxtScanPorts").Text
            $parts = $range -split "-"
            $from = [int]$parts[0]; $to = if ($parts.Count -gt 1) { [int]$parts[1] } else { $from }
            Add-Log (FC("Log_Ports")) "Scan $h ports $from-$to..." "#2563EB"
            $open = @()
            $from..$to | ForEach-Object {
                $port = $_
                try {
                    $tcp = [System.Net.Sockets.TcpClient]::new()
                    $r   = $tcp.BeginConnect($h, $port, $null, $null)
                    if ($r.AsyncWaitHandle.WaitOne(100)) { $open += $port }
                    $tcp.Close()
                } catch {}
            }
            if ($open.Count -gt 0) {
                Add-Log (FC("Log_Ports")) "Ports ouverts : $($open -join ', ')" "#059669"
            } else { Add-Log (FC("Log_Ports")) "Aucun port ouvert detecte" "#6B7280" }
        }
    })
    FC("DoNslookup").Add_Click({
        Run-BG {
            $h  = FC("TxtNslookup").Text
            try {
                $r = [System.Net.Dns]::GetHostAddresses($h) | ForEach-Object { $_.IPAddressToString }
                Add-Log (FC("Log_Dns")) "$h -> $($r -join ', ')" "#059669"
            } catch { Add-Log (FC("Log_Dns")) "Resolution $h -- Echec" "#DC2626" }
        }
    })
    FC("ShowAdapters").Add_Click({
        Run-BG {
            Get-NetAdapter | ForEach-Object {
                Add-Log (FC("Log_Ping")) "$($_.Name) -- $($_.Status) -- $($_.MacAddress)" "#374151"
            }
        }
    })
    FC("ResetWinsock").Add_Click({
        $r = [System.Windows.MessageBox]::Show("Reinitialiser Winsock ? (redemarrage requis)", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -eq "Yes") { Start-Process "netsh" "winsock reset" -Verb RunAs -WindowStyle Hidden; Add-Log (FC("Log_Ping")) "[OK] Winsock reset -- redemarrez" "#059669" }
    })
    FC("ResetTcpIp").Add_Click({
        $r = [System.Windows.MessageBox]::Show("Reinitialiser TCP/IP ?", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -eq "Yes") { Start-Process "netsh" "int ip reset" -Verb RunAs -WindowStyle Hidden; Add-Log (FC("Log_Ping")) "[OK] TCP/IP reset" "#059669" }
    })
    FC("SpeedLatency").Add_Click({
        Run-BG {
            $hosts = @("8.8.8.8","1.1.1.1","9.9.9.9","208.67.222.222")
            foreach ($h in $hosts) {
                $r = Test-Connection $h -Count 2 -EA SilentlyContinue
                if ($r) {
                    $ms = [math]::Round(($r.ResponseTime | Measure-Object -Average).Average)
                    Add-Log (FC("Log_Speed")) "$h -- $ms ms" $(if ($ms -lt 20) {"#059669"} elseif ($ms -lt 80) {"#D97706"} else {"#DC2626"})
                } else { Add-Log (FC("Log_Speed")) "$h -- Injoignable" "#DC2626" }
            }
        }
    })
}
