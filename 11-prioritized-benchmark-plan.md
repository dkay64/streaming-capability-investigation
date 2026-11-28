# 11 — Prioritized, Staged Benchmark Plan

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

Supersedes the **execution order** of [06-benchmark-plan.md](06-benchmark-plan.md); 06 remains the complete test catalogue (B0–B25) and holds the full acceptance-criteria table, which applies here unchanged. **Only Phase 0 is authorized. Every later phase needs the user's explicit go-ahead.**

## 0. Progress log (updated 2026-11-26 19:05)

| Phase | Status | Evidence / notes |
|---|---|---|
| 0 | **Done** (16:39–16:45) | 08–12 |
| 1 | **Done by user** (restart 18:01:33) | Verified in [13 §2](13-post-reboot-baseline.md). Outstanding, non-blocking: AC adapter wattage label; Ethernet reach |
| 2 | **Checkpoint 1 done — PAUSED (2026-11-26, user decision)** | **B0 done** 18:50:49–18:53:00 (`evidence/2026-11-26_post-reboot-clean/`; attended desktop). **B2-pre skipped by user decision.** Checkpoint 2 and the Phase 3 checklist are pending; see 13 §17 and `RESUME-FULL-INVESTIGATION.md`. **B1** (State A repeat) not needed — covered by the 15:52/16:40 samples. **B3/State C** moved to a game-load comparison (Phase 4b/9), because B0 already exceeds the State C desktop thresholds. **State D** → B23 |
| 3 | Not authorized | Phase 3 checklist (`14-phase3-obs-setup-checklist.md`) is delivered at Phase 2 Checkpoint 2. The **full OBS-enabled State B baseline** is measured at the end of Phase 3 |
| 4 | Not authorized | Prerequisites in 13 §13 |
| 5 | **Re-sequenced:** frame-time tool decision now **before Phase 4** | PresentMon needed for 1 %-low and frame-time criteria |
| 6–10 | Not authorized | Unchanged |

**Sequencing refinements (justified by Phase 2):**
1. **Phase 5 decision before Phase 4.** Phase 4's 1 %-low criterion requires a frame-time logger.
2. **State B is measured in two parts.** Without OBS, a "State B" sample is not representative. Dashboards and chat stay idle until you go live, so B2-pre underestimates their cost.
3. **State C is tested under game load, not at the desktop.** The desktop already has ample headroom; the open question is the FPS and 1 %-low effect of trimming. The leading candidate to exclude is OMEN Light Studio (~2 % CPU, ~154 k soft faults/s).
4. **Every session starts and ends with `scripts/check-config.ps1`,** and every sample uses `sample-resources.ps1 -Extended`. Together they record AC, battery, enforced GPU limit, display state, commit, encoder sessions and per-process GPU attribution.
5. **Record the Wi-Fi band, channel and RSSI before any network test (Phase 6).** The link changed from 5 GHz to 6 GHz after the reboot.

## 1. Phase map

| Phase | Purpose | Original tests | Essential? | Est. time | User participation | New software | Admin | External network | Restart/config change | Extra auth |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | Pre-reboot read-only update | — | ✔ (done) | done | No | No | No | Docs only | No | Authorized |
| 1 | Manual prep + restart | — | ✔ | 20–30 min | **Yes (all)** | No | No | No | **Restart (user)** | User-performed |
| 2 | Post-reboot background baselines | B0, B1, B2, B3 (+ State D part of B23) | ✔ B0, B2; optional B1, B3 | 30–45 min | Yes (open/close apps) | No | No | No | No | **Yes** |
| 3 | OBS manual setup + verification | (prereq of B6–B8) | ✔ | 30–45 min | **Yes (user configures)** | No (OBS installed) | No | No | OBS settings (user) | **Yes** |
| 4 | First local gameplay + recording test | B4/B5 + B6 + B7 (condensed) | ✔ | ~45 min incl. setup | **Yes (plays)** | PresentMon recommended | Possibly (PresentMon ETW) | No | Fortnite FPS cap (user) | **Yes** |
| 5 | Monitoring-tool decision | (enables frame-time + CPU sensors) | ✔ decision; tools optional | 15 min | Yes (downloads, if chosen) | PresentMon / HWiNFO | Possibly | Download | No | **User decides** |
| 6 | Single-platform stream validation | B14 or B15 (+ B11 network check) | ✔ | 45–60 min | Yes | No | No | **Yes** | No | **Yes (broadcast + network test)** |
| 7 | Dual-platform streaming | B17 (+ cloud-relay variant) | ✔ shared-encode; optional separate encodes/relays | 1–1.5 h | Yes | Aitum Multistream *or* cloud relay account | No | **Yes** | Plugin install | **Yes** |
| 8 | Advanced configs | B8, B16, B18, B19, B20, B21, B22, B23, B24 | Optional (high-value: B8, B16, B22) | 1–2 h each | Yes | Plugins, NVIDIA Broadcast, mods | No | Some | Some | **Yes, per test** |
| 9 | Hardware-configuration comparisons | B9 (+ Hybrid/Discrete, display, Wi-Fi/Ethernet B13, FPS caps) | High-value optional | 3–5 h total | Yes | HWiNFO recommended | Possibly | B13 only | **Mode switches, reboot for graphics** | **Yes** |
| 10 | Sustained validation | B10, B25 (+ B12 heavier household load) | ✔ one 1–2 h run; 4 h optional | 1–4 h per run | Yes | HWiNFO recommended | Possibly | Yes (if streaming) | No | **Yes** |

