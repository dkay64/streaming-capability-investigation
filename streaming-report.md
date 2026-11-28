# Streaming Capability Report — OMEN 17 (i7-13700HX / RTX 4070 Laptop)

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

**Audit date:** 2026-11-26 · **Phase:** initial read-only audit (no benchmarks run) · **Source of truth:** [01-requirements-and-plan.md](01-requirements-and-plan.md)

Labels: `[MEASURED]` on this PC · `[USER]` you reported · `[DOC]` official docs · `[EST]` estimate · `[UNVERIFIED]` · `[BENCH]` needs testing.

---

## Status note — 2026-11-26 (late evening)

This note supersedes the "Next" bullet in §0 below; the historical content is unchanged.
- **B2-pre was skipped** by user decision.
- **The investigation is paused** after Phase 2 Checkpoint 1.
- An informal OBS setup, local recording and first Twitch stream are documented separately in `tonight-stream-notes.txt`. They are not benchmarks.
- Current navigation and task status: `CLAUDE.md`, `CURRENT-STATUS.md` and `WORKSPACE-INDEX.md`.

## 0. Latest update — 2026-11-26 18:50 (post-reboot clean baseline B0, Phase 2 Checkpoint 1)

*State: attended desktop 48 min after a verified restart, with trimmed Chrome; auto-start apps plus OMEN Gaming Hub UI, Snipping Tool, Settings, Notepad and Claude Code open. Not a game or streaming load.* Full details: [13-post-reboot-baseline.md](13-post-reboot-baseline.md). Units: GiB/MiB (1024-based).

- **Security:** Microsoft Defender is the only registered antivirus. It is active, with real-time and tamper protection on and current signatures; the firewall is on. **McAfee removal is complete**: all 161 queued file operations finished, and no McAfee processes, services or drivers remain. Inert remnants remain, plus a Chrome external-extension registration for WebAdvisor (whether it is installed in Chrome is unverified). **No security concern.**
- **Memory pressure is gone in the prepared state:**
  - Commit: **29.3 %** (18.55 of 63.29 GiB), down from 95.5 % / 90.0 %.
  - Commit headroom: 44.8 GiB.
  - Available: 16.9 GiB.
  - Page reads: 5.3/s (was 76 / 1,146).
  - Pagefile in use: 0.27 GiB.
  - Chrome: 22 processes, 2.8 GiB commit (was 142 / 43.8 GiB). Most of the commit drop is accounted for by Chrome (41.0 of 48.6 GiB); the change cannot be attributed to a single action.
- **Pagefile shrank** at boot (43,981 → 32,406 MiB). **C: now 68.8 GiB free → ≈ 38.8 GiB usable** for recordings (≈ 4.6 h at 20 Mbps). hiberfil.sys uses 12.7 GiB.
- **CPU and GPU:**
  - CPU: 9.6 % average; no core above 58.5 %.
  - GPU: idle (P8, 5 W), VRAM 1.4 GiB, 0 encoder sessions.
  - **NVIDIA enforced limit still 140 W.**
  - AC online, battery not discharging.
- **OMEN settings:** Hybrid graphics persisted (internal panel still on the Intel iGPU). The 140 W ceiling is consistent with Performance mode. The other OMEN settings are not software-readable and remain user-confirmed only.
- **New observations:**
  - Wi-Fi is now on **6 GHz ch 165** (was 5 GHz ch 44).
  - **OMEN Light Studio** causes ~154,000 soft page faults/s and ~2 % CPU at idle — the largest avoidable background cost. Its gaming impact is not yet measured.
  - One HP App Helper service crash; it restarted automatically.
- **Upgrade view:** **64 GB RAM still not justified.** More SSD space is the most plausible future upgrade, and only for multi-hour high-bitrate archiving.
- **Readiness:** ready for Phase 3 (OBS setup). Phase 4 needs the Phase 3 setup plus a frame-time tool decision (PresentMon) first.
- **Next:** the user either sets up the optional pre-OBS moderate state (B2-pre, [13 §12.2](13-post-reboot-baseline.md)) or skips it. The Phase 3 checklist follows at Checkpoint 2. The full OBS-enabled State B is measured at the end of Phase 3.

