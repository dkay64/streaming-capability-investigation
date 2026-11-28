# 13 — Post-Reboot Verification and Background-State Baselines (Phase 2)

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

**Status:** **Checkpoint 1 complete** (context recovery, post-reboot security/configuration verification, clean B0 baseline, historical comparison) — 2026-11-26 18:13–19:05 local. **Checkpoint 2 pending:** optional pre-OBS moderate State B sample (B2-pre, §12) and the Phase 3 OBS setup checklist.
**Authorization used:** Phase 2 read-only diagnostics, passive sampling, workspace evidence/report updates. Nothing was installed, launched, closed, configured, enabled, disabled or deleted; no admin elevation; no external network tests; capture devices were not opened.
**Evidence:** `evidence/2026-11-26_post-reboot-clean/` (B0 raw data, config check, conditions, historical comparison CSV). Original (`evidence/`) and pre-reboot (`evidence/2026-11-26_pre-reboot/`) evidence untouched; `00-initial-diagnostics.txt` unchanged (SHA-256 prefix 2A40A3C6CB44CB80, last write 15:14).
**Scripts:** `scripts/sample-resources.ps1` (new opt-in `-Extended` switch; default behaviour unchanged), `scripts/check-config.ps1` (new, sanitized configuration snapshot), `scripts/summarize-samples.ps1` (new, identical statistics across evidence sets).

Labels: `[MEASURED]` this PC, this session · `[USER]` user-provided · `[SPEC]` verified specification · `[DOC]` official documentation · `[EST]` estimate/interpretation · `[ASSUMED]` · `[UNVERIFIED]` · `[BENCH]` needs a later benchmark.
Units in this report: **MiB/GiB = 1024-based** (Windows counters, pagefile and process memory are 1024-based); recording sizes use decimal GB (bitrate × time). See §7.3 for the unit conventions of earlier reports.

---

## 0. Checkpoint 1 summary

- **Restart verified** — user-initiated restart 18:01:33, clean shutdown, boot 18:02:19, logon 18:02:50 [MEASURED]. Startup activity had settled by 18:20; B0 was sampled 48 min after boot.
- **Security: no concern.** Microsoft Defender is the only registered antivirus, running in **active (Normal) mode with real-time protection, tamper protection and current signatures**; Windows Firewall on for all profiles; no detections or scans since boot [MEASURED].
- **McAfee removal: complete.** No McAfee processes, services, drivers, uninstall entries, scheduled tasks or Program Files folders remain; all 161 queued McAfee file operations completed. Only **inactive remnants** remain: two small data folders (0.73 MiB, no executables), two empty registry keys, and a Chrome external-extension registration for **McAfee WebAdvisor** whose in-browser status is unverified [MEASURED].
- **Memory pressure: resolved at the desktop.** Commit **29.3 %** (was 95.5 % / 90.0 %), commit headroom **44.8 GiB** (was 3.3 / 7.4 GiB), available RAM **16.9 GiB** (was 5.3 / 4.9 GiB), hard-fault page reads **5.3/s** (was 76 / 1,146/s), pagefile in use **0.27 GiB** (was 8.7 / 7.1 GiB) [MEASURED].
- **Pagefile shrank** from 43,981 MiB to **32,406 MiB** allocated at boot (system-managed); commit limit 74.6 → 63.3 GiB; **C: free 68.8 GiB** (was 62.8) [MEASURED].
- **CPU 9.6 % avg** (attended desktop), no logical processor above 58.5 %; **GPU idle (P8)**, VRAM 1.4 GiB; **NVIDIA enforced limit still 140 W**; AC online, battery not discharging [MEASURED].
- **Configuration persisted** where verifiable: Hybrid graphics (internal panel still on Intel iGPU), 140 W GPU ceiling (consistent with Performance mode), Balanced Windows plan, OBS 33.0.3 still never launched, C310 and Yeti present [MEASURED]. Other OMEN settings remain user-confirmed only [USER].
- **New observations:** Wi-Fi now on **6 GHz ch 165** (was 5 GHz ch 44); **OMEN Light Studio** causes ~154,000 soft page faults/s (94.5 % of all process faults) and ~2 % CPU; hiberfil.sys occupies 12.7 GiB; one HP App Helper service crash (auto-restarted) [MEASURED].
- **Ready for Phase 3 (OBS configuration):** yes. The first gameplay/recording benchmark (Phase 4) additionally needs the Phase 3 setup and a frame-time tool decision (§13).

## 1. Session continuity and recovered context

New Claude Code session (persistent memory was empty). Context recovered from the workspace: `01-requirements-and-plan.md` (primary), `08`–`12`, `streaming-report.md`, `02`, `03`, `06`, `07`, the sampler script, and the original/pre-reboot raw evidence (sampler metadata, timeseries, process tables). Retained unchanged: the B0–B25 catalogue (`06`), Phases 0–10 (`11`), full gaming/streaming/multistreaming/recording/content-creation scope, evidence labels, and all privacy/security/authorization restrictions.

**Historical figures re-verified from raw evidence** (same statistics script for all states, §7):

| Cited figure | Raw evidence | Verdict |
|---|---|---|
| 95.5 % commit (State A, 15:52) | 95.52 % avg | ✔ |
| 90.0 % commit (pre-reboot, 16:40) | 90.03 % avg | ✔ |
| ~1,146 page reads/s (pre-reboot) | 1,146.4/s avg | ✔ |
| ~44.9 GB Chrome private bytes (pre-reboot) | 44,862 MiB (= 43.8 GiB; "44.9" was MiB ÷ 1000) | ✔ value; unit convention noted |
| One renderer ~11.3 GB private bytes | largest Chrome process 11,332 MiB at 16:42 (11.07 GiB); 07 recorded 11,308 MiB at 16:43 | ✔ |
| Chrome GPU process ~8.25 GB | 2nd-largest Chrome process 8,452 MiB at 16:42 (= 8.25 GiB). The "gpu-process" type label came from a 16:43 check whose raw output was not saved | ✔ size; type label not re-verifiable |

**Inconsistencies / stale items identified (no historical text altered):**
1. **Units in earlier reports were mixed** (commit in decimal GB, pagefile/volumes in GiB, process memory as MiB ÷ 1000). Percentages and conclusions are unaffected (differences ≤ 7 %). This report uses MiB/GiB throughout.
2. **"Commit limit 80.1 GB"** = 74.6 GiB (31.65 GiB RAM + 42.95 GiB pagefile).
3. **Process counts 607 / 542** exclude the Idle pseudo-process (raw tables have 608 / 543 rows) — consistent.
4. **Defender signature time:** `Get-MpComputerStatus` shows "10:13 AM", the event log records the update at **18:13:28** — an 8-hour display offset in that cmdlet's timestamp; the pre-reboot "08:41" is likely 16:41 local [EST]. Signature age (0 days) and out-of-date flag (False) are unaffected.
5. **Plan sequencing:** `11` placed the monitoring-tool decision (Phase 5) after Phase 4, but Phase 4's 1 %-low criterion needs a frame-time logger → the decision is moved **before** Phase 4 (§13, `11` updated).
6. **Private working set depends on memory pressure.** Idle background apps had small private working sets in States A/T because Windows had trimmed them; in B0 the same apps keep more pages resident (e.g., Epic Games Launcher 36 → 198 MiB private WS while private bytes stayed 326 → 320 MiB). **Private bytes are the stable cross-state metric**; private-WS comparisons are shown with this caveat.

## 2. Manual preparation status (Phase 1)

