# Task 2: Pre-Stream Readiness Checker

**Status:** **EXPLORED (2026-11-27); continued as the separate project `streamready`** at `%USERPROFILE%\Documents\PersonalProjects\streamready`. That folder holds documentation only (research, draft specification, architecture, roadmap, open decisions); **no code exists and nothing has been built** (§6–§7).
*(Original status, kept for history: "DEFERRED — not started. No design, thresholds, scripts or execution prompt exist.")*
This file records the original purpose, boundaries and preliminary considerations. Do not implement anything, or perform any of its checks, without an explicit request.

## 1. Purpose

A reusable script, program, prompt or combination that the user can run before every stream. It should quickly confirm that conditions are suitable for streaming, without repeating the comprehensive investigation each time.

It should be usable from one or more of: Anaconda Prompt, Windows PowerShell, Command Prompt and Claude Code.

## 2. Desired qualities (from the user's stated goals)

- Efficient: fast enough to run before every stream.
- Privacy-conscious: no credentials, stream keys or tokens; sanitized output.
- **Read-only by default.** It reports; it does not change settings or close apps.
- Evidence-based: thresholds grounded in this workspace's measurements and benchmarks.
- Useful for ordinary preparation, not a research instrument.

## 3. Preliminary candidate considerations (not requirements)

These came up in the planning conversations [CHAT]. They are **not** finalized requirements, thresholds or implementation decisions, and they do not authorize inspecting any of these conditions now.

- AC power and battery behaviour; the relevant OMEN power configuration.
- GPU routing and OBS's GPU preference.
- Physical memory available; commit pressure; heavy background workloads.
- Local free space against the planned recording size, with the reserve (`docs/FINDINGS-AND-LIMITATIONS.md` §4).
- Security protection status.
- OBS readiness; unexpected active encoder sessions.
- Presence of the microphone and webcam, without activating them.
- Network adapter and connection state; Wi-Fi signal; Ethernet availability; VPN state.
- Cloud sync state; OMEN Light Studio and other background apps.
- Notification settings (Do Not Disturb).
- Relevant game configuration.
- Reuse of existing tools: `scripts/check-config.ps1` already gathers many of these read-only (`WORKSPACE-INDEX.md` §4).

## 4. Dependencies and open questions for when it starts

- **Meaningful thresholds** need the formal benchmarks, especially the full State B, Phase 4 and Phase 6. Until then, any thresholds would be provisional.
- **Unresolved questions:** the delivery form (script vs prompt vs both), output format, and which checks must avoid elevation.
- **Privacy:** it must never read OBS `service.json` or similar files.

## 4a. Decisions and context added 2026-11-27 [USER]

- **Location:** the checker will be built in its **own separate repository or folder**, outside this workspace (`docs/DECISIONS-LOG.md` D-27). Its name and location are not decided yet. *(Decided later on 2026-11-27: `streamready`, at `%USERPROFILE%\Documents\PersonalProjects\streamready`; see §6.)*
- **Delivery:** it must run before every stream from one or more of Anaconda Prompt, PowerShell, Command Prompt or Claude Code (unchanged from §1). Whether it is a script, a prompt or both is still open.
- **Timing:** the user intends to start it after public-repository preparation and before resuming the investigation (`CURRENT-STATUS.md` §8). Its thresholds will therefore be **provisional** until the formal benchmarks exist.
- **Inputs to read at the start:** this file, `docs/FINDINGS-AND-LIMITATIONS.md` §4–§5, the result of the informal OBS GPU-preference test if it has been run, and `WORKSPACE-INDEX.md` §4 (the existing read-only scripts, especially `scripts/check-config.ps1`, which can be copied or adapted, never edited here).

## 5. Not to do until requested

- Design its architecture.
- Choose thresholds.
- Write its scripts.
- Write its execution prompt.
- Run any of its checks.

*(§5 described the boundaries before 2026-11-27. The user then requested an exploration; see §6–§7. Building still needs an explicit request.)*

## 6. Scope change, 2026-11-27 [USER]

The user broadened the checker from a personal pre-stream check into a **product for anyone**:
- **Users:** people with no background in streaming, PCs or command lines; as few clicks as possible.
- **Two jobs:** a scan ("can this device stream, and why?") and, when the scan passes, a **live test with real-time metrics** of **one chosen activity at a time** (for example Fortnite, Minecraft, demanding games, FL Studio, Ableton, Spotify), modelled on the user's own informal OBS test (`tonight-stream-notes.txt`).
- **Surfaces:** a downloadable desktop app (**Windows first**), a product landing website, and a "Try it now" web page that checks what a browser can and links to the app for the rest.
- **Goals:** portfolio and personal use, a free public tool, and a possible paid product, together.
- **Location:** its own repository, named `streamready` (`docs/DECISIONS-LOG.md` D-36, D-37).

The original personal use is preserved: the planned "Check before my stream" button and the command line (usable from PowerShell, Command Prompt, Anaconda Prompt or Claude Code) cover §1–§2.

## 7. Exploration result, 2026-11-27

- **Where the material lives:** `%USERPROFILE%\Documents\PersonalProjects\streamready\docs\` (`MARKET-RESEARCH.md`, `PRODUCT-SPEC.md`, `ARCHITECTURE.md`, `ROADMAP.md`, `OPEN-DECISIONS.md`). It is not copied here (`procedures/SESSION-WORKFLOW.md` §5). That folder is not yet a Git repository or published.
- **Summary of the market check [EST]:** similar free tools already exist for individual pieces (a browser pre-stream check, a guided OBS test recording in private alpha, a hardware fit test inside one streaming app, an open-source desktop scanner). The remaining gap is combining them into one guided, measured, beginner-friendly test of the user's actual activity. Worth building for portfolio and personal use; worth trying as a free tool; unproven as a paid product.
- **Next step, only on request:** Phase 1 of `streamready/docs/ROADMAP.md` (a command-line pre-stream check on this laptop).
