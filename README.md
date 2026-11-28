# Streaming Capability Investigation

An evidence-based engineering investigation into what one gaming laptop can actually do for **gaming, livestreaming, multistreaming, local recording and content creation**. It covers the bottlenecks that exist, the settings and workload combinations that work, and whether any hardware purchase is justified. The aim is to answer these from measurements before spending money.

> **Status (2026-11-27): work in progress, currently paused** after the post-reboot baseline (Phase 2, Checkpoint 1).
> - An informal 1080p60 local recording and a short Twitch livestream were completed successfully on 2026-11-26. They are **informal practical tests, not controlled benchmarks**.
> - Maximum capability has **not** been established. Most planned benchmarks have not run yet.
>
> Current task status: [`CURRENT-STATUS.md`](CURRENT-STATUS.md).

**New to this project, or to streaming and PC hardware?** Read [`docs/START-HERE.md`](docs/START-HERE.md) first. It explains the background ideas in plain language, defines every term used here, says what each file is for, and lists the things that commonly confuse new readers.

## System under test

| Component | Summary |
|---|---|
| Laptop | HP OMEN 17 (17-cm2xxx), Windows 11 Home |
| CPU | Intel Core i7-13700HX (16 cores / 24 threads) |
| GPU | NVIDIA GeForce RTX 4070 Laptop GPU (8 GB, Ada; enforced limit measured at 140 W in Performance mode) plus Intel UHD integrated graphics (Hybrid mode) |
| Memory / storage | 32 GB DDR5-4800 (2 × 16 GB); 1 TB KIOXIA NVMe |
| Displays | Internal 1080p 144 Hz panel; 2 × Lenovo ThinkVision T24i-10 (1080p 60 Hz) via a ThinkPad USB-C Dock Gen 2 |
| Capture | Blue Yeti Classic USB microphone; Logitech C310 (720p) webcam |
| Network | Wi-Fi 6E (Intel AX211); ~40 Mbps upload in two short user-run tests |

Full inventory with evidence labels: [`docs/SYSTEM-AND-ENVIRONMENT.md`](docs/SYSTEM-AND-ENVIRONMENT.md).

## Scope

The investigation deliberately covers far more than "can it stream Fortnite at 1080p60":

- **Games:** Fortnite (several renderers, presets and FPS caps), Minecraft Java (vanilla, Sodium, modded, shaders) and Bedrock, plus other demanding titles.
- **Non-gaming content:** coding and AI-agent sessions, Just Chatting, tutorials, music production.
- **Output:** 720p to 4K and 30 to 144+ FPS. Game, canvas, output and recording settings are treated separately.
- **Encoders:** NVENC H.264, HEVC and AV1; Quick Sync; x264; multi-encode capacity.
- **Platforms and delivery:** Twitch and YouTube as equal primary platforms; Kick and TikTok as secondary. Single, dual and 3+ streams; shared vs separate encodes; Enhanced Broadcasting; cloud relays; vertical formats.
- **Recording:** recording alongside streaming; codecs, container and storage cost.
- **Operating conditions:** background-workload states, power modes (Balanced vs Performance), Hybrid vs Discrete graphics, displays, Wi-Fi vs Ethernet, thermals and multi-hour stability.
- **Policy:** platform compliance, especially Twitch's simulcast quality-parity guidelines.
- **Upgrades:** considered only where the evidence supports them.

The plan is a staged sequence of **Phases 0–10** and a catalogue of **26 benchmarks (B0–B25)** with pass/caution/fail criteria. A map of where each requirement lives: [`docs/SCOPE-AND-REQUIREMENTS-MAP.md`](docs/SCOPE-AND-REQUIREMENTS-MAP.md).

## Findings so far (all preliminary)

1. **Memory pressure** was found in the everyday workload: 95.5% of the commit limit was in use, driven mostly by ~42 GiB of browser private bytes, with heavy paging in a later sample. After trimming and a restart, the post-reboot baseline showed 29.3% commit use and negligible paging. The improvement **cannot be attributed to a single action**.
2. **Display routing:** the external 60 Hz limit is the monitors' own maximum, not the dock's. The internal 144 Hz panel is driven by the Intel GPU in Hybrid mode, and the external monitors by the NVIDIA GPU through the dock.
3. **Storage** is the clearest constraint for long, high-bitrate archival recording, but not for streaming or short tests.
4. **Informal tests:** a ~7-minute local recording and a ~5.5-minute Twitch stream at 1080p60 (NVENC H.264, 6000 Kbps) completed.
   - OBS reported 0 network-dropped frames on the stream.
   - Rendering lag and encoding lag were each about 0.6%.
   - The cause of the lag is unresolved.

Details, unit reconciliation and limitations: [`docs/FINDINGS-AND-LIMITATIONS.md`](docs/FINDINGS-AND-LIMITATIONS.md).

## Repository layout

