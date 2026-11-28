# 08 — Pre-Reboot Update

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

> **Follow-up 2026-11-26 (Phase 2):** the pending post-reboot checks listed in §10 were completed. See [13-post-reboot-baseline.md](13-post-reboot-baseline.md).
> - Restart verified (18:02).
> - Defender active.
> - **McAfee removal complete:** all 161 queued file operations done; only inert remnants plus a Chrome WebAdvisor extension registration remain.
> - OBS still never launched; C310 and Yeti present.
> - NVIDIA enforced limit still 140 W.
> - Pagefile 32,406 MiB; commit 29.3 %.
> - C: 68.8 GiB free.
>
> This file remains the pre-reboot record.

**State label:** *Transitional pre-reboot state — OBS installed, McAfee removal pending restart, webcam reconnected, OMEN Performance mode selected, Hybrid graphics retained, and existing background applications not yet deliberately trimmed.*
**Not a clean idle baseline.** Last boot 2026-11-24 04:28 (≈ 2.5 days uptime). RobloxPlayerBeta was running in the background (no window; 0.56 % CPU) [MEASURED].

Measurement times (local, 2026-11-26): device/OBS/security checks 16:39–16:40; passive sample **16:40:12–16:42:14 (122.4 s, 60 × 2 s)** → `evidence/2026-11-26_pre-reboot/`; memory/storage spot checks ~16:43. Non-elevated session. Original-audit evidence in `evidence/` is unchanged.

Labels: `[MEASURED]` this session · `[USER]` user-observed (incl. OMEN Gaming Hub screenshots) · `[DOC]` official · `[3P]` third-party · `[EST]` · `[UNVERIFIED]` · `[PENDING-REBOOT]` · `[BENCH]`.

## 1. Manual changes since the original audit [USER]

| Change | Status |
|---|---|
| Logitech webcam physically connected | Verified detected (§2) |
| McAfee Total Protection uninstall initiated; uninstaller reported "Software Removed … restart your PC" | Restart pending (§4) |
| OMEN Gaming Hub power mode set to **Performance** | GPU limit change observed (§6) |
| Graphics mode kept **Hybrid** (Discrete available, not selected) | Display routing unchanged (§6) |
| OBS Studio installed | Verified (§3) |
| Chrome tabs / background apps not trimmed; no restart | Confirmed by measurements (§5) |

## 2. Webcam — corrected status

