# Project History

How the project started, what happened and when, and how the work was carried out. All dates are 2026-11-26 (local time) unless stated. Times are approximate unless an evidence file or report records them exactly; exact times are marked [MEASURED].

## 1. Origin

The project began with a question: could an AI agent inspect the laptop directly? The agent would establish its exact hardware and software, see which applications and background processes were running, and judge whether the laptop could livestream to Twitch, YouTube and other platforms [CHAT].

Browser-based assistants could not inspect a local Windows system. Claude Code was therefore run locally, in a dedicated workspace, to perform read-only diagnostics. Other AI assistants (ChatGPT, Claude, Gemini) were used alongside it to plan, cross-check and refine the investigation [CHAT].

The objective then grew into a comprehensive investigation of the laptop's **maximum practical** gaming, streaming, multistreaming, recording and content-creation capabilities, and of whether any purchase is justified (`01` §1). The full scope was set out in the user's answers to 14 clarification questions and in requirement Parts A–H (`01` §2, §12a).

## 2. Chronology

| Time | Event | Record |
|---|---|---|
| ~00:35 | Initial discussion of AI-assisted local inspection and streaming capability | [CHAT] |
| ~14:57 | Claude Code first launched from the home directory. A dedicated workspace was created so that the whole home directory would not be the project scope | [CHAT] |
| ~15:01–15:14 | First read-only diagnostics and verification questions | `00-initial-diagnostics.txt` (last write 15:14 [MEASURED]) |
| ~15:15–15:45 | Requirements clarification (14 answers). The user ran two speed tests at ~15:31–15:32 | `01` §2, §4 |
| ~15:50–16:20 | Comprehensive read-only audit: State A sample at 15:52; reports `01`–`07` and `streaming-report.md` | `evidence/` (root), `02`–`07` |
| Afternoon | User actions: connected the C310 webcam, uninstalled McAfee (restart pending), installed OBS 33.0.3 (not launched), reviewed OMEN settings and chose Performance mode | `08`, `09` |
| 16:39–16:45 | Phase 0 pre-reboot update: transitional sample at 16:40; reports `08`–`12` | `evidence/2026-11-26_pre-reboot/` |
| 18:01:33 | Phase 1: the user trimmed Chrome and apps, then restarted [MEASURED] | `12`, `13` §2–§3 |
| 18:13–19:05 | Phase 2 Checkpoint 1: post-reboot verification; B0 at 18:50:49–18:53:00 [MEASURED]; three scripts created or extended; `13` written | `13`, `evidence/2026-11-26_post-reboot-clean/` |
| ~19:11–19:20 | The user paused the investigation and skipped B2-pre. `RESUME-FULL-INVESTIGATION.md` created | `13` §17, `01` change log |
| Evening | Informal OBS setup, then a local Fortnite recording (file timestamp 21:07:00) | `tonight-stream-notes.txt` §2–§7 |
| Evening | OBS "Run as administrator" compatibility box checked; first Twitch livestream; moderation setup | `tonight-stream-notes.txt` §8–§11 |
| ~22:03–22:12 | Informal-session notes written, then late-evening clarifications appended | `tonight-stream-notes.txt` |
| ~22:10 | Windows Graphics preference for OBS set to High performance (NVIDIA) | `tonight-stream-notes.txt`, clarifications |
| Late evening | Task 1: context consolidated into this workspace, which becomes the primary durable source of context | This `docs/` folder |
| ~23:00 | Workspace copied to `%USERPROFILE%\Documents\PersonalProjects\streaming-audit` and verified by hash comparison. The original was renamed as superseded and retired; three ZIP backups were made. The planned OBS GPU test and the separate project were added to the task register | `CURRENT-STATUS.md` §1, §7 |
| 2026-11-27 | Documentation accuracy and beginner-readiness review: `docs/START-HERE.md` added; the intended order of work recorded; separate repositories decided for future projects | `CURRENT-STATUS.md` §8; `docs/DECISIONS-LOG.md` D-26–D-28 |
| 2026-11-27 | Public-repository preparation: the workspace was copied to `streaming-capability-investigation` with a git-ignored `private/` layer holding the unredacted originals. Every file was reviewed, a few personal details were withheld from the tracked layer, and licenses and Git configuration files were added. The push is left to the user | `tasks/public-repository-preparation.md` §5; `docs/PUBLIC-RELEASE-NOTES.md`; D-29–D-33 |
| 2026-11-27 (afternoon) | **First publication:** the user initialized Git, ran the privacy checks and pushed one commit (68 files) to a public GitHub repository | `tasks/public-repository-preparation.md` §6; D-35 |
| 2026-11-27 (after publication) | Second documentation review: publication status updated everywhere, Git and GitHub explained for beginners, stale notes corrected. No file deleted | `CURRENT-STATUS.md` §1 |
| 2026-11-27 (evening) | Pre-stream checker explored: scope broadened into a beginner-friendly product, existing tools researched, and a documentation-only project folder `streamready` created outside this repository | `tasks/pre-stream-readiness-checker.md` §6–§7; D-36, D-37 |

## 3. Phase narrative (short)

1. **Initial diagnostics** gave a hardware and software inventory but no capability conclusion.
   - Samples were short; the desktop was not idle; commit and paging were not measured.
   - Corrections: `07` §6, `docs/FINDINGS-AND-LIMITATIONS.md` §1.
2. **The comprehensive audit** found severe commit pressure in the everyday workload (State A). It also reconciled display routing and checked encoder registration and platform policy.
3. **The pre-reboot update (Phase 0)** recorded a transitional state with much heavier paging. It produced the staged Phase 0–10 plan (`11`) and the manual checklist (`12`).
4. **Phase 2** verified the restart, Defender and McAfee removal, and established B0.
   - Memory pressure was absent in the prepared state.
   - About an hour of the session went into building and debugging the measurement tools. That led to the efficiency lessons in `docs/ENGINEERING-PRACTICES.md` §6.
5. **Pause.** The user's immediate goal became actually streaming, so the investigation was paused rather than reduced in scope.
6. **Informal session.** The user configured OBS, recorded and streamed. This proved basic feasibility; it did not measure capability.
7. **Task 1** consolidated the context so that future sessions do not depend on external conversations.

## 4. Working environment (historical)

- Claude Code ran natively on Windows, launched from Anaconda Prompt in the dedicated workspace [CHAT].
- Historical versions: Claude Code 2.1.332 with the Opus 5.5 model [CHAT]. These are historical facts, not requirements for future sessions.
- Diagnostics used built-in Windows tools (PowerShell 5.1, CIM/WMI, performance counters, `dxdiag`, `netsh`) and `nvidia-smi`. No third-party monitoring tools were installed (`07` §2).
- Earlier sessions ran in the same Claude Code workspace, but their conversation histories are **not** stored here and are not needed (see `docs/CONTEXT-COVERAGE.md` §1).

## 5. Lessons from the way the work was done

- **Verify claims against evidence.** Agreement between several AI assistants is not verification. Several early conclusions were later corrected by measurement (`01` §8, `07` §6), for example "~25 GB recoverable RAM", "dual real-time AV scanning", the webcam being "not detected", and the dock being blamed for 60 Hz.
- **Keep a dedicated workspace and durable files.** Context that lived only in conversations had to be reconstructed. Workspace files survive across sessions and assistants.
- **Practical use and investigation can coexist.** Pausing the formal plan to stream informally was a valid choice, as long as the informal results are labelled and do not stand in for benchmarks.
