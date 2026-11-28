# Session Workflow

Covers how to start a session, how to work, how to hand off, how to maintain the documentation and how to bring in a new project.

## 1. Starting a session

1. `CLAUDE.md` loads automatically. Read `CURRENT-STATUS.md`.
2. Identify the user's actual request. If it is ambiguous, ask. **Do not default to resuming the investigation.**
3. Use the routing table (`CLAUDE.md` §4) and read only the files it lists for that task.
4. Look for unfinished work: any `*-PROGRESS.md` file marked IN PROGRESS, and the latest dated entries in `CURRENT-STATUS.md` and the `01` change log.
5. If the task touches the system state, remember that everything documented is historical. Propose a read-only re-check (for example `scripts/check-config.ps1 -Tag <new-tag> -Label <name>`) and **ask before running it**.
6. Before acting, give a short plan: what you will read, what you will produce, and which approvals you need.

## 2. While working

- Stay inside the authorized scope (`procedures/SAFETY-AND-PRIVACY.md`). Ask before each step that needs approval.
- Announce measurement windows before they start.
- Reuse the existing scripts. Time-box side issues and log them in `docs/OPEN-ITEMS.md`.
- Label every new statement (`docs/ENGINEERING-PRACTICES.md` §1).

## 3. Interruption and handoff

If a task may not finish in this session, because of context limits, usage limits or a user pause, create or update a progress file next to the work, for example `docs/<TASK>-PROGRESS.md`, or a dated section in the relevant report. Use this template:

```
# <Task> — Progress
Status: IN PROGRESS | PAUSED | COMPLETED (date)
Authorization in force: <what the user approved; what it does NOT cover>
Done: <files created/changed, measurements taken + evidence folders>
Stopping point: <exact step>
Outstanding: <remaining steps>
Decisions made: <with rationale; also add to docs/DECISIONS-LOG.md>
Approvals still needed: <list>
Next safe action: <one concrete step>
```

Also update `CURRENT-STATUS.md`. For the investigation, the established pattern is a dated pause section in the latest report (as in `13` §17) plus an updated `RESUME-FULL-INVESTIGATION.md`, but only when the user asks for that.

## 4. Documentation maintenance (after meaningful work)

Update only the canonical home of each changed fact (`WORKSPACE-INDEX.md` §2), and keep history.

| What happened | Update |
|---|---|
| Task started, finished, paused or deferred | `CURRENT-STATUS.md` |
| Investigation phase work | A new numbered report (next: `14-…`), `11` §0 progress log, `01` change log (one line), `CURRENT-STATUS.md` |
| New measurement | A new `evidence/<date>_<tag>/` folder plus the report that interprets it. Never overwrite old values; state which newer result supersedes which |
| Configuration change (OBS, Windows, OMEN, Twitch) | `docs/CONFIGURATION-HISTORY.md` (new dated row or section) |
| Decision, or a recommendation adopted or rejected | `docs/DECISIONS-LOG.md` |
| Question resolved or newly found | `docs/OPEN-ITEMS.md` (mark resolved with the date and source; do not delete) |
| New conflict or correction | `docs/FINDINGS-AND-LIMITATIONS.md` §7 |
| Hardware or software inventory change | `docs/SYSTEM-AND-ENVIRONMENT.md` (dated) |
| New or changed script interface | `WORKSPACE-INDEX.md` §4, plus the script's header comment |
| New file or folder | `WORKSPACE-INDEX.md` §3 |
| Session rules changed by the user | `CLAUDE.md` (keep it concise) and `procedures/SAFETY-AND-PRIVACY.md` |
| Any new or changed tracked file (since 2026-11-27, the repository is public) | Check it against `procedures/SAFETY-AND-PRIVACY.md` §5 before saving. Unredacted material goes in `private/`; if something is withheld from a tracked file, add the value to `private/REDACTION-MAP.md` and the category to `docs/PUBLIC-RELEASE-NOTES.md` |
| Tracked files changed in this session (since the first push, 2026-11-27) | At the end, tell the user which files changed and that they reach GitHub only after the user commits and pushes (`private/GIT-PUSH-INSTRUCTIONS.md` Part G for Git Bash, Part E for PowerShell). Do not run Git yourself |

**Do not:**
- rewrite the documentation system after small interactions;
- edit historical reports beyond dated notes;
- copy large tables between files;
- update unrelated documents.

## 5. Introducing a new engineering project

The streaming investigation is **not** automatically the active task. When the user introduces a new project:

**Updated 2026-11-27 (user decision, `docs/DECISIONS-LOG.md` D-27):** new projects, including the pre-stream readiness checker and the separate engineering project, live in **their own repositories or folders outside this workspace**. This supersedes the earlier convention of a `projects/<name>/` subfolder here, which was never used.

1. Wait for the user's actual requirements, context and documents. Do not scaffold speculatively.
2. Read only the context relevant to it. For example, `docs/SYSTEM-AND-ENVIRONMENT.md` for hardware facts, and `procedures/SAFETY-AND-PRIVACY.md` always.
3. When work actually begins, agree the new repository's name and location with the user. Creating a folder outside this workspace is a file-system action outside the workspace, so ask first. Give the new repository its own `README.md` (purpose, status, authorization scope and layout) and its own `CLAUDE.md` if Claude Code will work there.
4. In this workspace, record only the link: the project's row in the `CURRENT-STATUS.md` task register (status and location, written with `%USERPROFILE%`) and, if useful, a `docs/DECISIONS-LOG.md` entry. Do not copy the project's documents here.
5. Carry over the evidence and labelling conventions where they apply. If the project reuses this workspace's scripts or facts, copy or cite them; never edit this workspace's `scripts/` or evidence from the other project.
6. Do not reorganize existing streaming-investigation files to make room. Propose any restructuring to the user first.
