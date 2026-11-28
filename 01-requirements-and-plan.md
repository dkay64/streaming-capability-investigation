# 01 — Requirements and Investigation Plan

**Status:** Persistent source of truth for the streaming audit. If conversation context is compacted, reread this file, `00-initial-diagnostics.txt`, and existing reports before continuing.
**Created:** 2026-11-26. **Governs:** Parts A–G of the user's requirements; Part E/F/G take precedence over earlier instructions where they conflict.
**Preserve:** `00-initial-diagnostics.txt` must not be modified.

> *Redacted for publication (2026-11-27):* the ISP name, speed-test server locations and household device counts are withheld in this copy (§2 #12, §4). VPN, remote-access, web-server and database software are named by category only. The unredacted original is kept locally under `private/originals/` (not published). See `docs/PUBLIC-RELEASE-NOTES.md`.

Labels used throughout the audit:
`[MEASURED]` directly measured on this PC · `[USER]` user-provided observation · `[SPEC]` verified hardware spec · `[DOC]` official documentation · `[EST]` calculated estimate · `[ASSUMED]` assumption · `[UNVERIFIED]` not yet verified · `[BENCH]` requires later benchmark.

---

## 1. Objective

Determine the **maximum practical** gaming, livestreaming, multistreaming, local recording, and content creation capabilities of the user's **existing** computer, considering its exact hardware, software, physical setup, network connection, and current foreground/background workloads — without unnecessary hardware purchases. The user is exploring options: **evaluate all reasonable scenarios**; do not collapse undecided preferences into fixed requirements.

## 2. Answers to the 14 initial clarification questions (as refined in Parts A–E)

| # | Topic | User answer | Status |
|---|---|---|---|
| 1 | Games / content | Fortnite; Minecraft Java (vanilla, Sodium, modded, shaders); Minecraft Bedrock; other demanding PC games; non-gaming: Just Chatting, coding, music production, tutorials, screen sharing | Confirmed scope |
| 2 | Game resolution / quality / FPS | Evaluate all: competitive/min-latency, max quality, balanced; 1080p/1440p/4K where feasible; 60/120/144+ FPS. Distinguish game vs stream resolution/FPS | Undecided → evaluate all |
| 3 | Priority | Evaluate max gaming perf, max stream quality, balanced — separately | Undecided → evaluate all |
| 4 | Platforms | Twitch + YouTube Live (equal primary); Kick, TikTok Live, others secondary. **Twitch: neither Affiliate nor Partner** | Confirmed |
| 5 | Single vs multi | Evaluate single, Twitch+YouTube, 3+, shared encode vs separate encoders/codecs/resolutions/bitrates | Evaluate all |
| 6 | Vertical | Evaluate horizontal-only baseline, live horizontal+vertical, vertical clips from recordings | Evaluate all |
| 7 | Recording | Evaluate none / same-quality / higher-quality / standalone recording. Retention undecided; estimate capacity from actual free space with reserve | Evaluate all |
| 8 | Production | Webcam, Yeti mic, background blur/removal, noise suppression, alerts/overlays, chat, Discord, browser sources, screen capture, music, scenes/transitions. Minimal vs feature-rich | Undecided → evaluate |
| 9 | Software | **OBS Studio preferred**; detect installed alternatives (Streamlabs, NVIDIA App/ShadowPlay, etc.); do not install | Confirmed |
| 10 | Background apps | States A (current), B (moderate), C (max-perf), D (coding/content creation). Retain functionality; no auto-closing | Confirmed method |
| 11 | Laptop / physical | HP OMEN 17; plugged in while gaming/streaming/recording (verify AC); OMEN mode unknown (determine if possible); built-in cooling only, no pad/stand; displays: internal + external #1 via HDMI to ThinkPad dock + external #2 via DisplayPort to same dock; monitor models/capabilities unknown; gaming display undecided; MUX/Advanced Optimus unknown | Confirmed setup, details to verify |
| 12 | Internet | Home cable ISP (name withheld); advertised 1,000 Mbps down, upload unknown; Wi-Fi currently; Ethernet availability unknown (user to confirm physical access); shared household | Confirmed |
| 13 | Cloud multistreaming | Prefer free/cost-effective; paid acceptable only if substantially justified; compare local plugins, free/paid cloud, Enhanced Broadcasting, hybrids | Confirmed |
| 14 | Hardware budget | Prefer no purchases; consider only if measurements/benchmarks demonstrate meaningful benefit | Confirmed |

## 3. Confirmed setup (user-provided `[USER]` and previously measured `[MEASURED]`)

**Hardware (from 00-initial-diagnostics.txt, to be reverified where time-sensitive):** OMEN by HP Laptop 17-cm2xxx; i7-13700HX (16C/24T); 32 GB DDR5-4800 (2×16 GB); RTX 4070 Laptop GPU 8 GB, driver 610.91; Intel UHD Graphics; KIOXIA 1 TB NVMe (65 GB free on C:); Intel Wi-Fi 6E AX211; Realtek GbE (present, not connected); BIOS F.08; Windows 11 Home build 26300.

**Displays `[USER]`:** internal laptop panel; primary external monitor via HDMI → ThinkPad dock; secondary external monitor via DisplayPort → same dock; dock → laptop. Models, native resolutions, refresh rates unknown. Prior dxdiag reported only two display modes (1080p144 on iGPU, 1080p~60 on NVIDIA) — **conflict to reconcile**.

**Audio / video `[USER]`:** closed-back headphones; black Blue Yeti USB mic, ~2–3 ft (possibly less) from laptop, <1 ft from mouth, gain dial ~12 o'clock (approximate; pattern unknown); Logitech 720p webcam connected (model unknown).

**Cooling `[USER]`:** built-in only.

## 4. Network results `[USER]` and limitations

Both tests run on **this laptop**, over **Wi-Fi**, 2026-11-26 ~3:31–3:32 PM local, during **lighter-than-usual household usage**.

| Test | Down | Up | Idle lat. | Loaded lat. (down/up) | Jitter (idle/down/up) | Loss |
|---|---|---|---|---|---|---|
| Ookla (nearby server; location withheld) | 473.06 | 41.03 | 13 ms | 49 / 25 ms | — | — |
| Cloudflare (nearby server; location withheld; IPv6) | 477 | 40.4 | 17 ms | 19.5 / 29 ms | 9.59 / 13.2 / 20.1 ms | 0% |
| Average | 475.03 | 40.72 | | | | |

The ISP's app listed the household's connected and offline devices (counts withheld in this copy).

Limitations: two short tests; light household load; not to ingest servers; do **not** treat 40.72 Mbps as guaranteed sustained capacity; do not assume connected devices are active or that the ISP's mobile devices use home internet. Use conservative / moderate / aggressive bandwidth budgets. No further external tests without explicit approval.

## 5. Workloads and scenarios to evaluate

- **Gaming:** Fortnite (Performance mode, DX11, DX12, competitive/balanced/High/Epic, Nanite, Lumen, HW RT, DLSS modes, frame gen only if officially supported, Reflex, native vs upscaled, uncapped/60/120/144+ caps, 1080p/1440p/4K); Minecraft Java (vanilla, Sodium, modded, light/medium/heavy shaders, render/simulation distances, texture packs, Java heap sizes, CPU- vs GPU-bound) and Bedrock (incl. RTX ray tracing where supported); other demanding games.
- **Streaming output:** 720p/936p/1080p/1440p/4K; 30/60 FPS (higher only if officially supported). Distinguish native game res, internal render res, upscaled res, OBS canvas, OBS output, recording res, ingest res, viewer playback res.
- **Encoders:** NVENC H.264/HEVC/AV1; QuickSync H.264/HEVC (AV1 only if HW supported); x264. Verify support, NVENC generation, engine count, session limits.
- **Platforms:** Twitch, YouTube, Kick, TikTok Live, others; single, dual, 3+, vertical+horizontal, shared vs separate encodes, Enhanced Broadcasting, cloud relays, hybrids.
- **Recording:** none / same-quality / higher-quality / standalone; codecs, bitrates, storage per hour, separate audio tracks; physical vs cloud-backed storage (G: is Google Drive, not an SSD).
- **Production:** minimal / moderate / feature-rich OBS setups.
- **Background states:** A current everyday; B moderate (OBS, Discord, Spotify, ~5–10 Chrome tabs illustrative, needed launchers, NVIDIA/HP/network/security services); C max-performance; D coding/content creation (VS Code, Claude Code, Codex, ChatGPT, other AI agents, Chrome, Discord, Spotify, R, a local database server, WSL/Docker/VMs, DAWs). Distinguish idle vs active, remote inference vs local execution.
- **Power/thermal:** Balanced vs Performance (gaming perf, encoding, temps, fans, power, clocks, thermal/power throttling); CPU/GPU power limits, TGP, Dynamic Boost, power sharing; 2–4 h sessions. Do not assume desktop RTX 4070 parity; do not infer headroom from idle.
- **Audio:** fan noise pickup vs placement/gain/pattern; noise suppression (RNNoise, Speex, NVIDIA Broadcast), gates/expanders, compression/limiting, monitoring, A/V sync, latency, CPU/GPU overhead; per-content audio profiles. No mic activation in the initial audit.
- **Security:** Defender vs McAfee registration, active/passive mode, real-time/periodic scanning, resource use. No changes.
- **Content creation:** coding streams, AI agents while streaming, music production, tutorials, editing, vertical clips.
- **Upgrades:** RAM 64 GB (if supported), SSD internal/external, Ethernet/networking, cooling pad/stand, direct monitor connection, monitors, webcam, peripherals, capture card, streaming PC — only with evidence; distinguish necessity vs convenience; prefer free fixes.

## 6. Policy research requirements

Verify from current official docs (cite URLs + verification date): codecs, audio, bitrates (recommended vs max), resolutions, frame rates, keyframes, rate control, profiles, HDR, eligibility, transcoding, playback options, simulcast restrictions for each platform. Specifically: Twitch Enhanced Broadcasting (eligibility for non-Affiliates, OBS/GPU/driver requirements, local encode count, bandwidth, codecs, compatibility with YouTube simulcast, plugins, recording); Twitch Simulcasting Guidelines exact wording on quality parity (1440p60/4K60 YouTube vs 1080p60 Twitch, different codecs, cloud restreaming, vertical, merged chat, Affiliate/Partner differences); non-Affiliate transcoding availability. Distinguish explicit rule / recommendation / interpretation / ambiguity. Never recommend a policy-violating configuration.

## 7. Updated preliminary assessment (pre-audit)

- Upload (~40.7 Mbps, light-load) plausibly sufficient for single and dual streams; 3+ local streams or live vertical tight → cloud relay candidate. Loaded latency/jitter suggest Wi-Fi/bufferbloat validation needed.
- Twitch non-Affiliate transcoding not guaranteed → Twitch bitrate and Enhanced Broadcasting need reevaluation.
- Display routing incomplete (3 physical displays vs 2 reported modes); dock type/bandwidth unknown.
- TGP/power limits unknown and decisive for sustained laptop performance.
- RAM pressure unmeasured (no commit/paging data).
- Encoding fundamentals plausible but unverified.

## 8. Previous conclusions requiring independent verification

1. Network as main risk. 2. ~25 GB recoverable RAM (overstated). 3. Dual real-time AV scanning (unproven). 4. YouTube 1440p AV1 + Twitch 1080p H.264 (parity policy). 5. Twitch 6,000 kbps for non-Affiliate. 6. Display 144 Hz/60 Hz picture (incomplete). 7. Enhanced Broadcasting as optional. 8. Platform limits, AV1/HEVC acceptance, NVENC session limits (from memory). 9. Single NVENC engine (inferred). 10. QuickSync lacks AV1 encode (inferred).

## 9. Diagnostic scope (Phase 2)

Hardware (CPU, RAM slots/max capacity, GPU, NVENC/NVDEC, power limits, clocks, throttle reasons), displays (EDID models, modes, connection types, active/inactive, primary, HDR/VRR, GPU routing), dock (USB/PnP identity, Alt-Mode vs DisplayLink), power (AC status, active power plan, OMEN mode if exposed), thermal (accessible sensors only; mark CPU package temp unverified if not available), storage (free space, pagefile, SSD health/media), network (WLAN interface: band, channel, PHY, signal, rates; adapter settings; VPN state), security (Security Center AV registration, Defender status), peripherals (webcam, Yeti — PnP identity only), software inventory (OBS, Streamlabs, NVIDIA App, DAWs, launchers, monitoring tools), game configs (Fortnite, Minecraft — relevant fields only), processes (60–120 s synchronized sampling of CPU/memory/commit/paging/disk/network/GPU; private working set/private bytes per process), Claude Code overhead accounted for.

## 10. Deliverables

`00-initial-diagnostics.txt` (preserved) · `01-requirements-and-plan.md` · `02-system-inventory.md` · `03-background-process-analysis.md` · `04-platform-and-encoding-analysis.md` · `05-preliminary-streaming-feasibility.md` · `06-benchmark-plan.md` · `07-diagnostic-evidence.md` · `streaming-report.md` (21 sections + decision matrix, relative links). Raw sanitized outputs and scripts under `evidence/` and `scripts/` in the workspace.

## 11. Constraints (all remain in effect)

**Authorized now:** read-only local diagnostics with existing tools; reading relevant game config fields (Fortnite, Minecraft) read-only; official public documentation research with generic queries; creating sanitized reports/scripts inside the workspace.

**Not authorized without explicit approval:** installing/downloading/executing new tools (PresentMon, HWiNFO, OBS, plugins); system/registry/power/display/network/audio/security/driver/BIOS changes; terminating/disabling/uninstalling anything; security exclusions; webcam/mic activation or opening the webcam to enumerate formats; audio/video capture; external speed/throughput/ingest tests; launching games or OBS; stress tests; benchmarks; test broadcasts or livestreams; administrator elevation (explain first: what, why, command, alternatives, risks).

**Privacy:** no browser history, passwords, credentials, tokens, stream keys, personal files, unrelated source code/projects; redact serials, MACs, public IPs, hostnames, account IDs; restrict outputs to relevant fields; never send diagnostic data to external services.

**Accuracy:** no fabricated measurements; no idle-to-sustained inference; high utilization ≠ bottleneck; two speed tests ≠ stability; AV processes ≠ dual real-time scanning; dock not blamed without evidence; configured mode ≠ max capability; preliminary OBS settings are not validated.

## 12. Remaining unknowns / later benchmarking

Ethernet physical availability (user); typical/heavy household network load; sustained thermals/clocks/power under load; CPU package temp/power (likely needs HWiNFO — deferred, approval required); frame-time metrics (PresentMon — deferred); actual NVENC multi-session capacity; fan noise and mic noise floor; webcam formats (requires opening device — approval); Twitch/YouTube ingest stability; OBS not yet evaluated in situ.

## 12a. Part H additions (2026-11-26, pre-reboot) — confirmed facts and new constraints

- **[USER/MEASURED] Webcam:** Logitech **C310** connected and detected (VID_046D&PID_081B, Logitech drivers); official spec 720p/30 fps. Do not open/activate without approval.
- **[USER/MEASURED] OBS Studio 33.0.3** (64-bit) installed at `C:\Program Files\obs-studio`, never launched, no plugins. Do not launch/configure without approval; do not read stream keys/tokens in OBS config.
- **[USER/MEASURED] McAfee** uninstall initiated; restart pending; Defender active. No manual cleanup or removal tools; re-verify after restart.
- **[USER] OMEN Gaming Hub 1101.2611.2.0:** Performance mode (user-selected), Thermal Auto, **Hybrid** graphics (Discrete available), Smart Performance Gain ON 45 W (max), Max Battery Drain 10 % (min), Undervolting OFF 0.000 V, Network Booster OFF. **Preserve all; do not change.**
- **[USER] Twitch Simulcasting FAQ text** supplied (see `10-platform-policy-update.md`); official example: degrading Twitch video quality relative to other platforms does not meet the guidelines; personal-use combining tools allowed.
- **Staged plan:** Phase 0 (authorized, done) → Phase 1 manual prep/restart (user) → Phases 2–10 each require explicit authorization (see `11-prioritized-benchmark-plan.md`, `12-manual-preparation-checklist.md`).
- Benchmark plans must log AC status, battery charge/discharge, NVIDIA enforced power limit, OMEN mode.
- Ethernet still unconfirmed; local-only benchmarks proceed without it.

## 12b. Phase 2 additions (2026-11-26, post-reboot) — verified facts and procedure updates

- **[USER] Phase 1 done**; exact checklist values not transcribed → independently verified (see `13-post-reboot-baseline.md`).
- **Deferred, outstanding, non-blocking:** AC adapter label wattage; Ethernet cable reach (laptop or dock). Never infer either from software (AC-online status, GPU limits, adapter presence).
- **[MEASURED] Post-reboot facts:**
  - Restart 18:01–18:02.
  - Defender active (only registered AV).
  - **McAfee removal complete** — inert remnants plus a Chrome WebAdvisor extension registration remain.
  - Pagefile system-managed at **32,406 MiB**; commit limit 63.29 GiB.
  - **C: 68.8 GiB free**; hiberfil.sys 12.66 GiB.
  - Wi-Fi now **6 GHz ch 165**.
  - NVIDIA enforced limit 140 W; Hybrid routing unchanged.
  - OBS 33.0.3 still never launched; C310 and Yeti present.
  - G HUB not running; Discord still not installed.
- **B0 baseline (attended desktop, trimmed Chrome):** commit 29.3 %, available 16.9 GiB, page reads 5.3/s, CPU 9.6 %, VRAM 1.4 GiB. The State A/T memory pressure is **not present** in the prepared state.
- **Procedure updates:**
  - Use `scripts/check-config.ps1` at the start/end of every session or benchmark (AC, battery, enforced limit, displays, commit, Defender).
  - Use `scripts/sample-resources.ps1 -Extended` for all new samples (per-core CPU, protected-process CPU, GPU engine/memory attribution, encoder sessions, battery).
  - Use `scripts/summarize-samples.ps1` for identical cross-state statistics.
  - Report memory in 1024-based units; compare states on private bytes and commit, not private WS.
- **State B split:** B2-pre (browser + background, no OBS; optional, Phase 2) vs full OBS-enabled State B (Phase 3). State A repeat (B1) not needed. State C → game-load comparison (Phase 4b/9). State D → B23.
- **Sequencing:** the frame-time tool decision (PresentMon) moves **before** Phase 4.

## 13. Change log

- 2026-11-26: Created from user's 14 answers + Parts A–G.
- 2026-11-26: Initial read-only audit executed; reports 02–07 and streaming-report.md saved. Corrections to confirmed-setup facts (no requirement changes): external monitors identified as 2 × Lenovo ThinkVision T24i-10 (EDID max 1080p60), both reported to Windows as DisplayPort via the ThinkPad USB-C Dock Gen 2; internal panel 1080p144 on the Intel iGPU; the user's Logitech webcam was **not detected** (only the internal HP camera); OBS, Discord, NVIDIA Broadcast and any DAW are not installed; Minecraft Bedrock not installed. Next phase awaits explicit user approval.
- 2026-11-26 16:39–16:45: Part H pre-reboot investigation (Phase 0). Added §12a; created 08–12; appended update notices to 02–07 and streaming-report.md (historical findings retained). Webcam and OBS status corrected; McAfee removal pending restart; OMEN configuration recorded.
- 2026-11-26 18:01: Phase 1 (user): manual preparation and restart.
- 2026-11-26 18:13–19:05: Phase 2, Checkpoint 1 (new session).
  - Context recovered; post-reboot security/configuration verified; B0 sampled 18:50:49–18:53:00 (`evidence/2026-11-26_post-reboot-clean/`); historical comparison re-derived from raw evidence.
  - Created `13-post-reboot-baseline.md`, `scripts/check-config.ps1` and `scripts/summarize-samples.ps1`; added `-Extended` to `scripts/sample-resources.ps1` (default unchanged).
  - Added §12b; appended labelled notices to 02, 03, 05, 07, 08, 09, 11, 12 and streaming-report.md.
  - No requirement changes. Awaiting the user's B2-pre decision (Checkpoint 2).
- 2026-11-26 (after 19:11): **Investigation paused by the user** after Phase 2 Checkpoint 1.
  - **B2-pre skipped**; the full OBS-enabled State B remains in scope.
  - Checkpoint 2 and `14-phase3-obs-setup-checklist.md` are pending.
  - The user is using a simplified streaming setup in the interim. **Scope unchanged.**
  - Deferred items: `13 §17`. Resumption prompt: `RESUME-FULL-INVESTIGATION.md`.
- 2026-11-26 (evening, during the pause): `tonight-stream-notes.txt` documents an **informal** local Fortnite recording and a short Twitch livestream, both user-run, plus OBS setup and Twitch moderation settings. It also records that the user enabled OBS's persistent "Run this program as an administrator" compatibility setting. Whether OBS actually ran elevated was **not** verified. These were user-reported and screenshot observations only: no formal benchmark was run, no phase was completed, and scope is unchanged.
- 2026-11-26 (late evening): **Task 1, context consolidation and workspace organization, completed.**
  - Added persistent context-retrieval entry points: `CLAUDE.md`, `README.md`, `WORKSPACE-INDEX.md`, `CURRENT-STATUS.md`, `docs/`, `tasks/` and `procedures/`.
  - No raw conversation archive was imported.
  - The original investigation scope is intact (no requirement changes). The investigation remains paused after Phase 2 Checkpoint 1.
  - Task 2 (pre-stream readiness checker) and Task 3 (public repository preparation) remain deferred and not started.
