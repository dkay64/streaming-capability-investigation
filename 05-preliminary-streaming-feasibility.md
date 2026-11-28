# 05 — Preliminary Streaming Feasibility

> *Generalized for publication (2026-11-27):* VPN, remote-access, web-server and database software are named by category only in this copy. The unredacted original is under `private/originals/` (local only; see `docs/PUBLIC-RELEASE-NOTES.md`).

> **Everything in this file is a preliminary candidate pending controlled benchmarks.** No configuration here has been validated by gaming, encoding, or streaming tests. FPS figures are deliberately not stated because none have been measured.

> **UPDATE 2026-11-26 (pre-reboot):** (1) OBS 33.0.3 is installed (not yet configured). (2) Webcam detected: Logitech C310, 720p30 — adequate for a facecam. (3) OMEN offers a **Discrete** graphics mode (restart required; MUX likely): the "Optimus copy" risk for internal-panel gaming can be tested in Phase 9; Hybrid retained for baselines; QuickSync may be unavailable in Discrete. (4) NVIDIA enforced limit 140 W in Performance mode. (5) Policy: Profile 2's "YouTube 1440p" and Profile 3b's separate AV1 encode carry the cautions in [10](10-platform-policy-update.md). (6) Storage now 62.8 GB free → ~32 GB usable; first 15-min test needs ≤ 4.5 GB. (7) Network Booster should stay OFF (may deprioritize OBS upload). Original content retained below.

> **UPDATE 2026-11-26 18:50 (post-reboot, Phase 2 — see [13](13-post-reboot-baseline.md)):** (1) Desktop memory pressure is gone in the prepared state: commit 29.3 % (18.55 of 63.29 GiB), 16.9 GiB available, page reads 5.3/s; the "background-limited in State A" caveats apply only if the everyday workload returns. (2) Storage: C: **68.8 GiB free** (pagefile shrank 43,981 → 32,406 MiB) → **≈ 38.8 GiB (≈ 41.6 GB) usable** with the 30 GiB reserve: ~15 h at 6 Mbps, ~4.6 h at 20 Mbps, ~2.3 h at 40 Mbps. hiberfil.sys (12.7 GiB) is a further free-space option (admin, user decision). (3) Wi-Fi now associates on **6 GHz ch 165** (was 5 GHz ch 44) — the earlier speed tests may not represent the current link. (4) All profiles below remain unvalidated candidates.

Inputs: [02-system-inventory.md](02-system-inventory.md), [03-background-process-analysis.md](03-background-process-analysis.md), [04-platform-and-encoding-analysis.md](04-platform-and-encoding-analysis.md).

## 1. Key constraints that shape every scenario

| Constraint | Evidence | Effect |
|---|---|---|
| Upload ≈ 40.7 Mbps measured under **light** household load | [USER] | Budget tiers below; not guaranteed |
| Wi-Fi 5 GHz, RSSI −56 dBm, 0 errors; dense RF environment; loaded latency up to 49 ms, upload jitter 20 ms | [MEASURED]/[USER] | Throughput adequate; long-session stability unproven |
| Twitch non-Affiliate: transcodes not guaranteed; no 2K | [DOC] | Twitch source bitrate is what many viewers get unless EB is used |
| Twitch simulcast quality-parity wording | [DOC excerpt] | Equal resolution/fps for Twitch when simulcasting (conservative) |
| One NVENC engine (likely), session cap 12 | [UNVERIFIED]/[DOC] | Many outputs share one engine's throughput |
| GPU: 115 W default, up to 140 W | [MEASURED] | High-tier laptop 4070 configuration; sustained clocks [BENCH] |
| VRAM 8 GB, 2.1 GB used at desktop | [MEASURED] | ~5.8 GB for game + OBS; matters for High/Epic Fortnite and shaders [EST] |
| Commit 95.5 % in State A | [MEASURED] | Run streams from State B/C |
| SSD 64.5 GB free, pagefile 43 GB | [MEASURED] | High-quality recording hours are limited |
| External monitors max 1080p60; internal 1080p144 on iGPU (Optimus) | [MEASURED] | Competitive >60 FPS play belongs on the internal panel |

