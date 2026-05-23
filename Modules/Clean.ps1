# ============================================================
#  Clean.ps1
# ============================================================
function Update-CleanSizes {
    Run-BG {
        $tw = Get-FolderSize "$env:windir\Temp"
        $tu = Get-FolderSize $env:TEMP
        $rb = (New-Object -ComObject Shell.Application).Namespace(0xA).Items() | Measure-Object -Property Size -Sum -EA SilentlyContinue
        $pf = Get-FolderSize "$env:windir\Prefetch"
        UI {
            FC("C_TmpWin").Text  = Format-Size $tw
            FC("C_TmpUsr").Text  = Format-Size $tu
            FC("C_Recycle").Text = Format-Size $rb.Sum
            FC("C_Prefetch").Text= Format-Size $pf
        }
    }
}

function Wire-Clean {
    FC("N_Clean").Add_Click({ Update-CleanSizes })
    FC("CleanTempWin").Add_Click({  Run-BG { $r=Clean-Dir "$env:windir\Temp"; Add-Log (FC("Log_Clean")) "[OK] Temp Windows : $($r.Count) fichiers -- $(Format-Size $r.Freed)" "#059669"; Update-CleanSizes } })
    FC("CleanTempUsr").Add_Click({  Run-BG { $r=Clean-Dir $env:TEMP; Add-Log (FC("Log_Clean")) "[OK] Temp User : $($r.Count) fichiers -- $(Format-Size $r.Freed)" "#059669"; Update-CleanSizes } })
    FC("EmptyRecycle").Add_Click({  Clear-RecycleBin -Force -EA SilentlyContinue; Add-Log (FC("Log_Clean")) "[OK] Corbeille videe" "#059669"; Update-CleanSizes })
    FC("CleanPrefetch").Add_Click({ Run-BG { $r=Clean-Dir "$env:windir\Prefetch"; Add-Log (FC("Log_Clean")) "[OK] Prefetch : $(Format-Size $r.Freed)" "#059669"; Update-CleanSizes } })
    FC("CleanLogs").Add_Click({
        Run-BG {
            wevtutil el 2>$null | ForEach-Object { wevtutil cl "$_" 2>$null }
            Add-Log (FC("Log_Clean")) "[OK] Logs Event Viewer effaces" "#059669"
        }
    })
    FC("CleanThumbs").Add_Click({
        Run-BG {
            $path = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
            $r = Clean-Dir $path
            Add-Log (FC("Log_Clean")) "[OK] Cache thumbnails : $(Format-Size $r.Freed)" "#059669"
        }
    })
    FC("CleanWUpdate").Add_Click({
        Run-BG {
            Stop-Service -Name wuauserv -Force -EA SilentlyContinue
            $r = Clean-Dir "$env:windir\SoftwareDistribution\Download"
            Start-Service -Name wuauserv -EA SilentlyContinue
            Add-Log (FC("Log_Clean")) "[OK] Cache Windows Update : $(Format-Size $r.Freed)" "#059669"
        }
    })
    FC("CleanRecent").Add_Click({
        Run-BG {
            $r = Clean-Dir "$env:APPDATA\Microsoft\Windows\Recent"
            Add-Log (FC("Log_Clean")) "[OK] Fichiers recents : $($r.Count) entrees supprimees" "#059669"
        }
    })
    FC("AnalyzeWinSxS").Add_Click({
        Run-BG {
            Add-Log (FC("Log_Clean")) "Analyse WinSxS en cours..." "#2563EB"
            $out = & dism /Online /Cleanup-Image /AnalyzeComponentStore 2>&1
            $out | ForEach-Object { Add-Log (FC("Log_Clean")) $_.ToString() }
        }
    })
    FC("CompressWinSxS").Add_Click({
        $r = [System.Windows.MessageBox]::Show("Compresser WinSxS via DISM ? (peut prendre 10-30 min)", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -eq "Yes") {
            Run-BG {
                Add-Log (FC("Log_Clean")) "Compression WinSxS..." "#2563EB"
                $out = & dism /Online /Cleanup-Image /StartComponentCleanup 2>&1
                $out | ForEach-Object { Add-Log (FC("Log_Clean")) $_.ToString() }
                Add-Log (FC("Log_Clean")) "[OK] WinSxS compresse" "#059669"
            }
        }
    })
    FC("CleanAll").Add_Click({
        $r = [System.Windows.MessageBox]::Show("Lancer le nettoyage complet ?", "Swiss ToolsBox", "YesNo", "Information")
        if ($r -ne "Yes") { return }
        Run-BG {
            Add-Log (FC("Log_Clean")) "Nettoyage complet en cours..." "#2563EB"
            Clean-Dir "$env:windir\Temp" | Out-Null
            Clean-Dir $env:TEMP | Out-Null
            Clear-RecycleBin -Force -EA SilentlyContinue
            Clean-Dir "$env:windir\Prefetch" | Out-Null
            wevtutil el 2>$null | ForEach-Object { wevtutil cl "$_" 2>$null }
            Clean-Dir "$env:LOCALAPPDATA\Microsoft\Windows\Explorer" | Out-Null
            Add-Log (FC("Log_Clean")) "[OK] Nettoyage complet termine" "#059669"
            Update-CleanSizes
        }
    })
    FC("AnalyzeClean").Add_Click({
        Run-BG {
            $items = @(
                @{Name="Temp Windows"; Path="$env:windir\Temp"}
                @{Name="Temp User";   Path=$env:TEMP}
                @{Name="Prefetch";    Path="$env:windir\Prefetch"}
                @{Name="Recents";     Path="$env:APPDATA\Microsoft\Windows\Recent"}
            )
            Add-Log (FC("Log_Clean")) "Analyse espace recuperable..." "#2563EB"
            $total = 0
            foreach ($i in $items) {
                $s = Get-FolderSize $i.Path
                $total += $s
                Add-Log (FC("Log_Clean")) "$($i.Name) : $(Format-Size $s)" "#374151"
            }
            Add-Log (FC("Log_Clean")) "Total recuperable estime : $(Format-Size $total)" "#2563EB"
        }
    })
}