## 0a. Previous update — 2026-11-26 16:40 (pre-reboot transitional state)

*State: OBS installed, McAfee removal pending restart, webcam reconnected, OMEN Performance selected, Hybrid graphics retained, background apps not yet trimmed. Not a clean idle baseline.* Details: [08](08-pre-reboot-update.md) · OMEN: [09](09-omen-configuration-analysis.md) · Policy: [10](10-platform-policy-update.md) · Staged plan: [11](11-prioritized-benchmark-plan.md) · Prep checklist: [12](12-manual-preparation-checklist.md).

- **Webcam:** Logitech **C310** now detected (720p/30 fps per Logitech) — earlier "not detected" finding superseded (it was unplugged).
- **OBS Studio 33.0.3** (64-bit) installed, never launched, no plugins — earlier "not installed" superseded.
- **Antivirus:** McAfee uninstalled, **restart pending** (161 McAfee file operations queued; no McAfee processes). **Defender active with real-time protection** — no security concern.
- **OMEN [USER]:** Performance, Thermal Auto, Hybrid (Discrete available — restart-switched, MUX likely), Smart Performance Gain 45 W, Max Battery Drain 10 %. NVIDIA enforced GPU limit now **140 W** [MEASURED].
- **Memory:** commit **90.0 %** (was 95.5 %); available 4.97 GB; **paging much more active** (page reads avg 1,146/s, peaks 9,138/s). Chrome: 44.9 GB commit, 11.3 GB private RAM; **one tab/extension process holds 11.3 GB and Chrome's GPU process 8.25 GB** of commit. Not an immediate stability risk; a real desktop memory-pressure condition; gaming impact still [BENCH]. RAM upgrade still **not justified**.
- **Storage:** C: **62.8 GB** free → ~32 GB usable with a 30 GB reserve; first 15-min test needs ≤ 4.5 GB.
- **Policy:** official FAQ example confirms that degrading Twitch's video quality relative to other platforms violates the guidelines → Twitch 1080p + YouTube 1440p/4K simulcasts are **likely non-compliant**; personal-only unified chat is allowed; public merged chat on Twitch is not.
- **Next:** user completes [12-manual-preparation-checklist.md](12-manual-preparation-checklist.md) (trim, restart, verify), then authorizes Phase 2.

The sections below are the **original audit summary (≈15:50–16:08)**, retained for history; items superseded above are marked inline.

## 1. Executive summary

- **This laptop can almost certainly stream 1080p60 to Twitch and YouTube at the same time**, with hardware encoding to spare. The RTX 4070 Laptop is a high-power configuration (115 W default, up to 140 W) [MEASURED], and its encoder supports H.264, HEVC and AV1 [MEASURED driver registration]. Sustained performance is still [BENCH].
- **What holds it back today is the everyday workload, not the hardware.**
  - Windows has committed **95.5 % of its memory limit**, and the pagefile has grown to **43 GB** [MEASURED].
  - Chrome alone holds about 43 GB of committed memory (9.6 GB of it in RAM) [MEASURED].
  - Streaming from a trimmed state is the single biggest free improvement.
- **Storage is the clearest hard limit for recording.** C: has **64.5 GB free**, which is about 34 GB usable after a safety reserve [MEASURED/EST]. That's roughly 2 hours of edit-quality 1080p60 footage.
- **Network:** 40.7 Mbps upload [USER] is enough for one or two 1080p60 streams. Stability on Wi-Fi under heavier household use is unproven. The Wi-Fi link itself looks healthy (5 GHz, −56 dBm, 0 errors) [MEASURED].
- **Twitch account limits matter.** As a non-Affiliate:
  - Twitch may not provide lower-quality versions for your viewers.
  - 2K (1440p) is not available.
  - Enhanced Broadcasting and Dual Format (horizontal plus vertical) *are* available [DOC].
