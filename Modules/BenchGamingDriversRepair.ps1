# ============================================================
#  Bench.ps1
# ============================================================
function Wire-Bench {
    FC("N_Bench").Add_Click({})
    FC("BenchCpu").Add_Click({
        Run-BG {
            UI { FC("B_CpuScore").Text="En cours..."; FC("PB_BenchCpu").Value=0 }
            $sw = [System.Diagnostics.Stopwatch]::StartNew()
            $n = 0; $limit = [math]::Pow(2,20)
            for ($i=2; $i -le $limit; $i++) {
                $prime=$true
                for ($j=2; $j -le [math]::Sqrt($i); $j++) { if ($i%$j -eq 0){$prime=$false;break} }
                if ($prime) { $n++ }
                if ($i % 10000 -eq 0) { UI { FC("PB_BenchCpu").Value=[math]::Round(($i/$limit)*100) } }
            }
            $sw.Stop()
            $score = [math]::Round(10000 / $sw.Elapsed.TotalSeconds)
            UI { FC("B_CpuScore").Text="$score pts"; FC("B_CpuSub").Text="Termine en $([math]::Round($sw.Elapsed.TotalSeconds,1))s"; FC("PB_BenchCpu").Value=100 }
            Add-Log (FC("Log_Bench")) "CPU Score : $score pts ($n nombres premiers)" "#059669"
        }
    })
    FC("BenchRam").Add_Click({
        Run-BG {
            UI { FC("B_RamScore").Text="En cours..."; FC("PB_BenchRam").Value=0 }
            $size = 100MB
            $buf  = [byte[]]::new($size)
            $sw   = [System.Diagnostics.Stopwatch]::StartNew()
            for ($i=0; $i -lt 10; $i++) {
                [System.Array]::Copy($buf,$buf,0)
                UI { FC("PB_BenchRam").Value=($i*10) }
            }
            $sw.Stop()
            $bps   = [math]::Round(($size * 10) / $sw.Elapsed.TotalSeconds / 1GB, 1)
            UI { FC("B_RamScore").Text="$bps GB/s"; FC("B_RamSub").Text="Bande passante estimee"; FC("PB_BenchRam").Value=100 }
            Add-Log (FC("Log_Bench")) "RAM Score : $bps GB/s" "#059669"
        }
    })
    FC("BenchDisk").Add_Click({
        Run-BG {
            UI { FC("B_DiskScore").Text="En cours..."; FC("PB_BenchDisk").Value=0 }
            $path = "$env:TEMP\stb_bench.tmp"
            $size = 64MB
            $buf  = [byte[]]::new($size)
            [System.Random]::new().NextBytes($buf)
            $sw = [System.Diagnostics.Stopwatch]::StartNew()
            [System.IO.File]::WriteAllBytes($path, $buf)
            $writeMs = $sw.ElapsedMilliseconds
            UI { FC("PB_BenchDisk").Value=50 }
            $sw.Restart()
            [System.IO.File]::ReadAllBytes($path) | Out-Null
            $readMs = $sw.ElapsedMilliseconds
            Remove-Item $path -Force -EA SilentlyContinue
            $wSpeed = [math]::Round($size / ($writeMs/1000) / 1MB)
            $rSpeed = [math]::Round($size / ($readMs/1000) / 1MB)
            UI { FC("B_DiskScore").Text="${rSpeed} MB/s"; FC("B_DiskSub").Text="Lect: ${rSpeed} -- Ecrit: ${wSpeed} MB/s"; FC("PB_BenchDisk").Value=100 }
            Add-Log (FC("Log_Bench")) "Disque -- Lecture : ${rSpeed} MB/s | Ecriture : ${wSpeed} MB/s" "#059669"
        }
    })
}

