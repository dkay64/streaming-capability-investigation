# Read-only configuration snapshot for the streaming audit (created 2026-11-26, Phase 2).
# Logs: uptime, AC/battery, Windows power plan, CPU counters, NVIDIA limits/state, displays,
# memory/commit/pagefile, storage, network adapters/connection type, capture-device PRESENCE
# (nothing is opened or activated), OBS install state (OBS is not launched; no config file
# contents are read), OMEN indicators, antivirus status.
# Changes nothing on the system. Output is sanitized: no serial numbers, MAC/IP addresses,
# SSIDs/BSSIDs, user names or host names.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File check-config.ps1 -Tag <evidence-subdir> -Label <name>
param([string]$Tag = '', [string]$Label = 'snapshot', [switch]$SkipFolderSizes)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$ev = if ($Tag) { Join-Path (Join-Path $root 'evidence') $Tag } else { Join-Path $root 'evidence' }
New-Item -ItemType Directory -Force $ev | Out-Null
$outFile = Join-Path $ev ("config-check-{0}.txt" -f $Label)
$lines = New-Object System.Collections.Generic.List[string]
function W([string]$s) { $lines.Add($s) }
function Sanitize([string]$s) {
  if (-not $s) { return $s }
  $s = $s -replace [regex]::Escape($env:USERPROFILE), '%USERPROFILE%'
  $s = $s -replace [regex]::Escape($env:COMPUTERNAME), '<host>'
  $s = $s -replace ('(?i)\b' + [regex]::Escape($env:USERNAME) + '\b'), '<user>'
  $s = $s -replace '\[[0-9A-Fa-f]{6}\]', '[redacted]'                       # printer MAC-derived suffix
  $s = $s -replace '\bHPI[0-9A-Fa-f]{6}\b', 'HPI<redacted>'
  $s = $s -replace '\b([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}\b', '<mac>'      # any MAC address
  $s
}
function FolderGB([string]$p) {
  if (-not (Test-Path -LiteralPath $p)) { return 'absent' }
  $sum = (Get-ChildItem -LiteralPath $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
  '{0:N2} GiB' -f ($sum / 1GB)
}

$now = Get-Date
$os = Get-CimInstance Win32_OperatingSystem
W ("=== Config check '{0}' at {1} ===" -f $Label, $now.ToString('yyyy-MM-dd HH:mm:ss'))
W ("Last boot: {0} | uptime {1:N1} min | {2} build {3}" -f $os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm:ss'), ($now - $os.LastBootUpTime).TotalMinutes, $os.Caption, $os.BuildNumber)

# ---------------- Power ----------------
W ''; W '=== Power ==='
Add-Type -AssemblyName System.Windows.Forms
$ps = [System.Windows.Forms.SystemInformation]::PowerStatus
W ("PowerLineStatus={0} | BatteryChargeStatus={1} | BatteryLifePercent={2:P0}" -f $ps.PowerLineStatus, $ps.BatteryChargeStatus, $ps.BatteryLifePercent)
try {
  $bs = Get-CimInstance -Namespace root\wmi -ClassName BatteryStatus -ErrorAction Stop | Select-Object -First 1
  W ("BatteryStatus: PowerOnline={0} Charging={1} Discharging={2} ChargeRate={3} mW DischargeRate={4} mW RemainingCapacity={5} mWh" -f $bs.PowerOnline, $bs.Charging, $bs.Discharging, $bs.ChargeRate, $bs.DischargeRate, $bs.RemainingCapacity)
} catch { W ("BatteryStatus: " + $_.Exception.Message) }
try { $fc = Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction Stop | Select-Object -First 1; W ("FullChargedCapacity={0} mWh" -f $fc.FullChargedCapacity) } catch { W ("FullChargedCapacity: " + $_.Exception.Message) }
try { $sd = Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction Stop | Select-Object -First 1; W ("DesignedCapacity={0} mWh" -f $sd.DesignedCapacity) } catch { W ("BatteryStaticData (design capacity): " + $_.Exception.Message) }
W ("Windows power plan: " + ((& powercfg /getactivescheme) -join ' ').Trim())
$pk = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' -ErrorAction SilentlyContinue
$ovMap = @{ 'ded574b5-45a0-4f42-8737-46345c09c238' = 'Best performance'; '961cc777-2547-4f9d-8174-7d86181b8a7a' = 'Best power efficiency'; '00000000-0000-0000-0000-000000000000' = 'Balanced' }
$ovAc = "$($pk.ActiveOverlayAcPowerScheme)"; $ovDc = "$($pk.ActiveOverlayDcPowerScheme)"
W ("Windows power-mode overlay: AC='{0}' ({1}) | DC='{2}' ({3}) [empty = Balanced]" -f $ovAc, $(if ($ovMap[$ovAc]) { $ovMap[$ovAc] } elseif (-not $ovAc) { 'Balanced' } else { 'other' }), $ovDc, $(if ($ovMap[$ovDc]) { $ovMap[$ovDc] } elseif (-not $ovDc) { 'Balanced' } else { 'other' }))
foreach ($q in @(@('SUB_VIDEO', 'VIDEOIDLE', 'Turn off display after'), @('SUB_SLEEP', 'STANDBYIDLE', 'Sleep after'))) {
  $o = & powercfg /q SCHEME_CURRENT $q[0] $q[1] 2>$null
  $ac = ($o | Where-Object { $_ -match 'Current AC Power Setting Index:\s*0x([0-9a-fA-F]+)' } | ForEach-Object { [Convert]::ToInt32($Matches[1], 16) }) | Select-Object -First 1
  $dc = ($o | Where-Object { $_ -match 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)' } | ForEach-Object { [Convert]::ToInt32($Matches[1], 16) }) | Select-Object -First 1
  W ("{0}: AC {1} s | DC {2} s (0 = never)" -f $q[2], $ac, $dc)
}

# ---------------- CPU ----------------
W ''; W '=== CPU ==='
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
W ("{0} | cores {1} | logical {2} | WMI MaxClockSpeed {3} MHz (base clock, not boost)" -f $cpu.Name.Trim(), $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors, $cpu.MaxClockSpeed)
$pc = (Get-Counter '\Processor Information(_Total)\% Processor Time', '\Processor Information(_Total)\% Processor Utility', '\Processor Information(_Total)\% Processor Performance', '\Processor Information(_Total)\Processor Frequency', '\Processor Information(_Total)\Actual Frequency', '\Processor Information(_Total)\% Performance Limit', '\Processor Information(_Total)\Performance Limit Flags', '\Thermal Zone Information(*)\Temperature', '\Thermal Zone Information(*)\% Passive Limit', '\Thermal Zone Information(*)\Throttle Reasons' -ErrorAction SilentlyContinue).CounterSamples
foreach ($s in $pc) {
  $n = $s.Path -replace '^\\\\[^\\]+\\', ''
  if ($n -like '*\temperature') { W ("{0,-62} {1} K = {2:N1} C (ACPI zone; NOT the CPU package sensor)" -f $n, $s.CookedValue, ($s.CookedValue - 273.15)) }
  else { W ("{0,-62} {1:N2}" -f $n, $s.CookedValue) }
}
W 'CPU package temperature / package power / PL1 / PL2 / voltage / fan RPM: not accessible non-elevated without extra tools [UNVERIFIED].'

# ---------------- NVIDIA ----------------
W ''; W '=== NVIDIA GPU (nvidia-smi) ==='
$f = 'name,driver_version,pstate,temperature.gpu,power.draw,enforced.power.limit,power.default_limit,power.min_limit,power.max_limit,clocks.gr,clocks.mem,clocks.max.gr,clocks.max.mem,memory.used,memory.total,utilization.gpu,utilization.encoder,utilization.decoder,encoder.stats.sessionCount,pcie.link.gen.current,pcie.link.width.current,clocks_event_reasons.active,display_active'
$hdr = $f -split ','
$val = ((& nvidia-smi --query-gpu=$f --format=csv,noheader 2>$null) -split ',\s*')
for ($i = 0; $i -lt $hdr.Count; $i++) { W ("{0,-28} {1}" -f $hdr[$i], $val[$i]) }
W 'Clock event-reason counters since boot:'
(& nvidia-smi -q -d PERFORMANCE 2>$null) | Where-Object { $_ -match ':\s*\d+\s*us\s*$' } | ForEach-Object { W ('  ' + $_.Trim()) }

# ---------------- GPU adapters (LUID map) ----------------
W ''; W '=== Graphics adapters (DirectX registry LUID map; GPU memory counters) ==='
$luidMap = @{}
Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\DirectX' -ErrorAction SilentlyContinue | ForEach-Object {
  $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
  if ($p.AdapterLuid -and $p.Description) { $l = [uint64]$p.AdapterLuid; $luidMap[('0x{0:x8}_0x{1:x8}' -f [uint32]($l -shr 32), [uint32]($l -band 0xFFFFFFFF))] = $p.Description }
}
$gm = (Get-Counter '\GPU Adapter Memory(*)\Dedicated Usage', '\GPU Adapter Memory(*)\Shared Usage' -ErrorAction SilentlyContinue).CounterSamples
foreach ($s in $gm) {
  if ($s.Path -match 'luid_(0x[0-9a-f]+_0x[0-9a-f]+)_phys_\d+\)\\(.+)$') { W ("{0,-40} {1,-16} {2:N0} MB" -f $luidMap[$Matches[1]], $Matches[2], ($s.CookedValue / 1MB)) }
}

# ---------------- Displays ----------------
W ''; W '=== Displays (active desktop outputs) ==='
$src = @"
using System; using System.Runtime.InteropServices;
public class AuditDisp {
 [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
 public class DISPLAY_DEVICE { public int cb = Marshal.SizeOf(typeof(DISPLAY_DEVICE));
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string DeviceName;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=128)] public string DeviceString;
  public int StateFlags;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=128)] public string DeviceID;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=128)] public string DeviceKey; }
 [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
 public struct DEVMODE {
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmDeviceName;
  public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra; public int dmFields;
  public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput;
  public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmFormName;
  public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight; public int dmDisplayFlags; public int dmDisplayFrequency;
  public int dmICMMethod; public int dmICMIntent; public int dmMediaType; public int dmDitherType; public int dmReserved1; public int dmReserved2; public int dmPanningWidth; public int dmPanningHeight; }
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern bool EnumDisplayDevices(string lpDevice, uint iDevNum, [In, Out] DISPLAY_DEVICE lpDisplayDevice, uint dwFlags);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern bool EnumDisplaySettings(string deviceName, int modeNum, ref DEVMODE devMode);
}
"@
if (-not ('AuditDisp' -as [type])) { Add-Type -TypeDefinition $src -ErrorAction SilentlyContinue }
$i = 0; $dd = New-Object 'AuditDisp+DISPLAY_DEVICE'
# [NullString]::Value is required: PowerShell would otherwise pass $null as "" and the API returns nothing.
while ([AuditDisp]::EnumDisplayDevices([NullString]::Value, [uint32]$i, $dd, 0)) {
  if ($dd.StateFlags -band 1) {
    $dm = New-Object 'AuditDisp+DEVMODE'; $dm.dmSize = [int16][Runtime.InteropServices.Marshal]::SizeOf([type]'AuditDisp+DEVMODE')
    [void][AuditDisp]::EnumDisplaySettings($dd.DeviceName, -1, [ref]$dm)
    $mon = New-Object 'AuditDisp+DISPLAY_DEVICE'
    [void][AuditDisp]::EnumDisplayDevices($dd.DeviceName, 0, $mon, 0)
    $code = if ($mon.DeviceID -match 'MONITOR\\([^\\]+)\\') { $Matches[1] } else { '?' }
    $max = 0; $j = 0; $m2 = New-Object 'AuditDisp+DEVMODE'; $m2.dmSize = $dm.dmSize
    while ([AuditDisp]::EnumDisplaySettings($dd.DeviceName, $j, [ref]$m2)) { if ($m2.dmPelsWidth -eq $dm.dmPelsWidth -and $m2.dmPelsHeight -eq $dm.dmPelsHeight -and $m2.dmDisplayFrequency -gt $max) { $max = $m2.dmDisplayFrequency }; $j++ }
    W ("{0} | adapter: {1} | monitor: {2} | primary={3} | {4}x{5} @ {6} Hz (highest at this resolution: {7} Hz) | position {8},{9}" -f $dd.DeviceName, $dd.DeviceString, $code, [bool]($dd.StateFlags -band 4), $dm.dmPelsWidth, $dm.dmPelsHeight, $dm.dmDisplayFrequency, $max, $dm.dmPositionX, $dm.dmPositionY)
  }
  $i++; $dd = New-Object 'AuditDisp+DISPLAY_DEVICE'
}
try {
  $votMap = @{ '0' = 'VGA'; '4' = 'DVI'; '5' = 'HDMI'; '10' = 'DisplayPort external'; '11' = 'DisplayPort embedded'; '-2147483648' = 'Internal'; '2147483648' = 'Internal' }
  $conn = Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorConnectionParams -ErrorAction Stop
  $ids = Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID -ErrorAction SilentlyContinue
  foreach ($c in $conn) {
    $code = ($c.InstanceName -split '\\')[1]
    $id = $ids | Where-Object { $_.InstanceName -eq $c.InstanceName }
    $fn = if ($id) { -join ($id.UserFriendlyName | Where-Object { $_ -ne 0 } | ForEach-Object { [char]$_ }) } else { '' }
    W ("Monitor {0} '{1}' | VideoOutputTechnology={2} ({3}) | Active={4}" -f $code, $fn, $c.VideoOutputTechnology, $votMap["$($c.VideoOutputTechnology)"], $c.Active)
  }
} catch { W ("WMI monitor params: " + $_.Exception.Message) }

