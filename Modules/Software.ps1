# ============================================================
#  Software.ps1 -- Logitheque / Catalogue apps
# ============================================================

$script:SoftwareCatalog = @(
    # Capture
    @{Id="Skillbrains.Lightshot";     Name="Lightshot";          Cat="Capture";       Desc="Capture d'ecran rapide"}
    @{Id="ShareX.ShareX";             Name="ShareX";             Cat="Capture";       Desc="Capture + annotations avancees"}
    @{Id="Greenshot.Greenshot";       Name="Greenshot";          Cat="Capture";       Desc="Capture legere et simple"}

    # Navigateurs
    @{Id="Google.Chrome";             Name="Chrome";             Cat="Navigateur";    Desc="Navigateur Google"}
    @{Id="Mozilla.Firefox.fr";        Name="Firefox";            Cat="Navigateur";    Desc="Navigateur Mozilla"}
    @{Id="Brave.Brave";               Name="Brave";              Cat="Navigateur";    Desc="Navigateur axe confidentialite"}
    @{Id="Opera.Opera";               Name="Opera";              Cat="Navigateur";    Desc="Navigateur avec VPN integre"}

    # Medias
    @{Id="VideoLAN.VLC";              Name="VLC";                Cat="Media";         Desc="Lecteur multimedia universel"}
    @{Id="clsid2.mpc-hc";            Name="MPC-HC";             Cat="Media";         Desc="Lecteur video leger"}
    @{Id="Spotify.Spotify";           Name="Spotify";            Cat="Media";         Desc="Streaming musical"}
    @{Id="Peter2.foobar2000";         Name="foobar2000";         Cat="Media";         Desc="Lecteur audio audiophile"}
    @{Id="HandBrake.HandBrake";       Name="HandBrake";          Cat="Media";         Desc="Encodage / conversion video"}

    # Outils
    @{Id="7zip.7zip";                 Name="7-Zip";              Cat="Outils";        Desc="Archiveur open source"}
    @{Id="RARLab.WinRAR";             Name="WinRAR";             Cat="Outils";        Desc="Archiveur RAR/ZIP"}
    @{Id="Notepad++.Notepad++";       Name="Notepad++";          Cat="Outils";        Desc="Editeur de texte avance"}
    @{Id="Microsoft.VisualStudioCode";Name="VS Code";            Cat="Outils";        Desc="Editeur de code Microsoft"}
    @{Id="Adobe.Acrobat.Reader.64-bit";Name="Acrobat Reader";   Cat="Outils";        Desc="Lecteur PDF Adobe"}
    @{Id="SumatraPDF.SumatraPDF";     Name="Sumatra PDF";        Cat="Outils";        Desc="Lecteur PDF leger"}
    @{Id="Bitwarden.Bitwarden";       Name="Bitwarden";          Cat="Securite";      Desc="Gestionnaire de mots de passe"}
    @{Id="DominikReichl.KeePass";     Name="KeePass";            Cat="Securite";      Desc="Gestionnaire mdp local"}

    # Monitoring
    @{Id="CPUID.CPU-Z";               Name="CPU-Z";              Cat="Monitoring";    Desc="Infos processeur detaillees"}
    @{Id="TechPowerUp.GPU-Z";         Name="GPU-Z";              Cat="Monitoring";    Desc="Infos carte graphique"}
    @{Id="REALiX.HWiNFO";            Name="HWiNFO";             Cat="Monitoring";    Desc="Monitoring materiel complet"}
    @{Id="CrystalDewWorld.CrystalDiskInfo"; Name="CrystalDiskInfo"; Cat="Monitoring"; Desc="Sante disques durs/SSD"}
    @{Id="CrystalDewWorld.CrystalDiskMark"; Name="CrystalDiskMark"; Cat="Monitoring"; Desc="Benchmark vitesse disque"}
    @{Id="CPUID.HWMonitor";           Name="HWMonitor";          Cat="Monitoring";    Desc="Temperatures et tensions"}

    # Communication
    @{Id="Discord.Discord";           Name="Discord";            Cat="Communication"; Desc="Chat vocal et textuel"}
    @{Id="Microsoft.Teams";           Name="Teams";              Cat="Communication"; Desc="Reunions et collaboration"}
    @{Id="Zoom.Zoom";                 Name="Zoom";               Cat="Communication"; Desc="Visioconference"}
    @{Id="OpenWhisperSystems.Signal"; Name="Signal";             Cat="Communication"; Desc="Messagerie chiffree"}
    @{Id="Telegram.TelegramDesktop";  Name="Telegram";           Cat="Communication"; Desc="Messagerie rapide"}

    # Dev & reseau
    @{Id="Git.Git";                   Name="Git";                Cat="Dev";           Desc="Controle de version"}
    @{Id="Python.Python.3.12";        Name="Python 3.12";        Cat="Dev";           Desc="Langage Python"}
    @{Id="OpenJS.NodeJS";             Name="Node.js";            Cat="Dev";           Desc="Runtime JavaScript"}
    @{Id="WinSCP.WinSCP";             Name="WinSCP";             Cat="Dev";           Desc="Client FTP/SFTP"}
    @{Id="PuTTY.PuTTY";               Name="PuTTY";              Cat="Dev";           Desc="Client SSH/Telnet"}
    @{Id="Postman.Postman";           Name="Postman";            Cat="Dev";           Desc="Test API REST"}

    # Securite
    @{Id="Malwarebytes.Malwarebytes"; Name="Malwarebytes";       Cat="Securite";      Desc="Anti-malware"}
    @{Id="piriform.ccleaner";         Name="CCleaner";           Cat="Securite";      Desc="Nettoyage et optimisation"}

    # Utilitaires systeme
    @{Id="Microsoft.PowerShell";      Name="PowerShell 7";       Cat="Systeme";       Desc="Shell PowerShell moderne"}
    @{Id="Microsoft.WindowsTerminal"; Name="Windows Terminal";   Cat="Systeme";       Desc="Terminal moderne"}
    @{Id="Rufus.Rufus";               Name="Rufus";              Cat="Systeme";       Desc="Creation cle USB bootable"}
    @{Id="Balena.Etcher";             Name="balenaEtcher";       Cat="Systeme";       Desc="Flash image disque"}
    @{Id="voidtools.Everything";      Name="Everything";         Cat="Systeme";       Desc="Recherche fichiers ultra-rapide"}
    @{Id="Flow-Launcher.Flow-Launcher";Name="Flow Launcher";     Cat="Systeme";       Desc="Lanceur d'applications"}
)

