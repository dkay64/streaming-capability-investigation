# Open Items

Unresolved questions, deferred checks, stale documentation and candidate next steps, gathered in one place.

**None of these is authorization to act.** Each needs a user request, and diagnostics or changes need approval.

Merged from: `13` §14 and §17, `11` §0, `RESUME-FULL-INVESTIGATION.md` §D, `tonight-stream-notes.txt` §12 and the clarifications, and Task 1 context.

When an item is resolved, mark it with the date and the source; do not delete it.

## 1. Investigation work pending

- Phase 2 Checkpoint 2.
- Phase 3 checklist `14-phase3-obs-setup-checklist.md`, reconciled with the informal OBS configuration.
- Full OBS-enabled State B measurement (end of Phase 3).
- PresentMon or other frame-time tool decision (before Phase 4).
- Phases 4–10 and all remaining applicable benchmarks (`docs/SCOPE-AND-REQUIREMENTS-MAP.md` §5).

## 2. OBS and the informal tests

| # | Question | Notes |
|---|---|---|
| O-1 | Which GPU did OBS use for scene rendering during the informal tests? | Hypothesis: the Intel iGPU [UNVERIFIED] (`docs/FINDINGS-AND-LIMITATIONS.md` §5) |
| O-2 | Does the High performance (NVIDIA) preference, set at ~22:10, reduce rendering or encoding lag? | Untested |
| O-3 | Did OBS actually run elevated during the stream? Is persistent elevation needed or beneficial? | Security implications (`docs/CONFIGURATION-HISTORY.md` §4) |
| O-4 | Which encoder and output settings are actually applied (mode, rate control, keyframe, profile, multipass, look-ahead, B-frames)? | Verify by privacy-safe means; never read `service.json` or stream keys |
| O-5 | Why did Enhanced Broadcasting stay enabled after re-running the wizard with its test unchecked? | — |
| O-6 | Did the lag happen during transitions or during gameplay? | No time-resolved data |
| O-7 | Where did the choppiness come from (game FPS, rendering lag, encoding lag, pacing, focus changes)? | — |
| O-8 | Actual Fortnite settings, game FPS and frame times. Why ~30 FPS while the user interacted with OBS? | The 2026-11-23 config had `FrameRateLimit=60`; possible focus or background throttling [UNVERIFIED] |
| O-9 | GPU, VRAM, NVENC, CPU, memory, temperature and power during gameplay | Not measured |
| O-10 | Mic levels, voice clarity, game-audio balance, A/V sync; voice-chat capture through Desktop Audio | Conflicting level targets (C-9) |
| O-11 | Viewer-side stream quality; VOD retention and playback | — |
| O-12 | Stability over long streams | Phase 10 |
| O-13 | Were OBS Stats counters reset between the setup, recording and stream phases? | Affects interpretation of the counters |

## 3. Twitch

- Exact analytics values (not supplied).
- Whether the first stream's VOD exists, and its playback quality.
- "Stop banned users from viewing": recommended, not confirmed.
- Final state of slow mode and of hyperlink blocking. Hold Hyperlinks is on; Block Hyperlinks is not confirmed.
- Current platform policies and limits: re-verify before multistreaming (B16, B17).

## 4. System, background and security

| Item | Status |
|---|---|
| OMEN Light Studio's effect on gaming and streaming | Unmeasured (State B vs C under load) |
| Chrome memory growth over days of normal use | Possible `scripts/check-config.ps1` spot check later (`13` §12.1) |
| Startup entries (Steam, Riot Client, Roblox, BlueStacks, Slack, Teams, Chime, Bluedot, NI Registration Wizard) | Still enabled at 18:44; current running state unknown; user decision |
| McAfee remnants and the WebAdvisor Chrome registration | Inert; in-browser status unverified; optional user check |
| HP App Helper service crash (18:06) | Watch for recurrence |
| Recurring boot events (BitLocker 24641, Firewall 2042, TPM-WMI 1796, and others) | Pre-existing; not shown to be harmless (`13` §4.3) |
| Effect of cloud sync (OneDrive, Google Drive) on upload and disk | Untested |
| Which apps should be closed for which workloads | Determined by the benchmarks; never closed automatically |

