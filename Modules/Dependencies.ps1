# ============================================================
#  Dependencies.ps1 -- Page Dependances & Sante Systeme
# ============================================================

$script:DepResults = @{}

function Test-Dependency($name) {
    switch ($name) {
        "dotnet8"   {
            $v = & dotnet --list-runtimes 2>$null | Where-Object { $_ -match "Microsoft.NETCore.App 8" }
            return @{OK=($null -ne $v); Version=($v -replace "Microsoft.NETCore.App ","" -split " ")[0]}
        }
        "dotnet6"   {
            $v = & dotnet --list-runtimes 2>$null | Where-Object { $_ -match "Microsoft.NETCore.App 6" }
            return @{OK=($null -ne $v); Version=($v -replace "Microsoft.NETCore.App ","" -split " ")[0]}
        }
        "netfx48"   {
            $k = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full" -EA SilentlyContinue
            return @{OK=($k.Release -ge 528040); Version="4.8 (Release $($k.Release))"}
        }
        "vcrx64"    {
            $vc = Get-ChildItem "HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64" -EA SilentlyContinue |
                  Get-ItemProperty -EA SilentlyContinue | Where-Object { $_.Installed -eq 1 }
            return @{OK=($null -ne $vc); Version="VC++ x64"}
        }
        "vcrx86"    {
            $vc = Get-ChildItem "HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x86" -EA SilentlyContinue |
                  Get-ItemProperty -EA SilentlyContinue | Where-Object { $_.Installed -eq 1 }
            return @{OK=($null -ne $vc); Version="VC++ x86"}
        }
        "directx"   {
            $dx = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\DirectX" -EA SilentlyContinue).Version
            return @{OK=($null -ne $dx); Version=$dx}
        }
        "webview2"  {
            $wv = Get-ItemProperty "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" -EA SilentlyContinue
            if (-not $wv) { $wv = Get-ItemProperty "HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" -EA SilentlyContinue }
            return @{OK=($null -ne $wv); Version=$wv.pv}
        }
        "java"      {
            $j = & java -version 2>&1 | Select-Object -First 1
            return @{OK=($null -ne $j -and $j -match "version"); Version=($j -replace '.*"(.*)".*','$1')}
        }
        "winget"    {
            $wg = & winget --version 2>&1
            return @{OK=($wg -match "v\d"); Version=$wg}
        }
    }
    return @{OK=$false; Version="N/A"}
}

$script:DepList = @(
    @{Id="dotnet8";  Label=".NET 8 Runtime";        WingetId="Microsoft.DotNet.Runtime.8";       Critical=$true}
    @{Id="dotnet6";  Label=".NET 6 Runtime";         WingetId="Microsoft.DotNet.Runtime.6";       Critical=$false}
    @{Id="netfx48";  Label=".NET Framework 4.8";     WingetId="Microsoft.DotNet.Framework.DeveloperPack_4"; Critical=$true}
    @{Id="vcrx64";   Label="VC++ Redist x64";        WingetId="Microsoft.VCRedist.2015+.x64";     Critical=$true}
    @{Id="vcrx86";   Label="VC++ Redist x86";        WingetId="Microsoft.VCRedist.2015+.x86";     Critical=$true}
    @{Id="directx";  Label="DirectX Runtime";         WingetId="";                                Critical=$false}
    @{Id="webview2"; Label="WebView2 Runtime";        WingetId="Microsoft.EdgeWebView2Runtime";    Critical=$false}
    @{Id="java";     Label="Java JRE";               WingetId="Oracle.JavaRuntimeEnvironment";    Critical=$false}
    @{Id="winget";   Label="Winget";                  WingetId="";                                Critical=$true}
)

function Update-DepGauge($id, $ok, $version) {
    UI {
        $bar   = FC("DepBar_$id")
        $lbl   = FC("DepLbl_$id")
        $ver   = FC("DepVer_$id")
        $btnR  = FC("DepFix_$id")
        if (-not $bar) { return }

        if ($ok) {
            $bar.Value      = 100
            $bar.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#059669")
            $lbl.Text       = "OK"
            $lbl.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#059669")
            if ($btnR) { $btnR.IsEnabled = $false }
        } else {
            $bar.Value      = 0
            $bar.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#DC2626")
            $lbl.Text       = "Absent"
            $lbl.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#DC2626")
            if ($btnR) { $btnR.IsEnabled = $true }
        }
        if ($ver -and $version) { $ver.Text = $version }
    }
}

