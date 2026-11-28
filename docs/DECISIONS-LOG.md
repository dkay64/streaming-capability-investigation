# Decisions Log

Confirmed decisions (§1) are kept separate from recommendations that were made but not confirmed as implemented (§2). All dates are 2026-11-26 unless stated.

**Permanence values:**
- **Standing:** a lasting principle.
- **Temporary:** applied to one session or test.
- **Conditional:** holds until a stated condition changes.

## 1. Confirmed decisions

| ID | When | Decision | Rationale | Source | Permanence / status | Consequences and uncertainty |
|---|---|---|---|---|---|---|
| D-01 | ~14:57 | Use a dedicated workspace instead of the home directory | Limit the project's scope and file access | [CHAT] | Standing | All project files live here |
| D-02 | ~15:15–15:45 | Run a comprehensive investigation, not a single yes/no check | The user is exploring options; preferences are undecided | `01` §1–§2 | Standing | Phases 0–10, B0–B25 |
| D-03 | ~15:15 | Evaluate the existing hardware first; buy only on evidence; prefer free or low-cost solutions | Avoid unnecessary purchases | `01` §2 #13–#14 | Standing | Upgrades assessed in `13` §11 |
| D-04 | ~15:15 onward | Read-only by default; explicit approval for every consequential action | Safety, privacy, reproducibility | `01` §11 | Standing | `procedures/SAFETY-AND-PRIVACY.md` |
| D-05 | ~15:15 | OBS Studio is the preferred software; Twitch and YouTube are equal primary platforms | User preference | `01` §2 #4, #9 | Standing (preference) | Platforms re-verified when needed |
| D-06 | Afternoon | Uninstall McAfee manually (user action); keep Defender | McAfee was registered but not the primary AV; avoid redundant security software | `08` §4, `13` §4.2 | Done | Removal complete after the restart; inert remnants and the WebAdvisor Chrome registration remain (unresolved, optional) |
| D-07 | Afternoon | Install OBS 33.0.3 but do not launch it before the baseline | Clean first run after the measurements | `08` §3 | Done; superseded by D-14 in the evening | — |
| D-08 | ~16:30 | Keep the OMEN configuration (Performance, Thermal Auto, Hybrid, SPG 45 W, MBD 10%, UV off, Network Booster off) for the baseline | Measure the configuration as used; change one variable at a time later | `01` §12a, `09` | **Conditional** (baseline only) | Alternatives are evaluated in Phase 9 (B9, Hybrid vs Discrete) |
| D-09 | ~16:40 | Address memory pressure (trim, then restart) before controlled benchmarks | State A/T commit at 95.5% / 90.0% with heavy paging would confound results | `08`, `12` | Done | B0 showed 29.3% commit; no single action can be credited (`13` §7.2) |
| D-10 | 18:01 | The user restarts after preparation | Complete the McAfee removal; clean baseline | `12`, `13` §3 | Done | Pagefile resized at boot |
| D-11 | ~16:45 / 19:05 | Defer extra monitoring tools (PresentMon, HWiNFO) until justified; decide on the frame-time tool **before** Phase 4 | Avoid unnecessary installs; Phase 4's 1%-low criterion needs a frame-time logger | `11` §0, §7; `13` §13 | Conditional (pending decision) | Phase 4 blocked on this decision |
| D-12 | ~19:11 | **Pause the investigation** after Phase 2 Checkpoint 1 | The immediate goal became streaming that evening | `13` §17 | Temporary (paused, not cancelled) | `RESUME-FULL-INVESTIGATION.md` |
| D-13 | ~19:11 | **Skip B2-pre**; keep the full OBS-enabled State B | B2-pre would mostly duplicate B0 and underestimate dashboard and chat cost | `13` §12.2, §17 | That measurement only | Full State B at the end of Phase 3 |
| D-14 | Evening | Run informal practical tests (configure OBS, record, stream) outside the benchmark protocol | Get streaming working quickly | `tonight-stream-notes.txt` §1 | Temporary | Results labelled informal; no phase completed |
| D-15 | Evening | Disable Enhanced Broadcasting for the first stream | Simplify troubleshooting; a single encode | `tonight-stream-notes.txt` §2 | **Temporary** | EB is still in scope (B16) |
| D-16 | Evening | Use a minimal scene (one Game Capture) and no facecam | Simplicity | `tonight-stream-notes.txt` §5 | **Temporary** | Webcam and production complexity still in scope (B21) |
| D-17 | Evening | First stream to Twitch only | Simplicity | `tonight-stream-notes.txt` §9 | **Temporary** | Multistreaming still in scope (B17) |
| D-18 | Between the tests | Check "Run as administrator" for `obs64.exe` | Intended to possibly improve GPU scheduling and rendering | `tonight-stream-notes.txt` §8 | Standing setting, **under review** | Effect and actual elevation unverified; security implications (`docs/CONFIGURATION-HISTORY.md` §4) |
| D-19 | Before the tests | Exit OMEN Light Studio | Reduce background overhead (~2% CPU, high soft-fault rate) | Clarifications | Temporary (per session) | Its effect on game performance is not measured |
| D-20 | Before the tests | Leave OneDrive and Google Drive sync unchanged (not paused) | User choice | Clarifications | Temporary | Sync's effect on upload and disk is untested |
| D-21 | After the stream | Turn on Twitch "Hold Hyperlinks for Review" | Response to link spam in chat | Clarifications | Standing (channel setting) | Distinct from "Block Hyperlinks" (not enabled) |
| D-22 | After the stream | Turn Shield Mode off after brief use | Its 1-month followers-only and 30 s slow mode were too restrictive for a new channel | `tonight-stream-notes.txt` §11 | Shield Mode reserved for attacks | — |
| D-23 | ~22:10 | Set the Windows Graphics preference for OBS to High performance (NVIDIA) | Hypothesis that OBS may have rendered on the iGPU | Clarifications | Standing setting, **untested** | Needs a controlled test |
| D-24 | Late evening | Use this workspace, not external AI conversations, as the durable context source; no raw conversation archive | Independence and continuity | Task 1 request | Standing | `CLAUDE.md`, `docs/` |
| D-25 | Late evening | Defer the pre-stream readiness checker (Task 2) and public-release preparation (Task 3) | Sequencing; each needs its own request | Task 1 request | Deferred | `tasks/` |
| D-26 | Late evening | Move the working copy to `%USERPROFILE%\Documents\PersonalProjects\streaming-audit`. The copy was verified by hash comparison; the original was renamed `…_SUPERSEDED_2026-11-26` and retired. Three ZIP backups were made on the internal drive | Organization; backups | User requests, 2026-11-26 | Standing | `CURRENT-STATUS.md` §7. A backup on a separate device is planned, not done |
| D-27 | 2026-11-27 | The pre-stream readiness checker and the separate engineering project each live in **their own repository or folder outside this workspace** | Keep this repository focused on the investigation | User request, 2026-11-27 | Standing | Supersedes the `projects/<name>/` convention (`procedures/SESSION-WORKFLOW.md` §5) and the 2026-11-26 wording "its own folder per §5" for the side project |
| D-28 | 2026-11-27 | Intended order: documentation review → public-repository preparation (with renaming) → pre-stream checker → separate project → resume the investigation. The informal OBS GPU test happens whenever the user is next ready to stream | User's planning | User request, 2026-11-27 | Conditional (an intention, not authorization) | `CURRENT-STATUS.md` §8 |
| D-29 | 2026-11-27 | **One folder, two layers.** The privacy-reviewed tracked layer is published; a git-ignored `private/` folder keeps a 1:1 copy of everything (including PII) for local use by the user and permitted agents. The new folder is the single working copy | The user wants full local information without publishing it; rule 4 forbids sanitizing originals in place | User request, 2026-11-27 | Standing | `CLAUDE.md` rule 8; `procedures/SAFETY-AND-PRIVACY.md` §5a. Supersedes D-26's working location. Risk: a `.gitignore` mistake would publish `private/`; mitigated by the staged-file checks before each push |
| D-30 | 2026-11-27 | Repository and folder name: **`streaming-capability-investigation`** | Descriptive and public-facing; matches the README title | User choice | Standing | Individual files keep their names, so no reference breaks |
| D-31 | 2026-11-27 | License: **MIT** for `scripts/`; **CC BY 4.0** for documentation, reports and data | Code reusable; documents reusable with credit | User choice | Standing | `LICENSE`, `LICENSE-docs`. Copyright holder set to "dkay64 (Dhruv Kesavarap)" at the user's request (2026-11-27), replacing the interim "contributors" wording |
| D-32 | 2026-11-27 | The user performs **all Git operations and the push manually**. Claude provides instructions only | User preference ("I have my own method") | User request | Standing | `private/GIT-PUSH-INSTRUCTIONS.md`; `CLAUDE.md` rule 8 |
| D-33 | 2026-11-27 | Withhold the ISP, household device counts, speed-test and ingest locations, the stream title, a printer model and descriptions of other projects; keep hardware, software lists, VID/PID and moderation settings | Threat model: nothing that identifies or locates the user, or helps target their accounts; specs may stay | User request; Claude's review | Standing; amended by D-34 | `docs/PUBLIC-RELEASE-NOTES.md` |
| D-34 | 2026-11-27 | Also generalize the **VPN, remote-access, web-server and database software** to categories (process names → placeholders such as `<vpn-service>`), including in `00` and the evidence CSVs | Product names and versions of network-facing software are an attack-surface detail; the categories keep the analysis meaningful | User request | Standing; amends D-33 | Public copies of `00` and eight CSVs now differ from the originals (which are kept in `private/originals/`); `docs/PUBLIC-RELEASE-NOTES.md` §2, §5 |
| D-35 | 2026-11-27 | **Published** the repository on GitHub as public: one commit (`5acdcdb`, 68 files) on branch `main`, with GitHub's noreply address as the commit email and email-exposure blocking turned on | Completes Task 3; keeps the personal email out of the commit history | User action (Git Bash), reviewed step by step | Standing | `tasks/public-repository-preparation.md` §6. From now on, tracked edits need a commit and push to reach GitHub, with the same pre-push checks |
| D-36 | 2026-11-27 | Broaden the pre-stream checker into a **product for anyone**: a Windows-first desktop app (scan, plus a guided live test of one chosen activity with real-time metrics), a landing website and a "Try it now" web page; goals: portfolio and personal use, a free public tool and a possible paid product | Make the tool useful to non-technical people on any system, not only to this laptop | User request | Conditional (a plan; nothing built) | `tasks/pre-stream-readiness-checker.md` §6. Similar free tools exist for parts of it; see that project's market research |
| D-37 | 2026-11-27 | Name the project **`streamready`** and create its folder at `%USERPROFILE%\Documents\PersonalProjects\streamready` with documentation only. Stack, license, business model and repository visibility stay open | Follows D-27 (separate repositories) | User choice | Standing | That folder's `docs/OPEN-DECISIONS.md`. It is not a Git repository yet |