[USER] Phase 1 substantially completed: work saved, needed Chrome tabs preserved, background applications reduced, Windows restarted, post-reboot checks performed; exact values not transcribed. Independent verification:

| Checklist item | Independent verification | Result |
|---|---|---|
| Restart (not shut down) | Event 1074 "restart" via Start menu 18:01:33; Kernel-General 13/12 at 18:02:00/18:02:20 | ✔ [MEASURED] |
| Wait ~10 min after login | Claude session started 18:10:32 (7.7 min after logon); B0 at 18:50 (48 min) | ✔ |
| Defender active, RTP on, no McAfee provider | §4.1 | ✔ |
| McAfee + WebAdvisor absent from Installed apps | No uninstall entries for either | ✔ (WebAdvisor Chrome registration remains, §4.2) |
| OMEN settings unchanged | Indirect indicators consistent; most settings not software-readable (§5.2) | Partly verified |
| C310 in Device Manager | "Logi C310 HD WebCam", status OK | ✔ |
| OBS present | 33.0.3, never launched | ✔ |
| C: free noted | 68.8 GiB | ✔ |
| Unneeded apps closed | VS Code, R, Slack, Chime, Teams, WhatsApp, Zoom, Roblox, Riot Client, BlueStacks, Steam not running (§6.1) | ✔ |
| Chrome trimmed | 22–23 processes, 2.8–3.0 GiB private bytes (was 142 / 43.8 GiB) | ✔ |

**Deferred physical checks — outstanding, non-blocking:**
1. **AC adapter rated wattage** — not read. Software shows only that AC is online; wattage is **not inferred** from the GPU limit, battery status or model specifications.
2. **Ethernet cable reach** (laptop port or dock) — not checked. Software shows both wired adapters (laptop Realtek GbE, dock Lenovo USB Ethernet) **present but media-disconnected**, i.e., no cable is connected now; physical reachability is **not inferred** from the presence of adapters or the dock.

## 3. Restart verification [MEASURED]

| Item | Value |
|---|---|
| Restart initiated | 18:01:33 (Start menu, user session, "Other (Unplanned)" reason code — the generic code for a manual restart) |
| OS shutdown / start | 18:02:00 / 18:02:20 (clean; last unexpected-shutdown event 6008 was 2026-11-01) |
| Last boot / logon / explorer | 18:02:19 / 18:02:50 / 18:02:53 |
| Previous boot | 2026-11-24 04:28 (Windows Update restart) → the 15:52 and 16:40 samples had ~2.5 days of uptime |
| Uptime at B0 start | 48.5 min |

**Startup settling.** Auto-start applications launched 18:02:51–18:05:52. Transient activity after logon: Defender security-intelligence update (Windows Update KB2267602 v1.463.486.0, 18:13:10–18:13:28); Visual Studio's scheduled `BackgroundDownload` updater task (18:13:36, finished with result 0x0). No Defender scan (no event 1000/1001 since boot), no Windows Update installation, no indexer burst. A 23-s settle check at 18:19:51 (17 min after logon) showed CPU 5–13 %, disk 98–99 % idle, page reads 0–2/s → **settled**. B0 started 30 min later.

## 4. Post-reboot security verification

### 4.1 Microsoft Defender [MEASURED]

| Check | Result |
|---|---|
| Security Center antivirus registrations | **Windows Defender only**, productState 0x061100 (unchanged); no third-party antispyware or firewall product registered |
| Running mode | **AMRunningMode = Normal (active)**; AMService, Antivirus, Antispyware enabled |
| Protection | Real-time, on-access, behavior monitoring, IOAV, network inspection: **all on**; **tamper protection on** |
| Signatures / platform | v1.463.486.0 installed 18:13:28; age 0 days; not out of date; platform 4.18.26100.4, engine 1.1.26100.4 |
| Health | ComputerState 0 (no active threats); no reboot required; no detection (1116/1117) or real-time-disabled (5001) events since boot |
| Services | WinDefend, MDCoreSvc (Auto, running); WdNisSvc, SecurityHealthService, Security Center, Defender Firewall running |
| Windows Firewall | Domain / Private / Public **enabled** |
| Config-change events (5007 ×10) | Service start-state transitions at startup and a config-hash change after the signature update — **no protection setting changed** |
| Scans | Last quick scan 2026-11-24 23:17; no full scan recorded; scheduled daily 02:00, scan-only-when-idle, CPU load factor 50 % (unchanged) |
| Resource use (B0) | MsMpEng **0.064 % CPU** (now measurable via performance counters), 190 MiB private WS, 355 MiB private bytes; whole Defender AV group (MsMpEng, core service, NIS, health service) 0.064 % CPU / 210 MiB / 388 MiB |
| Separate consumer app | "Microsoft Defender" app (MicrosoftSecurityApp, Microsoft 365 dashboard; auto-start): 0.018 % CPU, 160 MiB private WS, 245 MiB private bytes — not the antivirus engine; optional |

**Conclusion:** Windows has active antivirus protection; **no security or stability concern blocks performance measurements.**

### 4.2 McAfee removal [MEASURED]

| Component | Pre-reboot (16:39) | Post-reboot | Classification |
|---|---|---|---|
| Processes | none | none | Removed |
| Services (incl. "McAfee Application Installer Cleanup") | 4 stopped entries | **none registered** (no service registry keys for 22 known McAfee service/driver names) | Removed |
| Kernel drivers | none listed | none (no `mfe*.sys` in `System32\drivers`) | Removed |
| Uninstall entries (Total Protection, WebAdvisor) | absent | absent | Removed |
| Store packages / scheduled tasks / Run entries / WMI namespace | — | none | Removed |
| Program Files\McAfee, Program Files (x86)\McAfee, both Common Files\McAfee | 4 folders existed | **absent** | Removed by the restart |
| PendingFileRenameOperations | 378 entries, **161 McAfee** | 8 entries, **0 McAfee** | **Completed** |
| `C:\ProgramData\McAfee` | existed | 8 files, 0.01 MiB, no .exe/.dll/.sys; last write 16:12 (uninstall time) | Harmless inactive remnant |
| `%APPDATA%\McAfee` | — | 215 files, 0.72 MiB, no executables; dated 2023-06/07 (stale cache of an older McAfee component) | Harmless inactive remnant |
| `HKLM\SOFTWARE\McAfee` (+ WOW6432Node) | — | keys exist, **no subkeys** | Harmless inactive remnant |
| Chrome external-extension registration for **WebAdvisor** (`HKLM\SOFTWARE\(WOW6432Node\)Google\Chrome\Extensions\fheoggk…`, `update_url` = Chrome Web Store) | — | **present** | **Remaining optional McAfee product component.** It tells Chrome to install/keep the WebAdvisor extension. Whether the extension is installed/enabled inside Chrome is **[UNVERIFIED]** (browser profile not inspected) |

**Conclusion:** McAfee Total Protection removal is **complete**; **no active residual McAfee components** were found; no evidence of incomplete removal of the antivirus. Optional user check (no action taken by the auditor): `chrome://extensions` → if "McAfee WebAdvisor" is listed and unwanted, remove it there. The leftover folders/keys are inert; deleting them is unnecessary.

### 4.3 Event-log review since boot [MEASURED]

