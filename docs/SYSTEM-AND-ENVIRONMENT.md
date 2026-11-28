# System and Environment

A summary of the hardware, software and physical setup, with evidence labels and observation times.

**Canonical detail:**
- `02-system-inventory.md` (original audit, ~15:50);
- `09-omen-configuration-analysis.md` (OMEN);
- `13-post-reboot-baseline.md` §5 (post-reboot re-verification, 18:13–18:53).

**All values are historical** as of 2026-11-26. Re-verify time-sensitive items (drivers, free space, network, OMEN mode, running apps) before relying on them, for example with `scripts/check-config.ps1` once authorized.

## 1. Platform

| Item | Value | Label / when |
|---|---|---|
| Model | HP OMEN 17 ("OMEN by HP Laptop 17-cm2xxx") | [MEASURED] 15:01 |
| OS | Windows 11 Home 64-bit, build 26300 | [MEASURED] |
| BIOS | AMI F.08 (UEFI), dated 2023-08-09 | [MEASURED] |
| Security features | VBS and HVCI running; hypervisor present (WSL2/VBS) | [MEASURED] `02` §1 |
| HAGS | dxdiag reported it enabled on NVIDIA (15:01). Post-reboot, `HwSchMode` is not explicitly set (OS default) | [MEASURED] `02` §1, `13` §5.1 |
| Xbox Game Bar | Capture enabled; background recording off; Game Mode at default | [MEASURED] |

## 2. CPU

- **Processor:** Intel Core i7-13700HX, 16 cores (8P + 8E) / 24 threads [MEASURED count; P/E split SPEC].
- **Clocks:** WMI reports **2.1 GHz, which is the base clock, not a measured boost clock**. B0 showed an Actual Frequency average of 2,663 MHz at the desktop (`13` §6.3).
- **Not accessible:** CPU package temperature, package power, PL1/PL2 and fan RPM cannot be read without admin rights or third-party tools [UNVERIFIED]. ACPI zone `\_TZ.TZ01` is **not** the CPU package sensor.
- **Limit counters:** "% Performance Limit" stayed constant at 90 and "Performance Limit Flags" at 2 while idle; their meaning is undocumented [UNVERIFIED].

## 3. Memory

- **Installed:** 32 GB as 2 × 16 GB SK Hynix DDR5-4800 SODIMMs; both slots used; 31.65 GiB visible to the OS [MEASURED].
- **Maximum capacity:** SMBIOS reports 32 GB, while third-party listings say "up to 64 GB". **64 GB support is unverified.**
- **Pagefile:** system-managed. 43,981 MiB allocated before the reboot; **32,406 MiB** after it (resized at boot). Use at B0 was 275 MiB [MEASURED].
- **Commit limit:** 74.6 GiB before the reboot, **63.29 GiB** after.
- Memory history and unit reconciliation: `docs/FINDINGS-AND-LIMITATIONS.md` §2.

## 4. Graphics

| Item | NVIDIA GeForce RTX 4070 Laptop GPU | Intel UHD Graphics |
|---|---|---|
| Architecture / memory | Ada Lovelace (AD106), 8,188 MiB VRAM [MEASURED] | 128 MB dedicated + shared |
| Driver (original audit) | 610.91 (Windows 32.0.16.1091), CUDA UMD 13.3 | 31.0.101.5445 |
| Power limits | Default 115 W, minimum 5 W, maximum 140 W. **Enforced** limit: 129.16 W at 15:53 (mode unknown), then **140.00 W** at 16:40 and throughout B0 (Performance mode) [MEASURED] | — |
| Idle state | P8, ~5 W; PCIe Gen1 ×8 at idle (Gen4 ×8 maximum). Idle link speed says nothing about link speed under load | — |
| Role in Hybrid mode | Renders games; drives both external monitors through the dock | Drives the internal panel |

- An enforced power limit is a ceiling, **not** a measured sustained power draw.
- The laptop RTX 4070 is **not** equivalent to the desktop RTX 4070 (different die; 8 GB vs 12 GB).
- **Hardware encoders** (`02` §7): NVENC H.264, HEVC and AV1 MFTs are registered [MEASURED registration].
  - The number of NVENC engines is unconfirmed (widely reported as 1) [UNVERIFIED]. A WDDM "VideoEncode" engine entry does not establish the physical engine count.
  - Quick Sync H.264 and HEVC are registered. Quick Sync AV1 *encode* is doubtful on this iGPU [UNVERIFIED, conflicting].
  - OBS's own encoder list is the definitive check and has not yet been recorded formally.
