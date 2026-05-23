param([string]$action = 'info', [string]$arg1 = '', [string]$arg2 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'info' {
        $adapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
        $ip  = (Get-NetIPAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4 -EA SilentlyContinue).IPAddress
        $gw  = (Get-NetRoute -InterfaceIndex $adapter.InterfaceIndex -DestinationPrefix '0.0.0.0/0' -EA SilentlyContinue).NextHop
        $dns = (Get-DnsClientServerAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4 -EA SilentlyContinue).ServerAddresses
        $stats = Get-NetAdapterStatistics -Name $adapter.Name -EA SilentlyContinue

        $data = @{
            local_ip  = $ip
            gateway   = $gw
            mac       = $adapter.MacAddress
            dns       = @($dns)
            adapter   = $adapter.Name
            type      = if ($adapter.Name -match 'Wi|Wireless|WLAN') { 'wifi' } else { 'ethernet' }
            speed     = $adapter.LinkSpeed
            bytes_sent     = if ($stats) { $stats.SentBytes } else { 0 }
            bytes_received = if ($stats) { $stats.ReceivedBytes } else { 0 }
        }
        $sw.Stop()
        Out-Json -data $data -success $true -module 'network' -action 'info' -duration $sw.ElapsedMilliseconds
    }

    'public-ip' {
        try {
            $ip = (Invoke-RestMethod 'https://api.ipify.org?format=json' -TimeoutSec 8).ip
            $sw.Stop()
            Out-Json -data @{ip=$ip} -success $true -module 'network' -action 'public-ip' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{error='Impossible de recuperer IP publique'} -success $false -module 'network' -action 'public-ip' -duration $sw.ElapsedMilliseconds
        }
    }

    'ping' {
        $host   = $arg1
        $count  = if ($arg2) { [int]$arg2 } else { 4 }
        $results = @()
        $failed  = 0
        for ($i = 0; $i -lt $count; $i++) {
            try {
                $r = Test-Connection $host -Count 1 -EA SilentlyContinue
                if ($r) { $results += $r.ResponseTime }
                else { $failed++ }
            } catch { $failed++ }
        }
        $avg = if ($results.Count -gt 0) { [math]::Round(($results | Measure-Object -Average).Average) } else { $null }
        $min = if ($results.Count -gt 0) { ($results | Measure-Object -Minimum).Minimum } else { $null }
        $max = if ($results.Count -gt 0) { ($results | Measure-Object -Maximum).Maximum } else { $null }
        $loss = [math]::Round(($failed / $count) * 100)

        $sw.Stop()
        Out-Json -data @{
            host    = $host
            sent    = $count
            received= $count - $failed
            lost    = $failed
            loss_pct= $loss
            avg_ms  = $avg
            min_ms  = $min
            max_ms  = $max
            ok      = ($failed -eq 0)
        } -success $true -module 'network' -action 'ping' -duration $sw.ElapsedMilliseconds
    }

    'tracert' {
        $host = $arg1
        $hops = @()
        try {
            $out = & tracert -d -h 30 $host 2>&1
            $out | Where-Object { $_ -match '^\s+\d+' } | ForEach-Object {
                if ($_ -match '^\s+(\d+)\s+(.+)') {
                    $hops += @{ hop=$matches[1]; info=$matches[2].Trim() }
                }
            }
        } catch {}
        $sw.Stop()
        Out-Json -data @{host=$host; hops=@($hops)} -success $true -module 'network' -action 'tracert' -duration $sw.ElapsedMilliseconds
    }

    'nslookup' {
        $host = $arg1
        $type = if ($arg2) { $arg2 } else { 'A' }
        try {
            $results = [System.Net.Dns]::GetHostAddresses($host) | ForEach-Object { $_.IPAddressToString }
            $sw.Stop()
            Out-Json -data @{host=$host; type=$type; results=@($results)} -success $true -module 'network' -action 'nslookup' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{host=$host; error='Resolution echouee'} -success $false -module 'network' -action 'nslookup' -duration $sw.ElapsedMilliseconds
        }
    }

    'whois' {
        $target = $arg1
        try {
            $info = Invoke-RestMethod "https://ipinfo.io/$target/json" -TimeoutSec 8
            $sw.Stop()
            Out-Json -data @{
                target  = $target
                ip      = $info.ip
                org     = $info.org
                country = $info.country
                city    = $info.city
                region  = $info.region
                postal  = $info.postal
                timezone= $info.timezone
                hostname= $info.hostname
            } -success $true -module 'network' -action 'whois' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{error='Whois echoue'} -success $false -module 'network' -action 'whois' -duration $sw.ElapsedMilliseconds
        }
    }

    'dns-benchmark' {
        $servers = @(
            @{name='Cloudflare';  ip='1.1.1.1'}
            @{name='Google';      ip='8.8.8.8'}
            @{name='OpenDNS';     ip='208.67.222.222'}
            @{name='Quad9';       ip='9.9.9.9'}
            @{name='AdGuard';     ip='94.140.14.14'}
            @{name='Comodo';      ip='8.26.56.26'}
        )
        $results = @()
        foreach ($srv in $servers) {
            $times = @()
            for ($i = 0; $i -lt 3; $i++) {
                $r = Test-Connection $srv.ip -Count 1 -EA SilentlyContinue
                if ($r) { $times += $r.ResponseTime }
            }
            $avg = if ($times.Count -gt 0) { [math]::Round(($times | Measure-Object -Average).Average) } else { 999 }
            $results += @{name=$srv.name; ip=$srv.ip; ms=$avg; ok=($times.Count -gt 0)}
        }
        $best = ($results | Sort-Object ms | Select-Object -First 1).name
        $sw.Stop()
        Out-Json -data @{servers=@($results); recommended=$best} -success $true -module 'network' -action 'dns-benchmark' -duration $sw.ElapsedMilliseconds
    }

    'set-dns' {
        $primary   = $arg1
        $secondary = $arg2
        try {
            Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
                Set-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -ServerAddresses @($primary, $secondary) -EA SilentlyContinue
            }
            $sw.Stop()
            Out-Json -data @{primary=$primary; secondary=$secondary} -success $true -module 'network' -action 'set-dns' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{error=$_.Exception.Message} -success $false -module 'network' -action 'set-dns' -duration $sw.ElapsedMilliseconds
        }
    }

    'scan-ports' {
        $host  = $arg1
        $range = $arg2
        $parts = $range -split '-'
        $from  = [int]$parts[0]
        $to    = if ($parts.Count -gt 1) { [int]$parts[1] } else { $from }
        $open  = @()
        $from..$to | ForEach-Object {
            $port = $_
            try {
                $tcp = [System.Net.Sockets.TcpClient]::new()
                $ar  = $tcp.BeginConnect($host, $port, $null, $null)
                if ($ar.AsyncWaitHandle.WaitOne(150)) { $open += $port }
                $tcp.Close()
            } catch {}
        }
        $sw.Stop()
        Out-Json -data @{host=$host; range=$range; open=@($open)} -success $true -module 'network' -action 'scan-ports' -duration $sw.ElapsedMilliseconds
    }

    'scan-lan' {
        $subnet = $arg1
        if (-not $subnet) {
            $adapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
            $ip = (Get-NetIPAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4 -EA SilentlyContinue).IPAddress
            if ($ip) { $subnet = ($ip -replace '\.\d+$', '') }
        }
        $devices = @()
        $jobs = @()
        1..254 | ForEach-Object {
            $target = "$subnet.$_"
            $jobs += Start-Job -ScriptBlock {
                param($t)
                $r = Test-Connection $t -Count 1 -TimeoutSeconds 1 -EA SilentlyContinue
                if ($r) {
                    $hn = try { [System.Net.Dns]::GetHostEntry($t).HostName } catch { '' }
                    @{ip=$t; hostname=$hn; ms=$r.ResponseTime}
                }
            } -ArgumentList $target
        }
        $jobs | Wait-Job | Receive-Job | Where-Object { $_ } | ForEach-Object { $devices += $_ }
        $jobs | Remove-Job

        $sw.Stop()
        Out-Json -data @{subnet=$subnet; devices=@($devices)} -success $true -module 'network' -action 'scan-lan' -duration $sw.ElapsedMilliseconds
    }

    'adapters' {
        $adapters = Get-NetAdapter | ForEach-Object {
            $stats = Get-NetAdapterStatistics -Name $_.Name -EA SilentlyContinue
            @{
                name   = $_.Name
                status = $_.Status
                mac    = $_.MacAddress
                speed  = $_.LinkSpeed
                type   = $_.MediaType
                sent   = if ($stats) { $stats.SentBytes }     else { 0 }
                recv   = if ($stats) { $stats.ReceivedBytes } else { 0 }
            }
        }
        $sw.Stop()
        Out-Json -data @{adapters=@($adapters)} -success $true -module 'network' -action 'adapters' -duration $sw.ElapsedMilliseconds
    }

    'reset' {
        try {
            netsh winsock reset | Out-Null
            netsh int ip reset  | Out-Null
            ipconfig /flushdns  | Out-Null
            $adapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
            if ($adapter) {
                ipconfig /release $adapter.Name | Out-Null
                ipconfig /renew   $adapter.Name | Out-Null
            }
            $sw.Stop()
            Out-Json -data @{reset=$true; reboot_required=$true} -success $true -module 'network' -action 'reset' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{error=$_.Exception.Message} -success $false -module 'network' -action 'reset' -duration $sw.ElapsedMilliseconds
        }
    }

    'wifi' {
        try {
            $profiles = netsh wlan show profiles 2>&1
            $current  = netsh wlan show interfaces 2>&1
            $signalLine = $current | Where-Object { $_ -match 'Signal' }
            $signal = if ($signalLine -match ':\s+(\d+)%') { [int]$matches[1] } else { $null }
            $ssid   = ($current | Where-Object { $_ -match 'SSID' -and $_ -notmatch 'BSSID' } | Select-Object -First 1) -replace '.*:\s+',''
            $sw.Stop()
            Out-Json -data @{signal=$signal; ssid=$ssid.Trim()} -success $true -module 'network' -action 'wifi' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{} -success $false -module 'network' -action 'wifi' -duration $sw.ElapsedMilliseconds
        }
    }

    'export' {
        $path = "$env:USERPROFILE\Desktop\SwissToolsBox_Network.txt"
        $content = @()
        $content += "=== Swiss ToolsBox - Configuration Reseau ==="
        $content += "Date : $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')"
        $content += ""
        $content += ipconfig /all
        Set-Content $path -Value $content -Encoding UTF8
        $sw.Stop()
        Out-Json -data @{path=$path} -success $true -module 'network' -action 'export' -duration $sw.ElapsedMilliseconds
    }

    'flush-dns' {
        $null = & ipconfig /flushdns 2>&1
        $sw.Stop()
        Out-Json -data @{done=$true} -success $true -module 'network' -action 'flush-dns' -duration $sw.ElapsedMilliseconds
    }

    'renew-dhcp' {
        try {
            $adapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
            if ($adapter) {
                $null = & ipconfig /release "$($adapter.Name)" 2>&1
                $null = & ipconfig /renew   "$($adapter.Name)" 2>&1
            }
            $ip = (Get-NetIPAddress -InterfaceIndex $adapter.InterfaceIndex -AddressFamily IPv4 -EA SilentlyContinue).IPAddress
            $sw.Stop()
            Out-Json -data @{done=$true; ip=$ip} -success $true -module 'network' -action 'renew-dhcp' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{error=$_.Exception.Message} -success $false -module 'network' -action 'renew-dhcp' -duration $sw.ElapsedMilliseconds
        }
    }
}
