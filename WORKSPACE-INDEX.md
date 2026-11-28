# Workspace Index

Navigation map and canonical-source policy. Paths are relative to the workspace root.

**Status values:**
- **Current:** maintained, and reflects the latest documented state.
- **Historical:** a record of a point in time; do not update its findings.
- **Partially superseded:** historical, but later reports correct some statements. The newer source is named.
- **Planned:** does not exist yet.

## 1. Directory layout

```
streaming-capability-investigation/   (named streaming-audit until 2026-11-27)
├── CLAUDE.md                     Session instructions and task routing (auto-loaded)
├── README.md                     Overview for humans
├── WORKSPACE-INDEX.md            This file
├── CURRENT-STATUS.md             Authoritative task and phase status
├── RESUME-FULL-INVESTIGATION.md  Ready-to-paste prompt for resuming the investigation
├── tonight-stream-notes.txt      Informal OBS setup, recording and first stream (2026-11-26)
├── 00-initial-diagnostics.txt    First read-only diagnostics (immutable)
├── 01 … 13 *.md                  Numbered investigation reports
├── streaming-report.md           Consolidated report and decision matrix (as of 18:50 B0)
├── docs/                         Curated knowledge base (Task 1)
├── tasks/                        Definitions of pending and deferred tasks
├── procedures/                   Session workflow, safety and privacy
├── scripts/                      Read-only PowerShell diagnostic tools
├── evidence/                     Raw measurement data (immutable once written)
├── LICENSE, LICENSE-docs         MIT (scripts) and CC BY 4.0 (docs, reports, data)
├── .gitignore, .gitattributes    Keep private/ and .claude/ out of Git; keep evidence byte-exact
├── .git/                         Git's own database (created by the user's `git init`, 2026-11-27). Never edit by hand; never published as a file
├── .claude/                      Only if Claude Code saves local settings here (absent on 2026-11-27); machine-specific; never published
└── private/                      LOCAL ONLY, git-ignored: unredacted originals, redaction map, manifest, push guide
```

**Two layers (since 2026-11-27).** Everything except `private/`, `.git/` and `.claude/` is the **tracked, published layer** and has been privacy-reviewed (`docs/PUBLIC-RELEASE-NOTES.md`). It was first pushed to GitHub on 2026-11-27 (commit `5acdcdb`, 68 files). GitHub shows only what the user has since committed and pushed, so this folder can be ahead of it. `private/` exists only on the owner's machine; see `CLAUDE.md` rule 8 before using it.

**Updated 2026-11-27:** future engineering projects, including the pre-stream checker, live in **their own repositories outside this workspace** (`procedures/SESSION-WORKFLOW.md` §5). The earlier `projects/<name>/` convention is superseded and was never used. **New readers:** start with `docs/START-HERE.md`.

## 2. Canonical-source policy

Each kind of fact has one authoritative home. Other files summarize it and link back. When a fact changes, update the canonical source, or add a newer dated source and mark the older one as superseded.

