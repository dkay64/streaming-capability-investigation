# Summarize one or more sampler evidence folders with identical statistics (created 2026-11-26, Phase 2).
# Read-only on the evidence folders; writes only the optional -OutCsv file.
# Units: memory in MiB/GiB (1024-based); disk in MiB/s; network in KiB/s.
# Percentiles: nearest-rank on the sorted per-sample values (index floor((n-1)*p)).
# Invoke in-process so arrays bind correctly (powershell -File collapses "a,b" into one string):
#   & .\summarize-samples.ps1 -Dirs @('dirA','dirB') -Labels @('A','B') -PagefileAllocMiB @(43981,32406) [-OutCsv path]
param([string[]]$Dirs, [string[]]$Labels, [double[]]$PagefileAllocMiB, [string]$OutCsv = '')

function Stats($vals) {
  $v = @($vals | Where-Object { $_ -ne $null -and "$_" -ne '' } | ForEach-Object { [double]$_ } | Sort-Object)
  if (-not $v.Count) { return $null }
  [pscustomobject]@{ avg = ($v | Measure-Object -Average).Average; min = $v[0]; max = $v[-1]
    p50 = $v[[int][math]::Floor(($v.Count - 1) * 0.5)]; p95 = $v[[int][math]::Floor(($v.Count - 1) * 0.95)]; n = $v.Count }
}
function Col($rows, $name) { $rows | ForEach-Object { $_.$name } }
# Windows PowerShell 5.1 Measure-Object cannot sum a scriptblock expression, so sums go through SumF.
function SumF($rows, $field) { ((@($rows) | ForEach-Object { [double]($_.$field) }) | Measure-Object -Sum).Sum }
$mcAfee = '^(mcshield|MfeAVSvc|mfevtps|McCSPServiceHost|MMSSHOST|PEFService|McAPExe|ModuleCoreService|mfemms|McUICnt|WebAdvisor|QcShm|McInstruTrack|McDLC)$'

$table = [ordered]@{}
function Put($metric, $label, $value, $fmt = 'N1') {
  if (-not $table.Contains($metric)) { $table[$metric] = [ordered]@{ Metric = $metric } }
  $table[$metric][$label] = if ($value -eq $null -or "$value" -eq '') { 'n/a' } elseif ($value -is [string]) { $value } else { ('{0:' + $fmt + '}') -f $value }
}