# ---------------- Memory ----------------
W ''; W '=== Memory, commit and pagefile ==='
$inst = (Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum
$csys = Get-CimInstance Win32_ComputerSystem
W ("Installed (SMBIOS modules): {0:N1} GB | OS-visible: {1:N2} GB | AutomaticManagedPagefile={2}" -f ($inst / 1GB), ($os.TotalVisibleMemorySize * 1KB / 1GB), $csys.AutomaticManagedPagefile)
$mc = (Get-Counter '\Memory\Available MBytes', '\Memory\Committed Bytes', '\Memory\Commit Limit', '\Memory\% Committed Bytes In Use', '\Memory\Modified Page List Bytes', '\Memory\Standby Cache Normal Priority Bytes', '\Memory\Standby Cache Reserve Bytes', '\Memory\Standby Cache Core Bytes', '\Memory\Free & Zero Page List Bytes', '\Memory\Pool Paged Bytes', '\Memory\Pool Nonpaged Bytes', '\Paging File(_Total)\% Usage', '\Paging File(_Total)\% Usage Peak', '\Process(Memory Compression)\Working Set - Private' -ErrorAction SilentlyContinue).CounterSamples
W 'Units: GiB = 1024^3 bytes; MiB = 1024^2 bytes.'
foreach ($s in $mc) {
  $n = $s.Path -replace '^\\\\[^\\]+\\', ''
  if ($n -like '*available mbytes') { W ("{0,-56} {1:N0} MiB = {2:N2} GiB" -f $n, $s.CookedValue, ($s.CookedValue / 1024)) }
  elseif ($n -match '(bytes|commit limit|working set - private)$' -and $n -notmatch '%') { W ("{0,-56} {1:N2} GiB" -f $n, ($s.CookedValue / 1GB)) }
  else { W ("{0,-56} {1:N2} %" -f $n, $s.CookedValue) }
}
foreach ($pf in Get-CimInstance Win32_PageFileUsage) { W ("Pagefile {0}: allocated {1:N0} MiB | current use {2:N0} MiB | peak since boot {3:N0} MiB" -f $pf.Name, $pf.AllocatedBaseSize, $pf.CurrentUsage, $pf.PeakUsage) }
foreach ($pf in Get-CimInstance Win32_PageFileSetting -ErrorAction SilentlyContinue) { W ("PageFileSetting {0}: initial {1} MiB, maximum {2} MiB (0/0 = system managed)" -f $pf.Name, $pf.InitialSize, $pf.MaximumSize) }

# ---------------- Storage ----------------
W ''; W '=== Storage ==='
Get-Volume | Where-Object DriveLetter | Sort-Object DriveLetter | ForEach-Object {
  $pct = if ($_.Size) { $_.SizeRemaining / $_.Size } else { 0 }
  W ("{0}: fs={1} label='{2}' | size {3:N1} GiB | free {4:N1} GiB ({5:P1}) | type {6}" -f $_.DriveLetter, $_.FileSystem, $_.FileSystemLabel, ($_.Size / 1GB), ($_.SizeRemaining / 1GB), $pct, $_.DriveType)
}
Get-PhysicalDisk | ForEach-Object { W ("Physical disk: {0} | {1} | {2} | {3:N0} GiB | health {4} | operational {5}" -f $_.FriendlyName, $_.MediaType, $_.BusType, ($_.Size / 1GB), $_.HealthStatus, ($_.OperationalStatus -join ',')) }
if (-not $SkipFolderSizes) {
  W ("Folder size (size only, contents not inspected): %TEMP% {0} | Videos {1} | Google DriveFS cache {2}" -f (FolderGB $env:TEMP), (FolderGB ([Environment]::GetFolderPath('MyVideos'))), (FolderGB (Join-Path $env:LOCALAPPDATA 'Google\DriveFS')))
}

# ---------------- Network ----------------
W ''; W '=== Network ==='
Get-NetAdapter | Sort-Object Name | ForEach-Object { W ("Adapter '{0}' | {1} | {2} | link {3} | media {4}" -f $_.Name, $_.InterfaceDescription, $_.Status, $_.LinkSpeed, $_.MediaConnectionState) }
Get-NetRoute -DestinationPrefix '0.0.0.0/0', '::/0' -ErrorAction SilentlyContinue | Sort-Object { $_.RouteMetric + $_.InterfaceMetric } | ForEach-Object { W ("Default route {0} -> interface '{1}' (route metric {2} + interface metric {3})" -f $_.DestinationPrefix, $_.InterfaceAlias, $_.RouteMetric, $_.InterfaceMetric) }
$keep = '^\s*(Description|State|Radio type|Band|Channel|Receive rate \(Mbps\)|Transmit rate \(Mbps\)|Signal|Rssi|Authentication|Cipher)\s*:'
(& netsh wlan show interfaces) | Where-Object { $_ -match $keep } | ForEach-Object { W ('WLAN ' + ($_.Trim() -replace '\s{2,}', ' ')) }
Get-NetAdapterStatistics -ErrorAction SilentlyContinue | ForEach-Object { W ("Stats '{0}': rx {1:N1} MB, tx {2:N1} MB, rxErrors {3}, rxDiscards {4}, txErrors {5}, txDiscards {6} (cumulative since adapter start)" -f $_.Name, ($_.ReceivedBytes / 1MB), ($_.SentBytes / 1MB), $_.ReceivedPacketErrors, $_.ReceivedDiscardedPackets, $_.OutboundPacketErrors, $_.OutboundDiscardedPackets) }
W 'Physical Ethernet cable availability: not inferable from software (user check pending).'

# ---------------- Capture devices ----------------
W ''; W '=== Capture devices (PnP presence only; no device opened or activated) ==='
Get-PnpDevice -PresentOnly -Class Camera, Image -ErrorAction SilentlyContinue | ForEach-Object { $vp = if ($_.InstanceId -match '(VID_[0-9A-F]{4}&PID_[0-9A-F]{4})') { $Matches[1] } else { '' }; W ("Camera: {0} | status {1} | {2}" -f $_.FriendlyName, $_.Status, $vp) }
Get-PnpDevice -PresentOnly -Class AudioEndpoint -ErrorAction SilentlyContinue | Where-Object { $_.FriendlyName -match 'Microphone|Yeti|C310|Line In|Headset' } | Sort-Object FriendlyName | ForEach-Object { W ("Audio capture endpoint: {0} | status {1}" -f $_.FriendlyName, $_.Status) }
Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match '^USB\\VID_B58E&PID_9E84\\|^USB\\VID_046D&PID_081B\\' } | ForEach-Object { W ("USB device: {0} | class {1} | status {2} | {3}" -f $_.FriendlyName, $_.Class, $_.Status, ($_.InstanceId -replace '^(USB\\VID_[0-9A-F]{4}&PID_[0-9A-F]{4}).*$', '$1')) }

