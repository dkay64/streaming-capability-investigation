# 07 — Diagnostic Evidence

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

All commands ran in Windows PowerShell 5.1, **non-elevated**, on 2026-11-26. No settings were changed. Redactions: user profile paths → `%USERPROFILE%`; Windows user SIDs, Wi-Fi SSIDs/BSSIDs, MAC addresses, IP addresses, monitor and disk serial numbers were filtered out at collection time or omitted here. Raw sampler data: `evidence/` (process names and numbers only). Baseline from the first session: [00-initial-diagnostics.txt](00-initial-diagnostics.txt) (unchanged).

## 1. Timeline

| Time (local) | Activity |
|---|---|
| 15:01:12 | Round-1 diagnostics (00-initial-diagnostics.txt; nvidia-smi timestamp) |
| ~15:2x | Round-2 diagnostics (dxdiag, storage, full process list) — exact time not recorded |
| 15:31–15:32 | User's Ookla and Cloudflare speed tests (user-reported) |
| 15:52:43–15:54:46 | **Synchronized 122.7 s sampler** (60 × 2 s) — `scripts/sample-resources.ps1` |
| ~15:52–15:54 | Display enumeration (EnumDisplayDevices/EDID), dock/peripheral PnP, power/thermal, NVIDIA power query (nvidia-smi log timestamp 15:53:47) — ran in parallel with the sampler (their cost is included in the sample) |
| ~15:55–16:05 | Network, security, memory/pagefile/storage, software inventory, game configs, per-process VRAM |
| ~16:05–16:20 | Official documentation research (web search; Twitch help pages not directly fetchable) |

## 2. Commands (abridged; full text in this session's history)

| Area | Commands |
|---|---|
| Sampling | `Get-Counter` (Processor Information, Memory, Paging File, PhysicalDisk, Network Interface) every 2 s; `nvidia-smi --query-gpu=utilization.gpu,utilization.memory,utilization.encoder,utilization.decoder,memory.used,temperature.gpu,power.draw,clocks.gr,clocks.mem,clocks.video,pstate,clocks_throttle_reasons.active`; `Get-Process` CPU-time deltas; `\Process(*)\Working Set - Private` |
| Displays | user32 `EnumDisplayDevices`/`EnumDisplaySettings` via Add-Type; `root\wmi` WmiMonitorID (serials excluded), WmiMonitorConnectionParams, WmiMonitorBasicDisplayParams, WmiMonitorListedSupportedSourceModes; `System.Windows.Forms.Screen`; MonitorDataStore registry (read) |
| Dock/peripherals | `Get-PnpDevice -PresentOnly` filtered (VID/PID only, instance serials stripped); `Get-Service` DisplayLink check |
| Power/thermal | `SystemInformation.PowerStatus`; Win32_Battery; root\wmi BatteryStatus; `powercfg /getactivescheme`, `/list`, `/query SCHEME_CURRENT SUB_PROCESSOR`; HP_BIOSEnumeration (denied); `\Thermal Zone Information(*)\*`; MSAcpi_ThermalZoneTemperature (denied) |
| GPU | `nvidia-smi -q -d POWER,CLOCK,PERFORMANCE,TEMPERATURE,MEMORY` (UUID/serial lines removed); `nvidia-smi --query-gpu=power.limit,enforced.power.limit,power.default_limit,power.min_limit,power.max_limit,...` |
| Encoders | Media Foundation transform registry names; nvEncodeAPI64.dll / nvcuvid.dll versions; Intel mfx DLL versions in DriverStore |
| Network | `netsh wlan show interfaces` (SSID/BSSID/MAC lines filtered), `netsh wlan show drivers`, `netsh wlan show networks mode=bssid` (channel/band/signal only), `Get-NetAdapter -IncludeHidden`, `Get-NetAdapterStatistics`, `Get-NetAdapterAdvancedProperty`, `Get-NetRoute` (addresses omitted), `Get-VpnConnection`, `netsh int tcp show global` |
| Security | `root\SecurityCenter2 AntiVirusProduct`; `Get-MpComputerStatus`; `Get-MpPreference` (scan fields); services; uninstall registry (McAfee) |
| Memory/storage | Win32_PhysicalMemoryArray, Win32_PhysicalMemory, Win32_PageFileUsage/Setting, Win32_OperatingSystem, `Get-Volume`, `Get-PhysicalDisk`, `Get-StorageReliabilityCounter` (denied), `Get-Partition`, folder size sums (no file names listed) |
| Software | Uninstall registry (HKLM/HKCU, filtered), `Get-AppxPackage` (filtered), path existence checks, `wsl -l -v`, Win32_StartupCommand (SIDs redacted here) |
| Games | Epic manifests (name, version, size, path); Fortnite `GameUserSettings.ini` (`Select-String` of graphics keys only); Minecraft `options.txt` (graphics keys only), `launcher_profiles.json` (version/javaArgs only), folder names (mods/shaderpacks/resourcepacks/versions); Bedrock package/options check; Steam appmanifest names/sizes |
| VRAM per process | `\GPU Process Memory(*)\Dedicated Usage`, `\GPU Engine(*)\Utilization Percentage` (single sample) |

