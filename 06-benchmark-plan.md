# 06 — Controlled Benchmark Plan

> **UPDATE 2026-11-26:** The **execution order and phase structure** are superseded by [11-prioritized-benchmark-plan.md](11-prioritized-benchmark-plan.md) (staged Phases 0–10, minimum viable vs expanded paths, detailed Phase 4 protocol). This file remains the complete test catalogue (B0–B25) and acceptance-criteria reference. Additions: log AC/battery discharge and NVIDIA enforced power limit in every test; add Hybrid vs Discrete comparison (reboot required) to Phase 9; OBS install is no longer required (installed).

**Status: design only. Nothing here may run without the user's explicit authorization for that phase.** Order is prioritized so that cheap local tests come before external streaming tests, and single variables are isolated before combinations are expanded.

## 1. Tools

| Tool | Measures | Official source | Install / driver / admin | Anti-cheat considerations | Existing equivalent? |
|---|---|---|---|---|---|
| nvidia-smi (installed) | GPU util, NVENC/NVDEC util, VRAM, clocks, power, temps, throttle reasons, encoder sessions/FPS/latency | NVIDIA driver | None | None | — |
| Windows performance counters (built in) | CPU, per-core, memory/commit/paging, disk, network | Windows | None (some protected-process data needs admin) | None | — |
| `scripts/sample-resources.ps1` (this audit) | Synchronized 2 s sampling | Workspace | None | None | — |
| **OBS Studio** | Stats dock: render lag, encoding lag, network dropped frames, CPU, memory; recording | https://obsproject.com | **Install required** | None | No (not installed) |
| Aitum Vertical / Aitum Multistream (OBS plugins) | Vertical canvas; multi-destination outputs | https://obsproject.com/forum/resources/ (Aitum) | Plugin install | None | No |
| **PresentMon** (Intel, open source; portable console/GUI) | Per-frame times, FPS, 1 % lows, present mode, latency metrics | https://github.com/GameTechDev/PresentMon (Intel GameTechDev) | Portable exe; ETW capture typically needs admin or "Performance Log Users" membership [UNVERIFIED for this build] | ETW-based, no injection — generally compatible with Easy Anti-Cheat titles [UNVERIFIED for Fortnite specifically] | NVIDIA FrameView SDK is present inside NVIDIA app, but standalone logging is not confirmed [UNVERIFIED] |
| NVIDIA FrameView (standalone) | Frame times, FPS, PC latency, power | https://www.nvidia.com/en-us/geforce/technologies/frameview/ | Install | Overlay behavior with anti-cheat [UNVERIFIED] | Partly via NVIDIA app overlay |
| **HWiNFO64 portable** | CPU package temp/power, PL1/PL2, per-core clocks, throttling flags, SSD temp, fans (if exposed by OMEN EC) | https://www.hwinfo.com | Portable; loads a kernel driver; may prompt for admin | Generally tolerated; Riot Vanguard may block some drivers [UNVERIFIED] | No accessible equivalent for CPU temps |
| Twitch Inspector / bandwidth test | Ingest stability, bitrate consistency | https://inspector.twitch.tv | Account login; bandwidth-test mode (append `?bandwidthtest=true` to stream key) **to be verified** before use | — | — |
| Ookla/Cloudflare speed test | Throughput, latency, jitter, loss | speedtest.net / speed.cloudflare.com | Browser | — | — |
| Windows Sound Recorder or OBS recording of mic | Noise floor, clipping | Built-in / OBS | None / OBS | — | — |
| Avoid: RivaTuner Statistics Server overlays | Injects into games | — | — | Higher anti-cheat risk | Use PresentMon instead |

## 2. Acceptance criteria (evaluation thresholds)

