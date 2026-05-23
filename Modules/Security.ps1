# ============================================================
#  Security.ps1
# ============================================================
function Check-Sec {
    Run-BG {
        $fw  = (Get-NetFirewallProfile | Where-Object { $_.Enabled } | Measure-Object).Count
        $def = (Get-MpComputerStatus -EA SilentlyContinue).AntivirusEnabled
        UI {
            FC("Sec_Fw").Text  = if ($fw -gt 0)  { "Firewall actif ($fw profil(s))" }  else { "Firewall desactive" }
            FC("Sec_Def").Text = if ($def) { "Windows Defender actif" } else { "Windows Defender inactif" }
            $fc  = if ($fw -gt 0)  { "#059669" } else { "#DC2626" }
            $dc  = if ($def) { "#059669" } else { "#DC2626" }
            FC("Sec_Fw").Foreground  = [System.Windows.Media.BrushConverter]::new().ConvertFromString($fc)
            FC("Sec_Def").Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($dc)
        }
    }
}

function Wire-Security {
    FC("N_Security").Add_Click({ Check-Sec })
    FC("EnableFW").Add_Click({  Set-NetFirewallProfile -All -Enabled True;  Add-Log (FC("Log_Sec")) "[OK] Firewall active"    "#059669"; Check-Sec })
    FC("DisableFW").Add_Click({ $r=[System.Windows.MessageBox]::Show("Desactiver le firewall ?","Swiss ToolsBox","YesNo","Warning"); if ($r -eq "Yes") { Set-NetFirewallProfile -All -Enabled False; Add-Log (FC("Log_Sec")) "[!] Firewall desactive" "#DC2626"; Check-Sec } })
    FC("ShowFwRules").Add_Click({ Run-BG { Get-NetFirewallRule | Where-Object { $_.Enabled -eq "True" } | Select-Object -First 20 | ForEach-Object { Add-Log (FC("Log_Sec")) "$($_.DisplayName) -- $($_.Direction)" "#374151" } } })
    FC("DefenderScan").Add_Click({   Start-Process "MpCmdRun.exe" "-Scan -ScanType 1" -WindowStyle Hidden })
    FC("DefenderUpdate").Add_Click({ Start-Process "MpCmdRun.exe" "-SignatureUpdate" -WindowStyle Hidden })
    FC("CheckUpdates").Add_Click({   Start-Process "ms-settings:windowsupdate" })
    FC("UpdateHistory").Add_Click({  Start-Process "ms-settings:windowsupdate-history" })
    FC("UpdatePolicy").Add_Click({   Start-Process "gpedit.msc" })
    FC("LoadStartup").Add_Click({
        Run-BG {
            $items = Get-CimInstance Win32_StartupCommand | ForEach-Object { "$($_.Name) -- $($_.Command)" }
            UI { $lb = FC("Sec_Startup"); $lb.Items.Clear(); $items | ForEach-Object { $lb.Items.Add($_) | Out-Null } }
        }
    })
    FC("DisableStartup").Add_Click({ Start-Process "taskmgr"; Add-Log (FC("Log_Sec")) "Gestionnaire taches -> onglet Demarrage" "#374151" })
    FC("AuditServices").Add_Click({
        Run-BG {
            Get-Service | Where-Object { $_.Status -eq "Running" -and $_.StartType -eq "Automatic" } |
            Sort-Object DisplayName | Select-Object -First 25 | ForEach-Object {
                Add-Log (FC("Log_Sec")) "$($_.DisplayName) -- $($_.Name)" "#374151"
            }
        }
    })
    FC("ListConnections").Add_Click({
        Run-BG {
            $conns = & netstat -ano 2>&1 | Select-Object -Skip 4 | Select-Object -First 20
            $conns | ForEach-Object { Add-Log (FC("Log_Sec")) $_.ToString() "#374151" }
        }
    })
}
