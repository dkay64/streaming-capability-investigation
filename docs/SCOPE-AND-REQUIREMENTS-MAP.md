# Scope and Requirements Map

This file is an **index**, not a copy. It shows where each part of the original investigation scope is defined.

The authoritative sources are:
- `01-requirements-and-plan.md`: requirements and constraints;
- `06-benchmark-plan.md`: test catalogue and acceptance criteria;
- `11-prioritized-benchmark-plan.md`: phases and sequencing.

**Scope status:** unchanged and fully in force. The informal OBS session, the skipped B2-pre and the single-platform first stream did **not** reduce it.

## 1. Requirement sources

| Source | Where | Notes |
|---|---|---|
| Objective | `01` §1 | Maximum *practical* capability of the *existing* hardware; evaluate all reasonable scenarios; do not collapse undecided preferences into fixed requirements |
| The 14 clarification answers | `01` §2 (table) | Each row records whether the answer is confirmed or "undecided → evaluate all" |
| Parts A–G | `01` header and §3–§11 | Parts E/F/G take precedence over earlier instructions where they conflict (`01` header) |
| Part H (pre-reboot) | `01` §12a | C310, OBS, McAfee, OMEN settings, Twitch FAQ, staged plan |
| Phase 2 refinements | `01` §12b | Deferred physical checks, procedure updates, State B split, PresentMon before Phase 4 |
| Constraints (authorization, privacy, accuracy) | `01` §11 | Operationalized in `procedures/SAFETY-AND-PRIVACY.md` |
| Deliverables | `01` §10 | |
| Unknowns to benchmark | `01` §12, `13` §14 | |

## 2. Scope dimensions

| Dimension | Defined in | Benchmarks |
|---|---|---|
| **Gaming:** Fortnite (Performance mode, DX11, DX12; competitive, balanced, High, Epic; Nanite, Lumen, HW RT, DLSS, Reflex; uncapped, 60, 120, 144+; 1080p, 1440p, 4K), Minecraft Java (vanilla, Sodium, modded, shaders, render distances, heap sizes), Bedrock (incl. RTX), other demanding games | `01` §2 #1–#2, §5 | B4, B5, B19, B20 |
| **Non-gaming:** Just Chatting, coding, AI-assisted coding and agents, tutorials, screen sharing, music production | `01` §2 #1, §5 | B23, B24 |
| **Resolution and frame rate:** game vs internal render vs upscaled vs canvas vs output vs recording vs ingest vs viewer playback; 720p, 936p, 1080p, 1440p, 4K; 30/60 FPS output (higher only if officially supported) | `01` §2 #2, §5 | B4–B7, B17 |
| **Priorities:** maximum gaming performance, maximum stream quality and balanced, each evaluated separately | `01` §2 #3 | `05` §4 profiles |
| **Platforms:** Twitch and YouTube equal primary; Kick, TikTok and others secondary; Twitch account neither Affiliate nor Partner | `01` §2 #4, §6; `04`; `10` | B14–B17 |
| **Multistreaming:** single, dual, 3+; shared vs separate encodes; Enhanced Broadcasting; local plugins vs free or paid cloud relays; hybrids | `01` §2 #5, #13 | B8, B16, B17 |
| **Vertical:** horizontal-only baseline; live horizontal + vertical; vertical clips from recordings | `01` §2 #6 | B18 |
| **Recording:** none, same-quality, higher-quality, standalone; codecs, storage per hour, separate tracks; physical vs cloud storage | `01` §2 #7, §5; `11` §6 | B7, B8; Phase 4b |
| **Production complexity:** webcam, mic, background removal, noise suppression, alerts, overlays, chat, browser sources, music, scenes; minimal to feature-rich | `01` §2 #8 | B21 |
| **Software:** OBS preferred; detect alternatives; do not install without approval | `01` §2 #9 | — |
| **Background states A–D** | `01` §2 #10, §5; `13` §12 | B0–B3, B23 |
| **Laptop and physical setup:** AC power, OMEN modes, built-in cooling only, displays, gaming display undecided | `01` §2 #11, §3; `09` | B9, B10, Phase 9 |
| **Network:** Wi-Fi now; Ethernet availability unknown; shared household | `01` §2 #12, §4 | B11–B13 |
| **Power and thermal:** Balanced vs Performance; TGP and Dynamic Boost; 2–4 h sessions; no idle-to-sustained inference | `01` §5 | B9, B10, B25 |
| **Audio:** fan noise; noise suppression options; A/V sync; per-content profiles | `01` §5 | B22 |
| **Security:** Defender vs McAfee status and resource use; no changes | `01` §5 | (verified in `13` §4) |
| **Policy compliance:** Twitch simulcast quality parity, merged chat, EB eligibility, transcoding | `01` §6; `10` | B16, B17 |
| **Upgrades:** RAM, SSD, Ethernet, cooling, monitors, webcam, capture card, streaming PC; evidence only | `01` §2 #14, §5; `13` §11 | Derived from all |