### Redundancies / overlaps resolved
- B4/B5 (game-only) and B6/B7 (OBS render/record) are combined into one Phase 4 session with back-to-back segments.
- B1 (State A repeat) is largely covered by the original audit + Phase 0 sample; run only if useful for comparison.
- B11 (Wi-Fi baseline) is folded into the start of Phase 6; B12 (heavy household) into Phase 10.
- B9 and B10 share thermal logging; Phase 9 runs short mode comparisons, Phase 10 the long run.
- B16 (EB) and B17 (dual-platform) share setup; EB is tested after the shared-encode dual stream works.

### Dependencies
Phase 1 → 2 → 3 → 4 → (5 decision any time before frame-time-critical tests) → 6 → 7 → 8/9 → 10. Phase 9 graphics-mode comparison requires a reboot and should not overlap other variable changes. Phase 6/7 require stream keys entered **by the user** (never read by the auditor).

## 2. Minimum viable path (answers: "Can I reliably game and stream 1080p60 to Twitch + YouTube for a couple of hours?")
1. Phase 1 (prep + restart)
2. Phase 2: B0 (clean post-reboot) + B2 (moderate State B)
3. Phase 3: OBS NVENC H.264 1080p60 baseline
4. Phase 4: Fortnite game-only vs game + stream-equivalent recording (internal 144 Hz, Hybrid, Performance)
5. Phase 5: PresentMon (strongly recommended for 1 % lows)
6. Phase 6: one single-platform test (YouTube unlisted or Twitch bandwidth test)
7. Phase 7: Twitch + YouTube shared encode (local plugin **or** free cloud relay)
8. Phase 10: one 1–2 h session of the chosen config
**Estimated total:** ~6–8 hours spread over several sessions.

## 3. Expanded path (maximum capabilities)
Minimum path plus: Phase 4 high-quality recording variant (HEVC/AV1 CQ) → B8 multi-encode ceiling (NVENC + QuickSync) → EB (B16) → Dual Format / vertical (B18) → three platforms → Phase 9 (Balanced vs Performance; Hybrid vs Discrete; internal vs external; FPS caps; Wi-Fi vs Ethernet if available) → audio/fan-noise (B22) → production complexity (B21) → Minecraft vanilla/Sodium/shaders/Bedrock (B19/B20) → coding/AI-agent and music streams (B23/B24) → 4 h sustained (B25) and heavy-household network (B12). **Estimated total:** 20–30 hours.

## 4. Phase 2 detail — post-reboot baselines (requires authorization)
- Wait ~10 minutes after login so startup activity settles.
- **B0 clean post-reboot:** only auto-start apps; 120 s sample (`scripts/sample-resources.ps1 -Tag <date>_post-reboot-clean`).
- **B2 moderate (State B):** user opens OBS (idle, no capture), Fortnite launcher/Epic, 5–10 Chrome tabs needed for streaming, Spotify only if wanted; 120 s sample. *(Updated 2026-11-26: OBS was never launched or configured, so B2 is split into **B2-pre** — the same state without OBS, optional, in Phase 2; instructions in [13 §12.2](13-post-reboot-baseline.md) — and the **full OBS-enabled State B**, measured at the end of Phase 3.)*
- **B3 max-performance (optional):** B2 minus browser and optional apps.
- **State D (optional):** add VS Code, Claude Code, R, a local database server idle; then a short scripted local task the user chooses (e.g., a test run) — measured separately, not during gaming.
- Each sample logs: commit/limit, available, free list, standby, pagefile usage, page reads/sec, hard faults, CPU, per-core (add), GPU/VRAM/engines, disk, network, Defender status, AC/battery, NVIDIA enforced power limit. CPU temperature: user records OMEN Gaming Hub reading at start/end (supplementary).
- Comparisons: original State A (15:52) vs pre-reboot transitional (16:40) vs post-reboot clean vs State B (vs C). **Aggregate changes only; attribution to single apps/settings only where isolated.**

