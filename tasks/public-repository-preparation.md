# Task 3: Public GitHub Repository Preparation

**Status:** **COMPLETE — PUBLISHED (2026-11-27).** Content record: §5. Publication record: §6.
*(Earlier status on 2026-11-27, kept for history: "CONTENT PREPARED. Git setup and the push are pending and are done manually by the user.")*
*(Original status, kept for history: "DEFERRED — not started. The workspace is NOT safe to publish. This file records the purpose, scope and boundaries only. Do not audit, sanitize, initialize Git or publish without an explicit request.")*

## 1. Purpose

Turn this workspace into an accurate, sufficiently complete, professionally presented public GitHub repository. It should be suitable for citing on a resume, LinkedIn, a portfolio and engineering internship or job applications, and useful to people other than its creator.

## 2. Scope of the future task

- **Accuracy and completeness:** the claims are supported by the evidence; limitations are stated; informal results are clearly labelled.
- **Reproducibility:** what a reader can and cannot reproduce; script prerequisites; the scripts' single-machine validation.
- **Documentation:**
  - documentation quality and organization;
  - a public-facing README (`README.md` is written as a foundation but has not been reviewed for publication);
  - a licensing decision, which is **the user's choice**.
- **Privacy and security review of every disclosure surface:**
  - personal information, credentials and secrets;
  - account, machine and network identifiers;
  - sensitive file paths;
  - raw diagnostic evidence, logs, screenshots, configuration files and script output;
  - metadata;
  - Git history, if any exists by then.
- **Classification:** decide what to publish as-is, summarize, sanitize (as copies, with the originals preserved privately) or exclude.
- **What may stay:** ordinary non-identifying laptop specifications.

## 2a. Additions from the user, 2026-11-27 [USER]

- **Renaming:** choose a new name for the repository, the folder and the project, as part of this task. CLAUDE.md forbids renaming or moving files, so a rename needs the user's explicit approval at the time. Plan it to keep the cross-references working: renaming the top-level folder or the repository affects no internal links, but renaming individual files does.
- **Publishing:** the user will push to GitHub themselves, later. This task prepares the content; it does not push.
- **Threat model:** remove or exclude anything that could help someone attack the user or their accounts, or identify them. Examples: personal information, account and channel names, the Windows user name and home paths, host names, IP and MAC addresses, SSIDs and BSSIDs, serial numbers, account IDs, precise location, ISP and household details, and anything credential-bearing. Laptop specifications may stay.
- **Readability:** the public repository should be understandable to someone with little background. `docs/START-HERE.md` (added 2026-11-27) is the starting point.
- **Timing:** the user intends to do this before the pre-stream checker and before resuming the investigation (`CURRENT-STATUS.md` §8). The public README must state clearly that the investigation is in progress and paused.
- **Prompt:** the user will ask for this task's execution prompt later. Do not write it until asked.

## 3. Known concerns already identified

Locations only; the details are in `docs/OPEN-ITEMS.md` §6.

- A hard-coded home-directory path containing the local user name in `RESUME-FULL-INVESTIGATION.md` and `12-manual-preparation-checklist.md`.
- `00-initial-diagnostics.txt` and the `evidence/` files have not been audited and may contain identifiers.
- USB VID/PID values and device names in reports (generally non-identifying; review).
- Twitch-related notes deliberately exclude account and channel names; keep it that way.
- The new `docs/` files were written de-identified, but **that does not make the workspace publishable.**
- Added 2026-11-27:
  - `.claude/settings.local.json` is Claude Code's machine-specific settings file and contains the Windows user name. Exclude it (for example via `.gitignore`); never publish it.
  - `docs/SYSTEM-AND-ENVIRONMENT.md` §7 names the ISP and describes household devices. Decide whether to keep, generalize or remove this.
  - Backups outside the workspace are not part of the repository but hold the same unreviewed content. One of them is in a cloud-synced folder (`CURRENT-STATUS.md` §7).
  - `docs/CONTEXT-COVERAGE.md` and `docs/CONSOLIDATION-PROGRESS.md` are internal process records. Decide whether they help or confuse public readers.
  - `tonight-stream-notes.txt` has a time-relative name. A rename is a candidate, with approval and with its references updated.

## 4. Not to do until requested

