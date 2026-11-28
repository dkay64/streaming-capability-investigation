# Start Here: A Plain-Language Guide to This Workspace

**Written:** 2026-11-27; updated the same day after the first publication on GitHub. **Audience:** anyone opening this folder for the first time, including people with little or no background in streaming, PC hardware or this project, and AI agents starting a fresh session.

This guide explains what the project is, the background ideas you need, what every file is for, and what tends to confuse new readers. It summarizes; it does not replace the source documents. If this guide and a source document disagree, the source document wins. The current status of every task is always in [`CURRENT-STATUS.md`](../CURRENT-STATUS.md).

---

## 1. What this project is, in two paragraphs

The owner of one gaming laptop (an HP OMEN 17 with an Intel i7-13700HX processor, an NVIDIA RTX 4070 Laptop graphics card and 32 GB of memory) wanted to know what it can **really** do for gaming, live streaming (for example to Twitch or YouTube), streaming to several platforms at once, recording gameplay and making other content. In particular: is it good enough, what holds it back, and is buying anything new justified? The rule is to answer those questions from **measurements on this exact laptop**, not from guesses or marketing claims.

The work is done with the help of an AI coding assistant (Claude Code) running on the laptop. It reads system information, writes reports and keeps careful records, but it changes nothing without the owner's explicit approval for each step. The project is part-way through: some measurements exist, the owner has done one informal recording and one short informal Twitch stream, and the formal testing plan is **paused**, not abandoned.

## 2. Where things stand (summary as of 2026-11-27)

- **Formal investigation:** paused after its second phase. Most planned tests have not run. No conclusion about the laptop's maximum capability exists yet.
- **Informal practice:** a ~7-minute local recording and a ~5.5-minute Twitch stream at 1080p and 60 frames per second both worked. Some frames were late (about 0.6%), and the cause is unknown. These were practice runs, not controlled tests.
- **Public repository:** this folder was published on GitHub on 2026-11-27, with personal details withheld (`docs/PUBLIC-RELEASE-NOTES.md`). See §8 for how the folder and the GitHub copy relate.
- **Planned next work:** listed in `CURRENT-STATUS.md` §1 (task register) and §8 (intended order): a pre-stream checker, a short OBS test, a separate engineering project, then resuming the investigation. Nothing starts until the owner asks for it.

## 3. Background: how streaming and recording work

The investigation is easier to follow once you know the path a video frame takes.

```
 Game                OBS Studio                       Encoder               Destination
(draws frames  -->  (captures the game, combines  --> (compresses video --> Recording: saved to disk
 on the GPU)         it with mic, webcam, overlays:     so it is small)      Stream: uploaded over the
                     "rendering" or "compositing")                             internet to Twitch etc.
```

Each step can fail separately, and OBS reports each failure with its own counter:

| Where it fails | What OBS calls it | What it usually means |
|---|---|---|
| OBS cannot combine the frame in time | **Rendering lag** ("frames missed") | The graphics card was too busy, or OBS was running on a slower graphics chip |
| The encoder cannot compress frames fast enough | **Encoding lag** ("skipped frames") | Encoder overloaded or settings too demanding |
| The internet upload cannot keep up | **Dropped frames** (network) | Upload too slow or unstable |

A laptop like this one has **two graphics chips**: a power-saving Intel chip built into the processor (the "iGPU") and the powerful NVIDIA card (the "dGPU"). Which chip runs the game, which runs OBS, and which drives each screen all affect performance. A key open question here is whether OBS ran on the Intel chip during the informal tests, which might explain the late frames. That is a **hypothesis, not a finding** (`docs/FINDINGS-AND-LIMITATIONS.md` §5).

## 4. Glossary

General background in plain language. These are explanations, not measurements from this laptop. More precise technical definitions: `docs/ENGINEERING-PRACTICES.md` §3.

### Streaming and video