## 3. Key sanitized outputs

### 3.1 Displays
```
\\.\DISPLAY1 | Intel(R) UHD Graphics | primary=False | 1920x1080@144Hz | monitor CMN1774 | highest 1920x1080@144
\\.\DISPLAY5 | NVIDIA GeForce RTX 4070 Laptop GPU | primary=True | 1920x1080@59Hz | monitor LEN61CE | highest 1920x1080@60
\\.\DISPLAY6 | NVIDIA GeForce RTX 4070 Laptop GPU | primary=False | 1920x1080@59Hz | monitor LEN61CE | highest 1920x1080@60
DISPLAY2-4 (Intel), DISPLAY7-8 (NVIDIA): inactive outputs
EDID: CMN1774 (2020, 38x21 cm, Internal) | LEN T24i-10 x2 (2020, 53x30 cm, VideoOutputTechnology=10)
EDID modes LEN61CE: max 1920x1080@60 (preferred 1920x1080@59.93); CMN1774: 1920x1080@144, @60
```
Note: VideoOutputTechnology 10 = D3DKMDT_VOT_DISPLAYPORT_EXTERNAL. (An on-screen label in the raw script output mislabeled code 10; the D3DKMDT enumeration value is authoritative.)

### 3.2 Dock / peripherals (VID/PID only)
```
ThinkPad USB-C Dock Gen2 USB Audio  VID_17EF&PID_A396
Lenovo USB Ethernet                 VID_17EF&PID_A387   (adapter "Ethernet 2": Disconnected)
Generic SuperSpeed/USB Hubs         VID_17EF&PID_A391/A392/A395, VID_2109&PID_2820
Billboard Device                    VID_17EF&PID_A38F
Thunderbolt(TM) Controller - 1134 present; no DisplayLink service/device
Camera: HP Wide Vision HD Camera    VID_0408&PID_5477   (no Logitech camera present)
Yeti Classic                        VID_B58E&PID_9E84   (Microphone + Speakers endpoints)
Logitech VID_046D devices: only PID_C547 (LIGHTSPEED receiver / G915)
```

### 3.3 Power / thermal
```
PowerLineStatus=Online  BatteryLifePercent=100  PowerOnline=True Charging=False
Active scheme: Balanced (381b4222-...) ; ActiveOverlayAcPowerScheme: (empty)
Processor min/max state AC: 5% / 100%
HP_BIOSEnumeration: Access denied
\_TZ.TZ01 temperature = 333 K (~59.9 C), passive limit 100, throttle reasons 0   [ACPI zone, not CPU package]
MSAcpi_ThermalZoneTemperature: Access denied
% Processor Performance 112.6, Processor Frequency 1873 MHz, % Performance Limit 90   (single reading)
```

