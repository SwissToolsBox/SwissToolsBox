# ============================================================
#  Bloat.ps1
# ============================================================
$script:BloatApps = @(
    "Microsoft.3DBuilder","Microsoft.BingFinance","Microsoft.BingNews","Microsoft.BingSports","Microsoft.BingWeather",
    "Microsoft.GetHelp","Microsoft.Getstarted","Microsoft.Messaging","Microsoft.Microsoft3DViewer",
    "Microsoft.MicrosoftOfficeHub","Microsoft.MicrosoftSolitaireCollection","Microsoft.MixedReality.Portal",
    "Microsoft.NetworkSpeedTest","Microsoft.News","Microsoft.Office.Lens","Microsoft.Office.OneNote",
    "Microsoft.Office.Sway","Microsoft.OneConnect","Microsoft.People","Microsoft.Print3D",
    "Microsoft.SkypeApp","Microsoft.StorePurchaseApp","Microsoft.Todos","Microsoft.Wallet",
    "Microsoft.WebMediaExtensions","Microsoft.Whiteboard","Microsoft.WindowsAlarms","Microsoft.WindowsCamera",
    "Microsoft.WindowsCommunicationsApps","Microsoft.WindowsFeedbackHub","Microsoft.WindowsMaps",
    "Microsoft.Xbox.TCUI","Microsoft.XboxApp","Microsoft.XboxGameOverlay","Microsoft.XboxGamingOverlay",
    "Microsoft.XboxIdentityProvider","Microsoft.YourPhone","Microsoft.ZuneMusic","Microsoft.ZuneVideo",
    "Microsoft.PowerAutomateDesktop","MicrosoftTeams","Clipchamp.Clipchamp","Microsoft.549981C3F5F10",
    "Microsoft.BingSearch","Microsoft.WindowsSoundRecorder"
)

$script:BloatLabels = @{
    "Microsoft.3DBuilder"="3D Builder";"Microsoft.BingFinance"="Bing Finance";"Microsoft.BingNews"="Bing News"
    "Microsoft.BingSports"="Bing Sports";"Microsoft.BingWeather"="Bing Meteo";"Microsoft.GetHelp"="Aide"
    "Microsoft.Getstarted"="Demarrage";"Microsoft.Messaging"="Messagerie";"Microsoft.Microsoft3DViewer"="3D Viewer"
    "Microsoft.MicrosoftOfficeHub"="Office Hub";"Microsoft.MicrosoftSolitaireCollection"="Solitaire"
    "Microsoft.MixedReality.Portal"="Mixed Reality";"Microsoft.NetworkSpeedTest"="Speed Test"
    "Microsoft.News"="Actualites";"Microsoft.Office.Lens"="Office Lens";"Microsoft.Office.OneNote"="OneNote"
    "Microsoft.SkypeApp"="Skype";"Microsoft.Todos"="To-Do";"Microsoft.Wallet"="Portefeuille"
    "Microsoft.WindowsAlarms"="Alarmes";"Microsoft.WindowsCamera"="Camera"
    "Microsoft.WindowsCommunicationsApps"="Mail & Calendrier";"Microsoft.WindowsFeedbackHub"="Hub commentaires"
    "Microsoft.WindowsMaps"="Cartes";"Microsoft.XboxApp"="Xbox";"Microsoft.XboxGameOverlay"="Xbox Overlay"
    "Microsoft.XboxGamingOverlay"="Xbox Gaming Overlay";"Microsoft.YourPhone"="Lien telephone"
    "Microsoft.ZuneMusic"="Groove Musique";"Microsoft.ZuneVideo"="Films et TV"
    "Microsoft.PowerAutomateDesktop"="Power Automate";"MicrosoftTeams"="Microsoft Teams"
    "Clipchamp.Clipchamp"="Clipchamp";"Microsoft.549981C3F5F10"="Cortana";"Microsoft.BingSearch"="Bing Search"
    "Microsoft.WindowsSoundRecorder"="Enregistreur"
}