| Metric | Pass | Marginal | Fail |
|---|---|---|---|
| Avg FPS (capped tests) | ≥ 98 % of cap | 90–98 % | < 90 % |
| 1 % low FPS | ≥ 75 % of average | 60–75 % | < 60 % |
| Frame-time consistency | p99 ≤ 2× median; no spikes > 50 ms per minute | occasional 50–100 ms | repeated > 100 ms |
| Input/PC latency (Reflex/FrameView where available) | Increase with OBS ≤ 5 ms vs gaming-only | 5–10 ms | > 10 ms |
| OBS rendering lag (frames missed) | < 0.1 % | 0.1–0.5 % | > 0.5 % |
| OBS encoding lag (skipped frames) | < 0.1 % | 0.1–0.5 % | > 0.5 % |
| Network dropped frames | < 0.1 % | 0.1–1 % | > 1 % |
| NVENC utilization (sustained) | < 70 % | 70–85 % | > 85 % or skipped frames |
| GPU temperature | No HW thermal slowdown; < 85 °C sustained | 85–87 °C | Thermal slowdown active |
| CPU package temperature (HWiNFO) | < 90 °C sustained, no PROCHOT | 90–95 °C | Throttling flags |
| Power throttling | Clocks stable after 20 min (≤ 5 % drop) | 5–10 % | > 10 % |
| CPU utilization | No core pinned at 100 % with frame drops | — | Game thread saturation + drops |
| VRAM | ≤ 7.2 GB used | 7.2–7.8 GB | ≥ 7.8 GB / stutter |
| Commit | ≤ 80 % of limit | 80–90 % | > 90 % or pagefile growth |
| Hard-fault reads during play | < 50/s average, no sustained bursts | 50–200/s | > 200/s with stutter |
| Disk write (recording) | Sustained ≥ 5× recording bitrate, queue < 1 | — | Recording stalls |
| Upload (stream) | Bitrate stable ±5 %, ≤ budget tier | ±10 % | Bitrate drops/reconnects |
| Latency / jitter / loss (during stream) | ≤ 40 ms / ≤ 15 ms / 0 % | ≤ 80 ms / ≤ 30 ms / < 0.5 % | worse |
| Audio peaks | −12 to −6 dBFS speech peaks, never > −1 dBFS | −3 dBFS | Clipping |
| Mic noise floor (raw, fans at gaming load) | ≤ −60 dBFS | −60 to −50 | > −50 dBFS |
| Mic noise floor (after suppression) | ≤ −70 dBFS without artifacts | audible artifacts | — |
| Sustained session (2–4 h) | All above hold for full duration | degradation < 10 % | crashes/reconnects |

## 3. Prioritized test matrix

Legend — Auth: **L** local-only (needs approval for the session), **T** needs tool download/install approval, **A** admin approval, **M** mic/camera activation approval, **N** external network test approval, **S** test broadcast approval. User participation: **P** = user plays/operates.

| ID | Priority | Test | Auth | User | Duration |
|---|---|---|---|---|---|
| B0 | 1 | Idle baseline after reboot (State C-like) | L | Reboot | 2 min sampling |
| B1 | 1 | State A everyday baseline (repeat) | L | Normal use | 2–5 min |
| B2 | 1 | State B moderate baseline | L | User closes apps | 2–5 min |
| B3 | 1 | State C max-performance baseline | L | User closes apps | 2–5 min |
| B4 | 1 | Fortnite gaming-only (balanced, cap 60, external) | L + T (PresentMon) | P | 3 × 5 min replay or Creative map route |
| B5 | 1 | Fortnite competitive (internal 144 Hz, cap 144) gaming-only | L + T | P | 3 × 5 min |
| B6 | 2 | Install OBS; B4/B5 + OBS scene rendering, no encode | T | P | 5 min each |
| B7 | 2 | B4 + local recording only: NVENC H.264 6 Mbps, then HEVC CQ20, then AV1 CQ20 | T | P | 5 min each |
| B8 | 2 | Multi-encode stress, local only: record + 2–4 simultaneous local "fake" outputs (record to file) | T | P | 10 min |
| B9 | 2 | Balanced vs Performance OMEN mode (repeat B7 best config) | L (user switches mode) | P | 20 min each |
| B10 | 2 | Sustained thermal: 60 min gaming + recording, Performance mode | T (+HWiNFO) | P | 60 min |
| B11 | 3 | Wi-Fi network baseline under typical evening household load (speed tests ×3, 15 min apart) | N | Household normal | ~1 h window |
| B12 | 3 | Wi-Fi under heavier household load (others streaming video) | N | Coordination | 30 min |
| B13 | 3 | Ethernet comparison (laptop port and/or dock port) — same tests as B11 | N | Cable | 1 h |
| B14 | 3 | Twitch ingest test via bandwidth-test mode / Inspector (no public broadcast) | S | Account | 15 min |
| B15 | 3 | YouTube unlisted test stream (verify unlisted behavior first) | S | Account | 15 min |
| B16 | 4 | Twitch EB test (bandwidth test mode if supported) | S + T | P | 15 min |
| B17 | 4 | Dual-platform (Twitch + YouTube) shared encode vs separate encodes | S + T | P | 20 min each |
| B18 | 4 | Horizontal + vertical (Aitum Vertical) local recording first, then stream | T (+S) | P | 15 min |
| B19 | 4 | Minecraft Java vanilla (RD 12/20/29) and, if approved, Sodium + Iris shaders (light/medium/heavy) | L (+T for mods) | P | 5 min per config |
| B20 | 4 | Minecraft Bedrock (if installed with approval), RTX/Vibrant Visuals | T | P | 5 min |
| B21 | 5 | Production overhead: minimal → moderate → feature-rich scenes (browser sources, webcam, background removal) | T + M | P | 10 min each |
| B22 | 5 | Audio: fan noise and mic noise floor (Balanced vs Performance; current vs alternative placement; cardioid; suppression off/RNNoise/NVIDIA Broadcast) | M (+T for Broadcast) | P | 30–45 min |
| B23 | 5 | Coding/AI-agent workload while streaming/recording (State D) | L (+S) | P | 20 min |
| B24 | 5 | Music-production stream (after DAW chosen) | T + M | P | 20 min |
| B25 | 6 | Sustained 2–4 h full session with the chosen profile | S + T | P | 2–4 h |

