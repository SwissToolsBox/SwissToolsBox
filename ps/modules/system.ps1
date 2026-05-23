param([string]$action = 'info')

. "$PSScriptRoot\..\shared\helpers.ps1"

$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'info' {
        $cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
        $os   = Get-CimInstance Win32_OperatingSystem
        $gpu  = Get-CimInstance Win32_VideoController | Select-Object -First 1
        $bios = Get-CimInstance Win32_BIOS
        $cs   = Get-CimInstance Win32_ComputerSystem
        $mon  = Get-CimInstance Win32_VideoController

        $upSec = (Get-Date) - $os.LastBootUpTime
        $rTot  = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
        $rFree = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
        $rUsed = [math]::Round($rTot - $rFree, 1)

        $disks = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -ne $null } | ForEach-Object {
            $t = $_.Used + $_.Free
            $p = if ($t -gt 0) { [math]::Round(($_.Used / $t) * 100) } else { 0 }
            @{
                name  = $_.Name
                used  = $_.Used
                free  = $_.Free
                total = $t
                pct   = $p
                label = Format-Size $_.Used
                labelTotal = Format-Size $t
            }
        }

        $procs = Get-Process | Sort-Object CPU -Descending | Select-Object -First 15 | ForEach-Object {
            @{
                name = $_.ProcessName
                cpu  = [math]::Round($_.CPU, 1)
                ram  = [math]::Round($_.WorkingSet / 1MB)
                pid  = $_.Id
            }
        }

        try { $cpuTemp = (Get-CimInstance -Namespace root/WMI -ClassName MSAcpi_ThermalZoneTemperature -EA SilentlyContinue | Select-Object -First 1).CurrentTemperature / 10 - 273.15 } catch { $cpuTemp = $null }
        try { $ramSpeed = (Get-CimInstance Win32_PhysicalMemory | Select-Object -First 1).Speed } catch { $ramSpeed = $null }

        $data = @{
            cpu = @{
                name    = $cpu.Name.Trim()
                load    = $cpu.LoadPercentage
                cores   = $cpu.NumberOfCores
                threads = $cpu.NumberOfLogicalProcessors
                freq    = [math]::Round($cpu.MaxClockSpeed / 1000, 1)
                temp    = if ($cpuTemp) { [math]::Round($cpuTemp, 1) } else { $null }
            }
            ram = @{
                total   = $rTot
                used    = $rUsed
                free    = $rFree
                pct     = [math]::Round(($rUsed / $rTot) * 100)
                speed   = $ramSpeed
            }
            gpu = @{
                name    = $gpu.Name
                vram    = $gpu.AdapterRAM
                driver  = $gpu.DriverVersion
            }
            os = @{
                name    = $os.Caption
                build   = $os.BuildNumber
                arch    = $os.OSArchitecture
                uptime  = '{0}j {1}h {2}m' -f [int]$upSec.TotalDays, $upSec.Hours, $upSec.Minutes
            }
            bios = @{
                version = $bios.SMBIOSBIOSVersion
                vendor  = $bios.Manufacturer
                date    = $bios.ReleaseDate
            }
            machine = @{
                type    = if ($cs.PCSystemType -eq 2) { 'laptop' } else { 'desktop' }
                model   = $cs.Model
                vendor  = $cs.Manufacturer
            }
            disks  = @($disks)
            procs  = @($procs)
        }

        $sw.Stop()
        Out-Json -data $data -success $true -module 'system' -action 'info' -duration $sw.ElapsedMilliseconds
    }

    'kill' {
        $targetPid = $args[0]
        try {
            Stop-Process -Id ([int]$targetPid) -Force -EA Stop
            $sw.Stop()
            Out-Json -data @{killed=$targetPid} -success $true -module 'system' -action 'kill' -duration $sw.ElapsedMilliseconds
        } catch {
            $sw.Stop()
            Out-Json -data @{error=$_.Exception.Message} -success $false -module 'system' -action 'kill' -duration $sw.ElapsedMilliseconds
        }
    }
}