| Event | Since boot | 30-day history | Assessment |
|---|---|---|---|
| BitLocker-Driver 24641 (volume master key at restart) | 3 | 83 events, nearly daily since 10-28 | Pre-existing, recurring; unrelated to McAfee |
| Firewall 2042 "Config Read Failed" | 2 | 20 events on 7 boot days | Pre-existing; firewall profiles verified enabled |
| TPM-WMI 1796 Secure Boot SBAT update failed (0x800700c1) | 1 | 62 events, daily | Pre-existing Windows Secure Boot update issue |
| MsiInstaller 11722 (Xbox Service custom action) | 1 | 8 events on boot days | Pre-existing |
| SCM 7009 (Intel Platform License Manager timeout), 7023 (Downloaded Maps Manager) | 1 each | 7009 on 6 boot days | Pre-existing, benign |
| **SCM 7031 + Application Error 1000: HP App Helper HSA Service (AppHelperCap.exe, faulting module RtBWCtrl.dll 3.1.3.2)** | 1 (18:06:50), auto-restarted | first in 30 days | **New, minor.** HP software; RtBWCtrl is a Realtek bandwidth-control component [EST]. Not security-relevant; watch for recurrence |

## 5. Hardware and software configuration verification

### 5.1 Verified items [MEASURED unless noted]