| Term | Plain meaning |
|---|---|
| **OBS Studio** | Free software for recording and live streaming. The owner's preferred tool |
| **Scene / source / Game Capture** | In OBS, a *scene* is a layout; *sources* are its parts (game, webcam, mic). *Game Capture* is the source type that grabs a game's picture |
| **Resolution (1080p, 1440p, 4K)** | Picture size in pixels. 1080p = 1920 × 1080 |
| **Canvas vs output resolution** | OBS composes at the *canvas* size and can scale to a different *output* size for the stream or recording |
| **FPS (frames per second)** | How many pictures per second. The game's FPS, OBS's FPS and the stream's FPS are three different numbers |
| **Refresh rate (Hz)** | How many times per second a monitor can redraw. A 60 Hz monitor cannot show more than 60 FPS |
| **Bitrate (Kbps, Mbps)** | How much data per second the video uses. Higher usually means better quality and more upload or disk use. 6000 Kbps = 6 Mbps |
| **Encoder** | The part that compresses video. It can be hardware (a dedicated chip) or software (the CPU) |
| **NVENC** | NVIDIA's dedicated video-encoding hardware on the graphics card, separate from the part that draws games |
| **Quick Sync** | Intel's equivalent, on the processor's built-in graphics |
| **x264** | A software encoder that uses the CPU |
| **H.264, HEVC (H.265), AV1** | Video compression formats (codecs). H.264 is the most widely accepted; HEVC and AV1 compress better but are not supported everywhere |
| **CBR** | Constant bitrate: the encoder keeps the data rate steady, which streaming services prefer |
| **Keyframe interval** | How often a complete picture is sent (for example every 2 seconds); the frames in between store only changes |
| **Preset (P1–P7)** | NVENC's speed/quality trade-off. P1 is fastest, P7 is slowest and best quality. The informal tests used P5 |
| **Rendering lag, encoding lag, dropped frames** | See §3 |
| **Ingest server** | The streaming service's receiving server that OBS uploads to |
| **VOD** | Video on demand: a saved copy of a past stream |
| **Transcoding** | The streaming service making lower-quality copies so viewers on slow connections can watch. On Twitch it is not guaranteed for smaller channels |
| **Enhanced Broadcasting** | A Twitch feature where OBS itself encodes several quality versions and uploads them all. It uses more of the laptop's encoder and upload |
| **Multistreaming / simulcasting** | Streaming to several platforms at the same time. Platforms such as Twitch have rules about it (`10-platform-policy-update.md`) |
| **Remux** | Changing a recording's container (for example MKV to MP4) without re-compressing it |

### Laptop and Windows

| Term | Plain meaning |
|---|---|
| **CPU** | The main processor. Here: Intel Core i7-13700HX |
| **GPU / iGPU / dGPU** | Graphics processor. iGPU = the Intel chip built into the CPU; dGPU = the separate NVIDIA RTX 4070 Laptop GPU |
| **Hybrid vs Discrete graphics mode** | In *Hybrid* mode both GPUs are active, and the laptop's own screen is driven by the Intel chip. In *Discrete* mode the NVIDIA card drives everything. Switching needs a restart |
| **Windows Graphics preference** | A Windows setting that says which GPU a particular program should use. On 2026-11-26 the owner set OBS to "High performance (NVIDIA)". Its effect is **not yet tested** |
| **OMEN Gaming Hub** | HP's control app for this laptop: power modes, fans and graphics mode |
| **Performance / Balanced mode** | Power modes. Performance allows more power and heat for more speed |
| **Power limit (watts)** | The maximum power the GPU is *allowed* to draw. It is a ceiling, not what it actually uses |
| **RAM (memory)** | Fast working memory. This laptop has 32 GB |
| **Commit and commit limit** | Memory that Windows has *promised* to programs. The limit is RAM plus the pagefile. Running close to the limit (95.5% in the first measurement) means trouble |
| **Pagefile and paging** | Disk space Windows uses as overflow memory. Paging is moving data between memory and disk; heavy paging slows everything |
| **Private bytes** | Memory a single program has reserved for itself. Used here to compare program memory fairly across measurements |
| **Dock** | The ThinkPad USB-C Dock Gen 2 that connects two external monitors to the laptop |
| **PowerShell** | Windows' built-in command-line tool. The scripts in `scripts/` are PowerShell scripts |
| **`%USERPROFILE%`** | Windows shorthand for the current user's home folder. Used in these documents instead of real folder names, for privacy |
| **SHA-256 hash** | A fingerprint of a file's contents. If two files have the same hash, they are identical |

