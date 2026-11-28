# Read-only synchronized resource sampler for the streaming audit.
# Collects system counters + NVIDIA telemetry every ~2 s for N samples,
# and per-process CPU-time deltas / memory snapshots at start and end.
# Writes CSV/TXT into ..\evidence. Changes nothing on the system.
param([int]$Samples = 60, [int]$IntervalSec = 2, [string]$Tag = '', [switch]$Extended)
# -Tag writes into evidence\<Tag>\ so earlier runs are never overwritten
# (an empty Tag keeps the original 2026-11-26 15:52 output location).
# -Extended (added 2026-11-26, Phase 2) ADDS columns and files; the original columns, files and
# timing window are unchanged, so default runs stay comparable with the 15:52 and 16:40 runs.
#   Per sample: per-logical-processor % Processor Time; Actual Frequency, % of Maximum Frequency,
#   % Performance Limit, Performance Limit Flags; privileged/DPC/interrupt time; processor queue,
#   context switches, process/thread counts; Pages Input/Output, transition/cache/demand-zero
#   faults; pool sizes; system cache; standby lifetime; pagefile peak; disk latency/IOPS/queue;
#   ACPI thermal zone (NOT the CPU package); GPU adapter dedicated/shared memory; NVIDIA enforced
#   power limit, encoder sessions/FPS/latency, PCIe gen, display_active; battery every 5th sample.
#   Start/end snapshots (taken before t0 and after the original end snapshot): per-process CPU
#   and I/O from performance counters (includes protected processes such as MsMpEng/dwm),
#   per-process GPU engine busy time (GPU Engine\Running Time, 100 ns units) and GPU memory,
#   memory/commit/pagefile/C:/battery/NVIDIA/Defender snapshot, network adapter statistics.

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$ev = if ($Tag) { Join-Path (Join-Path $root 'evidence') $Tag } else { Join-Path $root 'evidence' }
New-Item -ItemType Directory -Force $ev | Out-Null
$stamp = Get-Date -Format 'yyyy-MM-ddTHH:mm:ss'
$metaLine = "start=$stamp samplerPID=$PID samples=$Samples interval=${IntervalSec}s"
if ($Extended) { $metaLine += ' extended=True' }
$metaLine | Out-File "$ev\sampler-meta.txt" -Encoding utf8

