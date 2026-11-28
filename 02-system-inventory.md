# 02 — System Inventory

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

Audit date: 2026-11-26 (local diagnostics run ~15:50–16:05). Read-only; non-elevated PowerShell session.
Labels: `[MEASURED]` `[SPEC]` `[DOC]` `[USER]` `[EST]` `[ASSUMED]` `[UNVERIFIED]` `[BENCH]`. Evidence details: [07-diagnostic-evidence.md](07-diagnostic-evidence.md).

> **UPDATE 2026-11-26 16:40 (pre-reboot) — see [08-pre-reboot-update.md](08-pre-reboot-update.md) and [09-omen-configuration-analysis.md](09-omen-configuration-analysis.md).** The tables below are the **original audit (≈15:50)** and are kept for history. Superseded items:
> - **Webcam:** "Logitech webcam NOT detected" → **superseded**: it was unplugged; now detected as **Logi C310 HD WebCam** (VID_046D&PID_081B), Logitech drivers 2.3.7.5 / 2.3.7.10; 720p/30 fps per Logitech.
> - **OBS Studio:** "not installed" → **superseded**: **OBS 33.0.3 64-bit** at `C:\Program Files\obs-studio`, never launched, no plugins.
> - **McAfee:** uninstall initiated; processes gone, uninstall entries gone, 161 McAfee file operations pending restart; Defender active.
> - **OMEN mode / graphics:** user-observed Performance, Thermal Auto, **Hybrid** with a selectable **Discrete** mode (MUX likely, unverified), SPG 45 W, MBD 10 %. NVIDIA enforced power limit now **140 W** (was 129.16 W).
> - **C: free:** 64.5 → **62.8 GB**; pagefile still 43.0 GB allocated (7.2 GB in use).
>
> **UPDATE 2026-11-26 18:44–18:53 (post-reboot, Phase 2 — see [13-post-reboot-baseline.md](13-post-reboot-baseline.md)).** Units here are 1024-based (GiB/MiB). Changes since the tables below:
> - **Pagefile:** system-managed, now **32,406 MiB allocated** (was 43,981), 275 MiB in use.
> - **Commit:** limit **63.29 GiB** (was 74.6 GiB, reported earlier as "80.1 GB" decimal).
> - **C: free:** **68.8 GiB**.
> - **hiberfil.sys:** 12.66 GiB (hibernation on, Fast Startup off).
> - **Wi-Fi:** associated on **6 GHz, channel 165**, 802.11ax, WPA3-Personal (H2E), RSSI −62 to −67 dBm, Rx 1,815 / Tx 576 Mbps (previously 5 GHz ch 44). Both Ethernet adapters disconnected.
> - **McAfee:** removed (only inert remnants remain).
> - **Unchanged:** displays (internal 1080p144 on Intel; 2× T24i-10 1080p60 on NVIDIA via dock), NVIDIA enforced limit 140 W, BIOS/driver versions, OBS 33.0.3 (never launched), C310 and Yeti present, Discord/Streamlabs/NVIDIA Broadcast not installed.
> - **CPU counters available non-elevated:** Actual Frequency, % Performance Limit (90 at idle), Performance Limit Flags (2 at idle; meaning [UNVERIFIED]).
> - **GPU topology:** WDDM exposes one VideoEncode engine on the RTX 4070 Laptop.
> - **Logitech G HUB:** not running (its startup entry is enabled).

## 1. Platform

| Item | Value | Source |
|---|---|---|
| Model | OMEN by HP Laptop 17-cm2xxx | [MEASURED] dxdiag, Win32_ComputerSystem |
| BIOS | AMI F.08 (UEFI), 2023-08-09 | [MEASURED] |
| OS | Windows 11 Home 64-bit, build 26300 | [MEASURED] |
| VBS / Memory Integrity (HVCI) | VBS running; HVCI running (SecurityServicesRunning = 2) | [MEASURED] |
| Hypervisor present | Yes (WSL2 / VBS) | [MEASURED] |
| HAGS (HW-accelerated GPU scheduling) | NVIDIA: Enabled; Intel: not supported/off | [MEASURED] dxdiag |
| Game Mode registry value | Not set (Windows default = on) | [MEASURED] / default [ASSUMED] |
| Xbox Game Bar capture | AppCaptureEnabled=1; background recording (HistoricalCapture) off | [MEASURED] |

## 2. CPU