### Units (a common source of confusion)

| Units | Meaning |
|---|---|
| **GB vs GiB** | GB is 1,000,000,000 bytes; GiB is 1,073,741,824 bytes (about 7% more). Windows usually shows binary sizes, but often labels them "GB". This project writes memory in **MiB/GiB** |
| **Mbps vs MB/s** | Mbps = mega*bits* per second (network, bitrate). MB/s = mega*bytes* per second (disk). 1 MB/s = 8 Mbps |
| **Values "as displayed"** | When an app such as OBS shows "66.6 GB", the documents copy it exactly as shown, because the app's unit convention is not verified |

### How the investigation is organized

| Term | Plain meaning |
|---|---|
| **Benchmark (B0–B25)** | A controlled, repeatable test with pass/caution/fail criteria. 26 are planned (`06-benchmark-plan.md`) |
| **Informal test** | Practice use, such as the first recording and stream. Useful, but **never counted as a benchmark** |
| **Phase (0–10)** | Stages of the investigation plan (`11-prioritized-benchmark-plan.md`). Each needs the owner's approval |
| **Checkpoint** | A point within a phase where work stops for the owner's go-ahead |
| **Baseline (B0)** | A reference measurement of the laptop doing little, taken after a restart, to compare other states against |
| **States A, B, C, D** | Named background-workload conditions: A = everyday heavy use, B = moderate streaming setup, C = maximum performance, D = coding/content creation (`docs/SCOPE-AND-REQUIREMENTS-MAP.md` §3) |
| **Evidence** | Raw output files from measurement runs, in `evidence/`. Never edited after they are written |
| **Evidence labels** | Tags in square brackets that say where each statement comes from: `[MEASURED]` measured by a tool, `[USER]` reported by the owner, `[SCREENSHOT]` read from a screenshot, `[RECOMMENDATION]` suggested but not confirmed as done, `[UNVERIFIED]` not confirmed, and others (`docs/ENGINEERING-PRACTICES.md` §1) |
| **Read-only** | Looking without changing anything. The default for all work here |
| **Claude Code / `CLAUDE.md`** | Claude Code is the AI assistant used here. `CLAUDE.md` is its instruction file, loaded automatically in every session |

### Git and GitHub (how the files are published)

| Term | Plain meaning |
|---|---|
| **Git** | A program that keeps a history of a folder's files. Each saved snapshot is a *commit* |
| **Repository ("repo")** | A folder tracked by Git, together with its history. Git keeps the history in a hidden `.git/` folder |
| **GitHub** | A website that hosts copies of Git repositories. This one is public, so anyone can read it |
| **Stage, commit, push** | *Stage* (`git add`) picks the changes to save; *commit* saves them as a snapshot on this computer; *push* uploads new commits to GitHub. Until the owner pushes, a change exists only on this computer |
| **`.gitignore`** | A list of files and folders Git must never track. Here it keeps `private/` off GitHub |
| **Tracked layer / `private/`** | *Tracked* files are the ones Git publishes. `private/` is ignored, so it stays on the owner's computer |
| **Commit author / "noreply" address** | Every commit records an author name and email publicly. The owner's commits use GitHub's private "noreply" address instead of a personal email |
| **Redaction** | Replacing a sensitive detail with a neutral placeholder, such as `%USERPROFILE%` or `<vpn-service>` |

## 5. What every file and folder is for

Status words (Current, Historical, and so on) are defined in `WORKSPACE-INDEX.md`, which is also the canonical file map.

### Start-up and navigation (root)

| File | What it is for |
|---|---|
| `README.md` | The front page: what the project is, the laptop, findings so far, and the layout |
| `CLAUDE.md` | Rules and a "which file to read for which question" table for the AI assistant. Humans can read it too |
| `CURRENT-STATUS.md` | **The single source of truth for what is done, paused, planned or not started** |
| `WORKSPACE-INDEX.md` | The detailed map: every file, its status, and which file is authoritative for which kind of fact |
| `RESUME-FULL-INVESTIGATION.md` | A ready-made set of instructions to paste into a new AI session when the owner wants to restart the paused investigation |

