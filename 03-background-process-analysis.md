# 03 — Background Process and Memory-Pressure Analysis

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

Measurement window: **2026-11-26 15:52:43 → 15:54:46 (122.7 s)**, 60 samples at 2 s, synchronized system counters + nvidia-smi; per-process CPU-time deltas and memory snapshots at start/end. Script: `scripts/sample-resources.ps1`. Raw data: `evidence/timeseries.csv`, `evidence/process-grouped.csv`, `evidence/process-end.csv`.

> **UPDATE 2026-11-26 16:40 (pre-reboot transitional state)** — a second 122.4 s sample is in [08-pre-reboot-update.md §7](08-pre-reboot-update.md) (`evidence/2026-11-26_pre-reboot/`). Summary: commit 90.0 % (72.1/80.1 GB, down from 95.5 %), available 4.97 GB, free list ~33 MB, **page reads avg 1,146/s (max 9,138/s)** — paging much more active than at 15:52; Chrome 142 processes, 11.3 GB private WS, 44.9 GB private bytes; one renderer 11.3 GB and the GPU process 8.25 GB private bytes. **McAfee section §5 below is the original configuration;** McAfee is now uninstalled pending restart (processes gone; Defender active). The analysis below is retained as the original-audit record.

> **UPDATE 2026-11-26 18:50 (post-reboot B0, Phase 2 — full detail in [13-post-reboot-baseline.md](13-post-reboot-baseline.md)).** 121.8 s extended sample, `evidence/2026-11-26_post-reboot-clean/`; attended desktop with trimmed Chrome; 1024-based units.
> - **Commit:** **29.3 %** (18.55 of 63.29 GiB); headroom 44.8 GiB.
> - **Memory:** available 16.9 GiB; page reads 5.3/s; page writes 0; pagefile 275 MiB in use; memory compression 166 MiB.
> - **CPU / processes:** 9.6 % avg; 367 processes.
> - **Chrome:** 22 processes; 2,833 MiB private bytes, 1,958 MiB private WS (was 44,862 / 11,338).
> - **Commit accounting (pre-reboot → B0):** −48.6 GiB in total, of which Chrome −41.0 GiB. This is accounting, not single-cause attribution.
> - **Defender:** MsMpEng is now measurable through performance counters: **0.064 % CPU**, 190 MiB private WS, 355 MiB private bytes. McAfee: none.
> - **OMEN Light Studio:** 1.96 % CPU and **~154,000 soft page faults/s (94.5 % of all process faults)** — this explains the 160–210 k/s system page-fault rate seen in every sample.
> - **Method caveat:** private working sets of idle apps were trimmed under the earlier memory pressure. Use private bytes for cross-state comparison.
> - The State B/C/D estimates in §4 below remain estimates. B0 already exceeds the State C commit threshold, and State C is now planned as a game-load comparison.

**State measured = State A (current everyday workload) at desktop.** No game, OBS, recording, or streaming was running. This is *not* representative of gaming/streaming load.

Applications open during the window [MEASURED]: Chrome (135 processes), VS Code (20), R (Rterm ×8), a local database server (8 + agent), Slack, Amazon Chime, Teams, WhatsApp, Snipping Tool, Adobe Creative Cloud helpers, OneDrive, Google Drive, Epic Games Launcher + EOS overlay, Riot Client, RobloxPlayerBeta, BlueStacks Services, Copilot app, OMEN Command Center/Light Studio, McAfee + Defender, VPN client service (VPN not connected), Claude Code (claude ×2) plus its PowerShell diagnostic processes. 607 processes total.

## 1. System-level results (120 s)