| Kind of information | Canonical source | Notes |
|---|---|---|
| Task and phase status | `CURRENT-STATUS.md` | Phase detail: `11` §0 |
| Session rules and routing | `CLAUDE.md` | Detail: `procedures/` |
| Original requirements, 14 clarification answers, constraints | `01-requirements-and-plan.md` §2–§12b | Scope map: `docs/SCOPE-AND-REQUIREMENTS-MAP.md` |
| Benchmark catalogue (B0–B25) and acceptance criteria | `06-benchmark-plan.md` §2–§4 | |
| Benchmark sequencing, Phases 0–10, Phase 4 protocol | `11-prioritized-benchmark-plan.md` | Supersedes the execution order in `06` §5 |
| Resuming the investigation | `RESUME-FULL-INVESTIGATION.md` | Plus `tasks/full-investigation.md` for changes since the pause |
| Hardware inventory (original audit) | `02-system-inventory.md` | Post-reboot re-verification: `13` §5 |
| Summary of the hardware and environment | `docs/SYSTEM-AND-ENVIRONMENT.md` | Derived; points to `02`/`09`/`13` |
| State A (15:52) background analysis | `03-background-process-analysis.md` | Units corrected in `13` §1 and §7.3 |
| Platform requirements, encoders | `04-platform-and-encoding-analysis.md` | Twitch simulcast policy updated by `10` |
| Twitch simulcast policy | `10-platform-policy-update.md` | Time-sensitive; re-verify before relying on it |
| Preliminary feasibility profiles | `05-preliminary-streaming-feasibility.md` | Preliminary, [BENCH] |
| Diagnostic commands, raw-output notes, inconsistencies | `07-diagnostic-evidence.md` | §5b covers Phase 2 |
| Pre-reboot (16:40) state | `08-pre-reboot-update.md` | |
| OMEN settings and their meaning | `09-omen-configuration-analysis.md` | Post-reboot verification: `13` §5.2 |
| Phase 1 manual checklist | `12-manual-preparation-checklist.md` | Historical; its §E folder path is the first location (dated location note added 2026-11-27) |
| B0 baseline and historical memory comparison | `13-post-reboot-baseline.md` §6–§9 | Raw: `evidence/2026-11-26_post-reboot-clean/` |
| Pause point and deferred items | `13` §17 | |
| Informal recording, stream and moderation | `tonight-stream-notes.txt` | The final "User clarifications" section takes precedence over earlier text in that file |
| Configuration changes over time | `docs/CONFIGURATION-HISTORY.md` | |
| Decisions and rationale; unconfirmed recommendations | `docs/DECISIONS-LOG.md` | |
| Cross-cutting findings, reconciled units, conflicts | `docs/FINDINGS-AND-LIMITATIONS.md` | Summaries only; values come from the reports |
| Open questions, deferred checks, stale documents | `docs/OPEN-ITEMS.md` | |
| Evidence labels, units, measurement practice | `docs/ENGINEERING-PRACTICES.md` | |
| Authorization and privacy rules | `procedures/SAFETY-AND-PRIVACY.md` | Derived from `01` §11 and later prompts |
| Project origin and chronology | `docs/PROJECT-HISTORY.md` | |
| Coverage audit of this consolidation | `docs/CONTEXT-COVERAGE.md` | |
| Plain-language orientation and glossary for newcomers | `docs/START-HERE.md` | Summary only; added 2026-11-27 |
| What was withheld for publication, and why | `docs/PUBLIC-RELEASE-NOTES.md` | Categories only; the values are in `private/REDACTION-MAP.md` (local) |
| Per-file publication disposition | `private/PUBLIC-RELEASE-MANIFEST.md` (local only) | |
| Workspace location and backups | `CURRENT-STATUS.md` §7 | |
| Intended order of upcoming work; task-number mappings | `CURRENT-STATUS.md` §1, §8 | |

## 3. File inventory

### Root

