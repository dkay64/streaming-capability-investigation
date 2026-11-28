# CLAUDE.md — Workspace Instructions

This file is loaded automatically at the start of every Claude Code session in this folder. Keep it short. The details live in the files it links to.

## 1. What this workspace is

This is an engineering workspace built around an evidence-based investigation of one laptop's **gaming, livestreaming, multistreaming, local-recording and content-creation capabilities**. The laptop is an HP OMEN 17 (i7-13700HX, RTX 4070 Laptop GPU, 32 GB RAM). The aim is to evaluate the existing hardware thoroughly before buying anything.

The workspace also serves as:
- a durable knowledge base for future streaming, OBS and performance work;
- a home for future engineering projects that the user explicitly introduces;
- a **public GitHub repository**, `streaming-capability-investigation`. It was first published on 2026-11-27 (commit `5acdcdb`, 68 files). The user does all Git work manually (`tasks/public-repository-preparation.md` §5–§6).

**The workspace files are the source of truth.** Do not depend on earlier AI conversations, `claude --continue`, auto-memory or compaction summaries. If memory and the files disagree, the files win.

## 2. Current status (one line; details in `CURRENT-STATUS.md`)

The comprehensive investigation is **paused after Phase 2 Checkpoint 1**. B2-pre was skipped. Checkpoint 2, the formal Phase 3 checklist (`14-phase3-obs-setup-checklist.md`, not yet created) and all later phases are pending. One informal recording and one informal Twitch stream have been done; they are **not** benchmarks. Task 2 (the pre-stream checker) was explored on 2026-11-27 and continues as the separate project `streamready` (`%USERPROFILE%\Documents\PersonalProjects\streamready`; documentation only, no code). Task 3 (public release) is complete: the repository was published on 2026-11-27. An informal OBS GPU-preference test is planned, and a separate engineering project is not yet introduced. The user's intended order of work is in `CURRENT-STATUS.md` §8. Task numbers differ between documents, so match tasks by name.

The working location is `%USERPROFILE%\Documents\PersonalProjects\streaming-capability-investigation` (since 2026-11-27). Earlier copies (`…\streaming-audit…`, renamed `…_SUPERSEDED_2026-11-26` and `ARCHIVED_streaming-audit_2026-11-27`) are superseded; never edit them (`CURRENT-STATUS.md` §7).

## 3. Rules that always apply

1. **The latest explicit user request defines what is authorized.** A task documented here is not permission to do it. Never resume the investigation or any deferred task on your own initiative.
2. **Read-only by default.** Installs and downloads, admin elevation, system/OBS/Twitch/OMEN/NVIDIA/power/network/audio/display/security changes, closing or launching apps, camera or mic activation, recordings and broadcasts, network tests, benchmarks and diagnostics each need explicit approval **for that step**. Full rules: `procedures/SAFETY-AND-PRIVACY.md`.
3. **Privacy.**
   - Never read or output credentials, stream keys, OAuth tokens or OBS `service.json`.
   - Never open browser data or unrelated personal files.
   - In new text, redact user names, home-directory paths (use `%USERPROFILE%`), host names, IP and MAC addresses, SSIDs, serials and account or channel names.
4. **Preserve history.**
   - Never edit `00-initial-diagnostics.txt`, anything under `evidence/`, or `scripts/`, unless a script change is explicitly requested.
   - Never edit numbered reports `01`–`13`, `streaming-report.md` or `tonight-stream-notes.txt` beyond the minimal dated additions a request authorizes.
   - Never rename or move existing files.
   - Put new evidence in a new `evidence/<YYYY-MM-DD>_<tag>/` folder.
5. **Evidence labels:** `[MEASURED]` `[USER]` `[SPEC]` `[DOC]` `[EST]` `[ASSUMED]` `[UNVERIFIED]` `[BENCH]` `[SCREENSHOT]` `[DERIVED]` `[RECOMMENDATION]` `[CHAT]`.
   - Never promote a recommendation or hypothesis to a fact.
   - Never treat a historical observation as the current state; re-verify time-sensitive facts.
   - Definitions and unit rules: `docs/ENGINEERING-PRACTICES.md`.
6. **Units:** memory in 1024-based MiB/GiB. Compare states on **commit and private bytes**, not private working set. Keep values exactly as an interface displayed them, with their original unit label.
7. **Conflicts:** keep both claims, their provenance and the chronology. Say whether a newer source supersedes the older one. Never silently rewrite. Known conflicts: `docs/FINDINGS-AND-LIMITATIONS.md` §7.
8. **Public repository with a private layer** (since 2026-11-27).
   - Everything **outside** `private/` is published. Keep all new tracked text privacy-safe (rule 3), including evidence, notes and test results.
   - `private/` is git-ignored and local only. It holds `originals/` (an exact copy of the pre-publication workspace), `REDACTION-MAP.md` (withheld values) and the push guide. Read it when a task genuinely needs an unredacted value. **Never copy its values into tracked files**, never move or rename it, and never change `.gitignore` so that it would be tracked.
   - New sensitive material (unredacted output, identifiers, personal notes) goes under `private/`.
   - Historical files in the tracked layer carry dated publication redactions; their unredacted versions are in `private/originals/`. Rule 4 still applies to both copies.
   - **Never run Git commands** (init, add, commit, remote, push) unless the user explicitly asks in that session. The user does Git manually.
   - Edits here reach GitHub only when the user commits and pushes them. After changing tracked files, remind the user, and point to `private/GIT-PUSH-INSTRUCTIONS.md` (Part G for Git Bash, which the user uses; Part E for PowerShell). Never write an email address into a tracked file; the pre-push check rejects it.