| Metric | Avg | Min | Max | P95 |
|---|---|---|---|---|
| CPU % Processor Utility (frequency-scaled) | 18.8 | 12.4 | 33.6 | 28.9 |
| CPU % Processor Time | 12.8 | 4.6 | 27.6 | 23.6 |
| CPU frequency (MHz) | 1,796 | 1,657 | 1,900 | 1,873 |
| Available memory (MB) | 5,436 | 5,301 | 5,606 | 5,550 |
| Committed bytes (GB) | 76.5 | 76.4 | 76.7 | 76.6 |
| Commit limit (GB) | 80.1 | — | — | — |
| **% committed bytes in use** | **95.5** | 95.4 | 95.7 | 95.7 |
| Pages/sec | 329 | 0 | 5,721 | 1,810 |
| Page reads/sec (hard-fault reads) | 76 | 0 | 2,114 | 206 |
| Page writes/sec | 0 | 0 | 0 | 0 |
| Page faults/sec (soft + hard) | 170,586 | 148,956 | 250,084 | 216,290 |
| Standby cache (normal+reserve+core, GB) | ~5.36 | | | |
| Free & zero list (MB) | 341 | 279 | 438 | 410 |
| Modified list (MB) | 115 | 89 | 161 | 160 |
| Pagefile % usage | 20.3 (≈ 8.8 GB of 43 GB) | | | |
| Disk read / write (MB/s) | 1.47 / 1.58 | 0 / 0 | 23.5 / 15.4 | 7.3 / 7.4 |
| Disk idle % | 97.8 | 81.5 | 100 | 100 |
| Network sent / received (KB/s) | 7.2 / 5.2 | | 53.8 / 43.3 | |
| GPU utilization % | 4.3 | 0 | 10 | 9 |
| NVENC / NVDEC utilization % | 0 / 0 | | | |
| VRAM used (MiB) | 2,112 | 2,111 | 2,112 | |
| GPU temp (°C) / power (W) | 46.5 / 5.4 | 46 / 5.2 | 47 / 5.9 | |
| GPU P-state / throttle reason | P8 ×60 / 0x1 (Idle) ×60 | | | |

## 2. Memory-pressure interpretation

**Physical RAM [MEASURED]:** ~26.2 GB in use; 5.4 GB "available", which is almost entirely standby cache (reclaimable) — only ~0.34 GB truly free.

**Commit [MEASURED]:** **95.5 % of the commit limit is committed.** The pagefile is system-managed and has already grown to **43 GB**. When commit approaches the limit, Windows extends the pagefile (consuming SSD free space — only 64.5 GB free) and, if it cannot, applications fail allocations or Windows shows low-memory warnings.

**Paging [MEASURED]:** Hard-fault reads average 76/s with bursts to 2,114/s; page writes were 0 during the window (no active paging-out), meaning memory was already trimmed/compressed before the window. Bursts of hard faults at the desktop indicate that some active pages live in the pagefile/compression store.

**Who holds the commit [MEASURED]:**

| Process group | Count | Working set (sum, MB) | **Private working set (MB)** | **Private bytes / commit (MB)** | Avg CPU % (of 24 threads) |
|---|---|---|---|---|---|
| chrome | 135 | 19,223 | **9,580** | **43,110** | 1.31 |
| Code (VS Code) | 20 | 2,475 | 651 | 2,600 | 0.04 |
| msedgewebview2 | 25 | 1,209 | 372 | 1,453 | 0.07 |
| Rterm (R) | 8 | 481 | 352 | 1,144 | 0.03 |
| claude (Claude Code) | 2 | 455 | 298 | 1,029 | 0.15 |
| dwm | 1 | 458 | 368 | 830 | n/a (protected) |
| Memory Compression | 1 | 769 | 821 | 19 | n/a |
| svchost | 97 | 1,767 | 330 | 662 | n/a (89 protected) |
| LightStudio-background (OMEN RGB) | 1 | 434 | 247 | 530 | **1.88 (highest)** |
| MsMpEng (Defender) | 1 | 352 | 191 | 593 | n/a (protected) |
| powershell (audit sampler/diagnostics) | 3 | 277 | 151 | 233 | 0.06 |
| Creative Cloud (+UI helpers) | 5 | 211 | 150 | 800 | 0.05 |
| Chime / Slack / msedge | 17 | 1,101 | 140 | 933 | ~0 |
| OMEN Command Center bg | 1 | 234 | 63 | 344 | 0.04 |
| EOS overlay + Epic launcher | 6 | ~320 | ~90 | ~260 | 0.23 |
| RobloxPlayerBeta | 1 | — | 34 | — | 0.61 |
| **All processes** | 607 | 38,167 | **15,545** | **62,035** | — |