### 3.4 NVIDIA
```
Performance State P8; Clocks Event Reasons: Idle Active; all slowdowns Not Active
Clocks Event Reasons Counters: SW Power Capping 929371 us; SW Thermal Slowdown 929371 us; HW Thermal 0; HW Power Braking 0
FB Memory: Total 8188 MiB, Reserved 240, Used 2112, Free 5837
GPU Current Temp 47 C; Target Temperature 87 C; T.Limit headroom 40 C
Power: Instantaneous 5.31 W; Current Power Limit 129.16 W; Default 115.00 W; Min 5.00 W; Max 140.00 W
VBIOS 95.06.15.40.14; PCIe Gen max 4 (host max 5), current 1; Link width 8x
query field "clocks.max.video" not valid on this driver (no impact)
```

### 3.5 Encoders
```
NVIDIA AV1 Encoder MFT | NVIDIA H.264 Encoder MFT | NVIDIA HEVC Encoder MFT
Intel(R) Hardware Accelerated AV1 Encoder MFT | Intel(R) Hardware H265 Encoder MFT | Intel(R) Quick Sync Video H.264 Encoder MFT | Intel(R) Hardware VP9 Encoder MFT
nvEncodeAPI64.dll 32.0.16.1091; nvcuvid.dll 7.17.16.1091
Intel: mfx_mft_h264ve_64 / h265ve_64 / av1hve_64 24.03.14; libmfxhw64 23.06.21
```

### 3.6 Network
```
Intel Wi-Fi 6E AX211 | connected | 5 GHz | channel 44 | 802.11ax | WPA3-Personal | CCMP
Receive 1134 Mbps | Transmit 721 Mbps | Signal 85% | RSSI -56
Driver 23.40.0.4 (2024-03-10), bands 2.4/5/6 GHz
Visible BSSIDs: 55 (2.4 GHz ch1 x10, ch6 x7; 5 GHz ch44 x4 at 40-85%; 6 GHz ch165 x3 at 50%)
Wi-Fi stats: ReceivedPacketErrors 0, ReceivedDiscarded 0, OutboundErrors 0, OutboundDiscarded 0
Adapters: Wi-Fi Up 721 Mbps; Ethernet 2 (Lenovo USB Ethernet) Disconnected; Ethernet 4 (Realtek Gaming GbE #2) Disconnected; VPN virtual adapter Disconnected
Default routes: Wi-Fi only (IPv4 and IPv6); VPN client service Running (tunnel down)
TCP autotuning normal; ECN disabled
```

### 3.7 Security
```
SecurityCenter2 AntiVirusProduct: Windows Defender, productState 0x061100 (only product listed)
Get-MpComputerStatus: AMRunningMode Normal; RealTimeProtectionEnabled True; OnAccess True; BehaviorMonitor True; IsTamperProtected True; QuickScanEndTime 2026-11-24 23:17; FullScanAge 4294967295 (never)
Get-MpPreference: ScanAvgCPULoadFactor 50; ScanOnlyIfIdleEnabled True; ScanScheduleDay 0; ScanScheduleTime 02:00
McAfee Total Protection 16.0 R48; services running: McAPExe, mccspsvc, PEFService, mfemms, mfevtp, WebAdvisor; ModuleCoreService Disabled/Stopped
Processes: MsMpEng 596 MB private bytes; MfeAVSvc 102; mcshield 35; McCSPServiceHost 9; mfevtps 7
```

### 3.8 Memory / storage
```
Memory array MaxCapacity 32 GB, 2 devices: Bottom-Slot 1 (left), Bottom-Slot 2 (right): SK Hynix HMCG78AEBSA095N 16 GB DDR5-4800 each
Pagefile: AutomaticManagedPagefile True; C:\pagefile.sys Allocated 43981 MB, Current 8772 MB, Peak 9517 MB
OS (KB): TotalVisible 33,184,532; Free 5,539,412; TotalVirtual 78,221,088; FreeVirtual 3,591,840
Sampler: Committed avg 76.5 GB; Commit Limit 80.1 GB; 95.52% in use
C: 952.5 GB, 64.5 GB free; KIOXIA KXG80ZNV1T02 NVMe Healthy, FW HP01AP40; StorageReliabilityCounter: access denied
Folder sizes: %USERPROFILE%\AppData\Local\Temp 6.8 GB; C:\Windows\SoftwareDistribution\Download 0.4 GB; %USERPROFILE%\Videos 99.7 GB
```