## 2. Network budget tiers (total of all simultaneous uploads)

| Tier | Share of 40.7 Mbps | Usable for streams | Rationale |
|---|---|---|---|
| **Conservative** | ~35–40 % | **≈ 14–16 Mbps** | Heavier household usage, Wi-Fi variance, gaming traffic, overhead; aligns with Kick's "under half your upload" |
| **Moderate** | ~55 % | **≈ 22 Mbps** | Typical evenings if household usage is moderate (unmeasured) |
| **Aggressive** | ~70 % | **≈ 28 Mbps** | Only with Ethernet and confirmed headroom under heavy household load |

Bandwidth is unlikely to be the limit for a single stream or Twitch+YouTube at 1080p60. **Stability (jitter, Wi-Fi contention, bufferbloat) is the open risk**, not raw throughput. Previous conclusion "network is the main risk" → **partially supported; reframed to stability**.

Advertised 1,000 Mbps vs measured 475 Mbps download is **irrelevant to streaming** (upload-bound). The VPN tunnel was not active [MEASURED]; if connected during a stream it would add a hop and could reduce throughput/raise latency [EST]. OneDrive/Google Drive uploads compete for upload bandwidth when syncing [EST].

## 3. Display and GPU-routing recommendation

| Use | Recommended display | Why |
|---|---|---|
| Competitive play at 120–144 FPS (Fortnite) | **Internal 144 Hz panel** | Only display above 60 Hz. Rendering on NVIDIA with Optimus copy to iGPU adds a small overhead/latency [EST]; a MUX/discrete mode (if present in OMEN Gaming Hub) would remove it — **verify, requires reboot and approval** |
| 60 FPS quality play, Minecraft shaders, cinematic | External T24i-10 (primary) | NVIDIA renders and scans out directly; 60 Hz cap matches a 60 FPS target |
| OBS preview, stats, audio mixer | Second T24i-10 | Keeps OBS off the game display |
| Chat, dashboards, alerts | Remaining screen (internal when gaming on external, or vice-versa) | |