# ---------------- OBS ----------------
W ''; W '=== OBS Studio (not launched by this script) ==='
$obs = Join-Path $env:ProgramFiles 'obs-studio\bin\64bit\obs64.exe'
if (Test-Path -LiteralPath $obs) { $it = Get-Item -LiteralPath $obs; W ("obs64.exe present | product version {0} | file date {1}" -f $it.VersionInfo.ProductVersion, $it.LastWriteTime.ToString('yyyy-MM-dd')) } else { W 'obs64.exe not found' }
$ue = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match '^OBS Studio' }
foreach ($u in $ue) { W ("Uninstall entry: {0} | {1}" -f $u.DisplayName, $u.Publisher) }
$cfg = Join-Path $env:APPDATA 'obs-studio'
W ("User config folder %APPDATA%\obs-studio exists: {0} (absent = OBS never launched for this user)" -f (Test-Path -LiteralPath $cfg))
if (Test-Path -LiteralPath $cfg) { W ("  config folder last write: {0} (contents not read)" -f (Get-Item -LiteralPath $cfg).LastWriteTime.ToString('yyyy-MM-dd HH:mm')) }
W ("Third-party plugin folders: ProgramData={0} | user={1}" -f (Test-Path (Join-Path $env:ProgramData 'obs-studio\plugins')), (Test-Path (Join-Path $cfg 'plugins')))
W ("obs64 process running: {0}" -f [bool](Get-Process obs64 -ErrorAction SilentlyContinue))