- Distinguish physical encoder hardware, driver-reported engines, active sessions, encoder utilization and codec capability (`docs/ENGINEERING-PRACTICES.md` §3).

## 5. Displays and dock

| Display | Mode | Driven by | Label |
|---|---|---|---|
| Internal panel (17.3", EDID CMN1774) | 1920×1080 @ 144 Hz | Intel UHD (Hybrid mode) | [MEASURED] |
| Lenovo ThinkVision T24i-10 #1 (Windows primary) | 1920×1080 @ 59.93 Hz (EDID max 60 Hz) | NVIDIA via the dock | [MEASURED] |
| Lenovo ThinkVision T24i-10 #2 | 1920×1080 @ 59.93 Hz | NVIDIA via the dock | [MEASURED] |

- **Dock:** ThinkPad USB-C Dock Gen 2, using DisplayPort Alt Mode (no DisplayLink found). The dock's USB-C port is wired to the NVIDIA GPU (`02` §5).
- **The 60 Hz limit is the monitors' own maximum**, not a dock limitation.
- **Connection type:** Windows reports *DisplayPort* for both external monitors. The user describes one connected by HDMI and one by DisplayPort [USER]. The dock may convert internally [EST]; the exact physical path remains a recorded distinction, not a resolved fact.
- **Game display:** a game on an external monitor is rendered and scanned out by the NVIDIA GPU. A game on the internal panel is rendered by NVIDIA and copied to the iGPU [EST copy overhead].
- **Display choice is undecided.** The `11` §5 Phase 4 plan used the internal 144 Hz panel. Both informal Fortnite tests ran on an external T24i-10 [USER].
- MUX / Advanced Optimus details are unverified. OMEN offers Hybrid and Discrete modes, and switching requires a restart (`09` §6).

## 6. Storage

- **Drive:** KIOXIA KXG80ZNV1T02 NVMe (sold as 1 TB; about 954 GB as reported). C: is 952.5 GiB NTFS. Health was OK; wear and temperature need admin [UNVERIFIED].
- **G: is a Google Drive virtual drive** (cloud-backed). It is **not** an independent local recording drive and must never be used as a recording target.
- **Second M.2 slot:** likely, per third-party family specs [UNVERIFIED].
- **Free space on C:**

| When | Value | Source |
|---|---|---|
| 15:52 | 64.5 GiB | [MEASURED] `02` §8 |
| 16:40 | 62.8 GiB | [MEASURED] `08` |
| 18:44 | 68.8 GiB | [MEASURED] `13` §9 |
| Before the informal recording | 66.6 "GB" as displayed by OBS | [SCREENSHOT] |
| After the recording | 61.8 "GB" as displayed by OBS | [SCREENSHOT] |
| After the stream | 60.3 "GB" as displayed by OBS | [SCREENSHOT] |

  It is unverified whether OBS's "GB" is 1000- or 1024-based. Analysis: `docs/FINDINGS-AND-LIMITATIONS.md` §4.
- **Large items** (`13` §9): hiberfil.sys 12.66 GiB (hibernation enabled, Fast Startup off); `%TEMP%` 7.52 GiB; Videos folder 99.69 GiB (size only; contents not inspected); Fortnite install about 77 GB.

## 7. Network

- **Active connection:** Wi-Fi on an Intel Wi-Fi 6E AX211 [MEASURED].
  - Original audit: 5 GHz ch 44, RSSI −56 dBm, PHY Rx 1,134 / Tx 721 Mbps (link reported 721–865 Mbps at different times).
  - After the reboot: **6 GHz ch 165**, RSSI −62 to −67 dBm, Rx 1,815 / Tx 576 Mbps, 0 errors (`13` §5.1).
  - PHY or link rates are **not** internet throughput.
  - The interface used during the informal stream was not re-verified.
- **Wired adapters:** the laptop's Realtek GbE and the dock's Lenovo USB Ethernet are both present but **disconnected**. Whether a cable can physically reach either is a deferred user check; never infer it from the adapters being present.
- **VPN:** a VPN client's service and driver are present but the tunnel is down. Driver presence does not mean the VPN is in use.
- **ISP:** a home cable ISP (name withheld for publication), advertised ~1,000 Mbps download; advertised upload not established [USER].
- **Speed tests:** two short tests by the user (`01` §4). Summary: `docs/FINDINGS-AND-LIMITATIONS.md` §3.
- **Household:** the internet connection is shared with other household devices [USER] (device counts withheld for publication). Connected does not mean active.

## 8. Peripherals and audio

- **Microphone:** Blue Yeti Classic, USB [MEASURED presence].
  - The user reports it sits under ~1 ft from the mouth and ~2–3 ft from the laptop, with gain around 12 o'clock [USER; not calibrated].
  - The pickup pattern is unknown.
  - Logitech Blue VO!CE (G HUB) is installed; G HUB was not running after the reboot, so Blue VO!CE was probably inactive [EST].
- **Webcam:** Logitech C310, a 720p/30 fps-class device. Connected in the afternoon, it was "not detected" at 15:52 only because it was unplugged. It has a built-in microphone endpoint, which has not been added to OBS.
  - The internal HP Wide Vision camera is also present.
  - Neither camera has been opened by the auditor.
- **Other audio:** closed-back headphones [USER]; dock USB audio; Realtek; NVIDIA HDMI/DP audio.

## 9. Power, cooling and OMEN Gaming Hub

| Setting | Value | Label |
|---|---|---|
| OMEN Gaming Hub | Version 1101.2611.2.0 | [MEASURED] package |
| Profile / power mode | Default Profile / **Performance** | [USER]. Performance is indirectly consistent with the 140 W enforced limit |
| Thermal control | Auto | [USER] |
| Graphics mode | **Hybrid** (Discrete available, not selected) | [USER]; verified indirectly by display routing |
| Smart Performance Gain | On, 45 W | [USER] |
| Maximum Battery Drain | 10% | [USER] |
| Undervolting | Off, 0 V | [USER] |
| Network Booster | Off | [USER] |
| Windows power plan | Balanced (only plan), no power-mode overlay | [MEASURED] |
| AC | Online and not discharging at idle | [MEASURED] |
| AC adapter wattage | **Unknown — deferred physical check** | Never infer it from software |
| Cooling | Built-in only; no pad or stand assumed or required | [USER] |

- **OMEN dashboard snapshots** [USER/SCREENSHOT; single readings]: fan ~2,200 RPM, CPU ~52–63 °C, GPU ~47–49 °C. These are desktop snapshots, not sustained thermal data.
- **Baseline decision:** the OMEN settings were kept unchanged for the baseline. That was not a refusal to evaluate alternatives (see `docs/DECISIONS-LOG.md`).

## 10. Relevant software

| Software | State (latest record) |
|---|---|
| OBS Studio 33.0.3 (64-bit) | Installed in the afternoon; first launched and configured informally in the evening. The settings are in `docs/CONFIGURATION-HISTORY.md` |
| NVIDIA app (ShadowPlay, FrameView SDK) | Installed (`02` §11) |
| Microsoft Defender | Active and the only registered antivirus after the reboot (`13` §4.1) |
| McAfee | Uninstalled. Inert remnants plus a Chrome WebAdvisor extension registration remain (whether the extension is active in Chrome is unverified) |
| Discord, Streamlabs, NVIDIA Broadcast, DAW, PresentMon, HWiNFO | Not installed (as of `13` §5.1) |
| Games / launchers | Epic and Fortnite; Steam; Riot Client + Vanguard; Roblox; BlueStacks; Minecraft Java (vanilla). Bedrock not installed |
| Background / startup items | See `13` §6.1. Run entries still enabled: Steam, Riot Client, Roblox, BlueStacks, Slack, Teams, Chime, Bluedot, NI Registration Wizard. Their current running state is unknown |

## 11. Game configuration (read-only, historical)

- **Fortnite**, from `GameUserSettings.ini` last written 2026-11-23 (`02` §12):
  - DirectX 12, 1920×1080, exclusive fullscreen, VSync off, **FrameRateLimit=60**;
  - High-ish preset, Lumen off, Nanite on, hardware RT off.
  - The settings in use during the informal tests are unknown.
- **Minecraft Java** (`02` §12): vanilla, render distance 29, VSync on, max FPS 260, default heap.