## 4. Task routing — read only what the task needs

Always start with `CURRENT-STATUS.md`. Then:

| Request type | Read first | Then, as needed |
|---|---|---|
| Resume the comprehensive investigation | `tasks/full-investigation.md` → `RESUME-FULL-INVESTIGATION.md` | `01`, `13` §13–§17, `11`, `tonight-stream-notes.txt` |
| What happened in the informal recording or stream? | `tonight-stream-notes.txt` (including the final clarification section) | `docs/CONFIGURATION-HISTORY.md` §3–§5 |
| What changed in OBS or Windows, and when? | `docs/CONFIGURATION-HISTORY.md` | `docs/DECISIONS-LOG.md` |
| Troubleshoot lag, FPS, encoding, audio or network | `docs/FINDINGS-AND-LIMITATIONS.md` §5–§7, `docs/OPEN-ITEMS.md` | `docs/CONFIGURATION-HISTORY.md`, `06` §2 (acceptance criteria), `11` §5, `procedures/SAFETY-AND-PRIVACY.md` (ask before any diagnostic) |
| Hardware or environment facts | `docs/SYSTEM-AND-ENVIRONMENT.md` | `02`, `09`, `13` §5 |
| Measurements, evidence or methodology | `docs/FINDINGS-AND-LIMITATIONS.md`, `docs/ENGINEERING-PRACTICES.md` | `WORKSPACE-INDEX.md` §4–§5 (scripts, evidence sets), `13` §6–§7, `07` |
| Original scope and requirements | `docs/SCOPE-AND-REQUIREMENTS-MAP.md` | `01`, `06`, `11` |
| Does a proposed action need approval? | `procedures/SAFETY-AND-PRIVACY.md` | `01` §11 |
| Explain the project or a file to a newcomer | `docs/START-HERE.md` | `WORKSPACE-INDEX.md` §3 |
| Results of the informal OBS GPU-preference test | `CURRENT-STATUS.md` §1 (that row), `docs/OPEN-ITEMS.md` O-1/O-2 | `docs/FINDINGS-AND-LIMITATIONS.md` §5 (the earlier counters to compare against) |
| Pre-stream readiness checker (Task 2; now `streamready`) | `tasks/pre-stream-readiness-checker.md` §6–§7 | Work happens in `%USERPROFILE%\Documents\PersonalProjects\streamready` (its own `CLAUDE.md`), not here. Do not build without a request |
| Public repository (Task 3): what was withheld, publishing updates | `docs/PUBLIC-RELEASE-NOTES.md`, `tasks/public-repository-preparation.md` §5 | `private/PUBLIC-RELEASE-MANIFEST.md`. Never run Git or publish without an explicit request |
| A task needs an unredacted value (user name, ISP, region, and so on) | `private/REDACTION-MAP.md` (local only) | `private/originals/`. Never copy the value into tracked files |
| New engineering project | `procedures/SESSION-WORKFLOW.md` §5 | Ask the user for its context first. It goes in a separate repository |
| Continue interrupted work, or hand off | `CURRENT-STATUS.md`, `procedures/SESSION-WORKFLOW.md` §3 | Any `*-PROGRESS.md` file |
| Update documentation after work | `procedures/SESSION-WORKFLOW.md` §4 | `WORKSPACE-INDEX.md` §2 (canonical sources) |

Navigation and canonical sources: `WORKSPACE-INDEX.md`. Project history: `docs/PROJECT-HISTORY.md`.

## 5. Conventions

- **Numbered reports** `00`–`13` are the investigation record.
  - The next investigation report is **14**, reserved for `14-phase3-obs-setup-checklist.md`.
  - Do not use investigation numbers for non-investigation documents.
- **Knowledge base:** `docs/`. **Task definitions:** `tasks/`. **Procedures:** `procedures/`.
- **Future projects**, including the pre-stream checker and the separate engineering project, go in **their own repositories outside this workspace** (user decision, 2026-11-27; this supersedes the earlier `projects/<name>/` convention). Create them only when the user starts that project, and record each in `CURRENT-STATUS.md` (`procedures/SESSION-WORKFLOW.md` §5).
- **Scripts:** `scripts/` holds three read-only PowerShell 5.1 tools.
  - Reuse them rather than writing new tooling.
  - Running them is diagnostics and needs authorization.
  - Interfaces: `WORKSPACE-INDEX.md` §4.
- Announce every measurement window before it starts, including its duration and whether the user must keep hands off the keyboard and mouse.

## 6. Working efficiently

- Do not read every report. Follow the routing table, and read sections rather than whole files where an index exists.
- Prefer measurements and user-facing results over building new tools.
- Time-box side issues and record them in `docs/OPEN-ITEMS.md`.
- After meaningful work, update `CURRENT-STATUS.md` and the relevant canonical document (`procedures/SESSION-WORKFLOW.md` §4).
- If a session must stop mid-task, leave a handoff (`procedures/SESSION-WORKFLOW.md` §3).