# ---------------- OMEN indicators ----------------
W ''; W '=== OMEN indicators (Gaming Hub settings are not readable without admin) ==='
$pkg = Get-AppxPackage -Name '*OMENCommandCenter*' -ErrorAction SilentlyContinue | Select-Object -First 1
W ("OMEN Gaming Hub package version: {0}" -f $pkg.Version)
foreach ($s in 'HPOmenCap', 'XTU3SERVICE', 'HPNetworkCap', 'HPAppHelperCap', 'HPSysInfoCap') { $x = Get-Service $s -ErrorAction SilentlyContinue; if ($x) { W ("Service {0} ({1}): {2}, start {3}" -f $s, $x.DisplayName, $x.Status, $x.StartType) } }
W ('OMEN UI process (HP.Omen.OmenCommandCenter) running: {0}' -f [bool](Get-Process 'HP.Omen.OmenCommandCenter' -ErrorAction SilentlyContinue))
W 'Indirect indicators: NVIDIA enforced power limit (140 W was observed with Performance mode) and the adapter driving the internal panel (Intel = Hybrid).'

# ---------------- Antivirus ----------------
W ''; W '=== Antivirus ==='
try {
  $m = Get-MpComputerStatus -ErrorAction Stop
  W ("Defender: AMRunningMode={0} AMService={1} AV={2} RTP={3} OnAccess={4} BehaviorMonitor={5} IOAV={6} NIS={7} Tamper={8} SigAge={9} d SigOutOfDate={10} ComputerState={11}" -f $m.AMRunningMode, $m.AMServiceEnabled, $m.AntivirusEnabled, $m.RealTimeProtectionEnabled, $m.OnAccessProtectionEnabled, $m.BehaviorMonitorEnabled, $m.IoavProtectionEnabled, $m.NISEnabled, $m.IsTamperProtected, $m.AntivirusSignatureAge, $m.DefenderSignaturesOutOfDate, $m.ComputerState)
} catch { W ("Get-MpComputerStatus: " + $_.Exception.Message) }
Get-CimInstance -Namespace root\SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue | ForEach-Object { W ("Security Center AV: {0} | productState 0x{1:X6}" -f $_.displayName, $_.productState) }
W ("McAfee processes running: {0} | McAfee services registered: {1}" -f @(Get-Process | Where-Object { $_.Name -match '^(mcshield|MfeAVSvc|mfevtps|McCSPServiceHost|MMSSHOST|PEFService|McAPExe|ModuleCoreService)$' }).Count, @(Get-CimInstance Win32_Service | Where-Object { $_.DisplayName -like '*McAfee*' -or $_.Name -like 'mfe*' }).Count)

$lines | ForEach-Object { Sanitize $_ } | Out-File -FilePath $outFile -Encoding utf8
$lines | ForEach-Object { Sanitize $_ }
"(saved to evidence\$Tag\config-check-$Label.txt)"
