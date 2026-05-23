param([string]$action = 'cpu')

$sw = [System.Diagnostics.Stopwatch]::StartNew()

switch ($action) {
    'cpu' {
        $swBench = [System.Diagnostics.Stopwatch]::StartNew()
        $n = 0; $lim = [math]::Pow(2, 20)
        for ($i = 2; $i -le $lim; $i++) {
            $p = $true
            for ($j = 2; $j -le [math]::Sqrt($i); $j++) { if ($i % $j -eq 0) { $p = $false; break } }
            if ($p) { $n++ }
        }
        $swBench.Stop()
        $score = [math]::Round(10000 / $swBench.Elapsed.TotalSeconds)
        $sw.Stop()
        @{success=$true;code=0;data=@{score=$score;seconds=[math]::Round($swBench.Elapsed.TotalSeconds,1);primes=$n};module='benchmark';action='cpu';duration=$sw.ElapsedMilliseconds;timestamp=(Get-Date -Format 'o')} | ConvertTo-Json -Compress
    }
    'ram' {
        $size = 100MB; $buf = [byte[]]::new($size)
        $swBench = [System.Diagnostics.Stopwatch]::StartNew()
        for ($i = 0; $i -lt 10; $i++) { [System.Array]::Copy($buf, $buf, 0) }
        $swBench.Stop()
        $bps = [math]::Round(($size * 10) / $swBench.Elapsed.TotalSeconds / 1GB, 2)
        $sw.Stop()
        @{success=$true;code=0;data=@{score=$bps};module='benchmark';action='ram';duration=$sw.ElapsedMilliseconds;timestamp=(Get-Date -Format 'o')} | ConvertTo-Json -Compress
    }
    'disk' {
        $path = "$env:TEMP\stb_bench_$(Get-Random).tmp"
        $size = 64MB; $buf = [byte[]]::new($size)
        [System.Random]::new().NextBytes($buf)
        $swBench = [System.Diagnostics.Stopwatch]::StartNew()
        [System.IO.File]::WriteAllBytes($path, $buf)
        $wMs = $swBench.ElapsedMilliseconds
        $swBench.Restart()
        [System.IO.File]::ReadAllBytes($path) | Out-Null
        $rMs = $swBench.ElapsedMilliseconds
        Remove-Item $path -Force -EA SilentlyContinue
        $sw.Stop()
        @{success=$true;code=0;data=@{read=[math]::Round($size/($rMs/1000)/1MB);write=[math]::Round($size/($wMs/1000)/1MB)};module='benchmark';action='disk';duration=$sw.ElapsedMilliseconds;timestamp=(Get-Date -Format 'o')} | ConvertTo-Json -Compress
    }
}