$counters = @(
 '\Processor Information(_Total)\% Processor Utility',
 '\Processor Information(_Total)\% Processor Time',
 '\Processor Information(_Total)\% Processor Performance',
 '\Processor Information(_Total)\Processor Frequency',
 '\Memory\Available MBytes',
 '\Memory\Committed Bytes',
 '\Memory\Commit Limit',
 '\Memory\% Committed Bytes In Use',
 '\Memory\Pages/sec',
 '\Memory\Page Reads/sec',
 '\Memory\Page Writes/sec',
 '\Memory\Page Faults/sec',
 '\Memory\Cache Bytes',
 '\Memory\Modified Page List Bytes',
 '\Memory\Standby Cache Normal Priority Bytes',
 '\Memory\Standby Cache Reserve Bytes',
 '\Memory\Standby Cache Core Bytes',
 '\Memory\Free & Zero Page List Bytes',
 '\Paging File(_Total)\% Usage',
 '\PhysicalDisk(_Total)\Disk Read Bytes/sec',
 '\PhysicalDisk(_Total)\Disk Write Bytes/sec',
 '\PhysicalDisk(_Total)\% Idle Time',
 '\PhysicalDisk(_Total)\Avg. Disk Queue Length',
 '\Network Interface(*)\Bytes Sent/sec',
 '\Network Interface(*)\Bytes Received/sec'
)
$extCounters = @(
 '\Processor Information(*)\% Processor Time',
 '\Processor Information(_Total)\Actual Frequency',
 '\Processor Information(_Total)\% of Maximum Frequency',
 '\Processor Information(_Total)\% Performance Limit',
 '\Processor Information(_Total)\Performance Limit Flags',
 '\Processor Information(_Total)\% Privileged Time',
 '\Processor Information(_Total)\% DPC Time',
 '\Processor Information(_Total)\% Interrupt Time',
 '\System\Processor Queue Length',
 '\System\Context Switches/sec',
 '\System\Processes',
 '\System\Threads',
 '\Memory\Pages Input/sec',
 '\Memory\Pages Output/sec',
 '\Memory\Transition Faults/sec',
 '\Memory\Cache Faults/sec',
 '\Memory\Demand Zero Faults/sec',
 '\Memory\Pool Paged Bytes',
 '\Memory\Pool Nonpaged Bytes',
 '\Memory\System Cache Resident Bytes',
 '\Memory\Long-Term Average Standby Cache Lifetime (s)',
 '\Paging File(_Total)\% Usage Peak',
 '\PhysicalDisk(_Total)\Avg. Disk sec/Read',
 '\PhysicalDisk(_Total)\Avg. Disk sec/Write',
 '\PhysicalDisk(_Total)\Disk Reads/sec',
 '\PhysicalDisk(_Total)\Disk Writes/sec',
 '\PhysicalDisk(_Total)\Current Disk Queue Length',
 '\Thermal Zone Information(*)\Temperature',
 '\Thermal Zone Information(*)\% Passive Limit',
 '\Thermal Zone Information(*)\Throttle Reasons',
 '\GPU Adapter Memory(*)\Dedicated Usage',
 '\GPU Adapter Memory(*)\Shared Usage'
)
$allCounters = if ($Extended) { $counters + $extCounters } else { $counters }
$nvFields = 'utilization.gpu,utilization.memory,utilization.encoder,utilization.decoder,memory.used,temperature.gpu,power.draw,clocks.gr,clocks.mem,clocks.video,pstate,clocks_throttle_reasons.active'
$names = 'gpu_util','gpu_memutil','enc_util','dec_util','vram_used_MiB','gpu_temp_C','gpu_power_W','gpu_clk_MHz','mem_clk_MHz','video_clk_MHz','pstate','throttle'
if ($Extended) {
  $nvFields += ',enforced.power.limit,encoder.stats.sessionCount,encoder.stats.averageFps,encoder.stats.averageLatency,pcie.link.gen.current,display_active'
  $names += 'enforced_limit_W','enc_sessions','enc_avg_fps','enc_avg_latency_us','pcie_gen','display_active'
}

function Get-ProcSnap {
  Get-Process | ForEach-Object {
    [pscustomobject]@{ Id=$_.Id; Name=$_.Name; CPU=$_.CPU; WS=$_.WorkingSet64; Priv=$_.PrivateMemorySize64 }
  }
}
function Get-PrivWS {
  $h=@{}
  (Get-Counter '\Process(*)\Working Set - Private','\Process(*)\ID Process' -ErrorAction SilentlyContinue).CounterSamples |
    Group-Object { $_.InstanceName } | ForEach-Object {
      $pid_ = ($_.Group | Where-Object Path -like '*id process').CookedValue
      $pws  = ($_.Group | Where-Object Path -like '*working set - private').CookedValue
      foreach($i in 0..([math]::Max(0,@($pid_).Count-1))){ if(@($pid_)[$i] -ne $null){ $h[[int]@($pid_)[$i]] = @($pws)[$i] } }
    }
  $h
}