OBS should run on the NVIDIA GPU (Windows Graphics settings — **a setting change; needs approval**). Use **Game Capture** (hooks the game's swapchain; works regardless of which display shows it). **Display Capture of the internal panel from OBS running on NVIDIA may be black or costly** due to cross-adapter copy [EST]. The dock does not limit any current display (monitors are natively 60 Hz) [MEASURED]. Connecting the 60 Hz monitors directly instead of via the dock would not raise refresh rate [EST]; any latency difference is unmeasured [BENCH].

## 4. Candidate profiles

All profiles: OBS Studio (not installed — installation requires approval), base canvas 1920×1080, color format NV12, Rec. 709, partial range, audio AAC 48 kHz, keyframe interval 2 s, Process priority Normal. NVENC options: Tuning High Quality, Multipass "Two Passes (Quarter Resolution)", Psycho-visual tuning on (adaptive quantization), Look-ahead off (re-test), B-frames 2, GPU 0.

### Profile 1 — Maximum competitive gaming performance
- **Game:** Fortnite Performance mode *or* DX12 low/competitive, internal 144 Hz panel, FPS cap 141–144 (or uncapped test), Reflex On (+Boost to test), DLSS Quality/Balanced vs native to test.
- **Stream:** Twitch-only or Twitch+YouTube shared encode — NVENC H.264, CBR **6,000 kbps**, 1080p60 (or **936p60 at 6,000 kbps** if GPU headroom is tight), preset **P4–P5**, profile High.
- **Encodes:** 1. **Upload:** ~6.5 Mbps.
- **Trade-offs:** lowest encoder load; minimal scene (game + mic + small alert); webcam off or simple crop. Twitch non-Affiliate viewers may lack lower qualities → consider EB (Profile 4) if viewers report buffering.
- **Risk:** Optimus copy on the internal panel; OBS rendering 60 FPS while game runs 144 FPS (normal).

### Profile 2 — Maximum stream visual quality
- **Game:** 1080p, FPS **capped at 60** (frees GPU headroom for OBS/encoder), High/Epic, Lumen/HW RT only if FPS stays stable; external 60 Hz monitor.
- **YouTube only:** NVENC **AV1**, CBR **10–12 Mbps 1080p60**, preset P6, or **1440p60 AV1 14–18 Mbps** upscaled from the 1080p canvas (Lanczos). Upscaling adds no real detail but can earn YouTube's higher-bitrate transcode ladder, often improving 1080p playback quality [EST/[3P] community practice; **not an official YouTube statement**]. **Do not simulcast to Twitch while doing 1440p** (parity).
- **Twitch only:** NVENC H.264 6,000 kbps 1080p60, preset P6 — or EB.
- **Upload:** 11–19 Mbps (YouTube); fits Conservative→Moderate.

### Profile 3 — Balanced gaming and streaming (recommended starting point)
- **Game:** Fortnite DX12, High textures/Medium effects, Lumen off, Nanite on (current config is close), DLSS Quality, Reflex On, cap **60** on external or **120** on internal (test both).
- **Twitch + YouTube (compliant):** 
  - Option 3a (single encode): NVENC H.264 CBR **6,000 kbps 1080p60**, P5 → Twitch + YouTube via OBS multistream plugin or cloud relay. 1 encode, ~6.5 Mbps (relay) or ~13 Mbps (local dual).
  - Option 3b (separate encodes): Twitch H.264 6,000 kbps 1080p60 + YouTube **AV1 1080p60 8 Mbps** (comparable quality; parity [AMBIG]). 2 encodes, ~15 Mbps.
- **Recording:** "same as stream" (no extra encode) or a separate high-quality track (Profile 5).

### Profile 4 — Maximum practical multistreaming
| Variant | Setup | Encodes | Upload | Notes |
|---|---|---|---|---|
| 4a Local, 3 platforms | One H.264 6,000 kbps 1080p60 encode → Twitch + YouTube + Kick (Kick ≤ 8,000) | 1 | ~19–20 Mbps | Moderate tier; plugin reuse of one encoder [ASSUMED per plugin] |
| 4b Cloud relay | One 6–8 Mbps encode → Restream (free: 2 channels; paid: 3+) | 1 | ~7–9 Mbps | Lowest upload and GPU load; adds relay latency and a dependency; branding on free tier [3P] |
| 4c Twitch EB + YouTube | EB (Auto, Max Video Tracks 3) + YouTube AV1 1080p60 8 Mbps | ~4 | ~18–22 Mbps | Gives Twitch viewers quality options; **compatibility uncertain** — test first |
| 4d Horizontal + vertical | Twitch Dual Format (EB + Aitum Vertical) **or** YouTube dual stream (horizontal 1080p60 + vertical 1080×1920 key) | 3–6 | 12–20 Mbps | Highest NVENC load; vertical scenes need a second layout |
| 4e TikTok LIVE | Only if eligible (followers/region) — via LIVE Studio or key | +1 | +3–6 Mbps | [ACCT] unverified |
- **Practical ceiling [EST]:** within the Moderate tier, about **3 horizontal 1080p60 destinations sharing one encode**, or **Twitch + YouTube with separate encodes plus a vertical output**, is the realistic maximum before network stability and NVENC throughput need proof. 4K streaming is technically accepted by YouTube but **not sensible** from a 1080p source on this upload (35 Mbps recommended) [DOC/EST].

### Profile 5 — Streaming with high-quality local recording
- Stream per Profile 3; **recording:** NVENC **HEVC or AV1, CQ/CQP 18–22**, preset P5, 1080p60, container **MKV** (or Hybrid MP4 in recent OBS) with remux; **separate audio tracks**: 1 = full mix, 2 = mic, 3 = game, 4 = Discord/voice, 5 = music (keep music off VOD/YouTube uploads where licensing is unclear).
- Encodes: 2 (stream + record). For editing in Premiere Pro 2024/2025: HEVC is broadly supported; AV1 decode/import support should be checked in the installed version [UNVERIFIED].
- Alternative with no extra encode: record "same as stream" (6 Mbps quality) — sufficient for Shorts/clips, weaker for edited YouTube uploads.
- Standalone recording (no stream): 1440p60 upscaled or 1080p60 at CQ 16–20 HEVC/AV1, preset P6–P7; or NVIDIA app/ShadowPlay instant replay (already installed).

### Profile 6 — Coding, music production, non-gaming content
- GPU and NVENC are nearly idle without a game → **highest stream quality at lowest risk**. Canvas 1080p (or 1440p canvas on YouTube-only streams for crisp text), **30 FPS** is sufficient for code/desktop and halves encode load; 60 FPS for music performance/motion.
- Twitch: H.264 6,000 kbps 1080p30 (text clarity) or 1080p60; YouTube: AV1 1080p30 6–8 Mbps or 1440p30 AV1 ~10 Mbps (YouTube-only).
- x264 "faster/medium" is viable here (16-core CPU, no game) but NVENC is simpler and keeps CPU free for builds/agents [EST].
- Watch local agent/build CPU spikes; OBS process priority "Above normal" is a candidate setting (approval).
- Music production: **no DAW is installed** [MEASURED]; when one is chosen, route via ASIO/WASAPI; OBS audio monitoring adds latency — monitor through the DAW/Yeti jack instead.

## 5. Streaming resolution analysis

| Output | When it makes sense | Bitrate guidance (H.264 / AV1-HEVC) [DOC/EST] |
|---|---|---|
| 720p60 | Twitch at ≤4,500 kbps; weak upload; viewers on mobile | 3,500–4,500 / 2,500–3,500 kbps |
| 936p60 (1664×936) | Twitch 6,000 kbps when fast motion makes 1080p60 blocky | 6,000 / — |
| 1080p60 | Default for Twitch (6,000), YouTube (8–12 AV1), Kick (≤8,000) | 6,000–8,000 / 8,000–12,000 |
| 1440p60 | YouTube-only (upscaled); Twitch 2K **not available** (non-Affiliate) | — / 14,000–18,000 |
| 4K60 | Not recommended (1080p source, ~35 Mbps) | — / 30,000–40,000 |
| 30 FPS | Coding, talk, slow content; better per-frame quality at same bitrate | ~60–70 % of the 60 FPS figure |

Resolution layers: game render resolution (e.g., DLSS internal ~67 % of 1080p in Quality) → displayed 1920×1080 → OBS canvas 1920×1080 → output (same or scaled) → recording (may differ) → platform ingest → viewer playback (platform transcodes; on Twitch non-Affiliate maybe source-only). **The monitor resolution does not limit OBS output**, but upscaling above the canvas adds no detail.

## 6. Game-specific preliminary guidance

### Fortnite (current: DX12, High-ish, Lumen off, Nanite on, cap 60, 1080p) [MEASURED config]
| Goal | Candidate settings | Expected trade-off |
|---|---|---|
| Competitive | Performance mode (lower GPU/CPU cost, simplified visuals) or DX12 Low; view distance Epic/Far; Reflex On; cap 141–144 on internal panel | Highest FPS/lowest latency; less visual fidelity for viewers |
| Balanced | Current config + DLSS Quality + Reflex; cap 60 (external) / 120 (internal) | Good visuals, GPU headroom for OBS |
| Max quality | DX12 Epic, Lumen + Nanite, HW ray tracing optional, DLSS Quality/Balanced, cap 60 | Highest GPU and VRAM use; watch VRAM (~5.8 GB free after desktop) |
- Fortnite officially supports **DLSS, Reflex, and DX12 hardware ray tracing** on RTX GPUs [DOC: NVIDIA Fortnite RTX article]; **DLSS Frame Generation support is unverified** — do not plan around it.
- Capping FPS (e.g., 60 or 120 instead of uncapped) reserves GPU time for OBS compositing and reduces "encoding lag"/"rendering lag" risk [EST]; validate with B-series tests.
- 4K/1440p rendering: displays are 1080p; DSR/DLDSR supersampling is possible but costly — low priority.

### Minecraft Java (current: vanilla, RD 29, sim 12, Fancy, VSync on) [MEASURED config]
- Render distance 29 is **CPU/memory-heavy** in vanilla; for streaming, RD 12–16 (sim 8–10) is a typical balanced target [EST].
- **Sodium** (Fabric) typically yields large FPS gains in vanilla-like play [3P]; **Iris** for shaders: light (e.g., Complementary Reimagined low), moderate (Complementary/BSL high), heavy (path-traced packs) — heavy packs are GPU-bound and VRAM-hungry [EST/[3P]].
- Java heap: vanilla/Sodium 4 GB; modded 6–8 GB; **more than ~8–10 GB rarely helps and adds GC pauses and commit pressure** [EST]. Installing mods/loaders requires approval.
- Bedrock is **not installed**; Bedrock RTX/Vibrant Visuals evaluation requires installation (approval).

## 7. Local recording and storage feasibility

Storage reality [MEASURED]: 64.5 GB free on C:. Recommended reserve **≈ 30 GB** (Windows/Fortnite updates of 10–20 GB, temp files, pagefile growth, editing caches) → **~34 GB usable now**. If commit is reduced (State B) and the PC is rebooted, the 43 GB pagefile may shrink substantially (amount [EST] 15–30 GB) → ~50–60 GB usable.

| Recording config | Approx. bitrate | GB / hour [EST = Mbps × 0.45] | Hours in ~34 GB | Hours in ~55 GB |
|---|---|---|---|---|
| Same as stream (H.264 6 Mbps) | 6 Mbps | 2.7 | ~12.5 | ~20 |
| 1080p60 HEVC/AV1 CQ ~23 | ~12 Mbps | 5.4 | ~6 | ~10 |
| 1080p60 HEVC/AV1 CQ ~20 (editing) | ~20 Mbps | 9 | ~3.8 | ~6 |
| 1080p60 H.264 high quality (CQ ~18) | ~40 Mbps | 18 | ~1.9 | ~3 |
| 1440p60 upscaled AV1 CQ ~20 | ~30 Mbps | 13.5 | ~2.5 | ~4 |
| 4K60 recording | ~60–80 Mbps | 27–36 | ~1 | ~1.5–2 |
| +1 audio track (AAC 160 kbps) | 0.16 Mbps | 0.07 | — | — |

CQ bitrates vary strongly with content (Fortnite foliage vs static coding). Low free space risks: pagefile growth failure, Windows/Fortnite update failures, recording stopping when the disk fills, and reduced SSD write performance near full (SLC cache shrinkage) [EST]. **Never record to G:** (Google Drive virtual drive).

## 8. Audio and production considerations

- **Fan noise [EST]:** the Yeti is a side-address condenser; at <1 ft from the mouth and 2–3 ft from the laptop, fan noise in Performance mode is likely audible at 12 o'clock gain. Free fixes to test: set the **cardioid** pattern (physical knob — unverified), speak into the **side** (Blue logo), move the mic **closer (4–8 in)** and **lower gain**, place the laptop **behind** the mic (cardioid rear null), aim exhaust vents away.
- **Processing chain (OBS):** Noise suppression (**RNNoise** — CPU, low cost) → Expander or Noise Gate → Compressor (≈3:1–4:1) → Limiter (−1 dB). NVIDIA Broadcast noise removal (GPU, not installed) is stronger but uses GPU time while gaming. **Blue VO!CE via G HUB is already installed** and runs on the mic before OBS — avoid double-processing.
- Monitor via the **Yeti headphone jack** (zero-latency); avoid OBS monitoring on the game audio device to prevent echo/latency.
- Per-content audio profiles: gaming (stronger suppression, gate), Just Chatting/coding (lighter suppression), music/vocals (suppression off, gain staged, limiter only).
- **Webcam:** the Logitech 720p webcam is **not detected** [MEASURED]. The internal HP Wide Vision HD camera is available as a fallback. 720p is adequate for a facecam window; background blur/removal costs GPU (NVIDIA Broadcast) or CPU/GPU (OBS plugin) — both installs [EST].
- **Music licensing:** Twitch and YouTube enforce copyright on VODs/streams; use licensed or royalty-free music and keep music on its own track so VOD/recording copies can exclude it [DOC general/ASSUMED].
- Merged chat and combined alerts are **not allowed on the Twitch stream while simulcasting** [DOC].

| Production level | Contents | Estimated overhead [EST] |
|---|---|---|
| Minimal | Game capture, mic (RNNoise), 1 alert browser source | OBS render ~2–4 % GPU, CPU small |
| Moderate | + webcam 720p, 2–3 browser sources (alerts, chat), music, 3–5 scenes with cut/fade | + browser-source CPU/GPU; webcam decode |
| Feature-rich | + webcam background removal, animated overlays, stinger transitions, vertical canvas, Discord capture | Highest; browser-source animations and AI background removal are the main costs |

## 9. Bottlenecks (confirmed / suspected)

| Component | Status | Evidence |
|---|---|---|
| Commit / memory pressure in State A | **Confirmed condition** (95.5 % commit, hard-fault bursts) — impact on games **suspected** | [MEASURED]; [BENCH] |
| SSD free space for recording | **Confirmed constraint** (64.5 GB free, 43 GB pagefile) | [MEASURED] |
| Network stability on Wi-Fi under household load | **Suspected** | loaded latency/jitter [USER]; long-session data missing |
| NVENC throughput with ≥3 simultaneous encodes | **Suspected** at the high end | single engine [UNVERIFIED]; no encode test |
| VRAM with Epic/Lumen/RT + OBS | **Suspected** | 2.1 GB used at desktop [MEASURED] |
| CPU | **Not a bottleneck at idle**; under gaming + streaming unknown | [MEASURED idle] |
| GPU power/thermal (115–140 W) | **Unknown** — sustained behavior needs benchmarks | [MEASURED limits only] |
| Dock / external displays | **Not a bottleneck** (monitors are natively 60 Hz) | [MEASURED] |
| Antivirus overlap | **Not demonstrated** | [MEASURED] |

## 10. Free optimizations (require user action/approval)
1. Stream from State B/C (Chrome tab discipline). 2. Reboot after reducing commit so the pagefile can shrink. 3. Pause cloud sync and keep the VPN disconnected while live. 4. Try Ethernet via the laptop port or the dock (cable only). 5. Cap game FPS while streaming. 6. Set OBS to the NVIDIA GPU; use Game Capture. 7. Check OMEN Gaming Hub for a graphics-mode (MUX/discrete) option and Performance vs Balanced. 8. Mic technique/pattern/gain adjustments. 9. Locate/reconnect the Logitech webcam. 10. Decide on McAfee.

## 11. Potential upgrades — evidence check

| Upgrade | Verdict | Necessity vs convenience | Free alternative first |
|---|---|---|---|
| Additional storage (2nd M.2 if free, or external USB-C/Thunderbolt SSD) | **Most justified** *if* high-quality recording/editing is a goal | Convenience→necessity for >2–4 h of edit-grade footage | Shrink pagefile by reducing commit; user-managed cleanup of large personal folders (e.g., 99.7 GB Videos) |
| Ethernet cable | **Low cost, likely beneficial for stability** — test first | Convenience/stability | Already have two Ethernet ports |
| 64 GB RAM | **Not justified** (pressure is workload-driven; max support unverified) | — | Trim Chrome |
| Cooling pad/stand | **Not justified yet** | Pending B7 thermal test | Performance vs Balanced comparison; vents clear |
| Direct monitor connection (bypass dock) | **No expected benefit** for current monitors | — | — |
| High-refresh external monitor | Optional convenience (internal 144 Hz already exists) | Convenience | Game on internal panel |
| New webcam | **Not justified** — first find the existing Logitech; internal camera exists | — | Reconnect existing webcam |
| New microphone | **Not justified** — Yeti is adequate; technique/processing first | — | Placement, pattern, gain, RNNoise |
| Capture card / streaming PC | **Not justified** — single-PC NVENC workflow is the standard path for this hardware | — | — |

## 12. Remaining uncertainties
NVENC multi-encode capacity; sustained GPU/CPU clocks, temps and power sharing; CPU temps (inaccessible); OMEN mode and MUX; Wi-Fi vs Ethernet stability under household load; ingest connectivity to Twitch/YouTube; EB + YouTube compatibility; exact Twitch policy wording; Fortnite/Minecraft FPS and frame times under OBS; fan noise in the mic; webcam presence/formats; Discord and DAW choices (not installed).