- The full public-release audit.
- Sanitizing or deleting original evidence.
- `git init`, creating or modifying `.gitignore`, staging, committing, creating remotes, pushing or rewriting history.
- Choosing a license.
- Publishing or uploading.
- Writing the detailed execution prompt for this task.

*(§4 described the boundaries before the task was requested. The user requested it on 2026-11-27; see §5.)*

## 5. Completion record (2026-11-27)

**Requested by the user on 2026-11-27.** The user's decisions:
- **Approach:** a reviewed copy in a new folder with the new name becomes the single working copy. A git-ignored `private/` folder inside it keeps a 1:1 copy of everything, including the sensitive parts, for local use.
- **Name:** `streaming-capability-investigation`.
- **License:** MIT for `scripts/`; CC BY 4.0 for documentation, reports and data.
- **Git:** the user does all Git operations and the push manually. Claude only provides instructions.

**Done:**
1. Copied all 63 project files to `%USERPROFILE%\Documents\PersonalProjects\streaming-capability-investigation`, twice: as the tracked layer and as `private/originals/`. Both copies were verified hash-identical to the source. `.claude/` was not copied; Claude Code creates its own.
2. **Reviewed every file:**
   - prose and scripts read in full;
   - every evidence CSV cell checked;
   - pattern scans for identifiers.
   The disposition of each file is recorded in `private/PUBLIC-RELEASE-MANIFEST.md`.
3. Redacted the tracked layer only, using minimal, dated edits and keeping all file names. The categories are in `docs/PUBLIC-RELEASE-NOTES.md`; the values are in `private/REDACTION-MAP.md`.
4. Updated the living documents for the new name, the two-layer structure and the public audience: `README.md`, `CLAUDE.md`, `CURRENT-STATUS.md`, `WORKSPACE-INDEX.md`, `docs/START-HERE.md`, `procedures/`, `tasks/` and the `docs/` logs.
5. Added `LICENSE`, `LICENSE-docs`, `.gitignore`, `.gitattributes`, `docs/PUBLIC-RELEASE-NOTES.md` and the `private/` support files.
6. Verified the result:
   - a privacy scan of the would-be-published file set;
   - a reference check;
   - the source workspace confirmed unchanged.

**Not done (by decision):** `git init`, commits, remotes and the push (the user, manually); renaming individual files (would break cross-references; the only candidate, `tonight-stream-notes.txt`, is explained in `docs/START-HERE.md` §7); deleting the old folders or backups (the user's decision).

**Publishing later updates:** before every push, re-run the staged-file checks in `private/GIT-PUSH-INSTRUCTIONS.md`.

## 6. Publication record (2026-11-27)

The user did every step by hand, in Git Bash. Claude ran no Git commands; it reviewed the pasted terminal output at each step [USER/CHAT].

1. **GitHub email privacy:** "Keep my email addresses private" and "Block command line pushes that expose my email" turned on [SCREENSHOT].
2. **`git init -b main`;** the commit author name and GitHub noreply email were set for this repository only. A check confirmed the noreply address.
3. **Ignore check:** `git check-ignore` matched both test paths under `private/` to the `.gitignore` rule. `git status --ignored` listed `private/` as the only ignored entry. No `.claude/` folder existed.
4. **Staged-file checks:**
   - 68 files were staged, the expected count, and the full list was reviewed.
   - No path under `private/` or `.claude/` was staged.
   - The search for withheld values, the email-address search and the recording/archive search all printed nothing. They were re-run with `--no-pager` after the first run's output was cut off by Git's pager.
5. **Commit:** `5acdcdb` "Initial public release", 68 files. The author was confirmed as the noreply address.
6. **Repository:** created on GitHub as public, with no README, `.gitignore` or license added there. It was then pushed.
7. **Confirmation:** the local `origin/main` reference equals `5acdcdb` [MEASURED: read from `.git/refs`, without running Git].

**Lessons, recorded in the local push guide:**
- The guide's commands were written for PowerShell. Git Bash needs equivalents: `$USERNAME` for `$env:USERNAME`, `wc -l` for `.Count`, `grep -E` for `Select-String`.
- Git's pager can hide output, so run the checks with `git --no-pager`.

**After publication:** the second documentation review (`CURRENT-STATUS.md` §1) changed tracked files. They reach GitHub with the user's next commit and push (`private/GIT-PUSH-INSTRUCTIONS.md` Part G for Git Bash, Part E for PowerShell).