# ---- Extended-mode helpers (read-only) ----
function Get-PerfProcSnap {
  # Keyed by PID + base name; instance keys come from the counter PATH (e.g. chrome#24) because
  # CounterSample.InstanceName drops the #N suffix.
  $cs = (Get-Counter '\Process(*)\% Processor Time','\Process(*)\ID Process','\Process(*)\IO Read Bytes/sec','\Process(*)\IO Write Bytes/sec','\Process(*)\Private Bytes','\Process(*)\Working Set','\Process(*)\Working Set - Private','\Process(*)\Page Faults/sec' -ErrorAction SilentlyContinue).CounterSamples
  $tmp = @{}
  foreach ($s in $cs) {
    if ($s.Path -match '\\process\((.+)\)\\([^\\]+)$') { $inst = $Matches[1]; $cn = $Matches[2] } else { continue }
    if (-not $tmp.ContainsKey($inst)) { $tmp[$inst] = @{} }
    $tmp[$inst][$cn] = $s
  }
  $h = @{}
  foreach ($inst in $tmp.Keys) {
    if ($inst -eq '_total') { continue }
    $d = $tmp[$inst]; if (-not $d.ContainsKey('id process') -or -not $d.ContainsKey('% processor time')) { continue }
    $procId = [int]$d['id process'].RawValue; $base = $inst -replace '#\d+$', ''
    $h["$procId|$base"] = [pscustomobject]@{ PID=$procId; Name=$base; CpuRaw=$d['% processor time'].RawValue; Ts=$d['% processor time'].Timestamp100NSec
      IORead=$d['io read bytes/sec'].RawValue; IOWrite=$d['io write bytes/sec'].RawValue; Priv=$d['private bytes'].RawValue
      WS=$d['working set'].RawValue; PrivWS=$d['working set - private'].RawValue; PF=$d['page faults/sec'].RawValue }
  }
  $h
}
function Get-GpuEngSnap {
  $h = @{}
  foreach ($s in (Get-Counter '\GPU Engine(*)\Running Time' -ErrorAction SilentlyContinue).CounterSamples) {
    if ($s.Path -match '\\gpu engine\((.+)\)\\') { $h[$Matches[1]] = [pscustomobject]@{ Raw=$s.RawValue; Ts=$s.Timestamp100NSec } }
  }
  $h
}
function Get-ExtSnapshot([string]$phase) {
  $os = Get-CimInstance Win32_OperatingSystem
  $pf = @(Get-CimInstance Win32_PageFileUsage)
  $vol = Get-Volume -DriveLetter C -ErrorAction SilentlyContinue
  $bat = Get-CimInstance -Namespace root\wmi -ClassName BatteryStatus -ErrorAction SilentlyContinue | Select-Object -First 1
  $nv = (& nvidia-smi --query-gpu=enforced.power.limit,power.default_limit,power.max_limit,pstate,temperature.gpu,memory.used,display_active --format=csv,noheader,nounits 2>$null) -split ',\s*'
  $mcp = (Get-Counter '\Process(Memory Compression)\Working Set - Private' -ErrorAction SilentlyContinue).CounterSamples | Select-Object -First 1
  $mp = Get-MpComputerStatus -ErrorAction SilentlyContinue
  [pscustomobject][ordered]@{
    phase=$phase; time=(Get-Date).ToString('HH:mm:ss')
    os_visible_MiB=[math]::Round($os.TotalVisibleMemorySize/1KB,1)
    os_freephys_MiB=[math]::Round($os.FreePhysicalMemory/1KB,1)
    commit_limit_MiB=[math]::Round($os.TotalVirtualMemorySize/1KB,1)
    commit_used_MiB=[math]::Round(($os.TotalVirtualMemorySize-$os.FreeVirtualMemory)/1KB,1)
    pagefile_allocated_MiB=($pf | Measure-Object AllocatedBaseSize -Sum).Sum
    pagefile_current_MiB=($pf | Measure-Object CurrentUsage -Sum).Sum
    pagefile_peak_MiB=($pf | Measure-Object PeakUsage -Sum).Sum
    memcompression_privws_MiB=if($mcp){[math]::Round($mcp.CookedValue/1MB,1)}else{''}
    c_size_GiB=if($vol){[math]::Round($vol.Size/1GB,2)}else{''}
    c_free_GiB=if($vol){[math]::Round($vol.SizeRemaining/1GB,2)}else{''}
    ac_online=$bat.PowerOnline; bat_charging=$bat.Charging; bat_discharging=$bat.Discharging; bat_discharge_mW=$bat.DischargeRate; bat_remaining_mWh=$bat.RemainingCapacity
    nv_enforced_W=$nv[0]; nv_default_W=$nv[1]; nv_max_W=$nv[2]; nv_pstate=$nv[3]; nv_temp_C=$nv[4]; nv_vram_MiB=$nv[5]; nv_display_active=$nv[6]
    defender_mode=$mp.AMRunningMode; defender_rtp=$mp.RealTimeProtectionEnabled
    processes=@(Get-Process).Count
  }
}
function Get-NetStats([string]$phase) {
  Get-NetAdapterStatistics -ErrorAction SilentlyContinue | ForEach-Object {
    [pscustomobject]@{ phase=$phase; time=(Get-Date).ToString('HH:mm:ss'); adapter=$_.Name; rx_bytes=$_.ReceivedBytes; tx_bytes=$_.SentBytes
      rx_errors=$_.ReceivedPacketErrors; rx_discards=$_.ReceivedDiscardedPackets; tx_errors=$_.OutboundPacketErrors; tx_discards=$_.OutboundDiscardedPackets }
  }
}