- **Simulcasting rules** require Twitch's viewing experience to be no worse than other platforms'. Merged chat is not allowed on the Twitch stream while simulcasting [DOC excerpt]. → Keep Twitch at the same resolution and frame rate as everywhere else.
- **Displays are not limited by the dock.** Both external monitors are Lenovo T24i-10s whose own maximum is 1080p at 60 Hz [MEASURED]. Your only screen above 60 Hz is the built-in 144 Hz panel, which runs through the Intel GPU (hybrid graphics mode) [MEASURED].
- **Your Logitech webcam is not detected.** Only the built-in HP camera is present [MEASURED]. *[Superseded 16:39: C310 detected after being connected.]*
- **OBS, Discord, NVIDIA Broadcast and any music-production software (DAW) are not installed** [MEASURED]. *[Superseded for OBS 16:39: OBS 33.0.3 installed.]*

## 2. Verified system specifications

- **CPU:** i7-13700HX, 16 cores / 24 threads.
- **RAM:** 32 GB DDR5-4800 (2×16 GB, both slots used).
- **GPU:**
  - RTX 4070 Laptop, 8 GB VRAM, driver 610.91.
  - Power limit 115 W default, 129 W currently enforced, 140 W maximum.
  - Plus Intel UHD Graphics (integrated).
- **Storage:** KIOXIA 1 TB NVMe, 64.5 GB free.
- **Wi-Fi:** Wi-Fi 6E AX211.
- **Wired network:** Realtek GbE port on the laptop, plus the dock's Ethernet port.
- **System:** BIOS F.08; Windows 11 Home build 26300; virtualization-based security and memory integrity are on.

Details: [02-system-inventory.md](02-system-inventory.md).

## 3. Confirmed physical setup

- **Power:** plugged in, battery 100 % [MEASURED].
- **Windows power plan:** Balanced [MEASURED].
- **OMEN performance mode:** unknown. Reading it requires admin [UNVERIFIED].
- **Cooling:** built-in only [USER].

**Displays:**

| Display | Model | Max refresh | Driven by | Role now |
|---|---|---|---|---|
| Internal | 17.3" 1080p (CMN1774) | **144 Hz** | Intel iGPU | Secondary |
| External 1 | Lenovo T24i-10 23.8" | **60 Hz** | NVIDIA (via dock) | **Primary** |
| External 2 | Lenovo T24i-10 23.8" | **60 Hz** | NVIDIA (via dock) | Secondary |

- **Dock:** ThinkPad USB-C Dock Gen 2. It uses DisplayPort over USB-C, not DisplayLink. Its Ethernet port is present but unused [MEASURED].
- **Microphone:** Yeti Classic detected over USB [MEASURED]; closed-back headphones [USER].
- **Webcam:** the Logitech webcam was **not found** [MEASURED].

## 4. Current application and resource use (State A, 122 s sample)

- **CPU:** 12.8 % average, 27.6 % peak [MEASURED].
- **Memory:**
  - Physical memory available: 5.4 GB [MEASURED].
  - Committed: **76.5 of 80.1 GB** [MEASURED].
  - Bursts of memory being read back from disk: up to 2,114 page reads per second [MEASURED].
- **GPU:** idle. **2.1 GB of VRAM is already in use at the desktop** [MEASURED].
- **Top memory users:** Chrome (135 processes), VS Code, Edge WebView, R, Claude Code [MEASURED].
- **Top idle CPU user:** OMEN Light Studio, the RGB lighting app (1.9 %) [MEASURED].
- **What closing apps would actually free:**
  - State B (moderate trim): **~8–9 GB of RAM and ~45 GB of committed memory** [EST].
  - **The earlier "~25 GB" claim was wrong.**

Details: [03-background-process-analysis.md](03-background-process-analysis.md).

## 5. Network performance and limitations

**Wi-Fi link** [MEASURED]:
- 5 GHz, channel 44, Wi-Fi 6 (802.11ax), WPA3.
- Signal: RSSI −56 dBm.
- Link rates: 1,134 Mbps receive / 721 Mbps transmit.
- 0 packet errors.
- 55 nearby Wi-Fi networks are visible; the 2.4 GHz band is congested.
- A VPN client is installed, but the tunnel is down [MEASURED].

**Speed tests (light household load)** [USER]:
- 40.7 Mbps up / 475 Mbps down.
- Latency: 13–17 ms idle, rising to 49 ms during a download.
- Jitter during upload: 20 ms.
- Packet loss: 0 %.

**Budget for all simultaneous uploads combined:**