### 3.9 Game configuration (relevant keys only)
```
Fortnite 43.11 (C:\Program Files\Epic Games\Fortnite): 64.5 + 4.3 + 8.4 GB
PreferredRHI=dx12, PreferredFeatureLevel=sm6, 1920x1080, FullscreenMode=0, FrameRateLimit=60, bUseVSync=False,
bUseNanite=True, bRayTracing=False, sg.GlobalIlluminationQuality=0, sg.ReflectionQuality=0, sg.ShadowQuality=2,
sg.TextureQuality=2, sg.ViewDistanceQuality=3, sg.EffectsQuality=2, TemporalSuperResolutionQuality=Recommended, DLSSQuality=1, bUseHDRDisplayOutput=False
Minecraft Java: renderDistance 29, simulationDistance 12, graphicsMode 1, enableVsync true, maxFps 260, fullscreen 1920x1080;
mods/shaderpacks absent; resourcepacks empty; launcher javaArgs empty; Bedrock not installed
```

## 4. Inaccessible / failed diagnostics

| Item | Result | Impact |
|---|---|---|
| HP_BIOSEnumeration (OMEN/MUX/graphics mode) | Access denied (needs admin) | OMEN mode and MUX unverified |
| MSAcpi_ThermalZoneTemperature | Access denied | Only one ACPI zone via counters; CPU package temp unavailable |
| Get-StorageReliabilityCounter | Access denied | SSD temp/wear unknown |
| Protected processes CPU (MsMpEng, dwm, svchost ×89, Memory Compression) | CPU time not readable non-elevated | Per-process CPU incomplete for these |
| Twitch help/legal pages | JavaScript shells; no text | Policy verified from search excerpts only |
| NVIDIA encode/decode support matrix | Not retrieved | NVENC engine count unverified |
| HP official spec sheet / Lenovo PSREF (dock, T24i-10) | Not retrieved | TGP advertised value, max RAM, dock bandwidth, monitor VRR unverified |
| Two scripted commands | PowerShell parse errors (empty pipe element) — corrected and re-run | None |
| First EnumDisplayDevices attempt | Struct marshalling returned no rows — corrected (class-based struct) and re-run | None |
| nvidia-smi field `clocks.max.video` | Not valid on this driver | None |

## 5. Inconsistencies between sources

| Topic | Source A | Source B | Resolution |
|---|---|---|---|
| Refresh rate | Win32_VideoController: 59 Hz for both adapters | EnumDisplaySettings/dxdiag: internal 144 Hz, externals 59.93 Hz | WMI reports one mode per adapter; per-display enumeration is authoritative |
| VRAM | Win32_VideoController AdapterRAM 4 GB | nvidia-smi 8,188 MiB; dxdiag 7,948 MB dedicated | WMI field caps at 4 GB |
| Wi-Fi link speed | 865 Mbps (round 1), 1,033 Mbps (Win32), 721 Mbps (now) | netsh Rx 1,134 / Tx 721 | PHY rates vary moment-to-moment; Get-NetAdapter shows Tx rate |
| Number of displays | dxdiag: 2 modes | EnumDisplayDevices/EDID: 3 active | dxdiag lists one per adapter; 3 confirmed |
| HDMI vs DisplayPort | User: one monitor via HDMI to dock | Windows: both "DisplayPort external" | Dock presents DP to the PC; HDMI conversion inside dock [EST] |
| Max RAM | SMBIOS: 32 GB | Third-party family listing: up to 64 GB | Unresolved; HP spec sheet needed |
| QuickSync AV1 | AV1 encoder MFT registered | Intel oneVPL tables: AV1 encode only on Arc | Unresolved; treat as unavailable until OBS lists it |
| Chrome memory | Round 2: 18.7 GB (summed working set) | Sampler: 9.6 GB private WS / 43.1 GB private bytes | Different measures; private WS = physical recovery; private bytes = commit |
| Per-process VRAM counter | dwm 3.2 GB "dedicated" | nvidia-smi 2.1 GB total used on NVIDIA | Counter sums across both adapters (iGPU "dedicated" is shared memory) |
| CPU per process (Code) | Round 1: 2.1 % (2 s sample) | Sampler: 0.04 % (122 s average) | Short samples catch spikes; 122 s average is more representative |