if ($Extended) {
  $xsnap = New-Object System.Collections.Generic.List[object]
  $xnet = New-Object System.Collections.Generic.List[object]
  $xsnap.Add((Get-ExtSnapshot 'start')); foreach ($n in @(Get-NetStats 'start')) { $xnet.Add($n) }
  $pp0 = Get-PerfProcSnap
  $ge0 = Get-GpuEngSnap
}

$t0 = Get-Date
$snap0 = Get-ProcSnap
$priv0 = Get-PrivWS

$rows = New-Object System.Collections.Generic.List[object]
for ($i=0; $i -lt $Samples; $i++) {
  $tick = Get-Date
  $cs = (Get-Counter $allCounters -ErrorAction SilentlyContinue).CounterSamples
  $g = (& nvidia-smi --query-gpu=$nvFields --format=csv,noheader,nounits 2>$null) -split ',\s*'
  $r = [ordered]@{ t = $tick.ToString('HH:mm:ss') }
  foreach($c in $cs){
    $k = $c.Path -replace '^\\\\[^\\]+\\',''
    if ($k -like 'network interface*') {
      $nk = if ($k -like '*sent*') {'net_sent_Bps'} else {'net_recv_Bps'}
      $r[$nk] = [double]($r[$nk]) + $c.CookedValue
    } elseif ($k -like '*avg. disk sec/*') { $r[$k] = [math]::Round($c.CookedValue,6) }
    else { $r[$k] = [math]::Round($c.CookedValue,2) }
  }
  for($j=0;$j -lt $names.Count;$j++){ $r[$names[$j]] = if($g.Count -gt $j){$g[$j]}else{''} }
  if ($Extended) {
    $bat = if ($i % 5 -eq 0) { Get-CimInstance -Namespace root\wmi -ClassName BatteryStatus -ErrorAction SilentlyContinue | Select-Object -First 1 } else { $null }
    $r['bat_online'] = if ($bat) { $bat.PowerOnline } else { '' }
    $r['bat_charging'] = if ($bat) { $bat.Charging } else { '' }
    $r['bat_discharging'] = if ($bat) { $bat.Discharging } else { '' }
    $r['bat_discharge_mW'] = if ($bat) { $bat.DischargeRate } else { '' }
    $r['bat_charge_mW'] = if ($bat) { $bat.ChargeRate } else { '' }
    $r['bat_remaining_mWh'] = if ($bat) { $bat.RemainingCapacity } else { '' }
  }
  $rows.Add([pscustomobject]$r)
  $elapsed = ((Get-Date) - $tick).TotalMilliseconds
  $wait = $IntervalSec*1000 - $elapsed
  if ($wait -gt 0) { Start-Sleep -Milliseconds ([int]$wait) }
}
$t1 = Get-Date
$snap1 = Get-ProcSnap
$priv1 = Get-PrivWS
if ($Extended) {
  $ge1 = Get-GpuEngSnap
  $pp1 = Get-PerfProcSnap
  $gpmS = (Get-Counter '\GPU Process Memory(*)\Dedicated Usage','\GPU Process Memory(*)\Shared Usage' -ErrorAction SilentlyContinue).CounterSamples
  $xsnap.Add((Get-ExtSnapshot 'end')); foreach ($n in @(Get-NetStats 'end')) { $xnet.Add($n) }
}
$rows | Export-Csv "$ev\timeseries.csv" -NoTypeInformation -Encoding utf8