| Tier | Upload you can use |
|---|---|
| Conservative | ~15 Mbps |
| Moderate | ~22 Mbps |
| Aggressive (Ethernet with proven headroom) | ~28 Mbps |

**What this means:**
- **Throughput is fine. Stability is the unknown.**
- **Ethernet** is recommended to test for stability; it isn't needed for speed.
- **Your 1,000 Mbps advertised download speed is irrelevant to streaming**, which depends on upload.

## 6. Display and dock findings

- **The 60 Hz limit is the monitors themselves, not the dock** [MEASURED EDID].
- **No HDR** on any connected display [MEASURED].
- **Variable refresh rate (VRR):** unverified.
- **Built-in panel = hybrid (Optimus) path:** games shown on the internal screen are rendered by NVIDIA and then copied to the Intel GPU for display [MEASURED routing]. Whether a MUX switch exists to bypass this is [UNVERIFIED]; check OMEN Gaming Hub.

**Recommended arrangement:**
- **Competitive play (>60 FPS):** the built-in 144 Hz panel.
- **60 FPS or visually rich play:** the primary T24i-10.
- **OBS:** on the second T24i-10.
- **Chat and dashboards:** on whichever screen is left.

**OBS setup:**
- Run OBS on the NVIDIA GPU (a setting change; needs your approval).
- Use Game Capture.
- Avoid Display Capture of the internal panel, which can come out black or costly because of the cross-GPU copy.

## 7. Hardware encoding

- **NVENC:** H.264, HEVC and AV1 are all registered with the driver [MEASURED].
- **NVENC engines:** most likely one physical engine [UNVERIFIED].
- **Session limit:** up to **12 simultaneous encode sessions** per system [DOC, NVIDIA SDK 13.1]. Sessions share that one engine's throughput, so real capacity needs testing [BENCH].
- **QuickSync (Intel):** H.264 and HEVC available as an optional second encoder [MEASURED]. QuickSync AV1 is doubtful [UNVERIFIED].
- **x264 (CPU encoding):** only sensible for non-gaming streams [EST].

Details: [04-platform-and-encoding-analysis.md](04-platform-and-encoding-analysis.md).

## 8. Laptop power and thermal findings

**GPU** [MEASURED]:
- Power limit 115 W default, 129 W currently enforced, 140 W maximum.
- Target temperature 87 °C.
- Idle: 47 °C at 5 W.
- Throttle counters since boot are negligible.

**CPU:**
- Package temperature, power draw and power limits **could not be read** without HWiNFO or admin [UNVERIFIED].
- One ACPI thermal zone read 59.9 °C, but that sensor is not the CPU package.

**Balanced vs. Performance mode** and whether built-in cooling holds up over 2–4 hours: [BENCH] (tests B9/B10). A cooling pad is not justified yet.

## 9. Antivirus and security findings

- **Defender:** the only antivirus registered with Windows Security Center, running in **active** mode with real-time protection on [MEASURED].
- **McAfee:** Total Protection is installed and its services are running, but it is **not registered as the antivirus provider**. Whether it's actually scanning is [UNVERIFIED]. Its overhead is about 0.1–0.15 GB of RAM and ~0 % CPU [MEASURED].
- **No evidence of two products scanning in real time at once**, and no demonstrated performance impact.
- Whether to keep or uninstall McAfee is your call; I made no changes.

## 10. Audio and production considerations

**Fan noise:** the Yeti is likely to pick up laptop fan noise in Performance mode at 12 o'clock gain [EST]. Free fixes to try:
- Use cardioid mode.
- Speak into the side of the mic.
- Move the mic closer (4–8 in) and lower the gain.
- Put the laptop behind the mic.

**Processing:**
- OBS chain: RNNoise → expander → compressor → limiter.
- Blue VO!CE is already installed via G HUB. Don't stack it with OBS filters.
- NVIDIA Broadcast is optional; it's not installed and costs GPU time.

**Webcam:** find and reconnect the Logitech before considering anything new. The built-in HP camera works as a fallback.

**Music:** keep it on a separate audio track. Licensing applies on both Twitch and YouTube.

## 11. Preliminary gaming and streaming capabilities (all [BENCH])