- Summed working sets (38.2 GB) exceed physical RAM because shared pages are counted repeatedly — confirming the earlier "18.7 GB Chrome" figure overstated Chrome's physical footprint.
- **Private working set is the realistic physical-RAM recovery figure; private bytes are the realistic commit recovery figure.** Kernel/driver commit (the remainder of ~76.5 GB) is not attributable per process here.
- **Chrome holds ~56 % of all system commit (43 GB)** while only 9.6 GB of it is resident. The remainder sits in the pagefile/compression store — this is what drives the 43 GB pagefile and 95.5 % commit.

**Claude Code overhead [MEASURED]:** claude ≈ 0.3 GB private WS / 1.0 GB commit / 0.15 % CPU; audit PowerShell ≈ 0.15 GB / 0.06 % CPU. Small; excluded from "recoverable" totals because it ends when the session ends.

### Reassessment of "RAM is a limiting factor"
- **Partially supported, but for a different reason than first stated.** Physical RAM is not exhausted at the desktop, but **commit is nearly exhausted (95.5 %)** and paging bursts occur. Adding Fortnite (typically several GB of commit and working set [EST]) plus OBS (~0.5–1.5 GB [EST]) on top of State A would force further pagefile growth onto a nearly full SSD and push more of Chrome's memory to disk — a plausible source of stutter and hitching [EST; BENCH required].
- **32 GB is not shown to be insufficient.** The pressure comes from the current workload (mainly Chrome), not from the gaming/streaming workload. A RAM upgrade is **not justified** by current evidence.

## 3. Realistically recoverable resources (estimates, no double counting)

| Action (user-initiated, normal app exit) | Physical RAM recovered [EST] | Commit recovered [EST] | CPU recovered [EST] | Notes |
|---|---|---|---|---|
| Reduce Chrome from ~135 processes to ~5–10 tabs (+ dashboards) | **~6–8 GB** | **~35–40 GB** | ~1 % | Largest single lever. Chrome Memory Saver could also help (setting change — needs approval) |
| Close Chrome entirely | ~9.5 GB | ~43 GB | ~1.3 % | Loses dashboard/chat tabs |
| Close VS Code (when not coding) | ~0.65 GB | ~2.6 GB | ~0 idle | Keep in State D |
| Close R sessions (Rterm ×8) | ~0.35 GB | ~1.1 GB | ~0 | Check for unsaved work |
| Stop the local database server (if not needed) | ~0.1 GB | ~0.1 GB | ~0 | Service — would be a configuration change; user decision |
| Close Slack, Chime, Teams, WhatsApp, Zoom | ~0.25 GB | ~1.3 GB | ~0 | Notification sounds also a stream risk |
| Close Roblox, BlueStacks Services, Riot Client, Epic (when not needed) | ~0.2 GB | ~0.5 GB | ~0.8 % | Epic needed to launch Fortnite |
| Close Creative Cloud helpers | ~0.15 GB | ~0.8 GB | ~0.05 % | |
| OMEN Light Studio background | ~0.25 GB | ~0.5 GB | **~1.9 %** | Top idle CPU consumer; RGB only |
| Pause OneDrive / Google Drive sync | ~0.15 GB | ~0.3 GB | variable | Main benefit is **upload bandwidth**, not RAM |

These are estimates from private working set / private bytes; actual recovery depends on shared pages and what reloads. Verify in benchmark B2/B3 ([06-benchmark-plan.md](06-benchmark-plan.md)).

## 4. Operating states

| State | Contents | CPU (desktop) | Physical RAM available | Commit | VRAM before game | Gaming/streaming risk |
|---|---|---|---|---|---|---|
| **A — current everyday** | As measured | 12.8 % avg [MEASURED] | 5.4 GB [MEASURED] | 95.5 % [MEASURED] | 2.1 GB [MEASURED] | **Elevated**: commit exhaustion, pagefile growth, hard-fault stutter [EST] |
| **B — moderate** | OBS, Spotify, 5–10 Chrome tabs, Epic, NVIDIA/HP/network/security services; close dev tools, chat apps, Roblox/BlueStacks/Riot; pause sync | ~10–11 % [EST] | **~12–14 GB** [EST] | **~45–55 %** [EST] | ~1.6–1.9 GB [EST] | Low [EST] |
| **C — maximum performance** | B minus Chrome (or 1–2 tabs), Spotify, Light Studio, Creative Cloud; keep Defender, NVIDIA, audio, OMEN Command Center | ~9 % [EST] | **~14–16 GB** [EST] | **~40–45 %** [EST] | ~1.4–1.7 GB [EST] | Lowest [EST] |
| **D — coding / content creation** | B + VS Code, Claude Code, Codex, R, a local database server, WSL as needed, Premiere for editing (not while gaming) | idle ~11 %; **active builds/tests/agents executing locally can use several cores** [EST] | ~10–12 GB [EST] | ~55–65 % [EST] | ~1.8–2.0 GB [EST] | Low for non-gaming streams; moderate if heavy local builds run during a game stream [EST] |