| Item | Value |
|---|---|
| Model | 13th Gen Intel Core i7-13700HX [MEASURED] |
| Cores / threads | 16 (8P + 8E) / 24 [MEASURED count; P/E split SPEC] |
| Cache | L2 14 MB, L3 30 MB [MEASURED] |
| Base clock (WMI MaxClockSpeed) | 2.1 GHz (WMI reports base, not boost) [MEASURED] |
| Observed frequency (idle, 120 s) | 1,657–1,900 MHz avg 1,796; % Processor Performance avg 118% (max 157%) [MEASURED] |
| "% Performance Limit" counter | 90% at idle (single reading) [MEASURED] — meaning under load not established |
| CPU package temperature | **UNVERIFIED — not accessible** (no sensor exposed without third-party tool/admin) |
| CPU package power / PL1 / PL2 | **UNVERIFIED — not accessible** |
| ACPI thermal zone \_TZ.TZ01 | 333 K ≈ 59.9 °C, passive limit 100%, throttle reasons 0 [MEASURED] — **this is an ACPI zone, not the CPU package temperature** |

## 3. Memory

| Item | Value |
|---|---|
| Installed | 32 GB = 2 × 16 GB SK Hynix HMCG78AEBSA095N DDR5-4800 SODIMM, both slots used ("Bottom - Slot 1/2") [MEASURED] |
| Visible to OS | 31.65 GiB [MEASURED] |
| SMBIOS max capacity | 32 GB, 2 slots [MEASURED] — conflicts with third-party listing "up to 64 GB" for the OMEN 17 family [DOC third-party]; **64 GB support UNVERIFIED** |
| Pagefile | System-managed, C:\pagefile.sys allocated **43.0 GB**, current use 8.8 GB, peak 9.5 GB [MEASURED] |
| Commit limit | 80.1 GB [MEASURED] |
| Committed (120 s avg) | **76.5 GB = 95.5 % of limit** [MEASURED] |
| Available (120 s avg / min) | 5,436 / 5,301 MB (mostly standby cache) [MEASURED] |
| Memory compression | ~0.8 GB private working set [MEASURED] |

Full analysis: [03-background-process-analysis.md](03-background-process-analysis.md).

## 4. GPUs