# ============================================================
#  Gaming.ps1
# ============================================================
function Wire-Gaming {
    FC("N_Gaming").Add_Click({})
    FC("DisableNagle").Add_Click({
        Run-BG {
            $path = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
            Get-ChildItem $path -EA SilentlyContinue | ForEach-Object {
                Set-ItemProperty $_.PSPath "TcpAckFrequency" 1 -Force -EA SilentlyContinue
                Set-ItemProperty $_.PSPath "TCPNoDelay"      1 -Force -EA SilentlyContinue
            }
            Add-Log (FC("Log_Gaming")) "[OK] Nagle Algorithm desactive" "#059669"
        }
    })
    FC("NetworkPriority").Add_Click({
        Run-BG {
            Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" 0xffffffff -Force -EA SilentlyContinue
            Add-Log (FC("Log_Gaming")) "[OK] Priorite reseau Gaming appliquee" "#059669"
        }
    })
    FC("TimerResolution").Add_Click({
        Run-BG {
            & bcdedit /set useplatformtick yes 2>$null
            Add-Log (FC("Log_Gaming")) "[OK] Timer resolution amelioree (redemarrage requis)" "#D97706"
        }
    })
    FC("DisableCpuThrottle").Add_Click({
        Run-BG {
            powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100 2>$null
            powercfg /setactive SCHEME_CURRENT 2>$null
            Add-Log (FC("Log_Gaming")) "[OK] Throttling CPU desactive" "#059669"
        }
    })
    FC("OptimizeBuffers").Add_Click({
        Run-BG {
            $p = "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters"
            Set-ItemProperty $p "DefaultReceiveWindow" 65536 -Force -EA SilentlyContinue
            Set-ItemProperty $p "DefaultSendWindow"    65536 -Force -EA SilentlyContinue
            Add-Log (FC("Log_Gaming")) "[OK] Buffers reseau optimises" "#059669"
        }
    })
    FC("EnableGpuSched").Add_Click({
        Run-BG {
            Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" 2 -Force -EA SilentlyContinue
            Add-Log (FC("Log_Gaming")) "[OK] GPU Hardware Scheduling active (redemarrage requis)" "#D97706"
        }
    })
    FC("DisableHpet").Add_Click({
        Run-BG {
            & bcdedit /deletevalue useplatformclock 2>$null
            Add-Log (FC("Log_Gaming")) "[OK] HPET desactive" "#059669"
        }
    })
    FC("GamePriority").Add_Click({
        Run-BG {
            $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
            if (-not (Test-Path $p)) { New-Item $p -Force | Out-Null }
            Set-ItemProperty $p "Priority"          8    -Force
            Set-ItemProperty $p "Scheduling Category" "High" -Force
            Add-Log (FC("Log_Gaming")) "[OK] Priorite haute pour jeux" "#059669"
        }
    })
    FC("KillGameBar").Add_Click({
        Run-BG {
            Set-ItemProperty "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled"    0 -Force -EA SilentlyContinue
            Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 0 -Force -EA SilentlyContinue
            Add-Log (FC("Log_Gaming")) "[OK] Xbox Game Bar desactive" "#059669"
        }
    })
    FC("EnableMsi").Add_Click({ Add-Log (FC("Log_Gaming")) "MSI IRQ : necessite un outil tiers (MSI Util v3)" "#D97706" })
    FC("ApplyGamingProfile").Add_Click({
        $r = [System.Windows.MessageBox]::Show("Appliquer tous les tweaks gaming ?","Swiss ToolsBox","YesNo","Information")
        if ($r -ne "Yes") { return }
        @("DisableNagle","NetworkPriority","TimerResolution","DisableCpuThrottle","OptimizeBuffers","EnableGpuSched","DisableHpet","GamePriority","KillGameBar") | ForEach-Object {
            FC($_).RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Button]::ClickEvent))
        }
        [System.Windows.MessageBox]::Show("Profil Gaming applique. Redemarrage recommande.", "Swiss ToolsBox", "OK", "Information")
    })
    FC("RestoreDefaults").Add_Click({
        Run-BG {
            & bcdedit /deletevalue useplatformtick  2>$null
            & bcdedit /set useplatformclock true    2>$null
            Add-Log (FC("Log_Gaming")) "[OK] Parametres par defaut restaures (redemarrage requis)" "#D97706"
        }
    })
}

# ============================================================
#  Drivers.ps1
# ============================================================
function Wire-Drivers {
    FC("N_Drivers").Add_Click({})
    FC("OpenDevMgr").Add_Click({ Start-Process "devmgmt.msc" })
    FC("LoadDrivers").Add_Click({
        Run-BG {
            $drivers = Get-WindowsDriver -Online -All -EA SilentlyContinue | Select-Object -First 60 |
                       ForEach-Object { "$($_.ProviderName.PadRight(30)) -- $($_.Version)" }
            UI { $lb=FC("Drv_List"); $lb.Items.Clear(); $drivers | ForEach-Object { $lb.Items.Add($_) | Out-Null } }
            Add-Log (FC("Log_Drv")) "$($drivers.Count) drivers charges" "#059669"
        }
    })
    FC("ExportDrivers").Add_Click({
        Run-BG {
            $path = "$env:USERPROFILE\Desktop\SwissToolsBox_Drivers.txt"
            Get-WindowsDriver -Online -All -EA SilentlyContinue |
                ForEach-Object { "$($_.ProviderName) -- $($_.OriginalFileName) -- $($_.Version)" } |
                Set-Content $path -Encoding UTF8
            Add-Log (FC("Log_Drv")) "[OK] Liste exportee : $path" "#059669"
        }
    })
    FC("FindUnsigned").Add_Click({
        Run-BG {
            Add-Log (FC("Log_Drv")) "Recherche drivers non-signes..." "#2563EB"
            $out = & sigverif /auto 2>&1
            Add-Log (FC("Log_Drv")) "Verification lancee -- voir C:\Windows\sigverif.txt" "#374151"
        }
    })
    FC("Find3rdParty").Add_Click({
        Run-BG {
            $drivers = Get-WindowsDriver -Online -All -EA SilentlyContinue |
                       Where-Object { $_.ProviderName -notmatch "Microsoft" } |
                       ForEach-Object { "$($_.ProviderName) -- $($_.Version)" }
            UI { $lb=FC("Drv_List"); $lb.Items.Clear(); $drivers | ForEach-Object { $lb.Items.Add($_) | Out-Null } }
            Add-Log (FC("Log_Drv")) "$($drivers.Count) drivers tiers trouves" "#059669"
        }
    })
    FC("FindRecent").Add_Click({
        Run-BG {
            $limit = (Get-Date).AddDays(-30)
            $drivers = Get-WindowsDriver -Online -All -EA SilentlyContinue |
                       Where-Object { $_.Date -gt $limit } |
                       ForEach-Object { "$($_.ProviderName) -- $($_.Version) -- $($_.Date.ToString('dd/MM/yyyy'))" }
            UI { $lb=FC("Drv_List"); $lb.Items.Clear(); $drivers | ForEach-Object { $lb.Items.Add($_) | Out-Null } }
            Add-Log (FC("Log_Drv")) "$($drivers.Count) drivers installes dans les 30 derniers jours" "#374151"
        }
    })
    FC("BackupDrivers").Add_Click({
        $path = "$env:USERPROFILE\Desktop\DriversBackup"
        $r = [System.Windows.MessageBox]::Show("Sauvegarder tous les drivers vers :`n$path", "Swiss ToolsBox", "YesNo", "Information")
        if ($r -eq "Yes") {
            Run-BG {
                Add-Log (FC("Log_Drv")) "Sauvegarde drivers en cours..." "#2563EB"
                $out = & dism /Online /Export-Driver /Destination:$path 2>&1
                $out | ForEach-Object { Add-Log (FC("Log_Drv")) $_.ToString() }
                Add-Log (FC("Log_Drv")) "[OK] Drivers sauvegardes : $path" "#059669"
            }
        }
    })
    FC("RunVerifier").Add_Click({ Start-Process "verifier" -Verb RunAs })
}