### The investigation record (root, numbered in the order they were written)

All were written on 2026-11-26. Some received short, dated notes later (for example on 2026-11-27, for publication); the notes are marked as additions, and the original text is unchanged. **Later reports correct earlier ones**, so an older report can contain statements that are no longer true. `WORKSPACE-INDEX.md` §3 says which.

| File | What it is for |
|---|---|
| `00-initial-diagnostics.txt` | The very first automated look at the laptop. Kept exactly as written |
| `01-requirements-and-plan.md` | What the owner wants to find out, the rules and the change log. **The authority on scope** |
| `02-system-inventory.md` | Detailed hardware and software list (some parts corrected later by `08` and `13`) |
| `03-background-process-analysis.md` | Analysis of what was running and using memory in the everyday state |
| `04-platform-and-encoding-analysis.md` | Requirements of Twitch, YouTube and others, and the laptop's encoders |
| `05-preliminary-streaming-feasibility.md` | Early, untested guesses at workable settings |
| `06-benchmark-plan.md` | The catalogue of 26 planned tests and their pass/fail criteria |
| `07-diagnostic-evidence.md` | The commands that were run and notes on their raw output |
| `08-pre-reboot-update.md` | State of the laptop just before the restart |
| `09-omen-configuration-analysis.md` | What each OMEN Gaming Hub setting means |
| `10-platform-policy-update.md` | Twitch's rules on streaming to other platforms at the same time (may have changed since) |
| `11-prioritized-benchmark-plan.md` | The staged plan: Phases 0–10 and their order |
| `12-manual-preparation-checklist.md` | The steps the owner did by hand before the restart (completed) |
| `13-post-reboot-baseline.md` | The latest formal report: the after-restart measurements, comparison, and the pause (§17) |
| `streaming-report.md` | A combined summary of findings up to the baseline |
| `tonight-stream-notes.txt` | Notes from the evening of **2026-11-26** ("tonight" means that evening): the informal OBS setup, recording and stream, plus later clarifications at the end |

### `docs/`: the knowledge base (summaries that link back to the reports)

| File | What it is for |
|---|---|
| `docs/START-HERE.md` | This guide |
| `docs/PROJECT-HISTORY.md` | How the project began and a timeline of what happened |
| `docs/SYSTEM-AND-ENVIRONMENT.md` | The laptop, screens, network, peripherals and settings in one place |
| `docs/SCOPE-AND-REQUIREMENTS-MAP.md` | Where each part of the full scope is defined |
| `docs/CONFIGURATION-HISTORY.md` | What settings were in place when, including OBS and Twitch |
| `docs/DECISIONS-LOG.md` | Decisions with their reasons, kept separate from suggestions that were never confirmed |
| `docs/FINDINGS-AND-LIMITATIONS.md` | The main findings, what they do and do not prove, and known contradictions between sources |
| `docs/OPEN-ITEMS.md` | Unanswered questions, deferred checks and privacy flags |
| `docs/ENGINEERING-PRACTICES.md` | The working rules: labels, units, how to measure fairly |
| `docs/CONTEXT-COVERAGE.md` | A historical audit of the 2026-11-26 documentation consolidation ("Task 1") |
| `docs/CONSOLIDATION-PROGRESS.md` | A historical progress record of that same consolidation (completed) |

### `tasks/` and `procedures/`

| File | What it is for |
|---|---|
| `tasks/full-investigation.md` | The paused investigation: where it stopped and what changed since |
| `tasks/pre-stream-readiness-checker.md` | A planned "run before every stream" check, broadened on 2026-11-27 into a beginner-friendly tool called `streamready` that will live in its own repository. Only planning documents exist so far |
| `tasks/public-repository-preparation.md` | The work that made this folder safe and presentable as a public GitHub repository, and its record. **Done**; first published 2026-11-27 |
| `procedures/SESSION-WORKFLOW.md` | How a work session should start, hand off and update the documents |
| `procedures/SAFETY-AND-PRIVACY.md` | What needs the owner's approval, what is never allowed, and what must be kept private |

### `scripts/`: measurement tools (Windows PowerShell 5.1, read-only)