### NVIDIA GeForce RTX 4070 Laptop GPU
| Item | Value |
|---|---|
| Architecture | Ada Lovelace [MEASURED nvidia-smi "Product Architecture"] |
| VRAM | 8,188 MiB (240 MiB reserved); **2.1 GB in use at desktop** (3 displays, dwm, Chrome) [MEASURED] |
| Driver | 610.91 (Windows 32.0.16.1091, 2026-07-28); CUDA UMD 13.3 [MEASURED] |
| VBIOS | 95.06.15.40.14 [MEASURED] |
| Power limit | **Default 115 W; current enforced 129.16 W; max 140 W; min 5 W** [MEASURED] → base TGP 115 W plus up to ~25 W Dynamic Boost [EST interpretation; HP's advertised figure not retrieved] |
| Temperature target | 87 °C; current 46–47 °C idle [MEASURED] |
| Idle state | P8, 210 MHz graphics, 5.2–5.9 W [MEASURED] |
| PCIe | Gen 4 ×8 max (host max Gen 5); Gen 1 at idle (power saving) [MEASURED] |
| Throttle-reason counters since boot | SW power cap 0.93 s, SW thermal 0.93 s, HW slowdown 0 [MEASURED] — negligible; under-load behavior [BENCH] |
| Driver model | WDDM (per-process GPU memory not reported by nvidia-smi) [MEASURED] |
| Desktop RTX 4070 parity | **Not equivalent** — laptop part (AD106, 8 GB) differs from desktop RTX 4070 (AD104, 12 GB) [SPEC/ASSUMED from public specs] |

### Intel UHD Graphics (iGPU)
Driver 31.0.101.5445 (2024-04-19); 128 MB dedicated + 16.2 GB shared; feature level 12_1; HAGS off [MEASURED]. Drives the internal panel (see §5).

## 5. Displays and dock (reconciled)

| Windows device | Panel | Physical | Connection reported | Driven by | Current mode | Max mode in EDID / driver list | Primary |
|---|---|---|---|---|---|---|---|
| DISPLAY1 | Internal laptop panel, EDID CMN1774 (2020), 38×21 cm (~17.3") | Laptop | Internal | **Intel UHD** | 1920×1080 @ 144 Hz | 1920×1080 @ 144 Hz | No |
| DISPLAY5 | Lenovo **ThinkVision T24i-10** (LEN61CE, 2020), 53×30 cm (~23.8") | External via dock | DisplayPort external (VOT=10) | **NVIDIA** | 1920×1080 @ 59.93 Hz | **1920×1080 @ 60 Hz** | **Yes** |
| DISPLAY6 | Lenovo ThinkVision T24i-10 (second unit) | External via dock | DisplayPort external (VOT=10) | **NVIDIA** | 1920×1080 @ 59.93 Hz | 1920×1080 @ 60 Hz | No |

Findings [MEASURED unless noted]:
- **Three active displays** (resolves the earlier 2-display picture; dxdiag listed only one mode per adapter).
- **The 60 Hz limit is the monitors' own EDID maximum**, not a dock limitation. Both T24i-10 units advertise no mode above 60 Hz at 1080p.
- Both external monitors report **DisplayPort** to Windows even though the user connects one by HDMI to the dock — consistent with the dock converting a DP Alt-Mode/MST stream to HDMI internally [EST]. Which physical monitor is on HDMI cannot be told apart (identical model).
- **Dock:** ThinkPad USB-C Dock Gen 2 (USB audio VID_17EF&PID_A396, hubs PID_A391/A392/A395, Billboard PID_A38F, **Lenovo USB Ethernet PID_A387** present but disconnected). **No DisplayLink** driver/service → display transport is USB-C **DisplayPort Alt Mode** [MEASURED absence of DisplayLink; Alt Mode EST]. Lenovo PSREF bandwidth spec not retrieved [UNVERIFIED]; two 1080p60 streams are well within DP Alt Mode capacity [EST].
- **The dock's USB-C port is wired to the NVIDIA GPU** (external outputs enumerate under the NVIDIA adapter). Games on external monitors are rendered and scanned out by the same GPU (no cross-GPU copy).
- **Internal panel is on the Intel iGPU → the laptop is currently in hybrid/Optimus mode.** A game on the internal panel is rendered by NVIDIA and copied to the iGPU for scan-out [MEASURED routing; copy overhead EST].
- **MUX switch / Advanced Optimus / discrete-only mode: UNVERIFIED.** HP BIOS WMI (HP_BIOSEnumeration) returned *Access denied* without admin. A third-party review lists a MUX on the closely related 17-ck2000 [DOC third-party]. OMEN Gaming Hub (OMENCommandCenter app 1101.2611.2.0) is installed and may expose a graphics-mode switch [UNVERIFIED].
- **HDR:** no Advanced Color support flags recorded for any connected monitor [MEASURED]; T24i-10 is not an HDR monitor [ASSUMED from EDID/spec class].
- **VRR / G-SYNC / Adaptive-Sync:** not determinable read-only for the internal panel; T24i-10 VRR support not found in docs [UNVERIFIED].
- A previously connected panel (LGD…) and a NOEDID entry exist in Windows' monitor history only (not active).

## 6. Power and cooling

| Item | Value |
|---|---|
| AC | **Online**, battery 100 %, not charging/discharging [MEASURED] |
| Windows power plan | Balanced (only plan); no power-mode overlay set (= "Balanced" power mode) [MEASURED] |
| Processor min/max state (AC) | 5 % / 100 % [MEASURED] |
| OMEN Gaming Hub performance mode | **UNVERIFIED** — not exposed via accessible WMI/registry; HP BIOS WMI requires admin |
| Cooling | Built-in only [USER] |
| Fan speed / noise | **UNVERIFIED — not accessible** |

## 7. Hardware encoders (registration verified; capacity not tested)

| Encoder | Evidence | Status |
|---|---|---|
| NVIDIA NVENC H.264 | "NVIDIA H.264 Encoder MFT" registered; nvEncodeAPI64.dll 32.0.16.1091 present | [MEASURED registration] |
| NVIDIA NVENC HEVC | "NVIDIA HEVC Encoder MFT" registered | [MEASURED registration] |
| NVIDIA NVENC AV1 | "NVIDIA AV1 Encoder MFT" registered | [MEASURED registration] |
| NVENC generation / engines | Ada = 8th-gen NVENC [SPEC]; engine count for AD106 laptop **not confirmed from NVIDIA's matrix** (widely reported as 1) [UNVERIFIED] |
| Session limit | 12 concurrent sessions per system for non-qualified GPUs per NVENC Application Note (SDK 13.1); earlier 8 [DOC] — driver-dependent |
| Intel Quick Sync H.264 | "Intel Quick Sync Video H.264 Encoder MFT" + mfx_mft_h264ve_64.dll 24.03.14 | [MEASURED registration] |
| Intel Quick Sync HEVC | "Intel Hardware H265 Encoder MFT" | [MEASURED registration] |
| Intel Quick Sync AV1 | "Intel Hardware Accelerated AV1 Encoder MFT" **registered**, but Intel's oneVPL table lists AV1 encode only for Arc; Raptor Lake iGPU AV1 **encode is doubtful** | **[UNVERIFIED — conflicting]**; treat as unavailable until OBS lists it |
| x264 (CPU) | Available in OBS by design [DOC/ASSUMED] | Not tested |

OBS's own encoder list (the definitive check) requires OBS, which is not installed.

## 8. Storage

| Item | Value |
|---|---|
| Physical disk | KIOXIA KXG80ZNV1T02 NVMe, 954 GB, Healthy, firmware HP01AP40 [MEASURED] |
| C: | 952.5 GB NTFS, **64.5 GB free (6.8 %)** [MEASURED] |
| G: | Google Drive virtual drive (cloud-backed; **not** a physical SSD) [MEASURED earlier] |
| Pagefile on C: | 43.0 GB allocated [MEASURED] |
| Temp folder | 6.8 GB [MEASURED size only] |
| User Videos folder | 99.7 GB [MEASURED size only; contents not inspected] |
| Fortnite install | ~77 GB (base 64.5 + STW 4.3 + LEGO 8.4) [MEASURED Epic manifests] |
| SSD wear/temperature | **UNVERIFIED** — StorageReliabilityCounter requires admin |
| Second M.2 slot | Third-party family spec lists 2 × M.2 [DOC third-party]; only one disk present → a free slot is likely but **UNVERIFIED** |

## 9. Networking

| Item | Value |
|---|---|
| Active connection | Wi-Fi, Intel Wi-Fi 6E AX211 160 MHz, driver 23.40.0.4 (2024-03-10) [MEASURED] |
| Band / channel / standard | **5 GHz, channel 44, 802.11ax**, WPA3-Personal, CCMP [MEASURED] |
| Signal | 85 %, RSSI −56 dBm [MEASURED] |
| PHY rates | Rx 1,134 Mbps / Tx 721 Mbps (Get-NetAdapter link 721–865 Mbps at different times) [MEASURED] |
| Errors/discards since boot | 0 received errors, 0 discards, 0 outbound errors [MEASURED] |
| Environment | 55 BSSIDs visible; 2.4 GHz heavily used (ch 1 ×10, ch 6 ×7); ch 44 has 4 BSSIDs at 40–85 % (likely includes the user's own router SSIDs [ASSUMED]); several 6 GHz BSSIDs visible [MEASURED] |
| Adapter settings | Transmit power Highest; Roaming Medium; Preferred band No preference; 6 GHz enabled; Throughput Booster off; MIMO power save Auto [MEASURED] |
| Ethernet | Laptop Realtek Gaming GbE (driver 2022) **disconnected**; dock Lenovo USB Ethernet **disconnected** [MEASURED] — two wired options exist |
| VPN | VPN client service running, **TUN adapter disconnected**, default route via Wi-Fi → **VPN not active** [MEASURED] |
| Internet throughput | 40.72 Mbps up / 475 Mbps down (user's two tests, light household load) [USER] |

## 10. Peripherals

| Device | Finding |
|---|---|
| Microphone | **Yeti Classic**, USB VID_B58E&PID_9E84 (Blue Microphones vendor ID), endpoints "Microphone (Yeti Classic)" and "Speakers (Yeti Classic)" (headphone jack), status OK [MEASURED]. Logitech **Blue VO!CE 2.0** audio-processing object installed (G HUB) [MEASURED]. Pickup pattern and gain knob are physical controls — **UNVERIFIED** |
| Webcam | **The user's Logitech 720p webcam was NOT detected.** Only the internal "HP Wide Vision HD Camera" (VID_0408&PID_5477) is present. The only Logitech USB device is a LIGHTSPEED receiver (G915 keyboard, VID_046D&PID_C547) [MEASURED]. Camera not opened |
| Other audio | Realtek speakers, Intel SST digital mic array, NVIDIA HD Audio (monitor audio ×2), dock USB audio, NVIDIA Virtual Audio |

## 11. Installed software (relevant)

| Category | Found [MEASURED] | Not found [MEASURED] |
|---|---|---|
| Streaming | NVIDIA app 11.0.1.184 incl. **ShadowPlay 11.0.1** and **FrameView SDK**; Xbox Game Bar | **OBS Studio, Streamlabs, XSplit, NVIDIA Broadcast, Twitch Studio** |
| Monitoring | NVIDIA FrameView SDK (via NVIDIA app) | PresentMon, CapFrameX, HWiNFO, MSI Afterburner, RTSS |
| Communication | Slack, Amazon Chime, Teams, Zoom, WhatsApp | **Discord** (no install found) |
| Music | Spotify (Store) | **No DAW** (FL Studio, Ableton, REAPER, Audacity, Cubase, Studio One, Bitwig not found) |
| Video editing | Adobe Premiere Pro 2024 & 2025, Media Encoder 2024/2025, Photoshop 2025, Clipchamp | DaVinci Resolve |
| Games / launchers | Epic Games Launcher + Fortnite 43.11; Steam (Among Us); Riot Client + VALORANT + **Riot Vanguard** (boot-start kernel anti-cheat); Roblox; BlueStacks 5; Minecraft Launcher data (.minecraft) | **Minecraft Bedrock** (no package or options file found) |
| Development | VS Code 1.147, Visual Studio 2022 + Build Tools 2019, Git, GitHub Desktop, Node.js 22, Python 3.12/3.13, Anaconda/Miniconda, R 4.5.2, a local database server (with a spatial extension), Temurin JDK 21, WSL2 Ubuntu (stopped), NI LabVIEW 2025 suite | Docker, VirtualBox, VMware |
| AI tools | Claude Code CLI (running), Codex CLI process seen earlier | ChatGPT desktop app, Claude desktop app |
| Security | Microsoft Defender; **McAfee Total Protection 16.0 R48**, McAfee WebAdvisor | — |
| Other | A VPN client, Google Drive, OneDrive, Adobe Creative Cloud, Logitech G HUB, OMEN Command Center / Light Studio / Audio Control, HP support apps, a remote-access host | — |

Startup entries include Steam, Epic, Riot Client, Roblox, BlueStacks Services, Slack, Chime, Teams, OneDrive, Google Drive, G HUB, Edge auto-launch, NI Registration Wizard [MEASURED; user SIDs redacted].

## 12. Game configuration (read-only, relevant fields only)

### Fortnite (GameUserSettings.ini, last written 2026-11-23) [MEASURED]
- Renderer: **DirectX 12** (PreferredRHI=dx12, feature level SM6) — not Performance mode.
- Resolution 1920×1080, FullscreenMode=0 (exclusive fullscreen), VSync off, **FrameRateLimit=60**, ShowFPS on, motion blur off.
- Quality: View distance Epic (3), Anti-aliasing 3, Shadows High (2), **Global Illumination (Lumen) Off (0)**, **Reflections Off (0)**, Post-processing 2, Textures High (2), Effects 2, Foliage 3, Shading 2, Landscape 3, MeshQuality 0, ResolutionQuality 100.
- **Nanite on**; **hardware ray tracing off**; TemporalSuperResolutionQuality=Recommended; DLSSQuality=1 present (which upscaler is active is not determinable from these keys) [UNVERIFIED].
- HDR output off. NVIDIA Reflex setting key not identified in the file [UNVERIFIED].
- Interpretation: a "High, Lumen-off, Nanite-on, 60 FPS-capped" profile.

### Minecraft Java (.minecraft/options.txt, last written 2026-11-26) [MEASURED]
- Vanilla (no mods, shaderpacks, or resource packs folders; no Fabric/Forge/Quilt versions; versions present 1.20.1–1.21.4 + snapshots).
- **Render distance 29** (very high), simulation distance 12, graphics Fancy, smooth lighting on, biome blend 2, particles All, clouds on, **VSync on**, max FPS 260, fullscreen 1920×1080.
- Launcher profiles: no custom JVM arguments (default heap) [MEASURED]; default heap size is launcher-defined [ASSUMED ~2 GB].
- No alternative launchers (Prism, Modrinth, CurseForge, Lunar, Feather, ATLauncher) found.

### Minecraft Bedrock — not installed [MEASURED].

## 13. Unavailable / inaccessible measurements

| Metric | Reason | Path to obtain |
|---|---|---|
| CPU package temp, power, PL1/PL2, per-core clocks under load | No accessible sensor; MSAcpi_ThermalZoneTemperature access denied | HWiNFO64 portable (approval) |
| OMEN mode, MUX / graphics mode, BIOS thermal settings | HP_BIOSEnumeration access denied | Admin read of HP WMI (approval) or user checks OMEN Gaming Hub |
| Fan RPM / noise | Not exposed | HWiNFO (may or may not expose OMEN fans) + later audio test |
| SSD temperature / wear | StorageReliabilityCounter needs admin | Admin (approval) or HWiNFO |
| Webcam formats | Device not detected; enumeration would open device | Connect webcam; approval to enumerate |
| NVENC multi-session capacity | Requires active encode | OBS benchmark (approval) |
| Monitor VRR support | Not exposed read-only | Monitor OSD / spec sheet |
| Frame-time metrics | No game run | PresentMon/FrameView (approval) |