Discord is listed in the user's intended State B but **is not installed** [MEASURED]; its typical footprint (~0.3–0.6 GB, small CPU, plus GPU for screen share) is an [EST] to be validated.

**Idle vs active applications:** All dev and AI tools were idle in this window (≤0.15 % CPU). AI coding agents perform inference remotely; their local cost comes from the commands they execute (builds, tests, package installs, indexing), which can briefly saturate multiple cores and disk. During a gaming stream that matters; during a coding stream (no game) the 16-core CPU and idle GPU leave substantial headroom [EST].

## 5. Security software findings

| Question | Finding | Label |
|---|---|---|
| Registered AV provider (Security Center) | **Only "Windows Defender"** is registered; state enabled, signatures up to date | [MEASURED] |
| Defender mode | **AMRunningMode = Normal (active)**, real-time, on-access, behavior monitoring, IOAV, network inspection all enabled; tamper protection on | [MEASURED] |
| Defender scans | Last quick scan 2026-11-24 23:17; no full scan recorded; scheduled daily 02:00, scan-only-if-idle on, avg CPU load factor 50 % | [MEASURED] |
| McAfee installed | McAfee Total Protection 16.0 R48 + WebAdvisor | [MEASURED] |
| McAfee services | Running: McAPExe, mccspsvc, PEFService, mfemms, mfevtp, WebAdvisor; stopped: Module Core (disabled), Firewall Core, Activation | [MEASURED] |
| McAfee real-time scanning | **Not registered with Security Center as an AV provider** → McAfee is very likely *not* the active real-time AV (an active third-party AV normally registers and pushes Defender to passive). Actual McAfee scanning state **UNVERIFIED** | [MEASURED registration / EST interpretation] |
| Dual real-time scanning | **No evidence.** Earlier claim ("both doing real-time scanning") was **incorrect as stated** | — |
| Resource use | McAfee processes ≈ 0.1–0.15 GB private WS total, ~0 % CPU; Defender ≈ 0.19 GB private WS, CPU not readable (protected) | [MEASURED] |
| Meaningful performance issue? | **Not demonstrated.** Overhead is small at idle; disk-scanning contention during recording is possible but unmeasured [BENCH] | |

Options (no action taken): if the McAfee subscription is inactive, uninstalling it through Windows Settings would remove redundant services while Defender continues protecting. Defender exclusions for recording folders are **not recommended** without evidence and explicit approval.

## 6. Applications and services that should not be closed

Windows core (csrss, wininit, services, lsass, svchost, dwm, explorer, Secure System, Registry, Memory Compression), Defender (MsMpEng, MDCoreSvc, SecurityHealthService), NVIDIA Display Container / nvcontainer, Intel and Realtek audio services, Intel SST, NVIDIA HD Audio, OMEN Command Center (performance/thermal profile), Logitech G HUB (if Blue VO!CE or G915 features are used), Wi-Fi/network services, Riot Vanguard (removing it breaks VALORANT; it is a boot driver — no action).

## 7. Optional optimizations (all require the user's action/approval; none performed)

1. Trim Chrome tabs before streaming (largest effect). Consider Chrome Memory Saver.
2. Close idle chat/dev apps; pause OneDrive/Google Drive during streams.
3. Exit OMEN Light Studio background if RGB control is not needed while streaming (~1.9 % CPU).
4. Review startup apps (Steam, Riot Client, Roblox, BlueStacks Services, Slack, Chime, Teams, NI Registration Wizard) to reduce boot-time commit.
5. After reducing commit, a reboot lets the system-managed pagefile shrink, returning SSD space.
6. Decide on McAfee (keep vs uninstall) — security decision, user's call.
