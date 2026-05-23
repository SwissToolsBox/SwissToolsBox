# ============================================================
#  System.ps1 -- Page Systeme
# ============================================================

function Load-System {
    UI {
        FC("S_Cpu").Text  = "Chargement..."
        FC("S_Ram").Text  = "..."
        FC("S_Os").Text   = "..."
        FC("S_Gpu").Text  = "..."
    }

    Run-BG {
        # CPU
        $cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1)
        $cpuName = $cpu.Name.Trim()
        $cores   = "$($cpu.NumberOfCores)c / $($cpu.NumberOfLogicalProcessors)t"
        $load    = $cpu.LoadPercentage

        # RAM
        $os      = Get-CimInstance Win32_OperatingSystem
        $ramTotal= [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
        $ramFree = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
        $ramUsed = [math]::Round($ramTotal - $ramFree, 1)
        $ramPct  = [math]::Round(($ramUsed / $ramTotal) * 100)

        # OS
        $osName  = $os.Caption
        $build   = $os.BuildNumber
        $upSec   = (Get-Date) - $os.LastBootUpTime
        $uptime  = "{0}j {1}h {2}m" -f [int]$upSec.TotalDays, $upSec.Hours, $upSec.Minutes

        # GPU
        $gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
        $gpuName = $gpu.Name
        $gpuMem  = if ($gpu.AdapterRAM) { Format-Size $gpu.AdapterRAM } else { "N/A" }

        # Disques
        $disks = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -ne $null } | ForEach-Object {
            $total = $_.Used + $_.Free
            $pct   = if ($total -gt 0) { [math]::Round(($_.Used / $total) * 100) } else { 0 }
            "$($_.Name): $(Format-Size $_.Used) / $(Format-Size $total) ($pct%)"
        }

        # Processus top CPU
        $procs = Get-Process | Sort-Object CPU -Descending | Select-Object -First 15 |
                 ForEach-Object { "{0,-28} {1,6} Mo" -f $_.ProcessName, [math]::Round($_.WorkingSet / 1MB) }

        UI {
            FC("S_Cpu").Text     = $cpuName
            FC("S_CpuLoad").Text = "$load% -- $cores"
            FC("PB_Cpu").Value   = $load

            FC("S_Ram").Text      = "${ramUsed} GB"
            FC("S_RamDetail").Text= "${ramUsed} / ${ramTotal} GB utilises"
            FC("PB_Ram").Value    = $ramPct

            FC("S_Os").Text    = "$osName (Build $build)"
            FC("S_Uptime").Text= "Uptime : $uptime"

            FC("S_Gpu").Text   = $gpuName
            FC("S_GpuMem").Text= "VRAM : $gpuMem"

            $lb = FC("S_Disks"); $lb.Items.Clear()
            $disks | ForEach-Object { $lb.Items.Add($_) | Out-Null }

            $lp = FC("S_Procs"); $lp.Items.Clear()
            $procs | ForEach-Object { $lp.Items.Add($_) | Out-Null }
        }

        Add-Log (FC("Log_System")) "Systeme rafraichi -- $cpuName" "#059669"
    }
}

function Wire-System {
    FC("N_System").Add_Click({ Run-BG { Load-System } })

    FC("S_Procs").Add_MouseDoubleClick({
        $sel = FC("S_Procs").SelectedItem
        if ($sel) {
            $name = $sel.ToString().Split(' ')[0].Trim()
            $r = [System.Windows.MessageBox]::Show("Terminer le processus '$name' ?", "Swiss ToolsBox", "YesNo", "Warning")
            if ($r -eq "Yes") {
                Get-Process -Name $name -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
                Add-Log (FC("Log_System")) "Processus termine : $name" "#DC2626"
                Run-BG { Load-System }
            }
        }
    })

    FC("RefreshSystem").Add_Click({ Run-BG { Load-System } })
    FC("KillProc").Add_Click({
        $sel = FC("S_Procs").SelectedItem
        if ($sel) {
            $name = $sel.ToString().Split(' ')[0].Trim()
            Get-Process -Name $name -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
            Add-Log (FC("Log_System")) "Processus termine : $name" "#DC2626"
            Run-BG { Load-System }
        }
    })
}
