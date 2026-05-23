param([string]$action = 'list', [string]$arg1 = '')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'list' {
        $drivers = Get-WmiObject Win32_PnPSignedDriver -EA SilentlyContinue |
                   Where-Object { $_.DeviceName -and $_.DriverVersion } |
                   Sort-Object DeviceName |
                   Select-Object -First 100 |
                   ForEach-Object {
                       $dateStr = ''
                       try {
                           if ($_.DriverDate) {
                               $dateStr = $_.DriverDate.Substring(0,4) + '-' + $_.DriverDate.Substring(4,2) + '-' + $_.DriverDate.Substring(6,2)
                           }
                       } catch {}
                       @{
                           provider = if ($_.Manufacturer) { $_.Manufacturer } else { 'Microsoft' }
                           name     = $_.DeviceName
                           version  = $_.DriverVersion
                           date     = $dateStr
                           class    = $_.DeviceClass
                       }
                   }
        $sw.Stop()
        Out-Json -data @{drivers=@($drivers)} -success $true -module 'drivers' -action 'list' -duration $sw.ElapsedMilliseconds
    }
    'third-party' {
        $drivers = Get-WmiObject Win32_PnPSignedDriver -EA SilentlyContinue |
                   Where-Object { $_.DeviceName -and $_.DriverVersion -and $_.Manufacturer -notmatch 'Microsoft' } |
                   Sort-Object DeviceName |
                   ForEach-Object { @{provider=$_.Manufacturer; name=$_.DeviceName; version=$_.DriverVersion; class=$_.DeviceClass} }
        $sw.Stop()
        Out-Json -data @{drivers=@($drivers)} -success $true -module 'drivers' -action 'third-party' -duration $sw.ElapsedMilliseconds
    }
    'recent' {
        $lim = (Get-Date).AddDays(-30)
        $drivers = Get-WmiObject Win32_PnPSignedDriver -EA SilentlyContinue |
                   Where-Object { $_.DeviceName -and $_.DriverVersion } |
                   ForEach-Object {
                       $dateStr = ''
                       try {
                           if ($_.DriverDate) {
                               $y=$_.DriverDate.Substring(0,4); $m=$_.DriverDate.Substring(4,2); $d=$_.DriverDate.Substring(6,2)
                               $dt = [datetime]"$y-$m-$d"
                               if ($dt -gt $lim) { $dateStr = "$d/$m/$y" }
                           }
                       } catch {}
                       if ($dateStr) { @{provider=$_.Manufacturer; name=$_.DeviceName; version=$_.DriverVersion; date=$dateStr} }
                   } | Where-Object { $_ }
        $sw.Stop()
        Out-Json -data @{drivers=@($drivers)} -success $true -module 'drivers' -action 'recent' -duration $sw.ElapsedMilliseconds
    }
    'export' {
        $path = "$env:USERPROFILE\Desktop\SwissToolsBox_Drivers.txt"
        Get-WmiObject Win32_PnPSignedDriver -EA SilentlyContinue |
            Where-Object { $_.DeviceName } |
            ForEach-Object { "$($_.DeviceName) | $($_.Manufacturer) | $($_.DriverVersion)" } |
            Set-Content $path -Encoding UTF8
        $sw.Stop()
        Out-Json -data @{path=$path} -success $true -module 'drivers' -action 'export' -duration $sw.ElapsedMilliseconds
    }
    'backup' {
        $path = "$env:USERPROFILE\Desktop\DriversBackup_$(Get-Date -Format 'yyyyMMdd')"
        $null = & dism /Online /Export-Driver /Destination:$path 2>&1
        $sw.Stop()
        Out-Json -data @{path=$path} -success $true -module 'drivers' -action 'backup' -duration $sw.ElapsedMilliseconds
    }
}