## 5. Power, thermal, network, storage, monitoring

| Item | Status |
|---|---|
| **AC adapter rated wattage** | Deferred **physical** user check; never infer it |
| **Ethernet physical reach** (laptop or dock) | Deferred **physical** user check; never infer it |
| Wi-Fi band, channel and RSSI before network tests | Record at Phase 6 start (now 6 GHz ch 165) |
| Meaning of Performance Limit Flags = 2 and % Performance Limit = 90 | [UNVERIFIED]; compare under load |
| CPU package temperature and power, PL1/PL2, throttling | Inaccessible; HWiNFO optional (needs approval) |
| Whether HWiNFO or other tools are justified | Phase 5 decision |
| Sustained power and thermal behaviour; Balanced vs Performance; Hybrid vs Discrete | Phases 9–10 |
| Unexplained free-space declines (≈ 5.3 GiB, 16:43→18:44; and the larger-than-recording decline during the informal recording) | Separate observations; causes unknown |
| OBS "GB" unit convention | Unverified |
| Recording retention policy; storage reserve calculations | Undecided |
| Contents of the Videos folder (99.69 GiB) | Size only; contents are the user's and not inspected |
| Hibernation (12.66 GiB) | Admin plus user decision |
| 64 GB RAM support (SMBIOS says 32 GB) | Unverified; not currently needed |
| Exact physical cabling of the external displays (HDMI vs DP) | C-3 |

## 6. Stale documentation and privacy flags (for Task 3)

**Stale (historical text kept, with superseding notes):**
- `streaming-report.md` §0 asked for a B2-pre decision. A dated status note now records the skip.
- `13` header and §15 describe Checkpoint 2 as awaiting a B2-pre decision. Superseded by `13` §16–§17.
- `02` (webcam, OBS) is superseded by `08`.

**Privacy flags found during Task 1** (categories and locations only; values deliberately not reproduced):
- `RESUME-FULL-INVESTIGATION.md`: a hard-coded Windows home-directory path containing the local user name (2 occurrences, header lines).
- `12-manual-preparation-checklist.md`: the same kind of path (1 occurrence, §E).
- `00-initial-diagnostics.txt` and the `evidence/` CSV and text files predate some sanitization helpers. They were **not** audited in Task 1; they may contain machine or network identifiers and must be reviewed in Task 3.
- Reports `02` and `13` contain USB VID/PID values and Windows device names. These are generally non-identifying but must be reviewed in Task 3.