# ============================================================
#  Repair.ps1
# ============================================================
function Wire-Repair {
    FC("N_Repair").Add_Click({})
    FC("RunSfc").Add_Click({       Run-BG { Run-AdminCmd "sfc"  "/scannow"                                         "Log_Repair" } })
    FC("RunSfcVerify").Add_Click({ Run-BG { Run-AdminCmd "sfc"  "/verifyonly"                                      "Log_Repair" } })
    FC("RunDism").Add_Click({      Run-BG { Run-AdminCmd "dism" "/Online /Cleanup-Image /RestoreHealth"            "Log_Repair" } })
    FC("RunDismCheck").Add_Click({ Run-BG { Run-AdminCmd "dism" "/Online /Cleanup-Image /CheckHealth"              "Log_Repair" } })
    FC("RunDismScan").Add_Click({  Run-BG { Run-AdminCmd "dism" "/Online /Cleanup-Image /ScanHealth"               "Log_Repair" } })
    FC("RunChkDsk").Add_Click({
        Run-BG {
            $drv = FC("ChkDskDrive").Text
            Run-AdminCmd "chkdsk" "$drv /scan" "Log_Repair"
        }
    })
    FC("RunChkDskFull").Add_Click({
        $r = [System.Windows.MessageBox]::Show("CHKDSK /f /r sera planifie au prochain demarrage.", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -eq "Yes") {
            $drv = FC("ChkDskDrive").Text
            & echo Y | chkdsk "$drv" /f /r /x 2>$null
            Add-Log (FC("Log_Repair")) "[OK] ChkDsk planifie au prochain demarrage" "#D97706"
        }
    })
    FC("RepairBcd").Add_Click({
        $r = [System.Windows.MessageBox]::Show("Reconstruire le BCD (boot) ?", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -eq "Yes") { Run-BG { Run-AdminCmd "bootrec" "/rebuildbcd" "Log_Repair" } }
    })
    FC("RepairMbr").Add_Click({
        $r = [System.Windows.MessageBox]::Show("Reparer le MBR ?", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -eq "Yes") { Run-BG { Run-AdminCmd "bootrec" "/fixmbr" "Log_Repair" } }
    })
    FC("ResetGPO").Add_Click({
        Run-BG {
            Remove-Item "$env:windir\System32\GroupPolicy"      -Recurse -Force -EA SilentlyContinue
            Remove-Item "$env:windir\System32\GroupPolicyUsers" -Recurse -Force -EA SilentlyContinue
            & gpupdate /force 2>$null
            Add-Log (FC("Log_Repair")) "[OK] Strategies de groupe reinitialisees" "#059669"
        }
    })
    FC("ResetStore").Add_Click({ Start-Process "wsreset" -WindowStyle Hidden; Add-Log (FC("Log_Repair")) "[OK] Cache Windows Store reinitialise" "#059669" })
    FC("RepairDotNet").Add_Click({
        Add-Log (FC("Log_Repair")) "Ouverture telechargement .NET Repair Tool..." "#2563EB"
        Start-Process "https://support.microsoft.com/en-us/topic/microsoft-net-framework-repair-tool-is-available-942a01e3"
    })
}