## 5a. Pre-reboot update evidence (2026-11-26 16:39–16:45, non-elevated)

| Time | Check | Sanitized result |
|---|---|---|
| 16:39 | Workspace inventory | 9 reports + 4 evidence files + 1 script present; `00-initial-diagnostics.txt` hash prefix 2A40A3C6CB44CB80 (unchanged); last boot 2026-11-24 04:28 |
| 16:39 | Cameras (`Get-PnpDevice -Class Camera,Image`) | `Camera Logi C310 HD WebCam OK VID_046D&PID_081B`; `Camera HP Wide Vision HD Camera VID_0408&PID_5477`; Logitech MEDIA + "Microphone (Logi C310 HD WebCam)" endpoint |
| 16:39 | Signed drivers | Logi C310 CAMERA Logitech 2.3.7.5 (2022-12-19, oem123.inf); MEDIA Logitech 2.3.7.10 (2025-07-21, oem49.inf); USB Video Device Microsoft usbvideo.inf |
| 16:39 | OBS | obs64.exe 33.0.3, PE 0x8664; uninstall entry "OBS Studio 33.0.3 / OBS Project"; no third-party plugin folders; `%APPDATA%\obs-studio` absent |
| 16:39 | Security Center | Windows Defender only, 0x061100 |
| 16:39 | Get-MpComputerStatus | AMRunningMode Normal; RTP/OnAccess/BM/IOAV/NIS True; tamper True; signatures 2026-11-26 08:41 |
| 16:39 | McAfee | No processes; services Stopped: mfemms (Auto), mfevtp, mfefire, "McAfee Application Installer Cleanup" (Auto); no McAfee system drivers; no uninstall entries; 4 McAfee folders exist; PendingFileRenameOperations 378 (161 McAfee) |
| 16:40 | Power | AC Online, 100 %, not charging/discharging, rate 0; FullChargedCapacity 79,473 mWh; Windows plan Balanced |
| 16:40 | nvidia-smi | enforced.power.limit **140.00 W**, default 115, max 140; 5.36 W; 46 °C; P8; VRAM 2,483 MiB |
| 16:40 | Roblox | RobloxPlayerBeta running, Responding, **no main window**, 1,976.6 CPU-s cumulative |
| 16:40 | HP WMI (class enumeration only) | root\HP\InstrumentedBIOS classes listed (HP_BIOSNumericSensor, HP_BIOSEnumeration…); instance read of HP_BIOSNumericSensor: **Access denied** |
| 16:40–16:42 | Passive sample (60 × 2 s) | see [08 §7](08-pre-reboot-update.md); evidence `evidence/2026-11-26_pre-reboot/` |
| 16:43 | Memory spot check | commit 71.8/80.1 GB (89.7 %); available 5,181 MB; pagefile 43,981 MB allocated / 7,248 MB current / 9,517 peak |
| 16:43 | Volumes | C: 952.5 GB, 62.8 GB free; G: (Google Drive) 59.7 GB free (virtual, mirrors host volume); DriveFS cache 1.2 GB; Temp 7.4 GB; Videos 99.7 GB (size only) |
| 16:43 | Chrome by `--type` flag | renderer 132 / 32.3 GB private; gpu-process 8.25 GB; browser 2.87 GB; utility 0.26 GB; largest renderer 11,308 MB private / 1,124 MB WS |
| 16:43 | Network | Wi-Fi 5 GHz ch44, RSSI −55, Rx 1,201 / Tx 649 Mbps; Ethernet ×2 disconnected; VPN virtual adapter disconnected; no NetQosPolicy; HPNetworkCap running (NetworkCap ~7 MB, 0 CPU-s) |
| ~16:45 | Docs | Logitech C310 spec; HP Tech Takes (Hybrid/Discrete, networking); HP OMEN Gaming Hub support doc **timed out**; Twitch ToS **JS shell again** |

