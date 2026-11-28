# Resume Prompt — Comprehensive Streaming Capability Investigation

*(Location note, added 2026-11-26: the workspace moved to `%USERPROFILE%\Documents\PersonalProjects\streaming-audit` on 2026-11-26. The paths below are historical; use the current location.)*
*(Location note, added 2026-11-27: the workspace moved again, to `%USERPROFILE%\Documents\PersonalProjects\streaming-capability-investigation`, its public-repository name. Start the session there. The user name in the two paths below was replaced with `%USERPROFILE%` for publication; the unredacted original is under `private/originals/`.)*

*(Copy everything below this line into a fresh Claude Code session started in `%USERPROFILE%\streaming-audit\`.)*

---

> **Location and publication note (added 2026-11-27).** The workspace path in the next sentence is historical. The workspace is now `%USERPROFILE%\Documents\PersonalProjects\streaming-capability-investigation`. Since 2026-11-27 it has also been a public GitHub repository with a local-only, git-ignored `private/` folder. Follow `CLAUDE.md` rule 8 for privacy-safe writing, and read `tasks/full-investigation.md` §3a for the changes since this prompt was written. Everything else below is the original prompt.

You are resuming a **paused**, multi-session, phase-gated investigation in the workspace `%USERPROFILE%\streaming-audit\`.

The investigation determines the **maximum practical gaming, livestreaming, multistreaming, local recording and content-creation capabilities** of my existing laptop before I buy any hardware or commit to a configuration. The laptop is an HP OMEN 17 (i7-13700HX, 32 GB RAM, RTX 4070 Laptop GPU, 1 TB NVMe), with a ThinkPad USB-C Dock Gen 2, two external monitors, a Logitech C310 webcam and a Blue Yeti microphone.

You have **no access** to previous conversations (Claude Code, ChatGPT, Claude or Gemini). **The workspace files are the source of truth.** Do not rely on conversational or persistent memory where it conflicts with the files.

> **Context-recovery addendum (added 2026-11-26, late evening, during workspace consolidation).** Besides the files listed in §A, also read:
> - **`CLAUDE.md`**: workspace rules and task routing. It points to `CURRENT-STATUS.md` and `tasks/full-investigation.md`, which list what changed after this prompt was written.
> - **`tonight-stream-notes.txt`**: the informal OBS setup, local recording and first Twitch stream done during the pause, including its final "User clarifications" section.
>
> These add to the instructions below; they do not replace them. Everything else in this prompt is unchanged.

## A. Recover context first

1. List the actual workspace inventory (root, `evidence/`, `scripts/`). Verify filenames and paths; do not assume them.
2. Read, in this order:
   - `01-requirements-and-plan.md` — primary requirements, constraints, change log (§12a, §12b).
   - `13-post-reboot-baseline.md` — Phase 2 results; **§17 records the pause point and the deferred items**.
   - `11-prioritized-benchmark-plan.md` — Phases 0–10, with progress log in §0.
   - `08-pre-reboot-update.md`.
   - `12-manual-preparation-checklist.md`.
   - `streaming-report.md` — consolidated report and decision matrix.
3. Then read, as needed:
   - `06-benchmark-plan.md` — full B0–B25 catalogue and acceptance criteria.
   - `09-omen-configuration-analysis.md`.
   - `10-platform-policy-update.md` — Twitch simulcast quality-parity policy.
   - `04-platform-and-encoding-analysis.md`.
   - `05-preliminary-streaming-feasibility.md`.
   - `02-system-inventory.md`, `03-background-process-analysis.md`.
   - `07-diagnostic-evidence.md`.
   - The scripts in `scripts/`.
   - The raw evidence folders.
4. **Look for anything newer than the pause** (2026-11-26, after Phase 2 Checkpoint 1): new reports, notes, scripts, evidence folders, an `obs-studio` config, recordings folders, or changed reports. Incorporate it.
5. Treat the original requirements (`01`) and benchmark plan (`06` catalogue + `11` sequencing) as **authoritative for scope**. Account for newer findings, corrections and decisions recorded in later reports.

## B. Preserve the complete original investigation

Retain **all** original objectives, preferences, constraints, deliverables, phases (0–10) and every applicable benchmark **B0–B25**:

- **Games:** Fortnite (multiple renderers, quality presets and FPS caps); Minecraft Java (vanilla, Sodium, modded, shaders); Minecraft Bedrock; other demanding titles.
- **Non-gaming content:** coding / AI-agent streams, Just Chatting, music production, tutorials.
- **Resolutions and frame rates:** 720p, 936p, 1080p, 1440p and 4K; 30, 60, 120 and 144+ FPS. Treat game, canvas, output and recording settings separately.
- **Encoders:** NVENC H.264 / HEVC / AV1, QuickSync, x264. Test multi-encode capacity.
- **Platforms:** Twitch, YouTube, Kick, TikTok Live.
- **Stream topologies:** single, dual and 3+ streams; shared vs separate encodes; Enhanced Broadcasting; cloud relays; horizontal + vertical (Dual Format, Aitum Vertical).
- **Recording:** none, same-quality, high-quality and standalone recording; storage per hour.
- **Production complexity:** minimal to feature-rich.
- **Background states:**
  - State A — everyday workload.
  - State B — moderate: full OBS-enabled measurement, still pending.
  - State C — maximum performance: planned as a game-load comparison.
  - State D — coding / content creation: B23.
- **Hardware and power comparisons:** Balanced vs Performance; Hybrid vs Discrete graphics; internal 144 Hz panel vs external monitors; Wi-Fi vs Ethernet.
- **Other areas:** audio / fan noise (B22), thermals and power over 2–4 h sessions, networking under household load, sustained validation (B10, B25).
- **Policy:** platform policy compliance, especially Twitch simulcast quality parity.
- **Upgrades:** evaluate only with evidence.

**Do not silently drop any requirement because an interim streaming setup was simpler.**

## C. Account for intervening work and changed conditions

Since the pause I may have configured OBS, played, recorded, streamed or multistreamed, changed settings, or installed software or updates. **Do not assume the system is still in its Checkpoint 1 state.**

- Recover what changed:
  - Check the workspace first.
  - Use permitted read-only checks, such as `scripts/check-config.ps1 -Tag <new-tag> -Label <name>`. It records AC/battery, power plan, NVIDIA limits, displays, memory/commit/pagefile, storage, network, capture-device presence, OBS install/config presence, OMEN indicators and Defender status.
  - If OBS has been configured, you may note that its config folder exists. **Never read stream keys, tokens or service credentials** (for example `service.json`).
- Ask me only for information that cannot be recovered from the files or from read-only checks.
- Reuse valid evidence. Repeat a measurement only when it is justified by changed conditions, a methodological limitation, or a benchmark requirement.
- Do not restore earlier configurations. Do not restart from Phase 0.
- **An informal successful stream or recording is not a controlled, benchmark-validated result.** Label it `[USER]` observation unless it was measured under the benchmark protocol.

## D. Resume point and how to continue

**Recorded pause point:** immediately after **Phase 2 Checkpoint 1**.

- **Completed:**
  - Post-reboot verification (Defender active; McAfee removal complete).
  - B0 baseline, 2026-11-26 18:50: an *attended* desktop baseline with trimmed Chrome, not strictly idle. Commit was 29.3 % and memory pressure was resolved.
  - Historical comparison.
- **Skipped (by my choice):** B2-pre, the moderate state without OBS.
- **Pending:**
  - Phase 2 Checkpoint 2.
  - Creating `14-phase3-obs-setup-checklist.md`. This file does not exist yet unless intervening work created it.

Unless intervening work changes the right resumption point, **continue with Checkpoint 2 and the Phase 3 OBS setup checklist.** The checklist must preserve the original requirements in `11` §5–§6 and `13` §13:

- First launch, auto-configuration wizard handling, profile and scene collection.
- Verifying the NVENC H.264 / HEVC / AV1 encoder list.
- A basic horizontal 1080p60 configuration. This is a starting benchmark, not a maximum.
- A **stream-equivalent recording profile** (NVENC H.264 CBR 6,000 kbps, MKV) and a **high-quality recording profile** (HEVC/AV1 CQ 18–20, multi-track).
- Game Capture, with OBS running on the NVIDIA GPU.
- Yeti microphone configuration: decide between Blue VO!CE via G HUB and OBS filters — not both.
- Webcam configuration (C310) only when separately authorized; the C310 microphone not added.
- Monitoring and levels, the Stats dock, and a recording path on C: (never the Google Drive G: drive).
- The **full OBS-enabled State B measurement** at the end of Phase 3.
- The **PresentMon / frame-time tool decision before the formal Phase 4 benchmark**.

If OBS was already configured during the pause, verify and adapt that configuration rather than redoing it. Then continue through **all remaining phases and applicable benchmarks** (Phases 3–10, B0–B25) subject to the authorization checkpoints in `11`.

AC adapter wattage and Ethernet availability remain **deferred user checks**. Do not let them block progress, and never infer them from software.

Deferred considerations are listed in `13` §17. They are **not** authorizations to change anything:
- WebAdvisor Chrome extension entry.
- OMEN Light Studio impact.
- Hibernation (12.7 GiB; admin plus my approval).
- Startup entries.
- Storage questions.
- The 6 GHz Wi-Fi band change.
- HP App Helper crash.
- CPU telemetry.
- The meaning of Performance Limit Flags.

## E. Safety and privacy (unchanged)

All original read-only, safety, privacy, redaction and explicit-approval rules in `01` §11 remain in force. **This prompt is not blanket authorization** for any of the following:
- Installing or downloading software (PresentMon, HWiNFO, plugins, mods).
- Administrator elevation.
- System, registry, power, OMEN, display, network, audio, security, driver or firmware changes.
- Closing or terminating applications.
- Activating the camera or microphone.
- Launching games or OBS.
- Active network or speed tests.
- Recordings or broadcasts.
- Credential, token or stream-key access.
- External data transfers.

Each requires my explicit approval for that step. Do not access unrelated personal files or browser data. Preserve all historical evidence (never overwrite; use new uniquely tagged `evidence/<tag>/` folders). Keep `00-initial-diagnostics.txt` unchanged. Redact serials, MAC/IP addresses, SSIDs, host and user names. Keep the evidence labels: `[MEASURED]` `[USER]` `[SPEC]` `[DOC]` `[EST]` `[ASSUMED]` `[UNVERIFIED]` `[BENCH]`. Use 1024-based units, and compare states on private bytes and commit, not private working set.

## F. Efficiency

The investigation has already consumed substantial time and tokens.

- Prioritize meaningful measurements, practical instructions and completing the original scope over building more diagnostic infrastructure.
- **Reuse existing scripts:**
  - `scripts/sample-resources.ps1 -Extended -Tag <tag>` — 60 × 2 s synchronized sampler.
  - `scripts/check-config.ps1`.
  - `scripts/summarize-samples.ps1` — call it in-process with `& path -Dirs @(...) -Labels @(...) -PagefileAllocMiB @(...)`, not via `powershell -File`.
- Time-box secondary troubleshooting and record non-essential issues for later.
- **Announce each controlled sampling window before it starts** (duration, and "don't touch keyboard or mouse") so I can stay hands-off.
- Stay rigorous, without expanding the scope.

## G. Start with a concise handoff assessment

After recovering context, and before any new measurement, report:

1. Completed work.
2. Remaining work.
3. Relevant changes since the pause (from the files and read-only checks).
4. Measurements that need repeating, if any, and why.
5. Actual blockers.
6. The next recommended phase or benchmark.
7. The user actions or authorizations required.

Then proceed from the appropriate point within the existing authorization boundaries. Stop at each checkpoint and wait for my go-ahead.