$script:SelectedSoftware = @{}

function Load-SoftwareCatalog {
    $filter = (FC("SoftFilter")).Text
    if ($filter -eq "Rechercher...") { $filter = "" }
    $catFilter = (FC("SoftCatFilter")).Text

    $panel = FC("SoftPanel")
    if (-not $panel) { return }

    UI { $panel.Children.Clear() }

    $list = $script:SoftwareCatalog
    if ($filter)    { $list = $list | Where-Object { $_.Name -like "*$filter*" -or $_.Desc -like "*$filter*" } }
    if ($catFilter -and $catFilter -ne "Toutes") { $list = $list | Where-Object { $_.Cat -eq $catFilter } }

    foreach ($app in $list) {
        $a = $app
        $isInstalled = Test-WingetInstalled $a.Id
        $isSelected  = $script:SelectedSoftware[$a.Id] -eq $true

        UI {
            $border = [System.Windows.Controls.Border]::new()
            $border.Margin          = [System.Windows.Thickness]::new(0,0,0,6)
            $border.Padding         = [System.Windows.Thickness]::new(12,10,12,10)
            $border.CornerRadius    = [System.Windows.CornerRadius]::new(8)
            $border.BorderThickness = [System.Windows.Thickness]::new(1)
            $bdrCol = if ($isSelected) { "#2563EB" } elseif ($isInstalled) { "#059669" } else { "#E5E7EB" }
            $bgCol  = if ($isSelected) { "#EFF6FF" } elseif ($isInstalled) { "#F0FDF4" } else { "#FFFFFF" }
            $border.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($bdrCol)
            $border.Background  = [System.Windows.Media.BrushConverter]::new().ConvertFromString($bgCol)

            $grid = [System.Windows.Controls.Grid]::new()
            $col1 = [System.Windows.Controls.ColumnDefinition]::new(); $col1.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
            $col2 = [System.Windows.Controls.ColumnDefinition]::new(); $col2.Width = [System.Windows.GridLength]::new(80)
            $grid.ColumnDefinitions.Add($col1); $grid.ColumnDefinitions.Add($col2)

            $sp = [System.Windows.Controls.StackPanel]::new()
            $tn = [System.Windows.Controls.TextBlock]::new()
            $tn.Text       = $a.Name
            $tn.FontSize   = 13; $tn.FontWeight = [System.Windows.FontWeights]::Medium
            $tn.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#111827")

            $td = [System.Windows.Controls.TextBlock]::new()
            $td.Text       = $a.Desc
            $td.FontSize   = 11
            $td.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#6B7280")

            $tc = [System.Windows.Controls.TextBlock]::new()
            $tc.Text       = $a.Cat
            $tc.FontSize   = 10
            $tc.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#9CA3AF")

            $sp.Children.Add($tn) | Out-Null
            $sp.Children.Add($td) | Out-Null
            $sp.Children.Add($tc) | Out-Null
            [System.Windows.Controls.Grid]::SetColumn($sp, 0)
            $grid.Children.Add($sp) | Out-Null

            $statusSp = [System.Windows.Controls.StackPanel]::new()
            $statusSp.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Right
            $statusSp.VerticalAlignment   = [System.Windows.VerticalAlignment]::Center

            if ($isInstalled) {
                $badge = [System.Windows.Controls.TextBlock]::new()
                $badge.Text       = "Installe"
                $badge.FontSize   = 11
                $badge.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#059669")
                $statusSp.Children.Add($badge) | Out-Null
            } else {
                $cb = [System.Windows.Controls.CheckBox]::new()
                $cb.Content    = "Selectionner"
                $cb.FontSize   = 11
                $cb.IsChecked  = $isSelected
                $cb.Add_Checked({ $script:SelectedSoftware[$a.Id] = $true; Update-InstallCount })
                $cb.Add_Unchecked({ $script:SelectedSoftware.Remove($a.Id); Update-InstallCount })
                $statusSp.Children.Add($cb) | Out-Null
            }

            [System.Windows.Controls.Grid]::SetColumn($statusSp, 1)
            $grid.Children.Add($statusSp) | Out-Null
            $border.Child = $grid
            $panel.Children.Add($border) | Out-Null
        }
    }
    Update-InstallCount
}