| Path | Purpose | Status | Type | Used for |
|---|---|---|---|---|
| `CLAUDE.md` | Session rules and task routing | Current | Instructions | Every session |
| `README.md` | Human-readable overview | Current | Derived | Orientation; the GitHub front page |
| `WORKSPACE-INDEX.md` | This map | Current | Navigation | Every session as needed |
| `CURRENT-STATUS.md` | Task and phase status | Current | Status | Every session |
| `RESUME-FULL-INVESTIGATION.md` | Paste-in prompt to resume the investigation | Current (written at the pause; context-recovery note added in Task 1; location notes added 2026-11-26 and 2026-11-27, the latter also inside the paste-in part). Its original paths are historical | Instructions | Resuming the investigation |
| `tonight-stream-notes.txt` | Informal OBS setup, recording, stream, moderation, plus late-evening clarifications | Current for the informal session | [USER]/[SCREENSHOT]/[DERIVED] record | Streaming troubleshooting; Phase 3 reconciliation |
| `00-initial-diagnostics.txt` | First diagnostic pass (~15:01–15:14) | Historical, **immutable** original (SHA-256 prefix 2A40A3C6CB44CB80) kept in `private/originals/`; the public copy has dated publication generalizations (`docs/PUBLIC-RELEASE-NOTES.md`) | Raw-ish evidence | Provenance of the initial inventory |
| `01-requirements-and-plan.md` | Requirements, constraints, change log | Current (source of truth for scope) | Authoritative requirements | All investigation work |
| `02-system-inventory.md` | Hardware/software inventory | Partially superseded (webcam and OBS status corrected by `08`; post-reboot facts in `13` §5) | Evidence interpretation | Hardware questions |
| `03-background-process-analysis.md` | State A memory pressure and process analysis | Historical; units clarified in `13` §7.3 | Evidence interpretation | Memory history |
| `04-platform-and-encoding-analysis.md` | Platform specs, encoders, budgets | Partially superseded by `10` (simulcast policy); time-sensitive | [DOC] analysis | Platform and encoder questions |
| `05-preliminary-streaming-feasibility.md` | Candidate profiles, display routing advice | Preliminary [BENCH] | Analysis | Configuration planning |
| `06-benchmark-plan.md` | B0–B25 catalogue and acceptance criteria | Current catalogue; execution order superseded by `11` | Authoritative test definitions | Benchmarks |
| `07-diagnostic-evidence.md` | Commands, sanitized outputs, inconsistencies | Historical, appended through Phase 2 | Evidence log | Methodology |
| `08-pre-reboot-update.md` | 16:39–16:45 transitional state | Historical | Evidence interpretation | Memory/security history |
| `09-omen-configuration-analysis.md` | OMEN settings analysis | Current for the recorded settings | Analysis | Power/thermal planning |
| `10-platform-policy-update.md` | Twitch simulcast policy with official wording | Current as of 2026-11-26; time-sensitive | [DOC] | Multistreaming compliance |
| `11-prioritized-benchmark-plan.md` | Phases 0–10, sequencing, Phase 4 protocol | Current | Authoritative plan | Investigation execution |
| `12-manual-preparation-checklist.md` | Phase 1 checklist | Historical (completed) | Procedure | Reference only |
| `13-post-reboot-baseline.md` | Phase 2: verification, B0, comparison, pause (§17) | Current (latest report) | Authoritative measurements | B0, memory, storage, readiness |
| `streaming-report.md` | Consolidated report and decision matrix | Partially superseded (current to B0 at 18:50; status note added in Task 1) | Consolidated summary | Overview of findings |
| `.claude/settings.local.json` | Claude Code's local permission settings for this folder, if the tool creates them | **Absent** on 2026-11-27: it was not copied into this folder, and Claude Code has not recreated it. If it appears, it is machine-specific and maintained by the tool | Tool configuration | Not project content. It may contain the Windows user name: **never publish**; excluded by `.gitignore` |
| `.git/` | Git's internal database: history, branches and the link to GitHub | Created by the user on 2026-11-27 | Tool data | Managed only by Git commands, which the user runs. Never edit, move or delete it by hand |
| `LICENSE` | MIT License for `scripts/` | Current (2026-11-27) | Legal | Reuse terms for code |
| `LICENSE-docs` | CC BY 4.0 notice for documentation, reports and data | Current (2026-11-27) | Legal | Reuse terms for everything except `scripts/` |
| `.gitignore` | Keeps `private/`, `.claude/`, recordings and archives out of Git | Current (2026-11-27) | Git configuration | **Never weaken the `private/` rule** |
| `.gitattributes` | Keeps `evidence/` and `00` byte-exact; CRLF for `.ps1` | Current (2026-11-27) | Git configuration | Integrity of cited hashes |
| `private/` (local only) | `originals/` (exact pre-publication copy, 63 files), `README.md`, `REDACTION-MAP.md`, `PUBLIC-RELEASE-MANIFEST.md`, `GIT-PUSH-INSTRUCTIONS.md` | Current (2026-11-27) | Private archive and tools | Unredacted values when a task needs them; never copied into tracked files |

### `docs/` — knowledge base

| Path | Purpose |
|---|---|
| `docs/START-HERE.md` | Plain-language guide for newcomers: background, glossary, what every file is for, common confusions (added 2026-11-27) |
| `docs/PUBLIC-RELEASE-NOTES.md` | What was reviewed, withheld and kept for the public release (added 2026-11-27) |
| `docs/PROJECT-HISTORY.md` | Origin, chronology, workflow, tool versions |
| `docs/SYSTEM-AND-ENVIRONMENT.md` | Hardware, software, displays, network, peripherals, power, with labels and dates |
| `docs/SCOPE-AND-REQUIREMENTS-MAP.md` | Index of the full original scope into `01`/`06`/`11` |
| `docs/CONFIGURATION-HISTORY.md` | Configuration states from the initial audit to post-stream changes |
| `docs/DECISIONS-LOG.md` | Decisions with rationale; recommendations not confirmed as implemented |
| `docs/FINDINGS-AND-LIMITATIONS.md` | Cross-cutting findings, unit reconciliation, conflicts, interpretation limits |
| `docs/OPEN-ITEMS.md` | Open questions, deferred checks, stale documents, privacy flags |
| `docs/ENGINEERING-PRACTICES.md` | Labels, units, metric glossary, measurement protocol, script lessons, agent workflow |
| `docs/CONTEXT-COVERAGE.md` | Task 1 coverage audit, cold-start walkthrough, validation results (historical, 2026-11-26) |
| `docs/CONSOLIDATION-PROGRESS.md` | Task 1 progress record (completed; historical) |