Method note: the sampler gained a `-Tag` parameter so new runs write to `evidence/<tag>/`; the original 15:52 files were not overwritten.

### Additional inconsistencies
| Topic | A | B | Resolution |
|---|---|---|---|
| Chrome RAM | OMEN Gaming Hub 3,359 MB [USER] | Measured: WS 21.4 GB, private WS 11.3 GB, private bytes 44.9 GB | OMEN metric undefined → unresolved; measured counters authoritative |
| GPU enforced power limit | 129.16 W (original) | 140.00 W (now) | Coincides with OMEN Performance selection; earlier mode unknown |
| C: free | 64.5 GB | 62.8 GB (OMEN 63.1 GB) | Normal activity (Temp +0.6 GB, OBS install); OMEN rounding/timing |

### Corrections / supersessions from Phase 0
| Earlier statement | Status |
|---|---|
| "Logitech webcam not detected" | **Superseded** (was unplugged; C310 detected) |
| "OBS not installed" | **Superseded** (33.0.3 installed) |
| McAfee installed/running | **Superseded** (uninstalled, restart pending) |
| "MUX unverified" | **Partially resolved**: Discrete mode exists [USER]; implementation (MUX) still unverified |
| "Commit 95.5 %" | **Historical**; now 90.0 %, with heavier paging activity |
| "YouTube 1440p with Twitch 1080p potentially inconsistent" | **Strengthened** to "likely non-compliant" by the official FAQ example |

## 5b. Phase 2 post-reboot evidence (2026-11-26 18:13–19:05, non-elevated; report: [13](13-post-reboot-baseline.md))

All read-only. Sanitization: host name, user name, printer MAC-derived suffix and any MAC/IP/SSID omitted. Units 1024-based.

| Time | Check | Sanitized result |
|---|---|---|
| 18:13 | Workspace / integrity | 14 top-level files (00–12 + streaming-report) + 8 evidence files in 2 sets + 1 script; `00-initial-diagnostics.txt` SHA-256 prefix 2A40A3C6CB44CB80 (unchanged; re-checked 19:11 together with all 8 historical evidence files — sizes and timestamps unchanged); memory directory empty |
| 18:13 | Boot events | 1074 restart via Start menu 18:01:33; Kernel-General 13 18:02:00, 12 18:02:20; LastBootUpTime 18:02:19; Winlogon 7001 18:02:50; last 6008 2026-11-01 |
| 18:16 | Process inventory | 376 processes; auto-start window 18:02:51–18:05:52; Chrome first 18:03:55; OMEN UI 18:06; Terminal/Claude 18:10; Snipping Tool, Settings 18:11; VS `BackgroundDownload` 18:13:36 (task result 0x0) |
| 18:16 | Defender | `Get-MpComputerStatus`: Normal; AV/AS/RTP/OnAccess/BM/IOAV/NIS True; tamper True; sig 1.463.486.0, age 0; ComputerState 0; platform 4.18.26100.4. SecurityCenter2: Windows Defender only (0x061100); no AntiSpyware/Firewall products. Firewall Domain/Private/Public enabled |
| 18:16 | McAfee | No processes/services/drivers (`Win32_SystemDriver`, `mfe*.sys`, 22 service keys)/uninstall entries/Appx/tasks/Run entries/WMI namespace; Program Files, x86 and Common Files McAfee folders absent; PFRO 8 entries, 0 McAfee; remnants: ProgramData\McAfee (8 files, 0.01 MiB), %APPDATA%\McAfee (215 files, 0.72 MiB, 2023), empty HKLM\SOFTWARE\McAfee keys, Chrome external-extension key for WebAdvisor (`update_url` = Chrome Web Store) |
| 18:18 | Event logs since boot | Defender: 1152 (client start), 5007 ×10 (startup state + config hash), 2000 ×2 (signatures 18:13:28); WU: KB2267602 installed 18:13:28; System errors: BitLocker 24641 ×3, Firewall 2042 ×2, TPM-WMI 1796, SCM 7009/7023/7031; App: MsiInstaller 11722 (Xbox Service), AppHelperCap crash (RtBWCtrl.dll). 30-day history: all recurring except the AppHelperCap crash |
| 18:20 | Settle check (23 s) | CPU 5.2–12.7 %; disk idle 98–99.4 %; page reads 0–2/s; top CPU Light Studio 2.25 %, System 1.51 %, Memory Compression 0.86 % |
| 18:22–18:37 | Counter / nvidia-smi capability tests | Processor Information has Actual Frequency, % Performance Limit, Performance Limit Flags; GPU Engine `Running Time` = 100 ns units (cross-checked against Utilization Percentage within 0.03 pts); DirectX registry LUID map: 0x16b14 NVIDIA, 0x164df Intel UHD, 0x16a91 Basic Render Driver; nvidia-smi supports encoder.stats.*, enforced.power.limit, display_active; NVIDIA exposes one VideoEncode engine |
| 18:49–18:50 | `check-config.ps1 -Label pre-B0` | see `evidence/2026-11-26_post-reboot-clean/config-check-pre-B0.txt` (power, GPU, displays, memory, storage, network, devices, OBS, OMEN indicators, AV) |
| 18:50:49–18:53:09 | **B0 sample** (`sample-resources.ps1 -Extended`, 60 × 2 s, window 121.8 s) | `evidence/2026-11-26_post-reboot-clean/` timeseries (110 columns), process-end/grouped, process-perf(-grouped), gpu-engine(-process), gpu-process-memory, snapshots, netstats, conditions (user input during run: yes) |
| 18:55–18:58 | Post-sample checks | Chrome by `--type`: renderer 15 / 2,368 MiB, GPU 360, browser 174, utility 5 / 113, crashpad 1; startup Run entries (names + StartupApproved); RestartApps not set; Game Bar AppCapture 1, HistoricalCapture 0; HwSchMode not set; Discord/Streamlabs/NVIDIA Broadcast absent; hiberfil.sys 12.66 GiB, pagefile.sys 31.65 GiB, swapfile 0.02 GiB |
| 19:00 | Historical comparison | `summarize-samples.ps1` over evidence/, 2026-11-26_pre-reboot/, 2026-11-26_post-reboot-clean/ → `historical-comparison.csv` |