for ($d = 0; $d -lt $Dirs.Count; $d++) {
  $dir = $Dirs[$d]; $L = $Labels[$d]; $alloc = $PagefileAllocMiB[$d]
  $ts = Import-Csv (Join-Path $dir 'timeseries.csv')
  $cols = $ts[0].PSObject.Properties.Name
  $meta = Get-Content (Join-Path $dir 'sampler-meta.txt') -ErrorAction SilentlyContinue
  Put 'Window (start, s, samples)' $L ((($meta | Select-String 'start=(\S+)').Matches.Groups[1].Value -replace '^.*T', '') + ', ' + (($meta | Select-String 'windowSec=(\S+)').Matches.Groups[1].Value) + ' s, n=' + $ts.Count)

  $s = Stats (Col $ts 'processor information(_total)\% processor time')
  Put 'CPU % Processor Time avg' $L $s.avg; Put 'CPU % Processor Time p95' $L $s.p95; Put 'CPU % Processor Time max' $L $s.max
  $s = Stats (Col $ts 'processor information(_total)\% processor utility'); Put 'CPU % Processor Utility avg' $L $s.avg; Put 'CPU % Processor Utility max' $L $s.max
  $s = Stats (Col $ts 'processor information(_total)\% processor performance'); Put 'CPU % Processor Performance avg' $L $s.avg
  if ($cols -contains 'processor information(_total)\actual frequency') { $s = Stats (Col $ts 'processor information(_total)\actual frequency'); Put 'CPU Actual Frequency avg (MHz)' $L $s.avg 'N0'; Put 'CPU Actual Frequency max (MHz)' $L $s.max 'N0' }
  else { Put 'CPU Actual Frequency avg (MHz)' $L $null; Put 'CPU Actual Frequency max (MHz)' $L $null }

  $s = Stats (Col $ts 'memory\available mbytes'); Put 'Available memory avg (MiB)' $L $s.avg 'N0'; Put 'Available memory min (MiB)' $L $s.min 'N0'
  $s = Stats (Col $ts 'memory\committed bytes' | ForEach-Object { [double]$_ / 1GB }); Put 'Committed avg (GiB)' $L $s.avg 'N2'; Put 'Committed max (GiB)' $L $s.max 'N2'
  $lim = Stats (Col $ts 'memory\commit limit' | ForEach-Object { [double]$_ / 1GB }); Put 'Commit limit (GiB)' $L $lim.avg 'N2'
  $s = Stats (Col $ts 'memory\% committed bytes in use'); Put 'Commit in use avg (%)' $L $s.avg 'N2'; Put 'Commit in use max (%)' $L $s.max 'N2'
  $hr = Stats ($ts | ForEach-Object { ([double]$_.'memory\commit limit' - [double]$_.'memory\committed bytes') / 1GB }); Put 'Commit headroom avg (GiB)' $L $hr.avg 'N2'; Put 'Commit headroom min (GiB)' $L $hr.min 'N2'
  $s = Stats (Col $ts 'paging file(_total)\% usage'); Put 'Pagefile usage avg (%)' $L $s.avg 'N2'
  Put 'Pagefile allocated (MiB)' $L $alloc 'N0'
  Put 'Pagefile in use avg (MiB, % x allocated)' $L ($s.avg / 100 * $alloc) 'N0'; Put 'Pagefile in use max (MiB)' $L ($s.max / 100 * $alloc) 'N0'
  $s = Stats (Col $ts 'memory\pages/sec'); Put 'Pages/sec avg' $L $s.avg 'N0'; Put 'Pages/sec p95' $L $s.p95 'N0'; Put 'Pages/sec max' $L $s.max 'N0'
  $s = Stats (Col $ts 'memory\page reads/sec'); Put 'Page reads/sec avg (hard-fault read ops)' $L $s.avg 'N1'; Put 'Page reads/sec p95' $L $s.p95 'N1'; Put 'Page reads/sec max' $L $s.max 'N1'
  $s = Stats (Col $ts 'memory\page writes/sec'); Put 'Page writes/sec avg' $L $s.avg 'N2'; Put 'Page writes/sec max' $L $s.max 'N2'
  if ($cols -contains 'memory\pages input/sec') {
    $s = Stats (Col $ts 'memory\pages input/sec'); Put 'Pages input/sec avg' $L $s.avg 'N1'; Put 'Pages input/sec max' $L $s.max 'N1'
    $s = Stats (Col $ts 'memory\transition faults/sec'); Put 'Transition (soft) faults/sec avg' $L $s.avg 'N0'
    $s = Stats (Col $ts 'memory\demand zero faults/sec'); Put 'Demand-zero faults/sec avg' $L $s.avg 'N0'
    $s = Stats (Col $ts 'memory\long-term average standby cache lifetime (s)'); Put 'Standby cache lifetime avg (s)' $L $s.avg 'N0'
  } else { foreach ($m in 'Pages input/sec avg', 'Pages input/sec max', 'Transition (soft) faults/sec avg', 'Demand-zero faults/sec avg', 'Standby cache lifetime avg (s)') { Put $m $L $null } }
  $s = Stats (Col $ts 'memory\page faults/sec'); Put 'Page faults/sec avg (soft+hard)' $L $s.avg 'N0'
  $s = Stats ($ts | ForEach-Object { ([double]$_.'memory\standby cache normal priority bytes' + [double]$_.'memory\standby cache reserve bytes' + [double]$_.'memory\standby cache core bytes') / 1GB }); Put 'Standby list avg (GiB)' $L $s.avg 'N2'
  $s = Stats (Col $ts 'memory\free & zero page list bytes' | ForEach-Object { [double]$_ / 1MB }); Put 'Free & zero list avg (MiB)' $L $s.avg 'N0'; Put 'Free & zero list min (MiB)' $L $s.min 'N0'
  $s = Stats (Col $ts 'memory\modified page list bytes' | ForEach-Object { [double]$_ / 1MB }); Put 'Modified list avg (MiB)' $L $s.avg 'N0'
  $s = Stats (Col $ts 'memory\cache bytes' | ForEach-Object { [double]$_ / 1MB }); Put 'System cache working set avg (MiB)' $L $s.avg 'N0'

  $s = Stats (Col $ts 'physicaldisk(_total)\disk read bytes/sec' | ForEach-Object { [double]$_ / 1MB }); Put 'Disk read avg (MiB/s)' $L $s.avg 'N2'; Put 'Disk read p95 (MiB/s)' $L $s.p95 'N2'; Put 'Disk read max (MiB/s)' $L $s.max 'N1'
  $s = Stats (Col $ts 'physicaldisk(_total)\disk write bytes/sec' | ForEach-Object { [double]$_ / 1MB }); Put 'Disk write avg (MiB/s)' $L $s.avg 'N2'; Put 'Disk write p95 (MiB/s)' $L $s.p95 'N2'; Put 'Disk write max (MiB/s)' $L $s.max 'N1'
  $s = Stats (Col $ts 'physicaldisk(_total)\% idle time'); Put 'Disk idle avg (%)' $L $s.avg; Put 'Disk idle min (%)' $L $s.min
  $s = Stats (Col $ts 'physicaldisk(_total)\avg. disk queue length'); Put 'Disk queue length avg' $L $s.avg 'N3'; Put 'Disk queue length max' $L $s.max 'N2'
  if ($cols -contains 'physicaldisk(_total)\avg. disk sec/read') {
    $s = Stats (Col $ts 'physicaldisk(_total)\avg. disk sec/read' | ForEach-Object { [double]$_ * 1000 }); Put 'Disk read latency avg (ms, per-sample means)' $L $s.avg 'N2'; Put 'Disk read latency max (ms)' $L $s.max 'N1'
    $s = Stats (Col $ts 'physicaldisk(_total)\avg. disk sec/write' | ForEach-Object { [double]$_ * 1000 }); Put 'Disk write latency avg (ms)' $L $s.avg 'N2'; Put 'Disk write latency max (ms)' $L $s.max 'N1'
  } else { foreach ($m in 'Disk read latency avg (ms, per-sample means)', 'Disk read latency max (ms)', 'Disk write latency avg (ms)', 'Disk write latency max (ms)') { Put $m $L $null } }

  $s = Stats (Col $ts 'net_sent_Bps' | ForEach-Object { [double]$_ / 1KB }); Put 'Network sent avg (KiB/s)' $L $s.avg; Put 'Network sent max (KiB/s)' $L $s.max
  $s = Stats (Col $ts 'net_recv_Bps' | ForEach-Object { [double]$_ / 1KB }); Put 'Network received avg (KiB/s)' $L $s.avg; Put 'Network received max (KiB/s)' $L $s.max

  $s = Stats (Col $ts 'gpu_util'); Put 'GPU util avg (%)' $L $s.avg; Put 'GPU util p95 (%)' $L $s.p95 'N0'; Put 'GPU util max (%)' $L $s.max 'N0'
  $s = Stats (Col $ts 'vram_used_MiB'); Put 'VRAM used avg (MiB)' $L $s.avg 'N0'; Put 'VRAM used max (MiB)' $L $s.max 'N0'
  $s = Stats (Col $ts 'gpu_temp_C'); Put 'GPU temp avg (C)' $L $s.avg; Put 'GPU temp max (C)' $L $s.max 'N0'
  $s = Stats (Col $ts 'gpu_power_W'); Put 'GPU power avg (W)' $L $s.avg 'N2'; Put 'GPU power max (W)' $L $s.max 'N2'
  $s = Stats (Col $ts 'enc_util'); Put 'NVENC util max (%)' $L $s.max 'N0'
  $s = Stats (Col $ts 'dec_util'); Put 'NVDEC util max (%)' $L $s.max 'N0'
  Put 'GPU P-states (count)' $L ((($ts | Group-Object pstate | ForEach-Object { "$($_.Name) x$($_.Count)" }) -join '; '))
  Put 'GPU clock-event reasons (count)' $L ((($ts | Group-Object throttle | ForEach-Object { "$($_.Name -replace '0x0000000000000','0x') x$($_.Count)" }) -join '; '))
  if ($cols -contains 'enforced_limit_W') { Put 'NVIDIA enforced power limit (W, per-sample values)' $L ((($ts | Group-Object enforced_limit_W | ForEach-Object { "$($_.Name) x$($_.Count)" }) -join '; ')) }
  else { Put 'NVIDIA enforced power limit (W, per-sample values)' $L $null }
  if ($cols -contains 'display_active') { Put 'NVIDIA display_active (per-sample values)' $L ((($ts | Group-Object display_active | ForEach-Object { "$($_.Name) x$($_.Count)" }) -join '; ')) }
  else { Put 'NVIDIA display_active (per-sample values)' $L $null }

  $pe = Import-Csv (Join-Path $dir 'process-end.csv')
  $pg = Import-Csv (Join-Path $dir 'process-grouped.csv')
  $all = @($pe | Where-Object { $_.Name -ne 'Idle' })
  Put 'Processes (end snapshot, excl. Idle)' $L $all.Count 'N0'
  Put 'Sum of private working sets, all processes (MiB)' $L (SumF $all 'PrivWS_MB') 'N0'
  Put 'Sum of private bytes, all processes (MiB)' $L (SumF $all 'Private_MB') 'N0'
  $ch = @($pe | Where-Object Name -eq 'chrome')
  Put 'Chrome processes' $L $ch.Count 'N0'
  Put 'Chrome summed working sets (MiB; overlapping)' $L (SumF $ch 'WS_MB') 'N0'
  Put 'Chrome private working set (MiB)' $L (SumF $ch 'PrivWS_MB') 'N0'
  Put 'Chrome private bytes (MiB)' $L (SumF $ch 'Private_MB') 'N0'
  $top = @($ch | Sort-Object { [double]$_.Private_MB } -Descending)
  Put 'Chrome largest process, private bytes (MiB)' $L $(if ($top.Count) { [double]$top[0].Private_MB } else { $null }) 'N0'
  Put 'Chrome 2nd-largest process, private bytes (MiB)' $L $(if ($top.Count -gt 1) { [double]$top[1].Private_MB } else { $null }) 'N0'
  $chg = $pg | Where-Object Name -eq 'chrome'; Put 'Chrome avg CPU (% of 24 threads)' $L $(if ($chg) { [double]$chg.AvgCPUpct } else { $null }) 'N2'
  $mc = $pe | Where-Object Name -eq 'Memory Compression'; Put 'Memory Compression private WS (MiB)' $L $(if ($mc) { [double]$mc.PrivWS_MB } else { $null }) 'N0'
  $md = $pe | Where-Object Name -eq 'MsMpEng'; Put 'Defender MsMpEng private WS / private bytes (MiB)' $L $(if ($md) { '{0:N0} / {1:N0}' -f [double]$md.PrivWS_MB, [double]$md.Private_MB } else { $null })
  $mca = @($pe | Where-Object { $_.Name -match $mcAfee })
  Put 'McAfee processes: count / private WS (MiB)' $L ('{0} / {1:N0}' -f $mca.Count, (SumF $mca 'PrivWS_MB'))
  $cl = @($pe | Where-Object Name -eq 'claude'); Put 'Claude Code (claude) private WS / private bytes (MiB)' $L $(if ($cl.Count) { '{0:N0} / {1:N0}' -f (SumF $cl 'PrivWS_MB'), (SumF $cl 'Private_MB') } else { $null })
}

$out = foreach ($k in $table.Keys) { [pscustomobject]$table[$k] }
if ($OutCsv) { $out | Export-Csv $OutCsv -NoTypeInformation -Encoding utf8 }
$out | Format-Table -AutoSize | Out-String -Width 260