function Update-HealthScore {
    $total    = $script:DepList.Count
    $critical = $script:DepList | Where-Object { $_.Critical }
    $okAll    = ($script:DepResults.Values | Where-Object { $_.OK }).Count
    $okCrit   = ($critical | Where-Object { $script:DepResults[$_.Id].OK }).Count
    $score    = [math]::Round(($okAll / $total) * 100)
    $critScore= [math]::Round(($okCrit / $critical.Count) * 100)

    UI {
        $gauge = FC("HealthScore")
        if ($gauge) {
            $gauge.Value = $score
            $col = if ($score -ge 80) { "#059669" } elseif ($score -ge 50) { "#D97706" } else { "#DC2626" }
            $gauge.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($col)
        }
        $scoreTxt = FC("HealthScoreTxt")
        if ($scoreTxt) { $scoreTxt.Text = "$score / 100" }

        $scoreSub = FC("HealthScoreSub")
        if ($scoreSub) { $scoreSub.Text = "$okAll / $total dependances OK -- Critique : $okCrit/$($critical.Count)" }
    }
}

function Run-DepScan {
    Add-Log (FC("Log_Dep")) "Analyse des dependances en cours..." "#2563EB"
    UI { FC("BtnScanDeps").IsEnabled = $false; FC("BtnFixAll").IsEnabled = $false }

    $script:DepList | ForEach-Object {
        $dep = $_
        $res = Test-Dependency $dep.Id
        $script:DepResults[$dep.Id] = $res
        Update-DepGauge $dep.Id $res.OK $res.Version
    }

    Update-HealthScore

    $missing = ($script:DepResults.Values | Where-Object { -not $_.OK }).Count
    $msg = if ($missing -eq 0) { "[OK] Toutes les dependances sont presentes" } else { "[!] $missing dependance(s) manquante(s) detectee(s)" }
    $col = if ($missing -eq 0) { "#059669" } else { "#DC2626" }
    Add-Log (FC("Log_Dep")) $msg $col

    UI {
        FC("BtnScanDeps").IsEnabled = $true
        FC("BtnFixAll").IsEnabled   = ($missing -gt 0)
    }
}

function Repair-Dependency($dep) {
    if (-not $dep.WingetId) {
        Add-Log (FC("Log_Dep")) "Reparation manuelle requise pour : $($dep.Label)" "#D97706"
        return
    }
    Add-Log (FC("Log_Dep")) "Reparation : $($dep.Label)..." "#2563EB"
    Run-BG {
        $out = & winget install --id $dep.WingetId --silent --accept-package-agreements --accept-source-agreements 2>&1
        $out | ForEach-Object { Add-Log (FC("Log_Dep")) $_.ToString() }
        $res = Test-Dependency $dep.Id
        $script:DepResults[$dep.Id] = $res
        Update-DepGauge $dep.Id $res.OK $res.Version
        Update-HealthScore
        Add-Log (FC("Log_Dep")) "[OK] $($dep.Label) -- reparation terminee" "#059669"
    }
}

function Wire-Dependencies {
    FC("N_Dependencies").Add_Click({ Run-BG { Run-DepScan } })
    FC("BtnScanDeps").Add_Click({ Run-BG { Run-DepScan } })

    FC("BtnFixAll").Add_Click({
        $missing = $script:DepList | Where-Object { -not $script:DepResults[$_.Id].OK -and $_.WingetId }
        foreach ($dep in $missing) { Repair-Dependency $dep }
    })

    # Boutons reparer individuels
    foreach ($dep in $script:DepList) {
        $d = $dep
        $btn = FC("DepFix_$($d.Id)")
        if ($btn) {
            $btn.Add_Click({ Repair-Dependency $d })
        }
    }
}