| File | What it is for |
|---|---|
| `scripts/sample-resources.ps1` | Records CPU, memory, disk and NVIDIA GPU readings every ~2 seconds, plus a snapshot of running programs |
| `scripts/check-config.ps1` | Writes a privacy-filtered snapshot of the laptop's settings (power, screens, memory, storage, network, OBS presence) |
| `scripts/summarize-samples.ps1` | Computes the same statistics for several recorded runs so they can be compared fairly |

Running any of them counts as a diagnostic and needs the owner's approval. They were written for and tested on this one laptop only.

### `evidence/`: raw measurement output (never edited)

| Location | Which run | Notes |
|---|---|---|
| `evidence/` (four files directly in the folder) | **State A**, everyday heavy use, 2026-11-26 15:52 | The first run, saved before tagged subfolders were introduced. Its odd location is historical |
| `evidence/2026-11-26_pre-reboot/` | Just before the restart, 16:40 | |
| `evidence/2026-11-26_post-reboot-clean/` | The **B0** baseline after the restart, 18:50 | Has extra files because it used the sampler's `-Extended` mode |

What the files inside contain:

| File | Contents |
|---|---|
| `timeseries.csv` | One row every ~2 seconds: CPU, memory, commit, paging, disk and GPU readings |
| `process-end.csv`, `process-grouped.csv` | Running programs and their CPU and memory use, per process and grouped by program name |
| `sampler-meta.txt` | When the run started and ended, and how many samples it took |
| `process-perf.csv`, `process-perf-grouped.csv` | Per-program CPU and disk activity from Windows performance counters (B0 only) |
| `gpu-adapters.txt`, `gpu-engine.csv`, `gpu-engine-process.csv`, `gpu-process-memory.csv` | Which GPUs exist, how busy each GPU engine was, and which programs used GPU time and memory (B0 only) |
| `snapshots.csv`, `netstats.csv` | Start and end snapshots of memory, storage, battery and GPU, and network-adapter counters (B0 only) |
| `config-check-pre-B0.txt` | Output of `check-config.ps1` just before B0 |
| `conditions.txt` | Conditions of the B0 run, including evidence that the owner was using the keyboard and mouse |
| `historical-comparison.csv` | The table comparing all three runs (`13` §7) |

### Other items

| Item | What it is for |
|---|---|
| `docs/PUBLIC-RELEASE-NOTES.md` | What was checked before publication, which details were withheld (by category) and what was deliberately kept |
| `LICENSE` | The MIT license: how others may reuse the scripts |
| `LICENSE-docs` | The CC BY 4.0 license: how others may reuse the documents and data (with credit) |
| `.gitignore` | Tells Git which files must never be uploaded, above all `private/` |
| `.gitattributes` | Tells Git to keep the evidence files byte-for-byte identical |
| `.git/` (hidden) | Git's own database for this folder: the history and the link to GitHub. Never edit it by hand. It exists only in the owner's copy and in clones |
| `.claude/settings.local.json` | Claude Code's local permission settings, **if** the tool creates them (none existed on 2026-11-27). Machine-specific and possibly containing the Windows user name. If it appears, leave it in place; `.gitignore` keeps it out of the public repository |
| `private/` | **Exists only on the owner's computer and is never uploaded.** It holds an exact copy of every file as it was before publication (`private/originals/`), a list of the details withheld from the public copy, a per-file checklist and the owner's upload instructions. If you are reading this on GitHub, it is absent by design |

### Things that do not exist yet (on purpose)

- `14-phase3-obs-setup-checklist.md`: the next investigation report, reserved until that work resumes.
- `.env`: not needed. Nothing here uses secret keys or configuration variables, and credentials must never be stored in this folder.
- Folders for separate projects: the pre-stream checker and the separate engineering project each get **their own repository outside this folder** (`docs/DECISIONS-LOG.md` D-27). The checker's planning folder, `streamready`, was created on 2026-11-27 next to this one; it is not published and contains no code yet. The engineering project has not started.

## 6. Reading paths by goal