**Script changes (Phase 2):**
- **`sample-resources.ps1` gained `-Extended`.** Extra columns and files only; the original 25 counters, nvidia-smi fields, timing window and outputs are unchanged when `-Extended` is omitted. It was tested in the scratchpad with 3 samples before use.
- **`check-config.ps1` and `summarize-samples.ps1` are new.**
- **Scripting issues found and fixed during development (none affected evidence):**
  - PowerShell passes `$null` to a .NET `string` parameter as "", so `EnumDisplayDevices` needs `[NullString]::Value`.
  - `CounterSample.InstanceName` drops the `#N` suffix, so per-process keys must come from the counter path.
  - `powershell -File` collapses array arguments, so the summarizer is invoked in-process.
  - In .NET regex replacements, `$_` means "entire input". One summarizer edit corrupted that derived script; it was rewritten.
  - Windows PowerShell 5.1 `Measure-Object` cannot sum scriptblock expressions.

**Inaccessible (unchanged):** CPU package temperature/power/PL1/PL2, HP BIOS WMI, fan RPM, SSD SMART, VSS/System Restore storage, `powercfg /requests` (all need admin or extra tools).

**Additional inconsistencies / corrections (Phase 2):**
| Topic | Earlier statement | Resolution |
|---|---|---|
| Units | "Commit 76.5/80.1 GB", "pagefile 43.0 GB", "Chrome 44.9 GB" | Mixed conventions (decimal GB / GiB / MiB ÷ 1000). Values re-expressed in GiB/MiB in 13; percentages unaffected |
| Chrome GPU process "8.25 GB" | Type from an unsaved 16:43 check | Sampler evidence: 2nd-largest Chrome process 8,452 MiB (= 8.25 GiB) at 16:42; type label not re-verifiable |
| Defender signature time | "08:41" (pre-reboot) | Cmdlet timestamp shows an 8-h display offset (10:13 vs event-log 18:13:28); age/out-of-date flags authoritative |
| NVIDIA throttle counters "since boot" | 07 §3.4 | Counters reset within a session (1.21 s at 18:22 → 0.06 s at 18:44): per-driver-session, not per-boot |
| Percentiles | e.g., A page-reads p95 206 | Nearest-rank method in 13 gives 140.5; averages/maxima identical |
| Private WS across states | Treated as physical recovery figure | Idle apps' private WS was trimmed under pressure in A/T; private bytes are the stable comparison metric |
| Wi-Fi band | 5 GHz ch 44 | Now 6 GHz ch 165 (post-reboot association) |