| Item | Pre-reboot | Post-reboot | Status |
|---|---|---|---|
| AC / battery | Online, 100 %, idle | **Online, 100 %, not charging or discharging (0 mW)**; 12 battery samples during B0 identical | Unchanged |
| Full-charge capacity | 79,473 mWh | 79,473 mWh (design capacity not exposed) | Unchanged |
| Windows power plan | Balanced | **Balanced**, no power-mode overlay | Unchanged |
| Display-off / sleep timeout (AC) | — | 600 s / 600 s | New info (relevant to unattended tests) |
| NVIDIA enforced power limit | 140.00 W | **140.00 W** in all 60 B0 samples (default 115, min 5, max 140) | Unchanged |
| GPU state | P8, ~5.4 W | P8, 5.1 W avg, 38.7 °C; max clocks 3,105 MHz GPU / 8,001 MHz memory; PCIe Gen1 ×8 at idle | Idle |
| NVIDIA clock-event counters | SW power cap 0.93 s since boot (15:53) | Counters **reset** between 18:22 (1.21 s) and 18:44 (0.06 s) → they are per-driver-session, not per-boot [MEASURED/EST] | Method note |
| Displays | internal 1080p144 on Intel; 2× T24i-10 1080p@59.93 on NVIDIA via dock DP | **identical** (internal CMN1774 secondary at left; T24i-10 #1 primary) | Unchanged → Hybrid persists |
| RAM | 32 GiB (2×16), 31.65 GiB visible | same | — |
| Pagefile | system-managed, 43,981 MiB allocated, 7,248 MiB used | **32,406 MiB allocated, 275 MiB used** (peak since boot 277) | **Changed (shrank at boot)** |
| C: free | 62.8 GiB | **68.8 GiB** of 952.5 GiB; KIOXIA NVMe healthy | +6.0 GiB |
| Network | Wi-Fi 5 GHz ch 44, RSSI −55, Rx 1,201 / Tx 649 Mbps | **Wi-Fi 6 GHz ch 165, 802.11ax, WPA3-Personal (H2E), RSSI −62 to −67 dBm, Rx 1,815 / Tx 576 Mbps**; 0 errors/discards; default routes via Wi-Fi only; both Ethernet adapters disconnected; VPN tunnel down | **Band changed** |
| Webcam | Logi C310 present | **present, OK** (VID_046D&PID_081B); "Microphone (Logi C310 HD WebCam)" endpoint OK; not opened | Unchanged |
| Microphone | Yeti Classic present | **present, OK** (VID_B58E&PID_9E84; Microphone + Speakers endpoints); not opened | Unchanged |
| OBS Studio | 33.0.3, never launched | **33.0.3 64-bit; `%APPDATA%\obs-studio` still absent → never launched/configured; no plugins; not running** | Unchanged |
| Game Bar / HAGS | capture enabled, background recording off; HAGS on (dxdiag) | AppCaptureEnabled 1, background recording 0, Game Mode default; HwSchMode not explicitly set (OS default; dxdiag earlier reported HAGS on) | Unchanged |
| Background encoders | — | **0 NVENC sessions in all 60 samples** (no ShadowPlay/Game Bar recording running) | — |
| Discord / Streamlabs / NVIDIA Broadcast | not installed | not installed | Unchanged |
| Logitech G HUB | running (State A) | startup entry enabled but **not running** → Blue VO!CE processing for the Yeti is probably inactive [EST] | Relevant to Phase 3 audio |

### 5.2 OMEN configuration — verified vs user-confirmed

| Setting | Last user-confirmed (pre-reboot) [USER] | Post-reboot software evidence | Status |
|---|---|---|---|
| Gaming Hub version | 1101.2611.2.0 | Store package 1101.2611.2.0 [MEASURED] | **Verified** |
| Profile | Default Profile | not readable | User-confirmed only |
| Power mode | Performance | NVIDIA enforced limit 140 W, identical to the pre-reboot Performance reading (129.16 W in the earlier, unknown mode) | **Indirectly consistent**, not directly verified |
| Graphics mode | Hybrid | Internal panel driven by Intel UHD, externals by NVIDIA (Discrete would move the internal panel to NVIDIA) | **Verified indirectly** (strong indicator) |
| Thermal control | Auto | fan/thermal policy not readable | Unverified |
| Smart Performance Gain | ON, 45 W | not readable | Unverified |
| Maximum Battery Drain | 10 % | not readable; battery did not discharge at idle on AC (idle observation only) | Unverified |
| Undervolting | OFF, 0.000 V | Intel XTU service (XTU3SERVICE) running, as before; offset not readable | Unverified |
| Network Booster | OFF | HP Network HSA service running (normal); setting not readable | Unverified |
| Cooling | built-in only, no pad/stand | — | User-confirmed |

CPU package temperature, package power, PL1/PL2, voltage and fan RPM remain **inaccessible** without admin or extra tools [UNVERIFIED]. The ACPI zone `\_TZ.TZ01` (317–322 K ≈ 44–49 °C in B0) is **not** the CPU package sensor.

## 6. B0 — clean post-reboot background baseline

### 6.1 Conditions and composition

| Item | Value |
|---|---|
| Window | 18:50:49 start (extended snapshots), samples 18:50:59–18:52:58, **121.8 s, 60 × 2 s**; end snapshots 18:53:09 |
| Method | `sample-resources.ps1 -Extended -Tag 2026-11-26_post-reboot-clean`; **sampler ran alone** (no parallel diagnostics); preceded by a 20-s quiet period |
| User activity | Keyboard/mouse input **occurred during the run** (last input 9 s before the end) → **attended desktop**, not unattended idle |
| Displays | all three active in all samples (`display_active` = Enabled ×60) |
| Power | AC online throughout; OMEN state per §5.2 |

**What was running** (367 processes excl. Idle) [MEASURED]:

- **Auto-started at logon (18:02:51–18:05:52):** OMEN Command Center background + Light Studio, NVIDIA container/overlay, Epic Games Launcher + EOS overlay, OneDrive, Google Drive, Adobe Creative Cloud (13 processes) and Acrobat helpers, Copilot app, Edge background (startup boost), Microsoft Defender consumer app, Spotify launcher stub (Spotify itself not open), VPN client notification, Wondershare helper, HP System Event Utility, Riot Vanguard tray, Phone Link, Realtek audio. Services: a local database server with its agent and web console, a remote-access host, NI LabVIEW services (~17 processes), Intel/HP services, WSL service (no distro running), Gaming Services.
- **Opened after logon (manual or session):** **Chrome** (first process 18:03:55; it has no auto-start entry and Windows "restart apps after sign-in" is off → most likely opened by the user [EST]), **OMEN Gaming Hub UI** (18:06), Windows Terminal + **Claude Code** (18:10), **Snipping Tool** (18:11), **Windows Settings** (18:11), **Notepad** (18:49).
- **Not running (were in State A):** VS Code, R, Slack, Chime, Teams, WhatsApp, Zoom, Roblox, Riot Client, BlueStacks, Steam, McAfee. Their Run entries (Steam, Riot Client, Roblox, BlueStacks, Slack, Teams, Chime, Bluedot, NI Registration Wizard) are **still enabled**; whether they launched and were closed, or did not launch, cannot be distinguished read-only. They may start again at the next boot.

**Discrepancy vs the intended "B0 = auto-start apps only":** Chrome and four utility windows (OMEN UI, Settings, Snipping Tool, Notepad) were open, and the user was interacting. Their measured footprint (below) lets a strict auto-start-only figure be estimated without another sample: removing them would lower commit by ≈ 3.7 GiB (to ≈ 14.9 GiB, ≈ 23.5 %), add ≈ 2.2 GiB available RAM, and remove ≈ 2.2 % CPU [EST]. **B0 is therefore labelled "post-reboot attended desktop with trimmed Chrome"** — it is neither completely idle nor maximally optimized.

| Opened-after-logon group | CPU % (of 24 threads) | Private WS (MiB) | Private bytes (MiB) |
|---|---|---|---|
| Chrome (22 processes) | 2.06 | 1,958 | 2,832 |
| OMEN Gaming Hub UI | 0.08 | 70 | 462 |
| Snipping Tool | 0.01 | 143 | 237 |
| Windows Settings | 0.00 | 1 | 131 |
| Notepad | 0.05 | 57 | 116 |
| **Subtotal** | **2.2** | **2,229** | **3,778** |
| Claude Code + Windows Terminal | 0.16 | 284 | 657 |
| PowerShell (sampler + tool host) | 0.28 | 199 | 268 |

### 6.2 Memory [MEASURED]

| Measure | B0 value | Definition / note |
|---|---|---|
| Installed / OS-visible | 32.0 GiB / 31.65 GiB | — |
| Resident in use (visible − available) | **14.70 GiB (46.4 %)** | physical pages in use incl. modified list |
| Available | **17,355 MiB avg (16.95 GiB)**, min 17,097 | standby + free/zero (reclaimable) |
| Standby list | 16.50 GiB | cached file/process pages, reclaimable; long-term standby lifetime ≈ 5,476 s (no cache pressure) |
| Free & zero list | 455 MiB avg, min 268 MiB | — |
| Modified list | 44 MiB | dirty pages awaiting write |
| Committed | **18.55 GiB avg** (max 18.86) | all commit charged against the limit (process private + kernel/shared) |
| Commit limit | **63.29 GiB** | 31.65 GiB RAM + 31.65 GiB pagefile |
| Commit in use | **29.31 % avg** (max 29.80) | — |
| Commit headroom | **44.75 GiB avg** (min 44.43) | room before the pagefile must grow |
| Pagefile allocated | **32,406 MiB (31.65 GiB)** | reserved on disk regardless of use |
| Pagefile actually used | **275 MiB (0.85 %)**; peak since boot 277 MiB | — |
| Pages/sec | 28 avg (p95 42, max 1,311) | hard-fault page I/O (reads + writes) |
| Page reads/sec (hard-fault read operations) | **5.3 avg** (p95 6.9; max 266 = first sample, sampler start-up) | **includes file-backed reads (DLLs, mapped files)** — not all are pagefile reads |
| Pages input/sec | 27.8 avg (max 1,311) | pages read to resolve hard faults |
| Page writes/sec, pages output/sec | **0 / 0** | no paging-out at all |
| Page faults/sec (soft + hard) | 163,479 avg | dominated by soft (demand-zero) faults from OMEN Light Studio (§6.6) |
| Transition / cache faults/sec | 1,830 / 178 avg | soft faults resolved from memory |
| Memory compression store | **166 MiB** private WS (0 % CPU) | was 821 / 1,485 MiB |
| Pool paged / nonpaged | 1.21 GiB / 0.87 GiB | kernel memory |
| System cache resident | 0.96 GiB | — |
| Sum of private WS, all processes | 7,763 MiB (7.58 GiB) | resident private pages; excludes kernel, shared/file-backed pages and the standby list |
| Sum of private bytes, all processes | 13,806 MiB (13.48 GiB) | process share of commit; the other ≈ 5.1 GiB of commit is kernel/driver/shared-section commit, not attributable per process here |

Do-not-sum caveat: summed working sets double-count shared pages (e.g., Chrome summed WS 3,200 MiB vs private WS 1,958 MiB). Per-process private WS also depends on memory pressure (§1 item 6).

### 6.3 CPU [MEASURED]

| Measure | B0 |
|---|---|
| % Processor Time | **9.6 avg**, p95 14.5, max 17.5 |
| % Processor Utility (frequency-scaled) | 14.2 avg, max 24.1 |
| Per logical processor | averages 2.3–27.7 %; **highest single-LP sample 58.5 %; no LP ≥ 90 % in any sample** |
| Effective frequency | Actual Frequency 2,663 MHz avg (max 3,234); % Processor Performance 126.8 % of the 2.1 GHz base |
| Limit indicators | % Performance Limit 90 (constant), Performance Limit Flags 2 (constant), % of Maximum Frequency 66–90 — constant at idle; **meaning of the flag value is undocumented in sources found [UNVERIFIED]**; compare under load in Phase 4/9 |
| Privileged / DPC / interrupt time | 5.15 % / 0.26 % / 1.23 % |
| Processor queue / context switches | 1.07 avg (max 19) / ≈ 86,900/s |
| Top consumers (perf counters, includes protected processes) | Chrome 2.06 %, **OMEN Light Studio 1.96 %**, System 1.23 %, PowerShell sampler 0.28 %, dwm 0.20 %, svchost (95) 0.18 %, OMEN background 0.15 %, Claude 0.13 %, Epic launcher 0.10 %, EOS overlay 0.09 %, MsMpEng 0.06 % |
| CPU package temp / power / PL1 / PL2 / throttling | **[UNVERIFIED]** — not accessible non-elevated; ACPI zone ≠ CPU package |

### 6.4 GPU [MEASURED]

| Measure | B0 |
|---|---|
| nvidia-smi utilization | 8.4 % avg, p95 23, max 60 (spikes coincide with user interaction) |
| WDDM engine time over the window (precise average) | NVIDIA **3D 3.36 %**, copy 0.87 % (System), Intel 3D 0.09 %; **NVENC 0 %, NVDEC 0 %**, encoder sessions 0 |
| GPU time by process | Chrome 2.44 % (NVIDIA 3D — an actively rendering page), System 0.87 % (copy), Notepad 0.34 %, dwm 0.26 % (+0.09 % Intel), Windows Terminal 0.18 %, csrss 0.15 %; all other background apps ≈ 0 |
| VRAM (dedicated) | **1,430 MiB avg** (max 1,570) of 8,188 MiB; counter view 1,439 MiB |
| VRAM by process (overlapping, do not sum) | dwm 663 MiB (3-display composition), Chrome 153, Snipping Tool 121, OMEN UI 117, Creative Cloud UI helper 113, explorer 102, NVIDIA overlay ~60 ×2, Notepad 51, WebView2 ~43 ×2, Copilot 38 |
| Shared GPU memory | NVIDIA 75 MiB; Intel iGPU 477 MiB |
| Temperature / power | 38.7 °C avg / 5.14 W avg (max 5.47 W), P8 in all samples, clock-event reason "idle" only |
| Enforced power **ceiling** vs actual draw | ceiling **140 W** (configured/enforced) vs **5.1 W** actual idle draw — the ceiling says nothing about sustained gaming power [BENCH] |
| Engine topology | WDDM exposes **one VideoEncode engine** and one VideoDecode engine on the RTX 4070 Laptop — consistent with, not proof of, a single physical NVENC unit [EST] |

### 6.5 Storage and network [MEASURED]

| Measure | B0 |
|---|---|
| C: free | **68.78 GiB** (7.2 % of 952.5 GiB) |
| Disk read / write | 0.12 / 0.30 MiB/s avg (max 5.1 / 1.6); 5.4 reads/s, 13.8 writes/s |
| Disk idle / queue | 98.7 % avg (min 94.6) / 0.024 avg |
| Disk latency | read 1.08 ms, write 2.29 ms (mean of per-sample averages; max 9.8 / 9.5 ms) |
| Network (all interfaces) | sent 8.2 KiB/s avg (max 70.6), received 5.8 KiB/s avg (max 89.1) |
| Wi-Fi adapter over the window | +0.61 MiB received, +0.91 MiB sent; **0 errors, 0 discards** |
| Active connection | **Wi-Fi only** (6 GHz); Ethernet adapters disconnected |

G: is Google Drive's virtual drive (local cache on C:, 1.16 GiB) — **not** independent recording storage.

### 6.6 Background processes [MEASURED]

**Largest groups by private bytes (commit):** Chrome 2,832 MiB · dwm 616 · OMEN Light Studio 584 · Claude 572 · svchost (95) 535 · Creative Cloud UI helper 472 · OMEN Gaming Hub UI 462 · WebView2 (12) 439 · Copilot 411 · MsMpEng 355 · OMEN background 354 · explorer 324.
**Largest groups by private working set:** Chrome 1,958 MiB · Light Studio 498 · svchost 429 · dwm 358 · Claude 250 · OMEN background 243 · WebView2 224 · PowerShell (sampler) 199 · Epic launcher 198 · MsMpEng 190.

| Category | Members (B0) | CPU % | Private WS / private bytes (MiB) |
|---|---|---|---|
| Game launchers / game background | Epic Games Launcher + EOS overlay (10 processes); Riot Vanguard tray; Gaming Services | 0.21 | 389 / 739 (Epic group) |
| Development | Local database server with agent and web console (12); NI LabVIEW services (17); WSL service (no VM) | 0.05 | 68 / 113 |
| Cloud sync | OneDrive (+co-authoring), Google Drive | 0.01 | 167 / 193 |
| Adobe | Creative Cloud (13), Acrobat helpers (4) | 0.05 | 119 / 887 |
| Communication | none running (Discord not installed); Phone Link idle | 0 | 34 / 80 |
| Security | Defender AV group; Defender consumer app; SmartScreen; VPN client service (tunnel down) | 0.08 | ≈ 370 / ≈ 630 |
| RGB / OEM | **OMEN Light Studio**; OMEN background; HP services | 2.1 | ≈ 740 / ≈ 940 + HP services |
| Claude Code + diagnostics | claude, Windows Terminal, PowerShell sampler/host | 0.44 | 483 / 925 |

**OMEN Light Studio (RGB lighting) — notable:** 1.96 % CPU (≈ half a logical processor; 1.88 % and 1.95 % in States A/T) and **20.2 million page faults in 131 s ≈ 154,000/s — 94.5 % of all process page faults**. These are demand-zero soft faults (no disk I/O): the process allocates and releases roughly 0.6 GiB/s of fresh memory, and its working set swung between ≈ 285 and ≈ 570 MiB within seconds [MEASURED/EST]. It is the largest avoidable idle CPU consumer and explains the high system page-fault rate in all three states [EST]. Effect on gaming/streaming is **unmeasured** [BENCH] — a candidate for the State C comparison.

### 6.7 Chrome [MEASURED]

| Measure | State A (15:52) | Pre-reboot (16:40–16:43) | **B0 (18:53 / 18:58)** |
|---|---|---|---|
| Processes | 135 | 142 | **22** (23 at 18:58) |
| Private bytes | 43,110 MiB | 44,862 MiB | **2,833 MiB** |
| Private WS | 9,580 MiB | 11,338 MiB | **1,958 MiB** |
| Summed WS (overlapping) | 19,223 MiB | 21,390 MiB | 3,200 MiB |
| Largest / 2nd process (private bytes) | 10,260 / 8,424 MiB | 11,332 / 8,452 MiB | **510 / 502 MiB** |
| By type (`--type` flag only) | — | renderer 132 (32.3 "GB"), GPU process 8.25 GiB, browser 2.87 "GB", utility 0.26 "GB" | renderer 15 (2,368 MiB; largest 573), GPU process 360 MiB, browser 174, utility 5 (113), crashpad 1 |
| CPU (Get-Process basis) | 1.31 % | 1.47 % | 2.17 % |

Chrome is still the largest single application group but **no longer an unusual memory contributor**. Something in Chrome renders continuously (2.4 % of the NVIDIA 3D engine, ≈ 2 % CPU, ≈ 3.6 MiB/s of process I/O that is not disk or network traffic — consistent with Chrome's inter-process pipes) [MEASURED/EST]; Chrome's Task Manager (Shift+Esc) would show which tab. A `VideoCaptureService` utility process exists — Chrome starts it when a page enumerates or uses capture devices; it does not mean the camera is on [EST]. No URLs, titles, history or content were read.

### 6.8 Claude Code overhead [MEASURED]

claude 0.13 % CPU, 250 MiB private WS, 572 MiB private bytes; Windows Terminal/console 0.02 %; audit PowerShell (sampler + tool host) 0.28 % CPU, 199 MiB private WS. Total ≈ 0.44 % CPU, ≈ 0.47 GiB resident, ≈ 0.9 GiB commit — included in B0, small, and ends with the session.

## 7. Historical comparison — State A vs transitional pre-reboot (T) vs B0

### 7.1 Numerical comparison [MEASURED; identical statistics on raw evidence]

| Metric | A — everyday, 15:52 | T — pre-reboot, 16:40 | **B0 — post-reboot, 18:50** | Δ B0 vs A | Δ B0 vs T |
|---|---|---|---|---|---|
| Uptime at sample | ~2.5 days | ~2.5 days | 48 min | | |
| CPU % Processor Time avg (p95 / max) | 12.8 (23.4 / 27.6) | 15.1 (19.6 / 23.2) | **9.6** (14.5 / 17.5) | −3.2 pts (−25 %) | −5.5 pts (−36 %) |
| CPU % Processor Utility avg | 18.8 | 19.9 | **14.2** | −4.6 pts | −5.7 pts |
| Physical memory in use (GiB / %) | 26.34 / 83.2 % | 26.79 / 84.7 % | **14.70 / 46.4 %** | −11.64 GiB (−44 %) | −12.09 GiB (−45 %) |
| Available avg (MiB) | 5,436 | 4,970 | **17,355** | +11,919 (+219 %) | +12,385 (+249 %) |
| Committed avg (GiB) | 71.25 | 67.16 | **18.55** | −52.70 (−74 %) | −48.61 (−72 %) |
| Commit limit (GiB) | 74.60 | 74.60 | **63.29** | −11.31 (−15 %) | −11.31 (−15 %) |
| Commit in use avg | 95.52 % | 90.03 % | **29.31 %** | −66.2 pts | −60.7 pts |
| Commit headroom avg (GiB) | 3.34 | 7.44 | **44.75** | +41.41 (×13.4) | +37.31 (×6.0) |
| Pagefile allocated (MiB) | 43,981 | 43,981 | **32,406** | −11,575 (−26 %) | −11,575 (−26 %) |
| Pagefile actually used (MiB) | 8,946 | 7,250 | **275** | −97 % | −96 % |
| Pages/sec avg (p95 / max) | 329 (973 / 5,721) | 10,223 (38,071 / 63,510) | **28** (42 / 1,311) | −91 % | −99.7 % |
| Page reads/sec avg (p95 / max) | 76.3 (140.5 / 2,114) | 1,146.4 (3,431 / 9,138) | **5.3** (6.9 / 266) | −93 % | −99.5 % |
| Page writes/sec avg (max) | 0.00 (0) | 0.08 (4.95) | **0.00** (0) | — | — |
| Page faults/sec avg (soft+hard) | 170,586 | 213,085 | 163,479 | −4 % | −23 % |
| Standby list (GiB) | 4.99 | 4.82 | **16.50** | +11.5 | +11.7 |
| Free & zero avg (min), MiB | 325 (266) | 31 (2) | **455 (268)** | | |
| Modified list (MiB) | 110 | 107 | 44 | | |
| Memory compression private WS (MiB) | 821 | 1,485 | **166** | −80 % | −89 % |
| Disk read avg / p95 (MiB/s) | 1.40 / 3.92 | 40.04 / 148.6 | **0.12 / 0.22** | −91 % | −99.7 % |
| Disk write avg / p95 (MiB/s) | 1.51 / 7.00 | 23.32 / 62.8 | **0.30 / 1.00** | −80 % | −99 % |
| Disk idle avg (min) | 97.8 % (81.5) | 62.4 % (2.0) | **98.7 % (94.6)** | | |
| Disk queue avg | 0.039 | 0.471 | 0.024 | | |
| Network sent / received avg (KiB/s) | 7.0 / 5.1 | 9.3 / 9.7 | 8.2 / 5.8 | ≈ same (idle) | ≈ same |
| GPU utilization avg (max) | 4.3 % (10) | 5.1 % (12) | 8.4 % (60) | higher — see note | |
| VRAM used avg (MiB) | 2,112 | 2,484 | **1,430** | −682 (−32 %) | −1,054 (−42 %) |
| GPU temperature / power avg | 46.5 °C / 5.39 W | 45.1 °C / 5.39 W | 38.7 °C / 5.14 W | | |
| NVIDIA enforced limit | 129.16 W (15:53 reading) | 140.00 W | **140.00 W** (×60) | +10.84 W | 0 |
| C: free (GiB) | 64.5 | 62.8 | **68.8** | +4.3 | +6.0 |
| Processes (excl. Idle) | 607 | 542 | **367** | −240 (−40 %) | −175 (−32 %) |
| Sum private WS, all processes (MiB) | 15,556 | 17,723 | **7,763** | −50 % | −56 % |
| Sum private bytes, all processes (MiB) | 62,033 | 60,757 | **13,806** | −78 % | −77 % |
| Chrome processes / private bytes (MiB) | 135 / 43,110 | 142 / 44,862 | **22 / 2,833** | −93 % | −94 % |
| Chrome private WS (MiB) | 9,580 | 11,338 | **1,958** | −80 % | −83 % |
| Defender MsMpEng private WS / bytes (MiB); CPU | 191 / 593; n/a (protected) | 237 / 608; n/a | 190 / 355; **0.064 %** | | |
| McAfee processes (private WS) | 9 (122 MiB) | 0 | 0 | removed | — |
| OMEN Light Studio CPU | 1.88 % | 1.95 % | 1.96 % | ≈ same | ≈ same |
| Claude Code private WS / bytes (MiB) | 298 / 1,029 | 236 / 642 | 269 / 559 | small | small |

Full metric set: `evidence/2026-11-26_post-reboot-clean/historical-comparison.csv`.

### 7.2 Commit accounting (T → B0) [MEASURED arithmetic]

Total commit fell **48.61 GiB**. Summed process private bytes fell 45.85 GiB, of which **Chrome 41.04 GiB (≈ 84 % of the total drop)**, other processes 4.81 GiB, and non-process (kernel/shared-section) commit 2.76 GiB. This is direct accounting — commit charged to processes that no longer exist — not a causal attribution to a single user action: the restart, the Chrome trim (142 → 22 processes), closing dev/chat apps and McAfee removal all happened between the two windows, and the data cannot show which change alone would have sufficed. The paging reduction (1,146 → 5.3 page reads/s) **cannot be apportioned** among those changes. Non-process commit also fell (A 10.7 → T 7.8 → B0 5.1 GiB); Chrome's pagefile-backed shared-memory sections are one plausible contributor [EST].

### 7.3 Methodological notes and comparability

- Same sampler, same default columns and 2-s cadence for all three; B0 adds extended columns (not compared historically).
- **B0 was attended** (user input during the window); A/T attendance unknown. Interaction mainly affects GPU spikes (B0 max 60 %) and a few CPU points.
- In A, display/dock/power diagnostics ran in parallel with the sampler (07 §1), slightly inflating A's CPU/disk; B0's sampler ran alone.
- Uptime differs (2.5 days vs 48 min): standby-list content, pagefile state and process working sets reflect it.
- GPU utilization from nvidia-smi is an instantaneous per-sample reading; the WDDM engine-time figure (3.36 % NVIDIA 3D) is the precise B0 average. B0's higher GPU figure reflects user interaction and an actively rendering Chrome page, not a change in the GPU.
- Private WS depends on memory pressure (§1 item 6); private bytes and commit are the like-for-like metrics.
- Percentiles: nearest-rank. Earlier reports' percentiles differ slightly (e.g., A page-reads p95 206 vs 140.5 here) because of a different method; averages and maxima match.

## 8. Memory-pressure analysis (updated)

- **Commit utilization:** 29.3 %, no longer high. The pagefile would only need to grow if commit exceeded 63.3 GiB — about 44.7 GiB above B0.
- **Physical headroom:** 16.9 GiB available (almost all standby cache), resident use 14.7 GiB. Healthy.
- **Paging activity:** effectively absent — 5.3 hard-fault read operations/s (many file-backed), 0 page writes, 275 MiB in the pagefile, memory compression 166 MiB, free list never below 268 MiB.
- **Disk activity associated with memory pressure:** disk 98.7 % idle; reads 0.12 MiB/s (pre-reboot 40 MiB/s).
- **Chrome:** 2.8 GiB commit / 2.0 GiB resident — largest app group, but no longer unusual.
- **Other contributors:** no other group exceeds 0.62 GiB of private bytes. The notable background cost is **CPU/page-fault churn from OMEN Light Studio**, not memory capacity.
- **Readiness for OBS and gaming tests:** the desktop no longer shows memory pressure. B0 already meets the original State B and State C acceptance thresholds from `06` (State B: commit ≤ 60 %, available ≥ 10 GB; State C: commit ≤ 50 %).
- **Verdict:** the memory-pressure condition seen at 15:52 and 16:40 has **materially improved — it is not present in the post-reboot state.** It was a property of the everyday workload (State A), and could return if browser tabs and apps accumulate over days [EST]. Mitigation: start each benchmark or stream session from a trimmed state and log `check-config.ps1` at the start (commit %, pagefile use).

## 9. Storage analysis (updated)

| Item | Value |
|---|---|
| C: free | **68.78 GiB** (was 62.8 pre-reboot, 64.5 original) [MEASURED] |
| Pagefile allocation after restart | **32,406 MiB** (was 43,981 MiB) → **−11.30 GiB** returned by the system-managed resize at boot [MEASURED] |
| Other space change 16:43 → 18:44 | ≈ −5.3 GiB net consumed elsewhere (free space rose only 6.0 GiB), **not attributable read-only** — System Restore/VSS storage needs admin; app caches possible [UNVERIFIED] |
| hiberfil.sys | **12.66 GiB** (hibernation enabled, Fast Startup off → used only if you hibernate) [MEASURED]. Turning hibernation off would free this space (requires admin; your decision; not authorized now) |
| Other system files | swapfile 0.02 GiB; Windows Update downloads 0.36 GiB; Defender definitions 0.22 GiB; %TEMP% 7.52 GiB; Videos 99.69 GiB (size only, contents not inspected); DriveFS cache 1.16 GiB |
| Recording reserve | **Keep ≥ 30 GiB free** (still appropriate): the pagefile can grow back by ≥ 11 GiB if State A returns; MKV→MP4 remux temporarily needs space equal to the recording; Windows updates |
| Usable for recordings now | 68.78 − 30 = **38.8 GiB ≈ 41.6 GB** [EST] |

| Recording bitrate (CBR) | GB per hour | Hours that fit in 41.6 GB [EST] |
|---|---|---|
| 6 Mbps (stream-equivalent) | 2.7 | ~15 h |
| 12 Mbps | 5.4 | ~7.7 h |
| 20 Mbps (edit quality) | 9.0 | ~4.6 h |
| 40 Mbps | 18.0 | ~2.3 h |

- **Planned initial tests (Phase 4, 10–15 min):** ≤ 4.5 GB even at 40 Mbps → **ample**.
- **Longer sessions:** a 2-h edit-quality (20 Mbps) recording (18 GB) fits; 4 h at 20 Mbps (36 GB) fits narrowly; 2 h at 40 Mbps fits; 4 h at 40 Mbps (72 GB) does not. CQ/CQP sizes vary with content — measure real GB/h in Phase 4 [BENCH].
- **Conclusion:** storage does not constrain Phases 3–4 or stream-equivalent recording. It **would** constrain multi-hour high-bitrate archival recording.

## 10. Updated bottleneck assessment

| Area | Status after B0 | Label |
|---|---|---|
| Memory capacity / commit | **Not a bottleneck in the prepared state** (29 % commit, 44.7 GiB headroom). Was a demonstrated desktop condition in State A/T | [MEASURED] |
| Paging / disk contention | **Resolved** at the desktop | [MEASURED] |
| CPU at desktop | Low (9.6 %); no saturated core | [MEASURED] |
| CPU under game + OBS load | Unknown; package temperature/power limits still inaccessible | [BENCH] |
| GPU / VRAM under load | Unknown; 6.6 GiB VRAM free at the desktop | [BENCH] |
| NVENC capacity | Unknown; idle and unused (0 sessions) | [BENCH] |
| Storage | Not limiting for first tests; limiting for multi-hour high-bitrate archives | [MEASURED/EST] |
| Network | Not involved in Phases 3–4. Wi-Fi changed to 6 GHz; stability under household load untested | [UNVERIFIED] |
| Background overhead | Small; largest avoidable item is OMEN Light Studio (~2 % CPU, 154 k soft faults/s) | [MEASURED]; impact [BENCH] |
| Antivirus | Single active product (Defender), 0.06 % CPU at idle | [MEASURED] |

## 11. Preliminary hardware-upgrade assessment (updated; no purchases recommended yet)

| Upgrade | Assessment | Status |
|---|---|---|
| **32 → 64 GB RAM** | **Not justified.** The desktop memory pressure disappeared once the workload was trimmed and the PC restarted; B0 leaves 44.7 GiB commit headroom and 17 GiB available. A future need is hypothetical: the State A workload (100+ tabs, 40+ GiB commit) running *simultaneously* with a game, OBS and heavy State D tools (VMs/Docker/large builds). 64 GB support is also unverified (SMBIOS reports a 32 GB maximum) | Defer until Phase 4 (game + OBS commit) and B23 (State D) |
| **Additional SSD** | **Most plausible future upgrade** — only if multi-hour edit-quality recording becomes a real requirement (≈ 4.6 h at 20 Mbps fit now). Free options first: disable hibernation (+12.7 GiB, admin, your decision); archive/move recordings yourself | Convenience now; necessity not demonstrated |
| Improved cooling | No evidence (GPU 39 °C idle; CPU package temperature unknown) | Defer to Phase 9/10 |
| Ethernet | Physical reach unknown (deferred user check). Not needed for Phases 3–5. Wi-Fi link healthy (0 errors) but on a new band; stability under load untested | Defer to Phase 6 / B13 |
| Webcam / mic / monitors / capture card / streaming PC | No evidence of need | Not justified |

## 12. Background-state plan — States A–D and the moderate State B

### 12.1 State A (everyday) — no repeat needed
The 15:52 and 16:40 samples already characterize State A (commit exhaustion driven by Chrome's 43–45 GiB of private bytes, plus paging bursts). Reopening that workload would answer no new question and would recreate memory pressure. A distinct, low-effort question remains — **does commit re-accumulate over days of normal use?** — answerable later with a single `check-config.ps1` spot check, not a benchmark. B1 is retained in the catalogue, unscheduled.

### 12.2 State B (moderate streaming) — split into two parts
1. **B2-pre — moderately optimized browser-and-background state *without* OBS** (Phase 2, optional; instructions below). Useful **only if it differs from B0**, i.e., if you will run Spotify and/or streaming dashboards and chat pop-outs while streaming. Its cost will be **underestimated**: dashboards and chat stay quiet while you are offline (no live preview video, no chat traffic).
2. **Full State B — OBS-enabled production state** (OBS open with scenes/sources configured, idle) → **deferred to Phase 3**, after OBS configuration. Measuring "State B" before OBS exists would be incomplete and is **not** labelled representative.

**Exact instructions for B2-pre** (please do these yourself; I will not open or close anything):
1. **Keep running:** everything that auto-started (Epic Games Launcher — needed for Fortnite; OneDrive; Google Drive; Creative Cloud; Copilot; OMEN background and Light Studio; NVIDIA). Keep **OMEN Gaming Hub open** (its CPU-temperature readout is the planned Phase 4 fallback). Keep Windows Terminal / Claude Code open.
2. **Close:** Snipping Tool, Windows Settings, Notepad (if you keep any of them, say so).
3. **Chrome — at most ~10 tabs in total, only what you would keep open while streaming:**
   - Twitch Stream Manager and/or YouTube Studio (Go Live / Live Control Room) — **only if you are already signed in**; do not sign in just for this test.
   - Up to 2 chat pop-outs (Twitch, YouTube) — same condition.
   - 1–3 reference tabs (e.g., these instructions, OBS docs).
   - Close tabs you won't use during a stream, especially any tab playing video or animation (Chrome is currently rendering continuously — Shift+Esc in Chrome shows which tab).
   - **Do not start any stream, preview or video playback.**
4. **Music — only if you plan to use music during streams:** open Spotify and play a playlist at normal volume through your headphones. Otherwise leave Spotify closed. (Copyrighted music on stream carries DMCA risk on Twitch and YouTube; this step is only for the resource measurement.)
5. **Communication:** Discord is not installed → nothing to add. Keep Slack, Teams, Chime, WhatsApp and Zoom closed.
6. **Do not open** OBS, any game, the Camera app, or anything that uses the webcam or microphone.
7. **Cloud sync:** leave as is. Pausing OneDrive/Google Drive barely changes an idle sample; it matters for upload bandwidth during real live streams.
8. Wait ~1 minute, then reply: **"State B-pre ready"** with the open dashboards/chats (names only, no URLs), the approximate total tab count, and whether Spotify is playing.
9. **After sending that message, leave the keyboard and mouse untouched for about 3 minutes**, until my next message appears. That gives an unattended sample; B0 was attended, and I will account for the difference.

**If you won't use Spotify, and dashboards/chats aren't relevant yet, reply "skip B2-pre".** I will then finish Phase 2 (Phase 3 checklist) without another sample. B2-pre would otherwise largely duplicate B0.

### 12.3 State C (maximum performance) — partial overlap with B0; desktop sample not needed now
B0 differs from State C mainly by Chrome (2.1 % CPU, 2.0 GiB resident, 2.8 GiB commit), OMEN Light Studio (2.0 %, 0.5 / 0.6 GiB), Creative Cloud (0.8 GiB commit), Copilot (0.5 GiB commit) and the utility windows. Removing them all is estimated at ≈ 4 % CPU, ≈ 2.9 GiB resident and ≈ 5 GiB commit [EST, from B0 per-process data]. Because B0 already has very large headroom, a desktop State C sample would add little. **State C's real question is whether trimming changes game performance** — test it **under game load** (State B vs C, same Fortnite route) in Phase 4b/9. Retained, deferred.

### 12.4 State D (coding / content creation) — retained, deferred to B23.

## 13. Readiness

**Phase 3 — OBS configuration: READY.**
- Security: OK.
- OBS: untouched and never launched (clean first-run).
- Resources: ample headroom.
- Devices: C310 and Yeti present.
- Displays: routing known.
- GPU ceiling: 140 W.
- AC: online.

**Phase 4 — first controlled Fortnite + local recording benchmark: NOT YET.** Prerequisites:
1. Phase 3 complete: OBS encoders listed (NVENC H.264/HEVC/AV1), scenes and sources configured, recording path on C:, Stats dock visible.
2. **Frame-time tool decision before Phase 4**, not after. Intel PresentMon (portable; ETW-based; may need admin or the Performance Log Users group) is required for the 1 %-low and frame-time criteria. Without it, Phase 4 can still measure average FPS (Fortnite counter), OBS render/encode lag, GPU/CPU counters and NVENC — but not 1 % lows. HWiNFO stays optional (CPU temperature/power). The OMEN Gaming Hub readout is the fallback.
3. Fortnite FPS cap and display choice set by you (plan: internal 144 Hz panel, cap 144; or start at 60).
4. Full State B measured in Phase 3 (OBS idle).
5. Free space ≥ 30 GiB reserve plus recording size — currently satisfied.
6. Your explicit Phase 4 authorization.

## 14. Remaining limitations and uncertainties
- CPU package temperature/power, PL1/PL2, throttling, fan RPM — inaccessible [UNVERIFIED].
- OMEN Thermal / SPG / MBD / undervolt / Network Booster — user-confirmed only.
- AC adapter wattage and Ethernet reach — deferred user checks.
- Meaning of Performance Limit Flags = 2 at idle [UNVERIFIED].
- In-Chrome state of the WebAdvisor extension [UNVERIFIED].
- ≈ 5.3 GiB of unexplained free-space consumption (VSS/System Restore unreadable without admin).
- B0 attended (user input) — comparisons with an unattended B2-pre need care.
- Desktop data only: nothing here predicts sustained gaming, encoding, thermal or network behaviour [BENCH].
- Wi-Fi band changed (6 GHz); the earlier speed tests (5 GHz) may not represent the current link.

## 15. Next steps
1. **You:** set up B2-pre per §12.2 and reply "State B-pre ready" — or reply "skip B2-pre".
2. **Auditor (after your reply):** sample B2-pre (unattended, `-Extended`, new evidence tag), compare it with B0, finish this report, and deliver the **Phase 3 OBS setup checklist** (`14-phase3-obs-setup-checklist.md`) — Checkpoint 2.
3. Optional, any time (your actions, not required): check `chrome://extensions` for McAfee WebAdvisor; decide whether OMEN Light Studio needs to run during gaming; review the enabled startup entries (Steam, Riot Client, Roblox, BlueStacks, Slack, Teams, Chime, Bluedot) in Task Manager → Startup apps; read the AC adapter label; check Ethernet reach.

## 16. Pending for Checkpoint 2
- ~~B2-pre measurements and comparison (or "skipped" record).~~ **Skipped by user decision (2026-11-26).**
- Phase 3 OBS setup checklist and the decisions/permissions needed before Phases 3–4.

## 17. Investigation paused — 2026-11-26 (after Checkpoint 1) [USER decision]

- **Completed and saved:**
  - Phase 2 Checkpoint 1.
  - Post-reboot verification (security, McAfee, configuration).
  - The B0 measurement (`evidence/2026-11-26_post-reboot-clean/`).
- **B0's nature:** an **attended** desktop baseline (user input during the window), not a strictly idle baseline.
- **B2-pre:** the user chose to **skip** it. **The full OBS-enabled State B measurement remains in scope** (end of Phase 3).
- **Still pending:** Checkpoint 2 and the formal Phase 3 checklist `14-phase3-obs-setup-checklist.md` (not yet created).
- **Tonight:** the user is temporarily switching to a simplified, practical streaming setup. **The comprehensive investigation (all original phases and applicable B0–B25 benchmarks) is paused, not cancelled or reduced.**
- **Deferred considerations.** None of these is authorization to make changes:
  - McAfee WebAdvisor Chrome extension registration: check in `chrome://extensions`.
  - OMEN Light Studio's impact during gaming and streaming (State C comparison).
  - Disabling hibernation to recover 12.7 GiB. Needs explicit approval and admin.
  - Unnecessary startup entries: Steam, Riot Client, Roblox, BlueStacks, Slack, Teams, Chime, Bluedot, NI Registration Wizard.
  - Storage: ≈ 38.8 GiB usable with the 30 GiB reserve; ≈ 5.3 GiB unexplained consumption; the additional-SSD question.
  - AC adapter wattage and Ethernet reach (non-blocking).
  - PresentMon / frame-time tool decision **before** Phase 4.
  - Wi-Fi band change to 6 GHz: record band, channel and RSSI before network tests.
  - HP App Helper crash: watch for recurrence.
  - Performance Limit Flags meaning.
  - CPU package telemetry (HWiNFO optional).
  - All other unresolved items in §14 and in reports 01–12.
- **Resumption:** `RESUME-FULL-INVESTIGATION.md` (workspace root) holds the ready-to-paste prompt for a fresh session.
- **During the pause (2026-11-26 evening):** see `tonight-stream-notes.txt` (workspace root). It covers an **informal** local Fortnite recording and a short Twitch livestream, both user-run, and records that the user enabled OBS's persistent "Run this program as an administrator" compatibility setting. Actual elevated process status was **not** verified. These are user-reported and screenshot observations, not formal benchmarks; no phase or benchmark is complete as a result.