$script:allApps = @()

function Load-BloatList {
    $panel = FC("BloatPanel")
    if (-not $panel) { return }
    UI { $panel.Children.Clear() }
    foreach ($pkg in $script:BloatApps) {
        $p = $pkg
        $label = if ($script:BloatLabels[$p]) { $script:BloatLabels[$p] } else { $p }
        UI {
            $cb = [System.Windows.Controls.CheckBox]::new()
            $cb.Content  = $label
            $cb.Tag      = $p
            $cb.FontSize = 12
            $cb.Margin   = [System.Windows.Thickness]::new(0,3,0,3)
            $installed   = Get-AppxPackage $p -EA SilentlyContinue
            if (-not $installed) {
                $cb.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#9CA3AF")
                $cb.IsEnabled  = $false
                $cb.ToolTip    = "Deja supprime"
            }
            $panel.Children.Add($cb) | Out-Null
        }
    }
}

function Wire-Bloat {
    FC("N_Bloat").Add_Click({ Run-BG { Load-BloatList } })
    FC("CheckAllBloat").Add_Click({
        FC("BloatPanel").Children | ForEach-Object {
            if ($_ -is [System.Windows.Controls.CheckBox] -and $_.IsEnabled) { $_.IsChecked = $true }
        }
    })
    FC("RemoveBloat").Add_Click({
        $selected = FC("BloatPanel").Children | Where-Object { $_ -is [System.Windows.Controls.CheckBox] -and $_.IsChecked }
        if ($selected.Count -eq 0) { return }
        $r = [System.Windows.MessageBox]::Show("Supprimer $($selected.Count) app(s) ?", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -ne "Yes") { return }
        Run-BG {
            foreach ($cb in $selected) {
                $pkg = $cb.Tag
                Get-AppxPackage $pkg -EA SilentlyContinue | Remove-AppxPackage -EA SilentlyContinue
                Get-AppxProvisionedPackage -Online -EA SilentlyContinue | Where-Object { $_.DisplayName -eq $pkg } |
                    Remove-AppxProvisionedPackage -Online -EA SilentlyContinue
                Add-Log (FC("Log_Bloat")) "[OK] $pkg supprime" "#059669"
            }
            Load-BloatList
        }
    })

    # Apps installees
    FC("LoadApps").Add_Click({
        Run-BG {
            $script:allApps = Get-Package -EA SilentlyContinue | Sort-Object Name | Select-Object -ExpandProperty Name
            UI {
                $lb = FC("LstApps"); $lb.Items.Clear()
                foreach ($a in $script:allApps) { $lb.Items.Add($a) | Out-Null }
            }
            Add-Log (FC("Log_Bloat")) "$($script:allApps.Count) apps trouvees" "#059669"
        }
    })
    FC("SearchApps").Add_GotFocus({
        if ((FC("SearchApps")).Text -eq "Rechercher...") { (FC("SearchApps")).Text = "" }
    })
    FC("SearchApps").Add_TextChanged({
        $f = (FC("SearchApps")).Text
        $lb = FC("LstApps"); $lb.Items.Clear()
        ($script:allApps | Where-Object { $_ -like "*$f*" }) | ForEach-Object { $lb.Items.Add($_) | Out-Null }
    })
    FC("UninstallApp").Add_Click({
        $sel = FC("LstApps").SelectedItem
        if (-not $sel) { return }
        $r = [System.Windows.MessageBox]::Show("Desinstaller '$sel' ?", "Swiss ToolsBox", "YesNo", "Warning")
        if ($r -ne "Yes") { return }
        Run-BG {
            & winget uninstall --name $sel --silent 2>&1 | ForEach-Object { Add-Log (FC("Log_Bloat")) $_.ToString() }
            Add-Log (FC("Log_Bloat")) "[OK] $sel desinstalle" "#059669"
        }
    })

    # Tweaks
    FC("DisableTelemetry").Add_Click({  Run-BG { Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" 0 -Force -EA SilentlyContinue; Add-Log (FC("Log_Bloat")) "[OK] Telemetrie desactivee" "#059669" } })
    FC("DisableCortana").Add_Click({    Run-BG { $p="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"; if(!(Test-Path $p)){New-Item $p -Force|Out-Null}; Set-ItemProperty $p "AllowCortana" 0 -Force; Add-Log (FC("Log_Bloat")) "[OK] Cortana desactivee" "#059669" } })
    FC("DisableAdId").Add_Click({       Run-BG { Set-ItemProperty "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" 0 -Force -EA SilentlyContinue; Add-Log (FC("Log_Bloat")) "[OK] ID publicitaire desactive" "#059669" } })
    FC("EnablePerfMode").Add_Click({    powercfg /setactive SCHEME_MIN 2>$null; Add-Log (FC("Log_Bloat")) "[OK] Mode Haute Performance active" "#059669" })
    FC("DisableAnimations").Add_Click({ Run-BG { Set-ItemProperty "HKCU:\Control Panel\Desktop\WindowMetrics" "MinAnimate" 0 -Force -EA SilentlyContinue; Add-Log (FC("Log_Bloat")) "[OK] Animations desactivees" "#059669" } })
    FC("DisableGameBar").Add_Click({    Run-BG { Set-ItemProperty "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0 -Force -EA SilentlyContinue; Add-Log (FC("Log_Bloat")) "[OK] Game Bar desactivee" "#059669" } })
    FC("StopOneDrive").Add_Click({  Stop-Process -Name "OneDrive" -Force -EA SilentlyContinue; Add-Log (FC("Log_Bloat")) "[OK] OneDrive stoppe" "#059669" })
    FC("RemoveOneDrive").Add_Click({
        Run-BG {
            & "$env:windir\SysWOW64\OneDriveSetup.exe" /uninstall 2>$null
            & "$env:windir\System32\OneDriveSetup.exe"  /uninstall 2>$null
            Add-Log (FC("Log_Bloat")) "[OK] OneDrive desinstalle" "#059669"
        }
    })
    FC("RestoreOneDrive").Add_Click({   Start-Process "winget" "install Microsoft.OneDrive --silent" -WindowStyle Hidden })
    FC("ClassicMenu").Add_Click({
        Run-BG {
            $p = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
            New-Item $p -Force | Out-Null; Set-ItemProperty $p "(Default)" "" -Force
            Add-Log (FC("Log_Bloat")) "[OK] Menu contextuel classique (redemarrage requis)" "#D97706"
        }
    })
    FC("DisableWidgets").Add_Click({    Run-BG { & winget uninstall "MicrosoftWindows.Client.WebExperience_cw5n1h2txyewy" 2>$null; Add-Log (FC("Log_Bloat")) "[OK] Widgets desactives" "#059669" } })
    FC("DisableTeamsChat").Add_Click({
        Run-BG {
            Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Chat" "ChatIcon" 3 -Force -EA SilentlyContinue
            Add-Log (FC("Log_Bloat")) "[OK] Teams Chat icone desactivee" "#059669"
        }
    })
}

# ============================================================
#  Install.ps1 -- Pre-installation
# ============================================================
function Wire-Install {
    FC("N_Install").Add_Click({})

    # Detection
    FC("CheckDotNet").Add_Click({
        Run-BG {
            $v = & dotnet --list-runtimes 2>&1 | Where-Object { $_ -match "Microsoft.NETCore.App" }
            $txt = if ($v) { ($v -replace "Microsoft.NETCore.App ","") -split " " | Select-Object -First 1 | ForEach-Object { $_ } | Select-Object -First 1 } else { "Non detecte" }
            UI { FC("I_DotNet").Text = $v -join ", "; $col = if ($v){"#059669"}else{"#DC2626"}; FC("I_DotNet").Foreground=[System.Windows.Media.BrushConverter]::new().ConvertFromString($col) }
        }
    })
    FC("CheckVCpp").Add_Click({
        Run-BG {
            $vc = Get-ChildItem "HKLM:\SOFTWARE\Microsoft\VisualStudio" -EA SilentlyContinue |
                  ForEach-Object { Get-ChildItem $_.PSPath -EA SilentlyContinue } |
                  Where-Object { $_.PSChildName -eq "x64" -or $_.PSChildName -eq "x86" } |
                  Get-ItemProperty -EA SilentlyContinue | Where-Object { $_.Installed -eq 1 }
            $txt = if ($vc) { "Installe" } else { "Absent" }
            UI { FC("I_VCpp").Text = $txt; $c=if($vc){"#059669"}else{"#DC2626"}; FC("I_VCpp").Foreground=[System.Windows.Media.BrushConverter]::new().ConvertFromString($c) }
        }
    })
    FC("CheckDX").Add_Click({
        Run-BG {
            $dx = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\DirectX" -EA SilentlyContinue).Version
            $txt = if ($dx) { "DirectX $dx" } else { "Non detecte" }
            UI { FC("I_DX").Text=$txt; $c=if($dx){"#059669"}else{"#D97706"}; FC("I_DX").Foreground=[System.Windows.Media.BrushConverter]::new().ConvertFromString($c) }
        }
    })
    FC("CheckWinget").Add_Click({
        Run-BG {
            $wg = & winget --version 2>&1
            $ok = $wg -match "v\d"
            UI { FC("I_Winget").Text=if($ok){$wg.ToString().Trim()}else{"Non installe"}; $c=if($ok){"#059669"}else{"#DC2626"}; FC("I_Winget").Foreground=[System.Windows.Media.BrushConverter]::new().ConvertFromString($c) }
        }
    })

    # Installations
    FC("Inst_DotNet8").Add_Click({  Install-WithWinget "Microsoft.DotNet.Runtime.8"         "Log_Install" })
    FC("Inst_DotNet6").Add_Click({  Install-WithWinget "Microsoft.DotNet.Runtime.6"         "Log_Install" })
    FC("Inst_NetFx48").Add_Click({  Install-WithWinget "Microsoft.DotNet.Framework.DeveloperPack_4" "Log_Install" })
    FC("Inst_VCpp").Add_Click({     Install-WithWinget "Microsoft.VCRedist.2015+.x64"       "Log_Install" })
    FC("Inst_VCppx86").Add_Click({  Install-WithWinget "Microsoft.VCRedist.2015+.x86"       "Log_Install" })
    FC("Inst_DX").Add_Click({       Start-Process "https://www.microsoft.com/fr-fr/download/details.aspx?id=35" })
    FC("Inst_Java").Add_Click({     Install-WithWinget "Oracle.JavaRuntimeEnvironment"      "Log_Install" })
    FC("Inst_WebView2").Add_Click({ Install-WithWinget "Microsoft.EdgeWebView2Runtime"      "Log_Install" })
    FC("Inst_7zip").Add_Click({     Install-WithWinget "7zip.7zip"                          "Log_Install" })
    FC("Inst_Npp").Add_Click({      Install-WithWinget "Notepad++.Notepad++"               "Log_Install" })
    FC("Inst_VLC").Add_Click({      Install-WithWinget "VideoLAN.VLC"                      "Log_Install" })
    FC("Inst_Chrome").Add_Click({   Install-WithWinget "Google.Chrome"                     "Log_Install" })
    FC("Inst_Firefox").Add_Click({  Install-WithWinget "Mozilla.Firefox.fr"                "Log_Install" })
    FC("Inst_GPUZ").Add_Click({     Install-WithWinget "TechPowerUp.GPU-Z"                 "Log_Install" })
    FC("Inst_CPUZ").Add_Click({     Install-WithWinget "CPUID.CPU-Z"                       "Log_Install" })
    FC("Inst_CDI").Add_Click({      Install-WithWinget "CrystalDewWorld.CrystalDiskInfo"   "Log_Install" })

    FC("Feat_HyperV").Add_Click({   Run-BG { $o=& dism /Online /Enable-Feature /FeatureName:Microsoft-Hyper-V-All /All /NoRestart 2>&1; $o|ForEach-Object{Add-Log (FC("Log_Install")) $_.ToString()}; Add-Log (FC("Log_Install")) "[OK] Hyper-V active (redemarrage requis)" "#059669" } })
    FC("Feat_WSL").Add_Click({      Run-BG { $o=& wsl --install 2>&1; $o|ForEach-Object{Add-Log (FC("Log_Install")) $_.ToString()}; Add-Log (FC("Log_Install")) "[OK] WSL 2 installe (redemarrage requis)" "#059669" } })
    FC("Feat_NetFx35").Add_Click({  Run-BG { $o=& dism /Online /Enable-Feature /FeatureName:NetFx3 /All /NoRestart 2>&1; $o|ForEach-Object{Add-Log (FC("Log_Install")) $_.ToString()} } })
    FC("Feat_Sandbox").Add_Click({  Run-BG { $o=& dism /Online /Enable-Feature /FeatureName:Containers-DisposableClientVM /All /NoRestart 2>&1; $o|ForEach-Object{Add-Log (FC("Log_Install")) $_.ToString()} } })
    FC("Feat_SSH").Add_Click({      Run-BG { Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0 -EA SilentlyContinue | Out-Null; Add-Log (FC("Log_Install")) "[OK] OpenSSH Client active" "#059669" } })
    FC("Feat_Telnet").Add_Click({   Run-BG { $o=& dism /Online /Enable-Feature /FeatureName:TelnetClient /NoRestart 2>&1; $o|ForEach-Object{Add-Log (FC("Log_Install")) $_.ToString()} } })

    # Profils
    FC("Profile_Desktop").Add_Click({
        $list = @("Google.Chrome","VideoLAN.VLC","7zip.7zip","Microsoft.VCRedist.2015+.x64","Microsoft.VCRedist.2015+.x86")
        $r=[System.Windows.MessageBox]::Show("Profil Bureau : $($list.Count) apps ?","Swiss ToolsBox","YesNo","Information")
        if($r -eq "Yes"){foreach($id in $list){Install-WithWinget $id "Log_Install"}}
    })
    FC("Profile_Gamer").Add_Click({
        $list = @("Microsoft.VCRedist.2015+.x64","Microsoft.VCRedist.2015+.x86","VideoLAN.VLC","7zip.7zip")
        $r=[System.Windows.MessageBox]::Show("Profil Gamer : $($list.Count) apps ?","Swiss ToolsBox","YesNo","Information")
        if($r -eq "Yes"){foreach($id in $list){Install-WithWinget $id "Log_Install"}}
    })
    FC("Profile_Dev").Add_Click({
        $list = @("Microsoft.DotNet.Runtime.8","Microsoft.EdgeWebView2Runtime","Notepad++.Notepad++","Git.Git","Microsoft.VisualStudioCode")
        $r=[System.Windows.MessageBox]::Show("Profil Dev : $($list.Count) apps ?","Swiss ToolsBox","YesNo","Information")
        if($r -eq "Yes"){foreach($id in $list){Install-WithWinget $id "Log_Install"}}
    })
    FC("Profile_All").Add_Click({
        $r=[System.Windows.MessageBox]::Show("Tout installer ? (10-20 min)","Swiss ToolsBox","YesNo","Warning")
        if($r -ne "Yes"){return}
        $list=@("Microsoft.DotNet.Runtime.8","Microsoft.DotNet.Runtime.6","Microsoft.VCRedist.2015+.x64","Microsoft.VCRedist.2015+.x86","Microsoft.EdgeWebView2Runtime","Oracle.JavaRuntimeEnvironment","7zip.7zip","Notepad++.Notepad++","VideoLAN.VLC","Google.Chrome","Mozilla.Firefox.fr","TechPowerUp.GPU-Z","CPUID.CPU-Z","CrystalDewWorld.CrystalDiskInfo")
        foreach($id in $list){Install-WithWinget $id "Log_Install"}
    })
}
