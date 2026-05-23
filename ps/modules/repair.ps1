param([string]$action = 'sfc', [string]$arg1 = 'C:')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'sfc'           { $out = & sfc /scannow              2>&1 | Out-String }
    'sfc-verify'    { $out = & sfc /verifyonly            2>&1 | Out-String }
    'dism-restore'  { $out = & dism /Online /Cleanup-Image /RestoreHealth 2>&1 | Out-String }
    'dism-check'    { $out = & dism /Online /Cleanup-Image /CheckHealth   2>&1 | Out-String }
    'dism-scan'     { $out = & dism /Online /Cleanup-Image /ScanHealth    2>&1 | Out-String }
    'chkdsk'        { $out = & chkdsk $arg1 /scan         2>&1 | Out-String }
    'chkdsk-full'   {
        & cmd /c "echo Y | chkdsk $arg1 /f /r /x" 2>&1 | Out-Null
        $out = "ChkDsk planifie au prochain demarrage sur $arg1"
    }
    'bcd'           {
        $out = & bootrec /rebuildbcd 2>&1 | Out-String
    }
    'mbr'           {
        $out = & bootrec /fixmbr 2>&1 | Out-String
    }
    'gpo-reset'     {
        Remove-Item "$env:windir\System32\GroupPolicy"      -Recurse -Force -EA SilentlyContinue
        Remove-Item "$env:windir\System32\GroupPolicyUsers" -Recurse -Force -EA SilentlyContinue
        $out = & gpupdate /force 2>&1 | Out-String
    }
    'store-reset'   {
        Start-Process 'wsreset' -WindowStyle Hidden -Wait
        $out = 'Cache Windows Store reinitialise'
    }
    'network-reset' {
        & netsh winsock reset 2>&1 | Out-Null
        & netsh int ip reset  2>&1 | Out-Null
        & ipconfig /flushdns  2>&1 | Out-Null
        $out = 'Reset reseau complet effectue. Redemarrage requis.'
    }
    'enable-feature' {
        $feature = $arg1
        if (-not $feature) { $out = "Nom de fonctionnalite manquant" }
        else {
            $out = & dism /Online /Enable-Feature /FeatureName:$feature /All /NoRestart 2>&1 | Out-String
        }
    }

    'enable-wsl' {
        $out = @()
        $out += & dism /Online /Enable-Feature /FeatureName:Microsoft-Windows-Subsystem-Linux /All /NoRestart 2>&1 | Out-String
        $out += & dism /Online /Enable-Feature /FeatureName:VirtualMachinePlatform /All /NoRestart 2>&1 | Out-String
        $out = $out -join "`n"
    }

    'enable-ssh' {
        try {
            $r = Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0 -EA SilentlyContinue
            $out = if ($r.RestartNeeded) { 'OpenSSH Client installe - redemarrage requis' } else { 'OpenSSH Client installe' }
        } catch {
            $out = "Erreur : $($_.Exception.Message)"
        }
    }

    default { $out = "Action inconnue : $action" }
}

$sw.Stop()
Out-Json -data @{output=$out; action=$action} -success $true -module 'repair' -action $action -duration $sw.ElapsedMilliseconds