"Task 1" in these two files means the 2026-11-26 context consolidation. It does not mean the 2026-11-27 documentation review.

### `tasks/` and `procedures/`

| Path | Purpose |
|---|---|
| `tasks/full-investigation.md` | Paused investigation: resume point and what changed since the pause |
| `tasks/pre-stream-readiness-checker.md` | Task 2 scope and history; explored 2026-11-27 and continued as the separate project `streamready` (documentation only) |
| `tasks/public-repository-preparation.md` | Task 3 scope and completion record (complete; first published 2026-11-27) |
| `procedures/SESSION-WORKFLOW.md` | Session start, handoff, documentation maintenance, new projects |
| `procedures/SAFETY-AND-PRIVACY.md` | Authorization matrix, privacy and redaction rules, stop conditions |

## 4. Scripts (read-only tools; running them requires authorization)

All three target **Windows PowerShell 5.1**, write only inside `evidence/` (or an explicit `-OutCsv` path), and change nothing on the system.

| Script | Purpose | Interface | Output | Notes and limitations |
|---|---|---|---|---|
| `scripts/sample-resources.ps1` | Synchronized resource sampler: system counters + nvidia-smi every ~2 s; per-process start/end snapshots | `-Samples 60 -IntervalSec 2 -Tag <dir> [-Extended]` | `evidence/<Tag>/timeseries.csv`, `process-end.csv`, `process-grouped.csv`, `sampler-meta.txt`; with `-Extended` also per-process perf, GPU engine/memory, snapshots, netstats | An empty `-Tag` writes to `evidence/` root (the original 15:52 location). `-Extended` adds columns and files and keeps the default comparable. The ACPI thermal zone is **not** the CPU package. No CPU package temperature or power |
| `scripts/check-config.ps1` | Sanitized configuration snapshot: uptime, AC/battery, power plan, CPU counters, NVIDIA limits, displays, memory/commit/pagefile, storage, network, capture-device presence, OBS install state, OMEN indicators, antivirus | `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\check-config.ps1 -Tag <dir> -Label <name> [-SkipFolderSizes]` | Text file in `evidence/<Tag>/` | Opens no devices and reads no OBS config contents. Redacts serials, MAC/IP addresses, SSIDs and user/host names. OMEN settings are largely unreadable |
| `scripts/summarize-samples.ps1` | Identical statistics across evidence sets (avg, nearest-rank p95, max) | **Run in-process:** `& .\scripts\summarize-samples.ps1 -Dirs @(...) -Labels @(...) -PagefileAllocMiB @(...) [-OutCsv path]` | Console table; optional CSV | `powershell -File` collapses array arguments; always use `&`. Units: MiB/GiB, MiB/s, KiB/s |

## 5. Evidence sets (immutable)

| Folder | State | When | Produced by | Interpreted in |
|---|---|---|---|---|
| `evidence/` (root files: `timeseries.csv`, `process-end.csv`, `process-grouped.csv`, `sampler-meta.txt`) | **State A** — everyday heavy workload | 2026-11-26 15:52 | `sample-resources.ps1` (default, no tag) | `03`, `07`, `13` §7 |
| `evidence/2026-11-26_pre-reboot/` | **T** — transitional pre-reboot | 2026-11-26 16:40 | `sample-resources.ps1 -Tag` | `08`, `13` §7 |
| `evidence/2026-11-26_post-reboot-clean/` | **B0** — post-reboot attended desktop, trimmed Chrome | 2026-11-26 18:50:49–18:53:00 | `sample-resources.ps1 -Extended`, `check-config.ps1`, `summarize-samples.ps1` | `13` §5–§9 (`historical-comparison.csv` = the §7 table) |

The State A files sit directly in `evidence/` because that run predates tagged folders. They must not be moved (CLAUDE.md §3.4).

No evidence folder exists for the informal recording or stream. Those results exist only as screenshot transcriptions in `tonight-stream-notes.txt`. The recording itself is outside the workspace (`%USERPROFILE%\Videos\2026-11-26 21-07-00.mp4`) and has not been inspected.
