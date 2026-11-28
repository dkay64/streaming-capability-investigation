# Safety, Authorization and Privacy

The operational form of the constraints in `01` §11, `01` §12a–§12b and the user's later instructions. These rules apply to every task, including future projects, unless the user explicitly changes them.

## 1. Authorization model

- **The latest explicit user request determines what is authorized.** Approval for one step, phase or session does not carry over to the next.
- A task, recommendation or plan written down in this workspace is **not** authorization to carry it out.
- **Never resume** the investigation, the pre-stream checker or the public-release work automatically.
- When unsure whether an action needs approval, treat it as needing approval and ask. Explain what the action does, why it is needed, the exact command, the alternatives and the risks.

## 2. Allowed without further approval (when they serve the current request)

- Reading workspace documents, scripts and, where needed, evidence.
- Creating or editing workspace documentation within the scope of the request.
- Read-only file integrity checks (for example hashes) and documentation consistency checks.

## 3. Requires explicit approval for that step

| Category | Examples |
|---|---|
| Diagnostics and telemetry | Running `scripts/*.ps1`, performance counters, `nvidia-smi`, event logs, any system inspection |
| Benchmarks and stress | Gaming benchmarks, GPU/CPU stress tests, sustained runs |
| Software | Installing, downloading or running new tools (PresentMon, HWiNFO, plugins, mods, NVIDIA Broadcast) |
| Elevation | Any administrator prompt (explain first) |
| System changes | Windows settings, registry, power plan, OMEN Gaming Hub (modes, fans, undervolting, graphics mode), NVIDIA settings, display, network, audio, drivers, BIOS, pagefile, hibernation, startup apps |
| Security | Antivirus settings, exclusions, removing McAfee remnants |
| Applications | Launching or closing OBS, games, browsers or any app. **Never close apps automatically**; tell the user what to do |
| OBS and Twitch | Changing OBS settings, scenes or plugins; changing Twitch settings |
| Capture devices | Activating or opening the microphone or webcam, including enumerating webcam formats |
| Recording and broadcasting | Local recordings; private, unlisted, test or public broadcasts |
| Network | Speed, bandwidth, ingest or other external network tests |
| Files | Deleting, moving or uploading personal files; accessing files outside the workspace |
| Restart | Restarting or shutting down the computer |
| Git and publishing | `git init`, `.gitignore`, staging, commits, remotes, pushes, history rewrites, any publication or upload |

## 4. Never (even with general approval, unless the user gives a specific, explicit instruction)

- Reading or outputting credentials, passwords, stream keys, OAuth tokens or account secrets. **Never read OBS `service.json`** or similar credential-bearing configuration.
- Inspecting browser history, tab contents, sessions or cookies, or unrelated personal files and source code.
- Sending diagnostic data to external services.
- Inferring the AC adapter wattage from software (GPU limits, battery status, model specifications), or Ethernet reach from the presence of adapters or the dock.
- Modifying `00-initial-diagnostics.txt` or existing files in `evidence/`.

## 5. Privacy and redaction (all new text and all output)

**Redact or omit:**
- real names;
- email addresses;
- account, channel or chat usernames (including spam accounts) and other players' names;
- spam or other sensitive URLs;
- the Windows user name and hard-coded home paths (write `%USERPROFILE%`);
- host names, IP and MAC addresses, SSIDs and BSSIDs;
- serial numbers and account IDs;
- precise location.

Also withhold from tracked files: the internet provider's name, household details, speed-test server and ingest-server locations, stream titles, descriptions of the user's other projects, and the product names and versions of VPN, remote-access, web-server and database software (name them by category; in data, use the placeholders listed in `private/REDACTION-MAP.md` §9). Decided in Task 3, 2026-11-27.

**May be kept:** non-identifying hardware models, component specifications, other software versions, technical measurements, other process names, and generic USB VID/PID values (reviewed in Task 3, 2026-11-27). New evidence from `scripts/sample-resources.ps1` contains raw process names, so apply the placeholders before committing it, or keep the raw output in `private/`.

**Existing privacy concerns** in historical files were resolved in Task 3 (`docs/OPEN-ITEMS.md` §6, `docs/PUBLIC-RELEASE-NOTES.md`).

## 5a. Public repository and the private layer (since 2026-11-27)

This folder is the working copy **and** a public GitHub repository (`streaming-capability-investigation`).

- **Tracked layer** (everything outside `private/`): published. Every new or changed tracked file must follow §5 before it is saved. That covers new evidence too: scripts must run with their sanitizers, and any unsanitized output goes to `private/`.
- **`private/`**: git-ignored and local only.
  - It holds `originals/`, an exact copy of the pre-publication workspace, plus `REDACTION-MAP.md`, `PUBLIC-RELEASE-MANIFEST.md` and `GIT-PUSH-INSTRUCTIONS.md`.
  - Read it only when the current task genuinely needs an unredacted value.
  - Never copy its values into tracked files or into output meant for publication.
  - Never move or rename it, or edit `.gitignore` so that it would be tracked.
  - Its files are unredacted, so the rules against printing credentials (§4) still apply when reading them.
- **Git and publishing** stay in the "requires explicit approval" category (§3). The user runs Git manually.
- **Before each push**, the user runs the staged-file checks in `private/GIT-PUSH-INSTRUCTIONS.md`.

## 6. Evidence preservation

- New measurements go to new folders, `evidence/<YYYY-MM-DD>_<tag>/`. Never overwrite.
- Preserve existing reports. Add dated notes or new reports instead of rewriting.
- Do not rename or move established files; they are cross-referenced throughout.

## 7. Test stop conditions (from `11` §9)

Stop a test if any of these occurs:
- GPU hardware thermal slowdown persists for more than 1 minute;
- CPU above 95 °C sustained (from HWiNFO or OMEN);
- the battery discharges continuously while on AC;
- commit exceeds 95% with pagefile-growth warnings;
- free disk space falls below 20 GB.

Also: no undervolting, overclocking, power-limit edits, battery-drain changes or security changes in any phase without separate authorization.