| If you want to… | Read |
|---|---|
| Get the gist in five minutes | `README.md`, then this guide's §2–§3 |
| Know what is done and what is next | `CURRENT-STATUS.md` |
| Understand the main results and their limits | `docs/FINDINGS-AND-LIMITATIONS.md` |
| Know the laptop's specs | `docs/SYSTEM-AND-ENVIRONMENT.md` |
| See what happened on the first stream | `tonight-stream-notes.txt` (read the final "User clarifications" section too) |
| Understand the full test plan | `docs/SCOPE-AND-REQUIREMENTS-MAP.md`, then `06` and `11` |
| Check whether something needs approval | `procedures/SAFETY-AND-PRIVACY.md` |
| Find any file or the authoritative source for a fact | `WORKSPACE-INDEX.md` |
| Understand what is public and how updates get published | §8 below, then `docs/PUBLIC-RELEASE-NOTES.md` |

## 7. Things that commonly confuse new readers

1. **The numbered reports are history, not the current state.** They were written in order on one day, and later ones correct earlier ones. For the latest state, use `CURRENT-STATUS.md` and the `docs/` files, which point to the right report.
2. **"tonight" in `tonight-stream-notes.txt` means the evening of 2026-11-26.** The file name is kept because many documents link to it.
3. **Task numbers differ between documents.** `tonight-stream-notes.txt` §13 and the owner's later lists number tasks differently from the register in `CURRENT-STATUS.md`. **Refer to tasks by name.** The mappings are in `CURRENT-STATUS.md` §1 and §8.
4. **"Task 1" in older `docs/` files means the 2026-11-26 context consolidation,** not the 2026-11-27 documentation review.
5. **Informal tests are not benchmarks.** The first recording and stream show that the setup works, not what its limits are.
6. **A recommendation is not a fact.** Anything labelled `[RECOMMENDATION]`, or listed in `docs/DECISIONS-LOG.md` §2, was suggested but not confirmed as done.
7. **Units:** see §4. "GB" in an app's display may not mean the same as GB in a report.
8. **Paths use `%USERPROFILE%`** instead of the real home folder, for privacy. In the public copy, the few historical paths that contained the real user name were changed to `%USERPROFILE%` too.
9. **The workspace was renamed and moved.** It started as `streaming-audit` in the home folder, moved to `Documents\PersonalProjects\streaming-audit` on 2026-11-26, and became `Documents\PersonalProjects\streaming-capability-investigation` on 2026-11-27. Paths in older files describe the old locations (`CURRENT-STATUS.md` §7).
10. **"Withheld" means private, not lost.** A few personal details are withheld from the public copy (`docs/PUBLIC-RELEASE-NOTES.md`). On the owner's computer the originals are kept in `private/`.
11. **The folder and GitHub can differ for a while.** Edits made on the owner's computer appear on GitHub only after the owner commits and pushes them (§8).
12. **Old copies named `streaming-audit` may exist outside this repository** on the owner's computer (for example `…_SUPERSEDED_2026-11-26` and `ARCHIVED_streaming-audit_2026-11-27`). They are superseded snapshots with outdated instructions. Never work in them; everything they contain is preserved here and in `private/originals/`.
13. **Some files are about the project's own housekeeping, not about the laptop.** For example, `docs/CONTEXT-COVERAGE.md`, `docs/CONSOLIDATION-PROGRESS.md` and `docs/PUBLIC-RELEASE-NOTES.md` describe how the documentation was assembled and published. You can skip them if you only want the findings.

## 8. This folder and the public GitHub copy

- **The owner's folder is the master copy.** GitHub holds the last version the owner pushed. The first publication was on 2026-11-27 (68 files).
- **What is published:** everything except `private/` (local only), `.git/` (Git's own data) and `.claude/` (tool settings). `.gitignore` enforces this.
- **Who publishes:** only the owner, by hand. AI assistants working here never run Git commands unless the owner asks in that session.
- **Before every push**, the owner runs privacy checks on the staged files. They confirm that nothing from `private/` is included, and that no withheld names, email addresses, recordings or archives are present. The checklist is in `private/GIT-PUSH-INSTRUCTIONS.md` (local only).
- **Reading on GitHub?** The `private/` folder, the push checklist and the redaction map referred to in some files are absent by design. Everything needed to follow the investigation is in the published files.