## 3. Background states (exact definitions)

| State | Definition | Status |
|---|---|---|
| A — everyday | The workload as found (heavy Chrome, dev and chat apps) | Measured 15:52 (and T at 16:40); a repeat (B1) is not needed (`13` §12.1) |
| B — moderate streaming | OBS, needed launchers, a few tabs, optional Spotify/Discord, required services (`01` §5) | Split (`13` §12.2): **B2-pre** (no OBS) was **skipped by the user**; the **full OBS-enabled State B** is still **pending** (end of Phase 3) |
| C — maximum performance | State B minus the browser and optional apps | Desktop sample not needed; to be tested **under game load** (Phase 4b/9) |
| D — coding / content creation | VS Code, Claude Code and other agents, R, a local database server, WSL/Docker, DAWs, and so on | Deferred to **B23** |
| B0 (transitional) | Post-reboot attended desktop with trimmed Chrome | Measured 18:50 |

## 4. Phases 0–10

The status of each phase is in `CURRENT-STATUS.md` §2; the full table is in `11` §1.

| Phase | Purpose | Tests |
|---|---|---|
| 0 | Pre-reboot read-only update | — |
| 1 | Manual preparation and restart (user) | — |
| 2 | Post-reboot background baselines | B0, (B1), B2, (B3) |
| 3 | OBS manual setup and verification, plus the full State B | Prerequisite for B6–B8 |
| 4 | First controlled gameplay + recording test | B4/B5 + B6 + B7 (condensed); protocol in `11` §5 |
| 5 | Monitoring-tool decision (moved **before** Phase 4) | PresentMon / HWiNFO / FrameView |
| 6 | Single-platform stream validation | B14 or B15 (+ B11) |
| 7 | Dual-platform streaming | B17 (+ cloud relay) |
| 8 | Advanced configurations | B8, B16, B18–B24 |
| 9 | Hardware-configuration comparisons | B9, Hybrid vs Discrete, display, Wi-Fi vs Ethernet (B13), FPS caps, State B vs C under load |
| 10 | Sustained validation | B10, B25 (+ B12) |

The minimum viable path is in `11` §2; the expanded path in `11` §3.

## 5. Benchmark catalogue B0–B25

Definitions and authorization codes: `06` §3. Acceptance criteria: `06` §2. Specifications: `06` §4.

| ID | Test | Status |
|---|---|---|
| B0 | Post-reboot baseline | **Done** (attended), `13` §6 |
| B1 | State A repeat | Not needed; kept in the catalogue, unscheduled |
| B2 | State B moderate | B2-pre skipped; **full OBS-enabled State B pending** |
| B3 | State C | Moved to a game-load comparison |
| B4 | Fortnite gaming-only (balanced, cap 60, external display) | Pending |
| B5 | Fortnite competitive (internal 144 Hz, cap 144) | Pending |
| B6 | OBS scene rendering, no encode | Pending |
| B7 | Local recording: NVENC H.264 6 Mbps, HEVC CQ20, AV1 CQ20 | Pending (the informal recording is **not** B7) |
| B8 | Multi-encode ceiling, local only | Pending |
| B9 | Balanced vs Performance | Pending |
| B10 | 60-min sustained thermal | Pending |
| B11–B13 | Wi-Fi typical load, Wi-Fi heavy load, Ethernet | Pending |
| B14 / B15 | Twitch bandwidth-test ingest / YouTube unlisted | Pending (the informal public stream is **not** B14) |
| B16 | Twitch Enhanced Broadcasting | Pending |
| B17 | Dual-platform, shared vs separate encodes | Pending |
| B18 | Horizontal + vertical | Pending |
| B19 / B20 | Minecraft Java / Bedrock | Pending |
| B21 | Production overhead | Pending |
| B22 | Audio: fan noise and mic noise floor | Pending |
| B23 | Coding / AI-agent (State D) | Pending |
| B24 | Music-production stream | Pending |
| B25 | Sustained 2–4 h session | Pending |

## 6. Undecided preferences (do not treat as fixed)

These remain open to evaluation:
- Game resolution, quality and FPS targets.
- Priority between gameplay and stream quality.
- Single vs multistream.
- Vertical workflow.
- Recording retention.
- Production complexity.
- Which display is used for gaming.
- Free vs paid cloud relay.

**One-time choices that are not permanent preferences:**
- No facecam (first stream only).
- Twitch only (first stream only).
- Enhanced Broadcasting disabled (first stream only).
- B2-pre skipped (that measurement only).
- OMEN settings unchanged (the baseline only).
