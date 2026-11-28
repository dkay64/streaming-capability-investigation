# Task: Comprehensive Streaming Capability Investigation

**Status:** PAUSED after Phase 2 Checkpoint 1 (2026-11-26, ~19:11, user decision). Paused, not cancelled; the scope is unchanged.
**Primary entry point:** `RESUME-FULL-INVESTIGATION.md`, a ready-to-paste prompt written at the pause.
**This file adds** what happened after that prompt was written, so a resumed session can reconcile it.

Resuming requires an explicit user request. Each phase after that still needs its own authorization (`11` §1).

## 1. Recorded stopping point

- **Done:** Phases 0–1. Phase 2 Checkpoint 1: post-reboot verification and B0 (attended desktop, 18:50:49–18:53:00).
- **Skipped:** B2-pre. **Not needed:** B1. **Moved:** B3/State C goes to a game-load comparison.
- **Pending:**
  - Phase 2 Checkpoint 2.
  - `14-phase3-obs-setup-checklist.md`, required content per `RESUME-FULL-INVESTIGATION.md` §D, `11` §5–§6 and `13` §13.
  - Full OBS-enabled State B.
  - The frame-time tool decision (before Phase 4).
  - Phases 4–10.

## 2. What happened after the resumption prompt was written

All of this is user-reported or screenshot-based and was not verified by measurement. Detail: `tonight-stream-notes.txt`, `docs/CONFIGURATION-HISTORY.md` §3–§5.

1. **OBS was configured informally:**
   - Twitch connected; 1080p60.
   - Simple Output: NVENC H.264, 6000 Kbps, P5.
   - Recording: Hybrid MP4, "High Quality, Medium File Size", to `%USERPROFILE%\Videos`.
   - Enhanced Broadcasting off.
   - Yeti with RNNoise.
   - One Game Capture scene for Fortnite.
   - No webcam.
   - **Reconcile** this with the formal Phase 3 checklist. **Do not redo** setup that already exists, and **do not assume** it meets the checklist (`docs/CONFIGURATION-HISTORY.md` §3 lists the differences from the `11` §5 plan).
2. **Informal local recording and a ~5.5-minute Twitch stream.** Rendering and encoding lag were each ~0.6%; 0 network drops on the stream. These **do not complete** Phase 3, Phase 4, B7, B14 or any other item.
3. **Changes after the tests:**
   - OBS "Run as administrator" compatibility box (actual elevation unverified).
   - OBS Windows Graphics preference = High performance (NVIDIA) at ~22:10 (untested).
   - OMEN Light Studio was exited before the tests; its current state is unknown.
   - Twitch Hold Hyperlinks for Review turned on.
4. **The game display used informally** was an external 60 Hz monitor. The Phase 4 plan used the internal 144 Hz panel. The display choice is still undecided (B4 vs B5).

## 3. Points the resumed session must handle

- Start with the handoff assessment required by `RESUME-FULL-INVESTIGATION.md` §G.
- Re-verify the system state read-only, **with approval**: `scripts/check-config.ps1` with a new tag. This covers AC, the GPU limit, displays, commit, storage, network band and OBS config presence. Never read stream keys or `service.json`.
- Verify the applied OBS settings by privacy-safe means, for example the user reading settings screens or the OBS log's settings summary, if the user approves. Confirm the encoder list (NVENC H.264, HEVC, AV1).
- Decide how to treat persistent elevation and the GPU preference. Each is one variable and should be tested separately (`docs/OPEN-ITEMS.md` O-1–O-3).
- Note that the informal ~0.6% lag would fall in the `11` §5 "Fail > 0.5%" band. This is a reason to investigate in Phase 4, not a verdict.
- Make the frame-time tool decision (PresentMon) before Phase 4. It requires download approval.
- **Deferred physical checks:** AC adapter wattage and Ethernet reach. Non-blocking; never inferred.

## 3a. Changes after 2026-11-26 (added 2026-11-27)

- **Workspace location:** it moved to `%USERPROFILE%\Documents\PersonalProjects\streaming-audit` on 2026-11-26, and on 2026-11-27 to `%USERPROFILE%\Documents\PersonalProjects\streaming-capability-investigation` (renamed for the public repository). Paths in `RESUME-FULL-INVESTIGATION.md` and `12` are historical (`CURRENT-STATUS.md` §7).
- **Public repository (2026-11-27):** everything outside `private/` is published. New reports, notes and evidence must be privacy-safe when written (`CLAUDE.md` rule 8). Use the scripts' built-in sanitizers, and put any unsanitized output in `private/`.
- **Order:** the user intends to resume the investigation **last**, after the public-repository preparation, the pre-stream checker, the informal OBS GPU-preference test and a separate engineering project (`CURRENT-STATUS.md` §8). Expect more intervening changes than the files above list, and re-verify the system state.
- **Informal OBS GPU-preference test:** if it has been run by then, its result bears on O-1/O-2 and on the Phase 3 reconciliation. It remains informal, not a benchmark.
- **Repository rename:** done on 2026-11-27 (see above). If it is renamed again, use its current name and location. The resumption prompt's paths are historical either way.

## 4. Scope reminders

Full scope: `docs/SCOPE-AND-REQUIREMENTS-MAP.md`.

**Do not narrow it** because the informal setup was simple. Multistreaming, Enhanced Broadcasting, vertical formats, webcam and production complexity, Minecraft, non-gaming content, recording formats, power and graphics modes, network comparisons and sustained runs all remain in scope.