## 6. Phase 1 — Verification of previous conclusions

| # | Previous conclusion | Status | Evidence / limitation |
|---|---|---|---|
| 1 | "RAM is the tightest resource" (4.5 GB free of 31.6) | **Partially supported** | Physical available 5.4 GB (mostly standby); real pressure is **commit 95.5 %** + pagefile 43 GB; caused by workload, not capacity |
| 2 | "Closing apps frees ~25 GB" | **Incorrect (overstated)** | Realistic physical recovery ~8–9 GB (State B) / ~10–11 GB (State C); commit recovery ~45 GB |
| 3 | "Chrome ~18.7 GB" | **Incorrect as a footprint** | 9.6 GB private WS; 43.1 GB commit |
| 4 | "Network is the main risk" | **Partially supported / reframed** | 40.7 Mbps up is adequate for 1–3 streams; stability under household load unproven |
| 5 | "Need ≥25 Mbps for dual stream" | **Confirmed as reasonable** | Dual 1080p60 ≈ 13–17 Mbps; tiers in 05 |
| 6 | "Use Ethernet" | **Supported (stability), not throughput** | Two Ethernet ports exist; Wi-Fi signal good, 0 errors |
| 7 | "NVENC supports AV1/HEVC/H.264" | **Confirmed (driver registration)**; capacity **requires benchmarks** | MFTs registered; Ada spec |
| 8 | "One NVENC engine" | **Unverified** | NVIDIA matrix not retrieved |
| 9 | "QuickSync H.264/HEVC, not AV1" | **Partially supported / ambiguous** | AV1 MFT registered vs Intel docs |
| 10 | "Session limit 8" | **Outdated** | NVIDIA SDK 13.1 note: 12 per system |
| 11 | "Display 59 Hz / internal 144 Hz on iGPU" | **Corrected & completed** | 3 displays; externals are T24i-10 1080p60 by EDID; dock not limiting |
| 12 | "McAfee and Defender both real-time scanning" | **Incorrect as stated** | Only Defender registered and active; McAfee scanning unverified, overhead small |
| 13 | "Storage: ~3 h at 40 Mbps with 65 GB" | **Corrected** | Needs ~30 GB reserve → ~1.9 h at 40 Mbps now |
| 14 | "Twitch 6,000 kbps 1080p60" | **Partially supported** | Matches Twitch guidance, but non-Affiliate transcodes not guaranteed → EB or lower bitrate considered |
| 15 | "YouTube 1440p AV1 while Twitch 1080p" | **Potentially non-compliant** | Simulcast quality-parity wording; avoid while simulcasting |
| 16 | "Enhanced Broadcasting is an optional extra" | **Corrected** | For non-Affiliates it is the main route to quality options; extra encodes and ~9–12 Mbps |
| 17 | "Twitch 2K via EB" (implied) | **Not available** to this account | Partners/Affiliates only |
| 18 | GPU / CPU bottleneck statements | **Require benchmarks** | Idle data only; GPU limits 115–140 W measured |
| 19 | Laptop power limits / thermals | **Partially measured** (GPU limits) / **requires benchmarks** | CPU limits inaccessible |
| 20 | Fan noise / audio trade-offs | **Requires benchmarks** | Mic not activated |
| 21 | "Set OBS to NVIDIA; Game Capture" | **Supported** | Internal panel on iGPU confirmed |
| 22 | "Two antivirus = wasted resources" | **Not demonstrated** | McAfee ~0.1–0.15 GB, ~0 % CPU |