## 5. Phase 4 detail — first controlled local gameplay + recording test (requires authorization)

**Objective:** measure the cost of OBS compositing + one NVENC H.264 1080p60 encode on Fortnite gameplay, plus thermals/power, with no network involvement.

**Fixed configuration (documented before starting):**
- Laptop: AC, Performance, Thermal Auto, **Hybrid**, SPG 45 W, MBD 10 %, Network Booster OFF; State B.
- Display: **internal 144 Hz panel** (confirmed 1920×1080 @ 144 Hz); Fortnite set to display there, exclusive/borderless fullscreen documented.
- Fortnite: current DX12 config (High-ish, Lumen off, Nanite on, RT off) with **FPS cap 144** (user changes from 60), Reflex On if available, DLSS/TSR mode recorded as shown in-game.
- OBS (configured by user in Phase 3): canvas/output 1920×1080, 60 FPS, NVENC H.264, CBR 6,000 kbps, keyframe 2 s, P5, High Quality, two-pass quarter-res, profile High, look-ahead off, psycho-visual on, B-frames 2, NV12/709/partial; Game Capture of Fortnite only; mic only (no filters yet); recording format MKV to `C:\Users\<user>\Videos\obs-tests\` ("same as stream" encoder for this test).
- Scenario: a repeatable private Creative island or Battle Lab route, ~4–5 min loop (same path each segment).

**Telemetry (auditor, after authorization):** extended sampler — counters 2 s (+ Actual Frequency, Performance Limit Flags, per-core), nvidia-smi 1 s (util, enc util, encoder sessions/FPS/latency, VRAM, clocks, power, enforced limit, temp, throttle reasons), battery status 10 s; PresentMon log (if approved) for FPS/1 % low/frame times; OBS log file after the test (render/encoding-lag summary lines only).

**Timeline (synchronized; auditor announces T0):**
| Time | User action | Auditor |
|---|---|---|
| T−10 min | State B ready; OBS open (idle); Fortnite launched to lobby on internal panel; note OMEN CPU temp | Confirm config; start logging at T0 |
| T0–T+3 | Warm-up: play the route (no recording) | Logging |
| T+3–T+8 | **Segment A — game only**: play route; read Fortnite FPS counter at T+4, +6, +8 (if no PresentMon) | Logging (+ PresentMon A) |
| T+8 | **Click "Start Recording"** | Mark time |
| T+8–T+13 | **Segment B — game + recording**: same route; read FPS at T+9, +11, +13 | Logging (+ PresentMon B) |
| T+13 | **Click "Stop Recording"**; return to lobby | Mark time |
| T+13–T+15 | Idle in lobby (cool-down); note OMEN CPU temp | Stop logging at T+15; collect file size + OBS log summary |

**Pass / Caution / Fail (Segment B vs A):**
| Metric | Pass | Caution | Fail |
|---|---|---|---|
| OBS encoding-lag skipped frames | < 0.1 % | 0.1–0.5 % | > 0.5 % |
| OBS rendering-lag missed frames | < 0.1 % | 0.1–0.5 % | > 0.5 % |
| OBS average frame render time | < 4 ms | 4–8 ms | > 8 ms |
| Avg FPS drop vs A | ≤ 5 % | 5–10 % | > 10 % |
| 1 % low FPS (PresentMon) | ≥ 75 % of avg | 60–75 % | < 60 % |
| NVENC utilization | < 50 % (single encode) | 50–70 % | > 70 % |
| GPU temp / throttle | No HW thermal/power-brake slowdown | SW power cap frequent | HW slowdown |
| Enforced GPU limit | Stays 140 W | drops ≤ 129 W | drops further |
| VRAM | ≤ 7.2 GB | 7.2–7.8 GB | ≥ 7.8 GB |
| Commit | ≤ 80 % | 80–90 % | > 90 % or pagefile growth |
| Page reads/sec (avg in B) | < 50 | 50–200 | > 200 with hitches |
| Battery while on AC | No discharge | brief discharge | sustained discharge |
| Recording | Plays; size ≈ 6 Mbps × 5 min ≈ 0.23 GB (±15 %) | — | corrupt/missing |

A pass here proves local rendering/encoding headroom only — **not** network stability or platform reliability.

## 6. Phase 3 detail — OBS setup outline (instructions will be given step by step after Phase 2; user performs them)
- **Stream-equivalent recording (Phase 4):** as listed above (CBR 6,000 kbps H.264).
- **High-quality recording (later Phase 4b/8):** NVENC HEVC (or AV1 if Premiere import verified), **CQP/CQ 18–20**, P5, 1080p60, MKV with remux to MP4, tracks: 1 mix / 2 mic / 3 game / 4 voice / 5 music. A 6,000 kbps CBR file is **not** suitable as an archival/editing master.
- Audio: 48 kHz stereo; Yeti as mic; C310 microphone not added; desktop audio = game output device.
- Stats dock enabled; recording path on C: (never G:).

## 7. Phase 5 — additional monitoring tools (user decides; nothing downloaded now)

| Tool | Provides | Why existing tools are insufficient | Portable | Admin | Driver | Overhead | Anti-cheat | Official source | Essential? |
|---|---|---|---|---|---|---|---|---|---|
| **Intel PresentMon** | Per-frame times, avg FPS, 1 %/0.1 % lows, present mode, latency metrics | No existing frame-time logger is accessible (NVIDIA app overlay shows live FPS but standalone logging unverified) | Yes (console exe) | ETW capture may need admin or Performance Log Users group [UNVERIFIED] | **No driver** (ETW) | Very low | ETW observation, no injection — generally compatible [UNVERIFIED for Fortnite's EAC] | https://github.com/GameTechDev/PresentMon | **Essential for 1 % lows / frame-time criteria** |
| **HWiNFO64 portable** | CPU package temp/power, PL1/PL2, per-core clocks, throttling flags, SSD temp, possibly fans | CPU telemetry not accessible (HP WMI/ACPI denied; no Windows counter) | Yes | Typically requests admin | **Loads kernel driver** | Low at 2 s polling | Generally tolerated; Riot Vanguard can block some drivers [UNVERIFIED] | https://www.hwinfo.com | **Optional** (recommended for Phases 9–10); OMEN Gaming Hub readings are a manual fallback |
| NVIDIA FrameView (standalone) | Frame times + PC latency + power | Alternative to PresentMon | Installer | Unknown | Unknown | Low | Overlay behavior unverified | https://www.nvidia.com/en-us/geforce/technologies/frameview/ | Optional alternative |
| RTSS/Afterburner overlays | — | — | — | — | Injects into games | — | Higher risk | — | **Not recommended** |

## 8. Phases 6–10 summaries
- **Phase 6:** YouTube **unlisted** live (anyone with the link can watch; it *is* a real external transmission of video and audio) **or** Twitch bandwidth-test mode (append `?bandwidthtest=true` to the stream key — to be re-verified against current Twitch docs before use; Twitch has **no private live mode**). Start with a 2-minute Wi-Fi check (RSSI/PHY logging), then 15 min single-platform at the Phase 4 settings. Metrics per 06.
- **Phase 7:** shared encode via Aitum Multistream (install approval) vs free cloud relay (account required; adds latency; branding). Separate-encode variant only after shared works. Measure aggregate upload, NVENC sessions, stability.
- **Phase 8:** prioritize B8 (multi-encode ceiling + QuickSync), B16 (EB), B22 (fan noise/mic), then B18, B21, B19/B20, B23/B24 by interest.
- **Phase 9:** one variable at a time; reboot required for Hybrid↔Discrete; cool-down ≥ 10 min between runs; identical route and caps.
- **Phase 10:** 1–2 h (essential) then optional 4 h; checkpoints every 15 min; battery and storage tracked; network stability with typical then heavier household load.

## 9. Safety and stability
Stop a test if: GPU HW thermal slowdown persists > 1 min; CPU (HWiNFO/OMEN) > 95 °C sustained; battery discharges continuously on AC; commit > 95 % with pagefile growth warnings; free disk < 20 GB. No undervolting, overclocking, power-limit edits, battery-drain increases, or security changes in any phase without separate authorization.
