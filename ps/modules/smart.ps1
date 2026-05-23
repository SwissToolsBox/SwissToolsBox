param([string]$action = 'status')

. "$PSScriptRoot\..\shared\helpers.ps1"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'status' {
        # Données WMI de base (sans admin)
        $wmiDisks = @{}
        Get-WmiObject Win32_DiskDrive -EA SilentlyContinue | ForEach-Object {
            $wmiDisks[$_.Model] = @{
                serial    = if ($_.SerialNumber) { $_.SerialNumber.Trim() } else { '--' }
                status    = if ($_.Status) { $_.Status } else { 'Unknown' }
                interface = if ($_.InterfaceType) { $_.InterfaceType } else { '--' }
                firmware  = if ($_.FirmwareRevision) { $_.FirmwareRevision.Trim() } else { '--' }
            }
        }

        $disks = Get-PhysicalDisk -EA SilentlyContinue | ForEach-Object {
            $disk = $_
            $rel  = Get-StorageReliabilityCounter -PhysicalDisk $disk -EA SilentlyContinue
            $wmi  = $wmiDisks[$disk.FriendlyName]

            @{
                name         = $disk.FriendlyName
                model        = $disk.Model
                size         = $disk.Size
                size_label   = Format-Size $disk.Size
                media_type   = $disk.MediaType
                health       = $disk.HealthStatus
                bus_type     = $disk.BusType
                serial       = if ($wmi) { $wmi.serial }    else { '--' }
                interface    = if ($wmi) { $wmi.interface } else { '--' }
                firmware     = if ($wmi) { $wmi.firmware }  else { '--' }
                status_wmi   = if ($wmi) { $wmi.status }    else { '--' }
                temperature  = if ($rel -and $rel.Temperature)    { $rel.Temperature }    else { $null }
                wear         = if ($rel -and $rel.Wear -ne $null) { $rel.Wear }           else { $null }
                hours        = if ($rel -and $rel.PowerOnHours)   { $rel.PowerOnHours }   else { $null }
                read_errors  = if ($rel -and $rel.ReadErrorsTotal -ne $null) { $rel.ReadErrorsTotal } else { $null }
                write_errors = if ($rel -and $rel.WriteErrorsTotal -ne $null) { $rel.WriteErrorsTotal } else { $null }
            }
        }

        $volumes = Get-Volume -EA SilentlyContinue | Where-Object { $_.DriveLetter } | ForEach-Object {
            @{
                letter   = $_.DriveLetter
                label    = $_.FileSystemLabel
                fs       = $_.FileSystem
                size     = $_.Size
                free     = $_.SizeRemaining
                pct_used = if ($_.Size -gt 0) { [math]::Round((($_.Size - $_.SizeRemaining) / $_.Size) * 100) } else { 0 }
                health   = $_.HealthStatus
            }
        }

        $sw.Stop()
        Out-Json -data @{disks=@($disks); volumes=@($volumes)} -success $true -module 'smart' -action 'status' -duration $sw.ElapsedMilliseconds
    }
}