# Per-process CPU deltas over the window (by PID, then grouped by name)
$win = ($t1 - $t0).TotalSeconds
$lp = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
$s0 = @{}; foreach($p in $snap0){ $s0[$p.Id] = $p }
$proc = foreach($p in $snap1){
  $b = $s0[$p.Id]
  $d = if ($b -and $p.CPU -ne $null -and $b.CPU -ne $null) { $p.CPU - $b.CPU } else { $null }
  [pscustomobject]@{ Id=$p.Id; Name=$p.Name; CPUsecDelta=$d; WS_MB=[math]::Round($p.WS/1MB,1); Private_MB=[math]::Round($p.Priv/1MB,1); PrivWS_MB=[math]::Round([double]$priv1[[int]$p.Id]/1MB,1); CPUaccessible=($p.CPU -ne $null) }
}
$proc | Export-Csv "$ev\process-end.csv" -NoTypeInformation -Encoding utf8
$grp = $proc | Group-Object Name | ForEach-Object {
  $acc = $_.Group | Where-Object CPUsecDelta -ne $null
  [pscustomobject]@{
    Name=$_.Name; Count=$_.Count
    AvgCPUpct=[math]::Round((($acc | Measure-Object CPUsecDelta -Sum).Sum / $win / $lp * 100),2)
    CPUinaccessible=@($_.Group | Where-Object { -not $_.CPUaccessible }).Count
    WS_MB=[math]::Round(($_.Group | Measure-Object WS_MB -Sum).Sum)
    PrivWS_MB=[math]::Round(($_.Group | Measure-Object PrivWS_MB -Sum).Sum)
    PrivateBytes_MB=[math]::Round(($_.Group | Measure-Object Private_MB -Sum).Sum)
  } }
$grp | Sort-Object PrivWS_MB -Descending | Export-Csv "$ev\process-grouped.csv" -NoTypeInformation -Encoding utf8

