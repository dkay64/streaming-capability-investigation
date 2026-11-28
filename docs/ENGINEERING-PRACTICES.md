# Engineering Practices

The conventions and lessons that keep this workspace's results trustworthy and its sessions efficient.

## 1. Evidence labels

| Label | Meaning |
|---|---|
| `[MEASURED]` | Directly measured on this PC by a tool, at a recorded time |
| `[USER]` | Reported by the user (actions, observations, physical facts) |
| `[SCREENSHOT]` | Read from a user-supplied screenshot and transcribed; not independently verified |
| `[SPEC]` | Verified manufacturer specification |
| `[DOC]` | Official documentation (cite the URL and the date checked) |
| `[EST]` | Calculated estimate or interpretation |
| `[DERIVED]` | Approximate calculation from observed values (for example duration from frame counts) |
| `[ASSUMED]` | Assumption made explicit |
| `[RECOMMENDATION]` | Suggested setting or action, **not** confirmed as done |
| `[UNVERIFIED]` | Unknown, or not verified well enough to rely on |
| `[BENCH]` | Needs a later controlled benchmark |
| `[CHAT]` | Context carried over from the earlier planning conversations where no workspace source exists. Where possible, also say whether it was a user statement, recommendation, observation or hypothesis |

**Rules:**
- Never promote `[RECOMMENDATION]` or `[UNVERIFIED]` to a fact.
- Keep "action confirmed as done" separate from "action suggested".
- Label historical values with their time. Never present a historical value as the current state.

## 2. Units

- **Memory:** 1024-based MiB/GiB. Windows counters, the pagefile and process memory are binary.
  - Several earlier reports used decimal GB, or MiB ÷ 1000; the reconciliation is in `13` §1 and §7.3.
- **Disk throughput:** MiB/s. **Network and bitrate:** Mbps or Kbps (decimal bits).
  - Never confuse Mbps with MB/s: 1 MB/s = 8 Mbps.
- **Recording sizes:** state the unit. Bitrate × time gives decimal GB. OBS shows its own labels; keep them as displayed and note that the convention is unverified.
- **Percentiles:** nearest-rank (`scripts/summarize-samples.ps1`).
- **Display values:** keep them exactly as displayed ("66.6 GB as displayed by OBS").

## 3. Metric distinctions (glossary)

| Term | Is | Is not |
|---|---|---|
| Physical memory in use | Resident pages (visible − available) | Commit |
| Commit (committed bytes) | Virtual memory charged against the commit limit (RAM + pagefile) | RAM use |
| Private bytes | A process's share of commit; stable across memory pressure | Residency |
| Private working set | Resident private pages; trimmed under pressure | A like-for-like metric across states |
| Summed working sets | Double-counts shared pages | Memory freed by closing apps |
| Pagefile allocated | Disk space reserved (system-managed; resized at boot) | Pagefile in use |
| Soft page fault | Resolved from memory (demand-zero, transition, cache) | Disk paging |
| Hard fault / page reads | Disk reads to resolve faults, **including file-backed reads** | All pagefile reads |
| OBS output FPS | Frames OBS produces | Game FPS |
| OBS rendering lag (missed frames) | Compositor missed its frame deadline (GPU or render contention) | Encoding lag or network drops |
| OBS encoding lag (skipped frames) | Encoder could not keep up | Rendering lag or network drops |
| Network dropped frames | Frames dropped because the connection could not keep up | Rendering or encoding lag |
| GPU utilization | 3D/compute engine busy | Encoder (NVENC) utilization |
| NVENC: hardware, driver engines, sessions, utilization, codec support | Five different things | Interchangeable |
| Enforced power limit | A ceiling | Measured sustained power |
| Wi-Fi PHY/link rate | Radio link rate | Internet throughput |
| Idle PCIe link speed | A power-saving state | Link speed under load |

## 4. Measurement protocol

- **Before any measurement:** get explicit authorization, then state the workload, its duration and the interaction conditions. **Announce the window** ("120 s, please don't touch the keyboard or mouse").
- **Record conditions** for every run:
  - attended vs unattended;
  - open apps;
  - AC and battery;
  - OMEN mode;
  - enforced GPU limit;
  - display used;
  - network interface and band.
  - Run `scripts/check-config.ps1` at the start and end, when authorized.
- **Never call a workload idle** without evidence. B0 was attended.
- **Change one variable at a time.** No causal claim from uncontrolled comparisons; the two informal tests are an example of what not to compare causally.
- **Keep informal tests separate from formal benchmarks.** Informal results are `[USER]`/`[SCREENSHOT]` and never mark a benchmark complete.
- **Preserve raw evidence:** new folder per run (`evidence/<YYYY-MM-DD>_<tag>/`); never overwrite.
- **Acceptance criteria:** `06` §2 and `11` §5. **Stop conditions:** `11` §9.
- **Time-sensitive facts** (policies, drivers, free space, network band) must be re-verified before consequential decisions.

## 5. Script development lessons (Phase 2)

Context: Windows PowerShell 5.1 on this machine. These are recorded so the same mistakes are not repeated.

- **.NET string parameters:** passing `$null` sends `""`. Use `[NullString]::Value` (this broke `EnumDisplayDevices` enumeration).
- **Array arguments:** `powershell -File` collapses array arguments into one string. Invoke in-process with `&`.
- **`Measure-Object`** in 5.1 cannot sum scriptblock expressions. Use a helper (`SumF` in `scripts/summarize-samples.ps1`).
- **Regex replacements:** in .NET replacement strings, `$_` means "the whole input". A replacement containing PowerShell-style `$_` corrupted a file. Escape `$` as `$$` or avoid regex replacements when editing code.
- **Counters:** `CounterSample.InstanceName` drops the `#N` suffix. Key per-process data on counter path + PID.
- **Units:** label every column; don't mix decimal and binary.
- **Sanitization:** device identifiers (for example a printer's MAC-derived suffix) leaked into output once. Run sanitizer regexes on all text output and re-check.
- **Validate before trusting:** cross-check a new script's output against an independent reading before relying on it.

## 6. Agent workflow and efficiency lessons

- **Fresh sessions per distinct task** are preferable. Recover context from the files (`CLAUDE.md` routing), not from long session histories, `--continue`, auto-memory or compaction.
- **Tooling must not dominate.** Phase 2 spent about an hour building and debugging scripts. Reuse the existing scripts; build new tooling only when the user asks or a measurement truly requires it.
- **Effort levels** (historical guidance, not a rule): medium for routine edits and small documentation; high for substantial analysis, planning and consolidation; maximum only when it is genuinely needed.
- **Context economy:** read report sections via the indexes, not whole reports. Don't copy large tables between documents; link instead.
- **Practical first when the user wants to stream:** give concrete step-by-step instructions, explain the important trade-offs, and avoid diagnostic detours. The investigation must not prevent ordinary use of the laptop.
- **Cross-checking:** agreement between assistants is not evidence. Verify against measurements and official documentation.
- **Interruption:** record the stopping point, outstanding work, decisions, approvals needed, evidence locations and the next safe action (`procedures/SESSION-WORKFLOW.md` §3).