Built-in vs external display (B5 vs B4) and dock vs direct connection (only if user wishes; expected no change) are folded into B4/B5.

## 4. Test specifications (representative detail)

### B0–B3 Background-state baselines
- **Objective:** measure realistic RAM/commit/CPU recovery for States A–C (validates [03](03-background-process-analysis.md) estimates).
- **Prereqs:** user saves work; for B0, reboot.
- **Config:** current power mode; displays as-is; Wi-Fi.
- **Variables changed:** set of open apps. **Held constant:** power mode, displays, network, time of day.
- **Metrics:** commit %, available MB, private WS by process, hard faults, CPU, VRAM.
- **Acceptance:** State B commit ≤ 60 %, available ≥ 10 GB; State C commit ≤ 50 %.
- **Safety:** none (read-only). **User:** closes/opens apps. **Tools:** existing. **Auth:** local session approval.

### B4/B5 Gaming-only baselines (Fortnite)
- **Objective:** establish FPS, 1 % lows, frame times, latency, GPU/CPU load, temps without OBS.
- **Prereqs:** State B; PresentMon approved; repeatable route (Creative map or replay).
- **Config:** B4 = current DX12 balanced, cap 60, external monitor; B5 = Performance mode or DX12 Low, cap 144, internal panel, Reflex On.
- **Variables:** display/route, cap, renderer. **Constant:** power mode, background state.
- **Metrics:** PresentMon frame times; nvidia-smi 1 s; counters 2 s; HWiNFO if approved.
- **Expected value:** reference for OBS overhead; tells whether Optimus copy costs measurable FPS/latency.
- **Acceptance:** criteria table.
- **Safety:** normal gameplay; no injection; no file edits. **User:** plays.

### B6–B8 OBS rendering and encoding (local only)
- **Objective:** isolate OBS compositing cost, then per-codec encode cost, then multi-encode capacity — **without any external streaming**.
- **Config:** canvas 1080p60; outputs to local files only (B8 uses multiple recording outputs/plugins to emulate 2–4 stream encodes).
- **Variables:** codec (H.264/HEVC/AV1), preset (P4/P5/P6), number of encodes, QuickSync as second encoder. **Constant:** game settings from B4.
- **Metrics:** OBS render/encode lag, NVENC util, encoder session count/FPS/latency (nvidia-smi), GPU util, FPS impact vs B4.
- **Acceptance:** encoding lag < 0.1 %, NVENC < 70 %, FPS drop vs B4 ≤ 5 %.
- **Diagnostic value:** determines the real NVENC ceiling and the value of QuickSync offload.

### B9/B10 Power mode and sustained thermals
- **Objective:** compare Balanced vs Performance (FPS, clocks, GPU power within 115–140 W, temps, throttle reasons, fan noise proxy), then 60 min sustained.
- **Prereqs:** user switches OMEN mode (system change by the user, with approval); HWiNFO for CPU data.
- **Metrics:** GPU power/clock/temp/throttle reasons each 1 s; CPU package temp/power; FPS drift over time.
- **Acceptance:** ≤ 5 % clock/FPS decline from minute 5 to minute 60; no HW thermal slowdown.
- **Safety:** monitor temps; stop if GPU hits thermal slowdown repeatedly or CPU > 95 °C.