**Added 2026-11-27 (documentation review):**
- `.claude/settings.local.json` (Claude Code's local settings, written by the tool) contains the Windows user name (2 occurrences). Never publish it.
- ~~`00-initial-diagnostics.txt` contains the user name at least once.~~ **Corrected 2026-11-27 (Task 3 full read):** the hit was a `C:\Users\<user>\…` placeholder; `00` contains no user name. (Its public copy was later generalized for software names only; see D-34.)
- `11` §5 uses a `C:\Users\<user>\…` **placeholder**, not a real name. Not a privacy flag.
- `docs/SYSTEM-AND-ENVIRONMENT.md` §7 names the ISP and describes household devices. Low risk; decide in Task 3.
- After the location note was inserted on 2026-11-26, the two `RESUME-FULL-INVESTIGATION.md` header occurrences are on lines 5 and 9.

**Resolved 2026-11-27 (Task 3, public-repository preparation).** Every flag above was handled in the tracked (publishable) copy; the unredacted originals are kept locally in the git-ignored `private/` folder:
- The user name in `RESUME-FULL-INVESTIGATION.md` and `12` was replaced with `%USERPROFILE%`.
- `00` and every `evidence/` file were read in full. A printer model in `config-check-pre-B0.txt` was generalized. At the user's request, the VPN, remote-access, web-server and database software names were also generalized throughout, including in `00` and the process CSVs (D-34). Other process names, VID/PID values and device names are kept as non-identifying technical data.
- The ISP name, household device counts, speed-test server locations, Twitch ingest region and stream title were generalized.
- `.claude/` is excluded by `.gitignore`.
- Details: `docs/PUBLIC-RELEASE-NOTES.md`.

## 7. Candidate next steps (recommendations, not executed)

From the planning conversations [CHAT]. These are candidates for when the user asks, and none of them is authorized now:
1. Reset OBS Stats and record ~2 minutes of representative Fortnite with the NVIDIA preference applied. Compare the counters with the informal results, allowing for workload differences.
2. Verify which GPU OBS uses, by an appropriate approved method.
3. Consider an explicit High performance preference for Fortnite.
4. Consider a dedicated recording subfolder.
5. Consider Windows Do Not Disturb while streaming.
6. Validate mic levels, game-audio balance and voice-chat capture.
7. Confirm the advanced encoder settings actually applied.
8. Reassess persistent OBS elevation.

## 8. Workspace and documentation items (added 2026-11-27)

| # | Item | Status |
|---|---|---|
| W-1 | Is the "separate engineering project" (`CURRENT-STATUS.md` §1) the same as the "separate, unrelated side project" excluded in `docs/CONTEXT-COVERAGE.md` §1? The user now describes it as **related** to this workspace | Unknown; ask the user when the project is introduced (`docs/FINDINGS-AND-LIMITATIONS.md` §7 C-14) |
| W-2 | Task numbers differ across `tonight-stream-notes.txt` §13, the register and the user's 2026-11-27 list | Mitigated: mappings in `CURRENT-STATUS.md` §1 and §8; refer to tasks by name |
| W-3 | Backup on a separate device (another laptop) | Planned, not done [USER] |
| W-4 | The ZIP backups predate the 2026-11-26/27 documentation updates, so they are already stale | Refresh them when convenient (user action) |
| W-5 | Time-relative or legacy names: `tonight-stream-notes.txt`; State A files in the `evidence/` root | Kept, because renaming or moving breaks references. Candidates for Task 3, with approval |
| W-6 | No `.gitignore`, `LICENSE` or Git repository yet; `.env` not needed | **Resolved 2026-11-27:** `.gitignore`, `.gitattributes`, `LICENSE` (MIT, scripts) and `LICENSE-docs` (CC BY 4.0) created. Git setup and the push are done **manually by the user** (`private/GIT-PUSH-INSTRUCTIONS.md`, local only). **Git repository created and first pushed 2026-11-27** (commit `5acdcdb`; `tasks/public-repository-preparation.md` §6) |
| W-7 | The retired folders (`%USERPROFILE%\streaming-audit_SUPERSEDED_2026-11-26`, and the 2026-11-26 working copy `%USERPROFILE%\Documents\PersonalProjects\streaming-audit`) and the 2026-11-26 ZIP backups still exist outside this repository | User decision. Everything they contain is preserved 1:1 in `private/originals/`. **Update 2026-11-27, after publication:** the 2026-11-26 working copy was still named `streaming-audit` [USER: terminal listing]. Its outdated `CLAUDE.md` would mislead a Claude Code session opened there. Renaming it to show it is superseded is recommended, and remains the user's decision [RECOMMENDATION]. **Update 2026-11-27:** renamed by the user to `ARCHIVED_streaming-audit_2026-11-27` [USER]. Whether to keep or delete the archived folders and ZIP backups remains the user's decision |
| W-8 | The push guide (`private/GIT-PUSH-INSTRUCTIONS.md`) was written for PowerShell, but the user used Git Bash. Git's pager also hid part of the first check's output | **Resolved 2026-11-27:** Git Bash equivalents with `--no-pager` added to the local guide as Part G |
| W-9 | Edits made after the first push are not on GitHub until the user commits and pushes them | Ongoing user action after each documentation change (`private/GIT-PUSH-INSTRUCTIONS.md` Part G for Git Bash, Part E for PowerShell) |

The controlled investigation (Phase 3 onward) is the rigorous way to answer most of these questions. Do not let informal tweaks replace it.