| Item | Finding |
|---|---|
| Detected | **Yes** — "Logi C310 HD WebCam", Camera class, status OK [MEASURED] |
| USB ID | VID_046D&PID_081B (Logitech C310) [MEASURED] |
| Drivers | Logitech camera driver 2.3.7.5 (2022-12-19, oem123.inf); Logitech MEDIA (audio) driver 2.3.7.10 (2025-07-21); Microsoft USB Video Device (usbvideo.inf) also bound [MEASURED] |
| Built-in microphone | "Microphone (Logi C310 HD WebCam)" endpoint present [MEASURED] — should be **disabled as an OBS source** later to avoid a second mic |
| Built-in camera | HP Wide Vision HD Camera (VID_0408&PID_5477) remains separate [MEASURED] |
| Official spec | **720p / 30 fps max**, 60° diagonal FOV, 1.2 MP sensor, mono mic, USB-A [DOC: [Logitech C310 product page](https://www.logitech.com/en-us/shop/p/c310-hd-webcam), [C310 technical specifications](https://support.logi.com/hc/en-gb/articles/360023464573-Logitech-HD-Webcam-C310-Technical-Specifications)]. Logitech's spec page also lists "30 fps @ 640×480", so 720p at a full 30 fps under all lighting is **[UNVERIFIED]** until enumerated |
| Camera opened? | **No.** Format enumeration would open the device — deferred (needs approval) |

Interpretation [EST]: 720p30 is adequate for a facecam window (typically ≤ 25 % of a 1080p canvas). It does not limit stream resolution. Low-light noise and fixed focus are its practical limits.

## 3. OBS Studio — verified

| Item | Finding |
|---|---|
| Installed | **Yes** [MEASURED] |
| Version | **33.0.3** (obs64.exe file/product version; uninstall entry "OBS Studio 33.0.3", publisher OBS Project) |
| Location | `C:\Program Files\obs-studio\` |
| Architecture | **64-bit** (PE machine 0x8664) |
| Third-party plugins | **None** (no ProgramData or user plugin folders) |
| User config / logs | **None** — `%APPDATA%\obs-studio` does not exist → OBS has **never been launched** |
| Virtual camera | Not registered (expected until first launch/use) |
| Encoder list | Cannot be read without launching OBS → **deferred to Phase 3** |

Requirements check: OBS 33.0.3 ≥ 30.2 (Enhanced Broadcasting) and ≥ 32.0 (cited for Dual Format) [DOC/3P]. Additional components eventually needed only for specific scenarios: Aitum Multistream (local multi-destination) and Aitum Vertical (vertical canvas / Dual Format), optional NVIDIA Broadcast. **Not installed, per instructions.**

## 4. McAfee — transitional status

| Check | Original audit (≈15:55) | Now (16:39) | Interpretation |
|---|---|---|---|
| Security Center AV entries | Windows Defender only | **Windows Defender only** | McAfee was never the registered AV |
| McAfee processes | mcshield, MfeAVSvc, mfevtps, McCSPServiceHost, MMSSHOST, PEFService, McAPExe | **None running** | Uninstall stopped them |
| McAfee services | McAPExe, mccspsvc, PEFService, mfemms, mfevtp, WebAdvisor running | Remaining entries all **Stopped**: mfemms (Automatic), mfevtp, mfefire, plus **"McAfee Application Installer Cleanup (…)"** (Automatic) | Cleanup service is designed to finish removal at next boot [EST] |
| McAfee kernel drivers (Win32_SystemDriver) | not checked | **None listed** | [MEASURED] |
| Uninstall registry entries (McAfee, WebAdvisor) | Present | **Absent** | Removal registered |
| Program folders (Program Files, x86, Common Files, ProgramData\McAfee) | — | **Still exist** | Expected until restart [EST] |
| PendingFileRenameOperations | — | **378 entries, 161 McAfee-related** | Files queued for deletion/replacement at restart [MEASURED] |

`McpManagementService` is a Windows service, **not** McAfee (name similarity only).
**Conclusion:** removal is in progress and consistent with a normal "reboot to finish" state. **Not yet verified complete** [PENDING-REBOOT]. No remnants were touched.

## 5. Microsoft Defender — current protection

Active and protecting [MEASURED]: AMRunningMode **Normal**; AntivirusEnabled, RealTimeProtection, OnAccess, BehaviorMonitor, IOAV, NIS all **True**; tamper protection on; signatures updated 2026-11-26 08:41 (age 0 days); Security Center productState unchanged (0x061100). **Windows currently has active antivirus protection. No security concern identified.**

Repeat after restart: Security Center registration, Get-MpComputerStatus, McAfee services/folders/pending renames, McAfee drivers.

## 6. OMEN configuration (summary — full analysis in [09](09-omen-configuration-analysis.md))

User-observed [USER]: Gaming Hub 1101.2611.2.0; Default Profile; **Performance**; Thermal **Auto**; **Hybrid** (Discrete available); Smart Performance Gain **ON, 45 W (maximum)**; Maximum Battery Drain **10 % (minimum)**; Undervolting OFF (0.000 V); Network Booster OFF. Screenshot readings (CPU 51.7–62.8 °C, GPU ~47–49 °C, fan 2,200 RPM, CPU 4.26 GHz @ 1.25 V) are uncontrolled instantaneous observations.

Independently measured [MEASURED]:
- **NVIDIA enforced power limit is now 140.00 W** (default 115 W, max 140 W). In the original audit it was **129.16 W**. The change coincides with selecting Performance mode, but which OMEN mode was active earlier is unknown, so attribution is [EST].
- Windows power plan is still "Balanced" (OMEN modes act through firmware/EC and the GPU driver, not the Windows plan) [MEASURED/EST].
- AC online, battery 100 %, not charging or discharging, charge/discharge rate 0, full-charge capacity 79,473 mWh [MEASURED]. Design capacity not exposed.
- Internal panel still on the Intel iGPU (Hybrid unchanged) [MEASURED in original audit; mode unchanged per user].
- CPU temperature/voltage, fan RPM: **still not accessible** via documented non-admin interfaces. HP's documented WMI sensor class `HP_BIOSNumericSensor` exists but returns **Access denied** without admin. Windows exposes no CPU-temperature counter. OMEN Gaming Hub readings remain supplementary user evidence.

## 7. Current resource measurements (122.4 s passive sample)

| Metric | Original audit 15:52 (State A) | **Pre-reboot 16:40** | Change |
|---|---|---|---|
| CPU % Processor Time avg / max | 12.8 / 27.6 | **15.1 / 23.2** | similar |
| CPU % Utility avg | 18.8 | 19.9 | similar |
| Available memory avg (MB) | 5,436 | **4,970** | −466 |
| Free & zero list avg (MB) | 341 | **33** (min 1.9) | nearly exhausted |
| Standby cache (GB) | ~5.36 | ~5.18 | similar |
| Committed / limit (GB) | 76.5 / 80.1 | **72.1 / 80.1** | −4.4 GB |
| % commit in use | 95.5 | **90.0** | −5.5 pts |
| Pagefile allocated / used | 43.0 / 8.8 GB | **43.0 / 7.2 GB** (peak 9.5) | — |
| Page reads/sec avg / max | 76 / 2,114 | **1,146 / 9,138** | **much higher** |
| Pages/sec avg / max | 329 / 5,721 | **10,223 / 63,510** | **much higher** |
| Page writes/sec | 0 | 0.08 | — |
| Disk read avg / max (MB/s) | 1.5 / 23.5 | **42.0 / 259.9** | much higher |
| Disk idle % avg | 97.8 | **62.4** (min 2.0) | busier |
| Memory Compression private WS | 0.82 GB | **1.49 GB** | higher |
| GPU util / VRAM | 4.3 % / 2,112 MiB | 5.1 % / **2,484 MiB** | +372 MiB |
| GPU temp / power | 46.5 °C / 5.4 W | 45.1 °C / 5.4 W | P8 idle both |
| Network sent / recv (KB/s) | 7.2 / 5.2 | 9.5 / 9.9 | idle |
| Processes | 607 | 542 | −65 |

**Top contributors (grouped):** Chrome 142 processes — WS 21.4 GB (summed), **private WS 11.3 GB**, **private bytes 44.9 GB** (≈ 62 % of system commit); msedgewebview2 1.6 GB commit; HP.Omen.OmenCommandCenter 0.79 GB commit (UI now open); Snipping Tool 0.66 GB; Claude Code 0.64 GB. VS Code and R are **no longer among the top processes** (apparently closed since the original audit [EST]). Top idle CPU: OMEN Light Studio 1.95 %, Chrome 1.47 %, Roblox 0.56 %, Claude 0.18 %.

**Chrome by process type (command-line `--type` flag only; no URLs/titles/content read):**

| Type | Count | Private bytes | Working set |
|---|---|---|---|
| renderer (tabs/extensions) | 132 | 32.3 GB | 19.4 GB |
| gpu-process | 1 | **8.25 GB** | 0.24 GB |
| browser (main) | 1 | 2.87 GB | 0.85 GB |
| utility | 5 | 0.26 GB | 0.25 GB |

The single largest renderer holds **11.3 GB** private bytes (1.1 GB resident). Two processes (that renderer + GPU process) account for ~19.6 GB of commit. Chrome's own Task Manager (Shift+Esc) can identify which tab/extension it is without any auditor access [EST].

**Interpretation:**
- Commit is lower than at 15:52 (90 % vs 95.5 %), but **active paging is now much higher**: hard-fault reads averaged ~1,150/s with bursts above 9,000/s and the free list near zero. Page reads include file-backed reads (e.g., application/DLL loads, scans), so not all of it is pagefile traffic [EST]; the pattern is still consistent with a working set larger than available RAM at the desktop.
- **Stability:** commit at 90 % with a growable system-managed pagefile and 62.8 GB disk free is **not an immediate crash risk** [EST], but it leaves little margin for a game + OBS session in this state.
- **Performance:** this is a **demonstrated memory-pressure condition at the desktop** and a **plausible** cause of stutter if a game is added without trimming; impact on gaming is **not yet demonstrated** [BENCH].

### OMEN "Chrome 3,359 MB" discrepancy
| Metric (Chrome, now) | Value |
|---|---|
| OMEN Gaming Hub "RAM" [USER] | 3,359 MB |
| Summed working sets | 21.4 GB |
| Summed private working sets | 11.3 GB |
| Summed private bytes (commit) | 44.9 GB |
| Main browser process only: private / WS | 2.87 GB / 0.85 GB |

None of the measured metrics equals 3.36 GB. OMEN may report a single process, a subset of processes, or a different counter (and at a different moment). **The definition OMEN uses is not documented in sources found → unresolved [UNVERIFIED].** Measured counters above are authoritative for this audit; the OMEN figure is not evidence that Chrome uses only 3.4 GB.

## 8. Storage

| Item | Original | Now | Note |
|---|---|---|---|
| C: free | 64.5 GB | **62.8 GB** (OMEN showed 63.1 GB [USER]) | −1.7 GB; Temp grew 6.8 → 7.4 GB [MEASURED]; OBS install and normal activity also consume space [EST] |
| G: free | (62 GB in round 2) | 59.7 GB (OMEN 59.9) | **G: is Google Drive's virtual drive**; its size/free figures mirror the C: volume and its local cache lives on C: (DriveFS cache ≈ 1.2 GB) [MEASURED/EST]. Not additional storage |
| Pagefile allocated / in use | 43.0 / 8.8 GB | 43.0 / 7.2 GB | Allocated space is reserved on disk regardless of use |
| Videos folder | 99.7 GB | 99.7 GB | Size only; contents not inspected; not assumed disposable |

**Reserve before recording benchmarks:** keep ≥ 30 GB free → **~32 GB usable now** [EST].
**First 10–15 min test is safe:** even at a high 40 Mbps the recording is ~4.5 GB for 15 min; at CQ ~20 HEVC/AV1 ~1.5–2.5 GB [EST].

| Duration | 6 Mbps (stream-equivalent CBR) | 12 Mbps | 20 Mbps | 40 Mbps |
|---|---|---|---|---|
| 15 min | 0.7 GB | 1.4 GB | 2.3 GB | 4.5 GB |
| 1 h | 2.7 GB | 5.4 GB | 9 GB | 18 GB |
| 2 h | 5.4 GB | 10.8 GB | 18 GB | 36 GB ⚠ exceeds usable |
| 4 h | 10.8 GB | 21.6 GB | 36 GB ⚠ | 72 GB ✖ |

CBR sizes are predictable (bitrate × time). **CQ/CQP (constant quality) sizes vary with content** — complex Fortnite scenes can exceed the nominal figure, static coding scenes fall far below; measure actual GB/hour in Phase 4 [BENCH].
**Assessment:** storage is **not** a limit for the first test or for stream-equivalent recordings; it **is** a limit for multi-hour edit-quality recording (≥ 20 Mbps for ≥ 2 h). Whether a reboot recovers space (pagefile shrink) is **not assumed**. Additional SSD capacity = **necessary only if multi-hour high-quality recording becomes a real requirement**; otherwise a convenience.

## 9. Network (unchanged baseline)
Wi-Fi 5 GHz ch 44, RSSI −55 dBm, Rx 1,201 / Tx 649 Mbps; both Ethernet adapters disconnected; VPN tunnel down; no Windows QoS policies [MEASURED]. User's speed tests retained as preliminary [USER]. **The first local recording benchmark does not depend on Ethernet or internet at all.**

## 10. Pending post-reboot checks
Security Center + Defender status; McAfee services/folders/pending renames/drivers; uninstall entries; OBS still installed; C310 still detected; OMEN mode/graphics/SPG/MBD persistence (user-observed + NVIDIA enforced limit); commit/pagefile/available memory/paging (comparable 120 s sample); C: free space; startup activity settled (wait ~10 min after login).

## 11. Unresolved
OMEN Chrome RAM metric definition; exact Smart Performance Gain / Battery Drain implementation; MUX vs Advanced Optimus implementation; CPU temps/power via accessible interfaces (none found); AC adapter rating; C310 real-world 720p frame rate; NVENC capacity; Twitch ToS §11 verbatim (pages still not fetchable).