### B11–B13 Network stability
- **Objective:** measure upload capacity and stability under typical/heavier household load, Wi-Fi vs Ethernet.
- **Method:** 3 speed tests per condition (Ookla + Cloudflare), 15 min apart; in parallel a 15-min ping log to a neutral host (e.g., 1.1.1.1) to measure latency/jitter/loss; record Wi-Fi RSSI/PHY rate each minute (netsh, read-only).
- **Variables:** household load, medium. **Constant:** laptop location, time window.
- **Acceptance:** upload ≥ 1.5× chosen stream budget at the 10th percentile; jitter ≤ 15 ms; loss 0 %.
- **Auth:** N (external tests). **User:** coordinates household load; connects cable.

### B14–B17 Ingest and platform tests
- **Objective:** confirm stable ingest to Twitch/YouTube and EB/multistream behavior.
- **Prereqs:** verify Twitch bandwidth-test behavior (no public broadcast) and YouTube unlisted behavior **before** use; OBS configured by the user or with approval; stream keys entered by the user (never read by the auditor).
- **Metrics:** OBS dropped frames, Twitch Inspector stability, bitrate variance, NVENC load, Wi-Fi metrics.
- **Acceptance:** dropped frames < 0.1 % over 15 min; no reconnects.
- **Note:** Twitch has no fully private broadcast mode; test only via bandwidth-test mode or accept a short public test.

### B18 Vertical
- Local recording of horizontal + vertical canvases first (no streaming), then (if approved) Twitch Dual Format or YouTube dual stream.

### B19/B20 Minecraft
- Vanilla RD 12/20/29 (CPU-bound comparison), heap 4 vs 6 GB (only if user approves editing launcher JVM args), then Sodium/Iris and shader tiers if user approves installing mods. Metrics as B4 plus Java process commit/GC behavior.

### B21 Production overhead
- Add components one at a time: webcam (720p30) → browser alerts → chat → animated overlay → stinger → background removal (OBS plugin vs NVIDIA Broadcast). Requires camera activation approval.

### B22 Audio / fan noise
- **Objective:** quantify fan noise in the mic and the effect of free adjustments.
- **Steps:** (1) room silence reference; (2) laptop idle, Balanced; (3) Fortnite load, Balanced; (4) same, Performance; (5) repeat 3–4 with alternative placement (mic 4–8 in from mouth, laptop behind mic, lower gain), cardioid confirmed on the knob; (6) RNNoise vs NVIDIA Broadcast (if installed) vs Blue VO!CE.
- **Metrics:** noise floor dBFS (silence segments), speech peak dBFS, clipping count, subjective artifact check, CPU/GPU cost of each suppression.
- **Requires:** microphone activation approval (M); recordings stay local and are deleted on request.

### B23 Coding / AI-agent workload
- Stream/record a coding session while an agent runs builds/tests locally; measure CPU spikes and OBS lag. Requires no game.

### B25 Sustained full session
- Chosen profile, 2–4 h, with periodic checkpoints (every 15 min) of all metrics and recording file integrity.

## 5. Recommended execution order
1. **B0–B3** (no tools needed) → 2. approve **PresentMon** (+ optionally HWiNFO) → **B4–B5** → 3. approve **OBS install** → **B6–B8** (local only) → 4. **B9–B10** (power/thermal) → 5. **B22** audio (mic approval) → 6. **B11–B13** network (external tests approval; Ethernet if available) → 7. **B14–B17** ingest/platform tests (broadcast approval) → 8. **B18–B21, B23–B24** as interest dictates → 9. **B25** sustained session.

## 6. Approvals needed (summary)
| Approval | Needed for |
|---|---|
| Download/run PresentMon (portable) | B4+, frame-time metrics |
| Download/run HWiNFO64 portable (kernel driver) | CPU temps/power/throttling, SSD temp, fans |
| Admin elevation (read-only HP BIOS WMI query `Get-CimInstance -Namespace root\HP\InstrumentedBIOS -ClassName HP_BIOSEnumeration`) | MUX/graphics mode and OMEN BIOS settings (alternative: user looks in OMEN Gaming Hub) |
| Install OBS Studio (+ Aitum plugins) | B6+ |
| User changes OMEN performance mode | B9 |
| External speed/ping tests | B11–B13 |
| Twitch bandwidth-test / YouTube unlisted broadcasts | B14–B17, B25 |
| Microphone / webcam activation | B21, B22 |
| Minecraft mods/loaders, Bedrock install | B19–B20 |