**Fortnite** — current setup: DX12, High-ish, Lumen off, Nanite on, capped at 60 FPS [MEASURED].
- Officially supported: DLSS, Reflex, DX12 hardware ray tracing [DOC].
- Frame generation: unverified.
- Capping FPS while streaming is recommended.

**Minecraft Java** — current setup: vanilla, render distance 29, VSync on [MEASURED].
- Render distance 12–16 and Sodium are typical streaming choices [EST].
- Java memory: 4–8 GB; more rarely helps [EST].
- Bedrock is not installed.

**Non-gaming streams** (coding, Just Chatting, music) leave the GPU nearly idle, which allows the highest stream quality.

## 12. Individual platform feasibility

| Platform | Feasible? | Best candidate |
|---|---|---|
| Twitch | Yes | H.264 1080p60, 6,000 kbps CBR; or Enhanced Broadcasting for viewer quality options |
| YouTube | Yes | AV1 1080p60, 8–12 Mbps; 1440p60 AV1 14–18 Mbps only when streaming to YouTube alone |
| Kick | Yes | H.264 1080p60, up to 8,000 kbps (Kick's maximum) |
| TikTok LIVE | Depends on your account | Unverified eligibility (follower count, region) |

## 13. Multistreaming feasibility

| Scenario | Encodes | Upload | Status |
|---|---|---|---|
| Twitch + YouTube, one shared H.264 encode | 1 | ~13 Mbps | **Promising** |
| Twitch H.264 + YouTube AV1, same resolution | 2 | ~15–17 Mbps | Promising; parity rule ambiguous |
| Twitch + YouTube + Kick, shared encode | 1 | ~19–20 Mbps | Promising at the moderate network tier |
| Cloud relay (Restream free: 2 channels) | 1 | ~7–9 Mbps | Lowest load; adds relay latency and branding |
| Twitch Enhanced Broadcasting + YouTube | ~4 | ~18–22 Mbps | Running both at once is technically uncertain |
| Horizontal + vertical (Twitch Dual Format or YouTube dual stream) | 3–6 | 12–20 Mbps | Highest encoder load; needs testing |

## 14. Candidate OBS configurations (preliminary)

**Settings shared by all profiles:**
- Canvas: 1920×1080.
- Color: NV12, Rec. 709, partial range.
- Keyframe interval: 2 s.
- NVENC: High Quality tuning, two-pass at quarter resolution, psycho-visual tuning on, look-ahead off, 2 B-frames.
- Audio: AAC 160 kbps.

**Profiles:**

| Profile | Stream settings | Recording |
|---|---|---|
| 1. Competitive | Game: internal 144 Hz, Reflex on, cap 141–144. Stream: H.264 1080p60 (or 936p60), 6,000 kbps, preset P4–P5 | Same as stream |
| 2. Max quality | YouTube only: AV1 1080p60 10–12 Mbps, preset P6, or 1440p60 AV1 14–18 Mbps. Game capped at 60 | Optional |
| 3. Balanced *(start here)* | H.264 1080p60, 6,000 kbps, P5, shared to Twitch + YouTube. Alternative: separate YouTube AV1 1080p60 at 8 Mbps | Same as stream, or Profile 5 |
| 4. Max multistream | Single shared encode to 3 platforms, or a cloud relay | — |
| 5. Stream + high-quality recording | Profile 3 | HEVC/AV1 CQ 18–22, MKV, 5 audio tracks |
| 6. Coding / music | 1080p30 or 60; YouTube-only can use a 1440p30 canvas | Optional |

Full tables: [05-preliminary-streaming-feasibility.md](05-preliminary-streaming-feasibility.md).

## 15. Local recording and storage

About 34 GB is usable now (64.5 GB free minus a ~30 GB reserve). Hours of recording that fit:

| Recording quality | Hours |
|---|---|
| Same as stream (6 Mbps) | ~12 |
| 12 Mbps | ~6 |
| 20 Mbps (edit quality) | ~3.8 |
| 40 Mbps | ~1.9 |

- Reducing committed memory and rebooting may shrink the 43 GB pagefile and roughly double the usable space [EST].
- **Never record to G:** — it's the Google Drive virtual drive, not a physical disk.

## 16. Confirmed and suspected bottlenecks

**Confirmed conditions:**
- Commit at 95.5 % in State A.
- Low SSD free space for recording.

**Suspected:**
- Wi-Fi stability under household load.
- NVENC throughput with 3+ encodes.
- VRAM at Epic quality with Lumen or ray tracing, plus OBS.
- The Optimus copy cost on the internal panel.

**Not bottlenecks:**
- The dock.
- Antivirus overlap.
- CPU at idle.

**Unknown:**
- Sustained thermals and power sharing between CPU and GPU.

## 17. Free optimizations (your action or approval required)

1. Stream from State B or C: keep 5–10 Chrome tabs open, close idle development and chat apps.
2. Reboot afterward so the pagefile can shrink.
3. Pause OneDrive and Google Drive sync, and keep the VPN off while live.
4. Try an Ethernet cable, either at the laptop or at the dock.
5. Cap game FPS while streaming.
6. Set OBS to the NVIDIA GPU and use Game Capture.
7. Check OMEN Gaming Hub for a MUX setting and for Performance mode.
8. Adjust mic technique, pattern and gain.
9. Reconnect the Logitech webcam.
10. Decide on McAfee.

## 18. Potential hardware upgrades

| Upgrade | Verdict |
|---|---|
| **More storage** (2nd M.2 slot if free, or an external USB-C SSD) | **Most justified**, if you want hours of edit-quality recordings. Try the free space recovery first. |
| Ethernet cable | Cheap; test the stability benefit first |
| 64 GB RAM | **Not justified.** The pressure comes from the workload, and 64 GB support is unverified. |
| Cooling pad | Not justified until the thermal tests (B9/B10) |
| Bypassing the dock / new monitors | No benefit for the current monitors; the built-in panel already does 144 Hz |
| Webcam or microphone | Not justified. Fix detection and mic technique first. |
| Capture card / streaming PC | Not justified |

## 19. Remaining uncertainties

- Real NVENC capacity.
- CPU temperatures and power limits.
- OMEN mode and MUX switch.
- Fan noise in the mic.
- Wi-Fi vs. Ethernet stability under household load.
- Connection quality to Twitch's and YouTube's ingest servers.
- Whether Enhanced Broadcasting and YouTube work together.
- Exact Twitch simulcast wording (the help pages couldn't be read directly).
- Game FPS and frame times with OBS running.
- Where the webcam is.
- TikTok eligibility.
- Maximum supported RAM.

## 20. Prioritized next steps

1. **You (no approval needed):**
   - Check whether the Logitech webcam is plugged in.
   - Look in OMEN Gaming Hub for the current performance mode and any graphics-mode / MUX option.
   - Read Twitch's Simulcasting Guidelines in a browser.
   - Check whether an Ethernet cable can reach the laptop or the dock.
2. **Approve benchmarks B0–B3:** background-state baselines using the existing tools.
3. **Approve PresentMon** (and optionally HWiNFO), then run B4–B5 gaming-only baselines with you playing.
4. **Approve the OBS install**, then run B6–B8 local recording and encode tests. Nothing gets streamed at this stage.
5. Then B9–B10 (power and thermals), B22 (audio), B11–B13 (network), and B14–B17 (ingest tests).

Plan: [06-benchmark-plan.md](06-benchmark-plan.md).

## 21. Supporting reports

- [13-post-reboot-baseline.md](13-post-reboot-baseline.md) — **Phase 2:** restart, Defender/McAfee verification, configuration persistence, clean B0 baseline, A vs T vs B0 comparison, storage, upgrade view, State B plan
- [08-pre-reboot-update.md](08-pre-reboot-update.md) — webcam, OBS, McAfee/Defender, OMEN, current resources and storage (pre-reboot)
- [09-omen-configuration-analysis.md](09-omen-configuration-analysis.md) — power modes, SPG, battery drain, Hybrid/Discrete, Network Booster
- [10-platform-policy-update.md](10-platform-policy-update.md) — Twitch simulcast FAQ analysis and compliant patterns
- [11-prioritized-benchmark-plan.md](11-prioritized-benchmark-plan.md) — staged Phases 0–10, minimum vs expanded paths, Phase 4 protocol
- [12-manual-preparation-checklist.md](12-manual-preparation-checklist.md) — prep, restart, post-reboot checks, next prompt

- [00-initial-diagnostics.txt](00-initial-diagnostics.txt) — first-session results (unchanged)
- [01-requirements-and-plan.md](01-requirements-and-plan.md) — requirements and constraints
- [02-system-inventory.md](02-system-inventory.md) — hardware, software, displays, network, games
- [03-background-process-analysis.md](03-background-process-analysis.md) — memory pressure, operating states, antivirus
- [04-platform-and-encoding-analysis.md](04-platform-and-encoding-analysis.md) — platform rules, simulcast policy, encoders
- [05-preliminary-streaming-feasibility.md](05-preliminary-streaming-feasibility.md) — profiles, budgets, storage, upgrades
- [06-benchmark-plan.md](06-benchmark-plan.md) — test matrix and approvals
- [07-diagnostic-evidence.md](07-diagnostic-evidence.md) — commands, outputs, inconsistencies, corrections

## Decision matrix

> *Note 2026-11-26 (Phase 2):* the "Background-limited? — in State A" entries below describe the everyday workload. In the post-reboot prepared state (B0), commit is 29 % with 44.8 GiB headroom, so those scenarios are **not** background-limited at the desktop. Their behaviour under game + OBS load is still [BENCH]. The webcam row's "not detected" was superseded at 16:39 (C310 detected).

| Scenario | Tech supported | Promising, unverified | Hardware-limited? | Background-limited? | Storage-limited? | Network-stability-limited? | Platform/account-limited? | Not supported | Needs benchmark |
|---|---|---|---|---|---|---|---|---|---|
| Twitch 1080p60 H.264 | ✔ | ✔ | — | in State A | — | possible | non-Affiliate transcodes | — | ✔ |
| Twitch Enhanced Broadcasting | ✔ | ✔ | NVENC load | — | — | needs ~9–12 Mbps | ✔ available | — | ✔ |
| Twitch 2K (1440p) | — | — | — | — | — | — | **✔ Affiliates/Partners only** | **✔ for this account** | — |
| YouTube 1080p60 AV1 | ✔ | ✔ | — | in State A | — | — | — | — | ✔ |
| YouTube 1440p60 (YouTube only) | ✔ | ✔ | — | — | — | moderate tier | parity issue if simulcasting | — | ✔ |
| YouTube 4K60 | ✔ (YouTube accepts it) | — | — | — | — | **✔ (~35 Mbps)** | — | impractical | — |
| Kick 1080p60 | ✔ | ✔ | — | — | — | — | — | — | ✔ |
| TikTok LIVE | ? | — | — | — | — | — | **✔ eligibility unknown** | — | — |
| Twitch + YouTube 1080p60 | ✔ | ✔ | — | in State A | — | moderate | parity (ambiguous across codecs) | — | ✔ |
| Twitch + YouTube + Kick | ✔ | ✔ | NVENC if separate encodes | — | — | **✔** | — | — | ✔ |
| Horizontal + vertical live | ✔ | ✔ | **✔ NVENC** | — | — | **✔** | — | — | ✔ |
| Cloud relay multistream | ✔ | ✔ | — | — | — | — | free-tier limits | — | ✔ |
| Stream + same-quality recording | ✔ | ✔ | — | — | minor | — | — | — | ✔ |
| Stream + high-quality recording | ✔ | ✔ | NVENC | — | **✔** | — | — | — | ✔ |
| Standalone high-quality recording | ✔ | ✔ | — | — | **✔** | — | — | — | ✔ |
| Fortnite competitive 144 Hz + stream | ✔ | ✔ | Optimus copy? | in State A | — | — | — | — | ✔ |
| Fortnite Epic + Lumen/RT + stream | ✔ | — | **✔ VRAM/GPU** | in State A | — | — | — | — | ✔ |
| Minecraft heavy shaders + stream | ✔ | — | **✔ GPU/VRAM** | — | — | — | — | — | ✔ |
| Coding / AI-agent stream | ✔ | ✔ | — | heavy local builds | — | — | — | — | ✔ |
| Music-production stream | ✔ | — | — | — | — | — | — | needs a DAW installed | ✔ |
| Webcam with background removal | ✔ | — | GPU cost | — | — | — | — | **webcam not detected** | ✔ |