function Update-InstallCount {
    UI {
        $count = $script:SelectedSoftware.Count
        $btn   = FC("BtnInstallSelected")
        if ($btn) {
            $btn.Content    = if ($count -gt 0) { "Installer ($count) app(s) selectionnee(s)" } else { "Installer la selection" }
            $btn.IsEnabled  = ($count -gt 0)
        }
    }
}

function Install-Selected {
    $toInstall = $script:SoftwareCatalog | Where-Object { $script:SelectedSoftware[$_.Id] }
    if ($toInstall.Count -eq 0) { return }

    $r = [System.Windows.MessageBox]::Show(
        "Installer $($toInstall.Count) application(s) ?`n`n" + ($toInstall.Name -join "`n"),
        "Swiss ToolsBox -- Logitheque", "YesNo", "Information")
    if ($r -ne "Yes") { return }

    UI { FC("BtnInstallSelected").IsEnabled = $false }

    foreach ($app in $toInstall) {
        $a = $app
        Run-BG {
            Add-Log (FC("Log_Soft")) "Installation : $($a.Name)..." "#2563EB"
            $out = & winget install --id $a.Id --silent --accept-package-agreements --accept-source-agreements 2>&1
            $out | ForEach-Object { Add-Log (FC("Log_Soft")) $_.ToString() }
            Add-Log (FC("Log_Soft")) "[OK] $($a.Name) installe" "#059669"
        }
    }

    $script:SelectedSoftware.Clear()
    UI {
        FC("BtnInstallSelected").IsEnabled = $false
        Load-SoftwareCatalog
    }
}

function Wire-Software {
    FC("N_Software").Add_Click({ Run-BG { Load-SoftwareCatalog } })

    FC("SoftFilter").Add_GotFocus({
        if ((FC("SoftFilter")).Text -eq "Rechercher...") { (FC("SoftFilter")).Text = "" }
    })
    FC("SoftFilter").Add_TextChanged({ Load-SoftwareCatalog })
    FC("SoftCatFilter").Add_SelectionChanged({ Load-SoftwareCatalog })

    FC("BtnInstallSelected").Add_Click({ Install-Selected })

    FC("BtnSelectAll").Add_Click({
        $visible = $script:SoftwareCatalog | Where-Object { -not (Test-WingetInstalled $_.Id) }
        foreach ($a in $visible) { $script:SelectedSoftware[$a.Id] = $true }
        Load-SoftwareCatalog
    })

    FC("BtnClearSel").Add_Click({
        $script:SelectedSoftware.Clear()
        Load-SoftwareCatalog
    })
}