if ($Extended) {
  # Per-process CPU / I/O from performance counters (window = perf snapshot timestamps)
  $pr = foreach ($k in $pp1.Keys) {
    $b = $pp1[$k]; $a = $pp0[$k]
    $dts = if ($a) { $b.Ts - $a.Ts } else { 0 }
    [pscustomobject]@{
      PID=$b.PID; Name=$b.Name
      CPUsec=if ($a -and $dts -gt 0) { [math]::Round(($b.CpuRaw - $a.CpuRaw)/1e7,3) } else { $null }
      CPUpct=if ($a -and $dts -gt 0) { [math]::Round(($b.CpuRaw - $a.CpuRaw)/$dts/$lp*100,3) } else { $null }
      IORead_MB=if ($a) { [math]::Round(($b.IORead - $a.IORead)/1MB,2) } else { $null }
      IOWrite_MB=if ($a) { [math]::Round(($b.IOWrite - $a.IOWrite)/1MB,2) } else { $null }
      PageFaults=if ($a) { $b.PF - $a.PF } else { $null }
      PrivateBytes_MB=[math]::Round($b.Priv/1MB,1); WS_MB=[math]::Round($b.WS/1MB,1); PrivWS_MB=[math]::Round($b.PrivWS/1MB,1)
      InBothSnapshots=[bool]$a; IsSampler=($b.PID -eq $PID)
    } }
  $pr | Sort-Object CPUpct -Descending | Export-Csv "$ev\process-perf.csv" -NoTypeInformation -Encoding utf8
  $pr | Group-Object Name | ForEach-Object {
    [pscustomobject]@{
      Name=$_.Name; Count=$_.Count
      CPUpct=[math]::Round(($_.Group | Measure-Object CPUpct -Sum).Sum,3)
      IORead_MB=[math]::Round(($_.Group | Measure-Object IORead_MB -Sum).Sum,2)
      IOWrite_MB=[math]::Round(($_.Group | Measure-Object IOWrite_MB -Sum).Sum,2)
      PageFaults=($_.Group | Measure-Object PageFaults -Sum).Sum
      PrivateBytes_MB=[math]::Round(($_.Group | Measure-Object PrivateBytes_MB -Sum).Sum)
      WS_MB=[math]::Round(($_.Group | Measure-Object WS_MB -Sum).Sum)
      PrivWS_MB=[math]::Round(($_.Group | Measure-Object PrivWS_MB -Sum).Sum)
    } } | Sort-Object CPUpct -Descending | Export-Csv "$ev\process-perf-grouped.csv" -NoTypeInformation -Encoding utf8

  # GPU adapters (DirectX registry LUID -> description)
  $luidMap = @{}
  Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\DirectX' -ErrorAction SilentlyContinue | ForEach-Object {
    $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
    if ($p.AdapterLuid -and $p.Description) { $l = [uint64]$p.AdapterLuid; $luidMap[('0x{0:x8}_0x{1:x8}' -f [uint32]($l -shr 32), [uint32]($l -band 0xFFFFFFFF))] = $p.Description }
  }
  $luidMap.GetEnumerator() | ForEach-Object { "luid_{0} = {1}" -f $_.Key, $_.Value } | Out-File "$ev\gpu-adapters.txt" -Encoding utf8
  $pname = @{}; foreach ($p in $pp1.Values) { $pname[$p.PID] = $p.Name }

  # GPU engine busy % over the window (sum over processes per engine; Running Time is in 100 ns units)
  $ge = foreach ($k in $ge1.Keys) {
    if (-not $ge0.ContainsKey($k)) { continue }
    if ($k -notmatch '^pid_(\d+)_luid_(0x[0-9a-f]+_0x[0-9a-f]+)_phys_(\d+)_eng_(\d+)_engtype_(.*)$') { continue }
    $dts = $ge1[$k].Ts - $ge0[$k].Ts; if ($dts -le 0) { continue }
    [pscustomobject]@{ PID=[int]$Matches[1]; Luid=$Matches[2]; Eng=[int]$Matches[4]; EngType=$Matches[5]; BusyPct=([math]::Max(0, ($ge1[$k].Raw - $ge0[$k].Raw)) / $dts * 100) }
  }
  $ge | Group-Object Luid, Eng, EngType | ForEach-Object { $f = $_.Group[0]
    [pscustomobject]@{ Adapter=$luidMap[$f.Luid]; Luid=$f.Luid; Engine=$f.Eng; EngType=$f.EngType; BusyPct=[math]::Round(($_.Group | Measure-Object BusyPct -Sum).Sum,3) } } |
    Sort-Object Adapter, EngType, Engine | Export-Csv "$ev\gpu-engine.csv" -NoTypeInformation -Encoding utf8
  $ge | Where-Object { $_.BusyPct -gt 0 } | Group-Object PID, Luid, EngType | ForEach-Object { $f = $_.Group[0]
    [pscustomobject]@{ PID=$f.PID; Name=$pname[$f.PID]; Adapter=$luidMap[$f.Luid]; EngType=$f.EngType; BusyPct=[math]::Round(($_.Group | Measure-Object BusyPct -Sum).Sum,3) } } |
    Sort-Object BusyPct -Descending | Export-Csv "$ev\gpu-engine-process.csv" -NoTypeInformation -Encoding utf8

  # GPU memory per process at the end of the window
  $gpm = @{}
  foreach ($s in $gpmS) {
    if ($s.Path -match 'gpu process memory\(pid_(\d+)_luid_(0x[0-9a-f]+_0x[0-9a-f]+)_phys_\d+\)\\(.+)$') {
      $gpid = [int]$Matches[1]; $gl = $Matches[2]; $gc = $Matches[3]; $key = "$gpid|$gl"
      if (-not $gpm.ContainsKey($key)) { $gpm[$key] = [pscustomobject]@{ PID=$gpid; Name=$pname[$gpid]; Adapter=$luidMap[$gl]; Dedicated_MB=0; Shared_MB=0 } }
      if ($gc -like 'dedicated*') { $gpm[$key].Dedicated_MB = [math]::Round($s.CookedValue/1MB,1) } else { $gpm[$key].Shared_MB = [math]::Round($s.CookedValue/1MB,1) }
    }
  }
  $gpm.Values | Where-Object { $_.Dedicated_MB -gt 0 -or $_.Shared_MB -gt 0 } | Sort-Object Dedicated_MB -Descending | Export-Csv "$ev\gpu-process-memory.csv" -NoTypeInformation -Encoding utf8

  $xsnap | Export-Csv "$ev\snapshots.csv" -NoTypeInformation -Encoding utf8
  $xnet | Export-Csv "$ev\netstats.csv" -NoTypeInformation -Encoding utf8
}
"end=$($t1.ToString('yyyy-MM-ddTHH:mm:ss')) windowSec=$([math]::Round($win,1)) logicalProcs=$lp" | Out-File "$ev\sampler-meta.txt" -Append -Encoding utf8