## 2. Recommendations made but not confirmed as implemented

These were suggested [RECOMMENDATION] in the planning conversations or in the reports. **Do not assume any of them was done.**

| ID | Recommendation | Context | Source |
|---|---|---|---|
| R-01 | Advanced Output with CBR, 2-second keyframes, P5, High profile, High Quality tuning, single-pass or quarter-res multipass, look-ahead off, 2 B-frames, psycho-visual tuning | Streaming encoder | `tonight-stream-notes.txt` §3; `11` §5 |
| R-02 | A dedicated recording subfolder (e.g. `Videos\OBS` or `Videos\obs-tests`) | Recording organization | [CHAT]; `11` §5 |
| R-03 | Reset OBS Stats before each test | Clean counters | `tonight-stream-notes.txt` §6 |
| R-04 | Pause OneDrive and Google Drive sync while streaming | Upload and disk contention | `tonight-stream-notes.txt` §8 (the user chose not to: D-20) |
| R-05 | Turn on Twitch "Stop banned users from viewing" | Moderation | `tonight-stream-notes.txt` §11 |
| R-06 | Block hyperlinks; make sure slow mode is off; keep Shield Mode for attacks | Moderation | `tonight-stream-notes.txt` §11 (Hold Hyperlinks chosen instead: D-21) |
| R-07 | Windows Do Not Disturb while streaming | Desktop Audio captures notification sounds | [CHAT] |
| R-08 | Be aware that Desktop Audio also captures game voice chat | Privacy and audio mix | [CHAT] |
| R-09 | Microphone peak targets: **−20 to −10 dB** vs **−12 to −6 dB** | Two different suggestions; **neither is a measured acceptance criterion** (`docs/FINDINGS-AND-LIMITATIONS.md` §7) | [CHAT]; `tonight-stream-notes.txt` §4 |
| R-10 | A short (~2 min) focused recording test after the NVIDIA GPU preference, compared against the informal counters | Test the iGPU hypothesis | [CHAT] |
| R-11 | Verify which GPU OBS actually uses, by an appropriate method | Same | [CHAT] |
| R-12 | Consider an explicit High performance preference for Fortnite, if not already in effect | GPU assignment | [CHAT] |
| R-13 | Reassess whether persistent OBS elevation is needed | Security vs benefit | [CHAT]; `tonight-stream-notes.txt` §8 |
| R-14 | Do not click spam links; do not buy artificial engagement | Channel safety | [CHAT] |
| R-15 | Optional user checks: WebAdvisor in `chrome://extensions`; review startup entries; read the AC adapter label; check Ethernet reach | Housekeeping | `13` §15 item 3 |
| R-16 | Disabling hibernation would free 12.66 GiB (admin + user decision) | Storage | `13` §9 |

## 3. How to add entries

Append new rows with the next ID. Never edit an old row's decision. If a decision is reversed, add a new row and mark the old row "superseded by D-xx" in its status column.