| Path | Contents |
|---|---|
| `00-initial-diagnostics.txt`, `01`–`13` reports | The investigation record, in chronological order. `01` holds the requirements; `13` is the latest report |
| `streaming-report.md` | Consolidated report and decision matrix (as of the post-reboot baseline) |
| `tonight-stream-notes.txt` | Record of the informal OBS setup, recording and first stream (evening of 2026-11-26) |
| `CURRENT-STATUS.md` | What is done, paused, planned or not started (authoritative) |
| `CLAUDE.md` | Instructions that Claude Code loads automatically in this folder |
| `WORKSPACE-INDEX.md` | Detailed file map and the authoritative source for each kind of fact |
| `RESUME-FULL-INVESTIGATION.md` | Instructions for resuming the paused investigation |
| `docs/` | Knowledge base: the plain-language guide (`docs/START-HERE.md`), history, environment, configuration history, decisions, findings, open items, practices, and the public-release notes |
| `tasks/` | Definitions of pending and deferred tasks |
| `procedures/` | Session workflow, safety and privacy rules |
| `scripts/` | Read-only PowerShell 5.1 tools: resource sampler, configuration snapshot, cross-run summarizer |
| `evidence/` | Raw CSV and text output from three sampling runs |
| `LICENSE`, `LICENSE-docs` | MIT license for the scripts; CC BY 4.0 for documentation and data (see [License](#license)) |
| `.gitignore`, `.gitattributes` | Keep local-only material out of Git; keep evidence files byte-exact |

The owner's working copy also has a `private/` folder, which holds the unredacted originals. It is deliberately never uploaded, so it does not appear on GitHub.

Full file map and canonical sources: [`WORKSPACE-INDEX.md`](WORKSPACE-INDEX.md).

## Tools

- **`scripts/sample-resources.ps1`** records synchronized system counters and NVIDIA telemetry every 2 s, plus per-process snapshots. An `-Extended` mode adds per-core, GPU-engine and encoder-session data.
- **`scripts/check-config.ps1`** writes a sanitized, read-only configuration snapshot.
- **`scripts/summarize-samples.ps1`** computes identical statistics across evidence sets.

**Requirements:** Windows with **Windows PowerShell 5.1** (only Windows 11 has been tested); an NVIDIA GPU with the driver's `nvidia-smi` for the GPU fields. No administrator rights are needed, and the scripts change nothing on the system. Interfaces and examples: [`WORKSPACE-INDEX.md`](WORKSPACE-INDEX.md) §4.

The scripts were written for this investigation and validated on this one machine. They are working research tools, not general-purpose or production-ready software. Some sections are specific to this laptop (for example the OMEN service names, and the microphone and webcam USB IDs). Read a script before running it, and review its output before sharing it: the scripts mask user names, host names and MAC addresses, but device names they report may still be identifying.

## Method

- **Read-only by default.** Every system change, install, test, recording or broadcast requires explicit approval.
- **Evidence-labelled statements:** `[MEASURED]`, `[USER]`, `[SPEC]`, `[DOC]`, `[EST]`, `[DERIVED]`, `[SCREENSHOT]`, `[RECOMMENDATION]`, `[UNVERIFIED]`, `[BENCH]` (needs a benchmark) and others. See [`docs/ENGINEERING-PRACTICES.md`](docs/ENGINEERING-PRACTICES.md).
- **Units:** memory in 1024-based units. Comparisons use commit and private bytes. Displayed values are kept with their original unit labels.
- **Raw evidence is never overwritten.** New runs go to new tagged folders.
- **AI-assisted, human-directed.** The diagnostics and documents were produced with Claude Code running on the laptop under the owner's step-by-step approval. Agreement between AI assistants was never treated as verification; claims are checked against measurements.

## Limitations

- **Single machine, single day of measurements (2026-11-26; none since):** desktop-state measurements plus two informal tests. No controlled gaming, encoding, thermal, network-stability or multistreaming benchmark has run yet.
- **Inaccessible telemetry:** CPU package temperature and power were not accessible without additional tools or administrator rights.
- **Network:** throughput comes from two short speed tests under light household load.
- **Time-sensitive information:** platform policies, driver versions and technical limits must be re-verified before they are relied on.

## Privacy

This public version was reviewed file by file before publication (2026-11-27). A small number of personal details are **withheld**: the Windows user name in three historical folder paths, the internet provider and household device counts, speed-test server and Twitch ingest locations, a printer model, the first stream's title, one description of a separate project, and the product names of the VPN, remote-access, web-server and database software (named only by category). No credentials, stream keys, account or channel names, IP or MAC addresses, Wi-Fi names or serial numbers were ever recorded. Hardware models, other software versions and process names are kept as technical data. What was changed, by category, is listed in [`docs/PUBLIC-RELEASE-NOTES.md`](docs/PUBLIC-RELEASE-NOTES.md).

## License

- **Code** (`scripts/`): [MIT License](LICENSE).
- **Documentation, reports and data** (everything else): [Creative Commons Attribution 4.0 International (CC BY 4.0)](LICENSE-docs).

## What happens next

The owner's intended order, recorded on 2026-11-27. Each item starts only when the owner asks for it (details: [`CURRENT-STATUS.md`](CURRENT-STATUS.md) §8):

1. Documentation accuracy and beginner-readiness review (done 2026-11-27; a second pass followed publication).
2. Preparing this repository for publication, including the new name (done; first published 2026-11-27).
3. A pre-stream readiness checker, in its own separate repository. Explored on 2026-11-27 and broadened into a planned beginner-friendly tool called `streamready`; planning documents only so far.
4. An informal ~2-minute OBS test of the NVIDIA GPU setting, run whenever the owner is next ready to stream.
5. A separate, related engineering project, in its own repository.
6. Resuming and completing the full investigation.

## Using this workspace with Claude Code

Open a new Claude Code session in this folder. `CLAUDE.md` is loaded automatically: it routes each kind of request to the minimum set of files and states the authorization and privacy rules. Start by stating the task. Nothing resumes automatically.
