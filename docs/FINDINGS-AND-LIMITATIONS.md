# Findings and Limitations

Cross-cutting findings, gathered so they can be found quickly, together with their interpretation limits and the known conflicts between sources.

**Values come from the canonical reports cited.** If this file and a report disagree, the report and its raw evidence win. Units: MiB/GiB are 1024-based. Values displayed by an interface (OBS, OMEN) keep their original labels.

## 1. Initial diagnostics (~15:01–15:14; `00`, verified in `07` §6)

**What was measured:**
- Free physical memory 4.5 / 4.7 GB in two readings (`Win32_OperatingSystem.FreePhysicalMemory`).
- Short CPU readings of ~15%, plus a separate WMI reading of ~30%.
- VRAM ~1,947 MiB.
- GPU utilization 8 / 12 / 21% (min / avg / max) in a short sample.
- NVENC utilization 0%, 0 encoder sessions.
- GPU ~50 °C, ~5.8 W.
- PCIe Gen1 ×8 at idle.
- ~65 GB free [MEASURED; CHAT summary].

**Process inventory (summed working sets):** Chrome ~136 processes / 18,675 MB; VS Code ~20 / 3,784 MB; plus Windows services, WebView2, R, Claude Code, memory compression, Defender, dwm, OMEN Light Studio, Slack, Chime and others.

**Limitations recorded at the time:**
- Summed working sets double-count shared pages, so closing an app does not free its summed total.
- Samples were too short to show sustained behaviour.
- The desktop was not shown to be idle.
- Which apps were running (for example Roblox) was not fully established.
- Commit and paging were not measured.
- NVENC codec support was inferred.
- No OBS, gaming or encoding test was run.
- An idle PCIe link speed and a single temperature or power snapshot say nothing about behaviour under load.
- **No capability conclusion was justified.**

## 2. Memory pressure: history and unit reconciliation

Canonical: `13` §7 (identical statistics on all three raw evidence sets), `03`, `08`.

| Metric | State A 15:52 | T 16:40 | B0 18:50 |
|---|---|---|---|
| Committed (avg) | **71.25 GiB** | 67.16 GiB | **18.55 GiB** |
| Commit limit | 74.60 GiB | 74.60 GiB | 63.29 GiB |
| Commit in use | **95.52%** | 90.03% | **29.31%** |
| Available RAM (avg) | 5,436 MiB | 4,970 MiB | 17,355 MiB (16.95 GiB) |
| Pagefile allocated / used | 43,981 / 8,946 MiB | 43,981 / 7,250 MiB | 32,406 / 275 MiB |
| Page reads/s (avg) | 76.3 | **1,146.4** | 5.3 |
| Disk read (avg) | 1.40 MiB/s | 40.04 MiB/s (≈ 42 MB/s) | 0.12 MiB/s |
| Chrome processes / private bytes | 135 / 43,110 MiB (42.1 GiB) | 142 / 44,862 MiB (43.8 GiB) | 22 / 2,833 MiB |
| Largest Chrome process | — | 11,332 MiB (11.07 GiB) | — |
| Second largest (reported as the GPU process) | — | 8,452 MiB (8.25 GiB); the type label could not be re-verified | — |

**Unit reconciliation.** Earlier reports and conversations used decimal GB, or MiB ÷ 1000:
- "76.5 GB of 80.1 GB" = 71.25 of 74.6 GiB.
- "44.9 GB Chrome" = 43.8 GiB.
- "43 GB pagefile" = 42.95 GiB.
- "99.7 GB Videos" = 99.69 GiB as measured in `13` §9.

Percentages and conclusions are unaffected (`13` §1).

**Interpretation limits:**
- Commit is not physical RAM. Private bytes are not residency. Pagefile allocation is not pagefile use. Not every hard fault reads the pagefile; page reads include file-backed reads.
- **The ~52.7 GiB commit drop (A → B0) is not a reduction in physical RAM use.** Resident use fell 11.6 GiB.
- The restart, the Chrome trim, closing apps and the McAfee removal all happened between T and B0. **No single action can be credited.** Chrome accounts for ~84% of the private-bytes drop by direct accounting, which is not a causal claim (`13` §7.2).
- Paging and disk activity could not be attributed to particular processes.
- The pressure could return if tabs and apps accumulate over days [EST].

**B0 conditions:**
- 60 samples × 2 s, 121.8 s, 18:50:49–18:53:00.
- **Attended:** the user used the keyboard and mouse during the window.
- Chrome and four utility windows were open.
- B0 is a "post-reboot attended desktop with trimmed Chrome", not an idle baseline (`13` §6.1).

**Snapshot discrepancy.** A planning-conversation figure of "18.3 GiB of 63.3 GiB, 28.9%" for a post-reboot snapshot was **not found** in the workspace. The pre-B0 configuration check (`evidence/2026-11-26_post-reboot-clean/config-check-pre-B0.txt`) records 18.60 GiB / 63.29 GiB / 29.39%; B0 averaged 18.55 GiB / 29.31%. Use the workspace values.

## 3. Network

Canonical: `01` §4. Two user-run tests over Wi-Fi at ~15:31–15:32, with lighter-than-usual household use, on the 5 GHz link:

| Test | Down | Up | Idle latency | Loaded latency (down / up) | Jitter (idle / down / up) | Loss |
|---|---|---|---|---|---|---|
| Ookla | 473.06 Mbps | 41.03 Mbps | 13 ms | 49 / 25 ms | — | — |
| Cloudflare (IPv6) | 477 Mbps | 40.4 Mbps | 17 ms | 19.5 / 29 ms | 9.59 / 13.2 / 20.1 ms | 0% |
| Average | 475.03 | **40.72** | | | | |

**Interpretation:**
- ~40.7 Mbps upload is plausibly enough for one or two 1080p60 streams, subject to overhead, household load, stability and encoder limits [EST].
- **Two short tests do not demonstrate sustained reliability or multistreaming capacity.**
- The tests did not go to ingest servers.
- The Wi-Fi link has since moved to 6 GHz, so the tests may not represent the current link (`13` §14).
- The informal Twitch stream showed **0 dropped frames out of 20,000** over ~5.5 minutes. That is encouraging, but it is not a stability test.
- No external network tests may be run without approval.

## 4. Storage

Canonical: `13` §9; `tonight-stream-notes.txt` §12.

- **Reserve rule:** keep **≥ 30 GiB free**.
  - Rationale (`13` §9): the pagefile can grow back by ≥ 11 GiB if State A returns; remuxing needs temporary space equal to the recording; Windows updates need room.
  - It is a **preliminary working rule**, not a validated minimum.
  - The stop rule during tests is free space < 20 GB (`11` §9).
- **Usable space at B0:** 68.78 − 30 = 38.8 GiB [EST].
- **Informal recording:** 1.4 GiB for ~7 min 12 s, i.e. ≈ **11.7 GiB/h, ≈ 28 Mbps** [DERIVED]. That is far above the 6 Mbps stream rate, consistent with the "High Quality, Medium File Size" preset.
- **Unexplained decline:** free space shown by OBS fell 66.6 → 61.8 "GB" across the recording (~4.8) against a 1.4 GiB file, then to 60.3 after the stream.
  - Whether OBS's "GB" is decimal or binary is unverified.
  - Caches, the pagefile and sync clients were discussed as possible causes; **no cause has been established**.
  - This is **separate** from the ≈ 5.3 GiB unexplained change between 16:43 and 18:44 (`13` §9). Do not combine the two observations.
- **Not yet decided or assessed:** recording retention, an additional SSD (the most plausible future upgrade, only for multi-hour archival recording), and hibernation (12.66 GiB, admin and user decision).

## 5. Informal OBS tests (2026-11-26 evening)

Canonical: `tonight-stream-notes.txt`. These are **informal and not benchmarks.**

| | Local recording | Twitch livestream |
|---|---|---|
| Rendering lag (missed frames) | 146 / 26,400 (0.6%) | 114 / 20,658 (0.6%) |
| Encoding lag (skipped frames) | 156 / 25,923 (0.6%) | 117 / 20,014 (0.6%) |
| Network dropped frames | n/a | 0 / 20,000 |
| OBS FPS / average render time (screenshot) | 60 / 0.4 ms | 60 / 0.4 ms |
| OBS CPU / memory (point-in-time, after stopping) | 1.1% / 311.5 MB | 0.42% / 345.9 MB |
| Output | 1.4 GiB | 245.7 MiB |
| Duration / rate [DERIVED] | ~7 min 12 s / ~28 Mbps | ~5 min 34 s / ~6.2 Mbps |
| "Run as administrator" checkbox | Not yet set | Set; actual elevation unverified |
| OBS GPU preference | Not set | Not set |

**Before recording (setup period):** rendering lag 98 / 52,136 (0.2%), encoding 0 / 0, network 0 / 0. Whether the counters were reset between phases is unverified.

**User assessment of the recording:** "a bit choppy here and there", but "very watchable" for the average viewer [USER]. No one has inspected the file objectively.

**Against the `11` §5 criteria, for orientation only (not an evaluation):** both lag metrics (0.6%) would fall in the "Fail > 0.5%" band of the Phase 4 thresholds. These were uncontrolled tests, so this is a reason to investigate, not a verdict.

**What the tests show:** the setup can record and broadcast Fortnite at 1080p60 to Twitch under the conditions used.

**What they do not show:**
- maximum capability, optimal settings or sustained reliability;
- multistreaming;
- that administrator mode had any effect, positive or negative (the workloads differed and elevation was unverified);
- actual game FPS. OBS output FPS is not game FPS. Fortnite's counter showed ~30 FPS while the user interacted with OBS; the config read on 2026-11-23 had a 60 cap; the cause is unknown;
- the source of the choppiness;
- audio quality or sync;
- quality as viewers saw it;
- any telemetry (CPU, GPU, VRAM, NVENC, thermal, power or memory).

Do **not** add rendering lag and encoding lag together as a frame-loss rate. Similar rounded percentages do not mean identical performance.

**Open hypothesis [UNVERIFIED]:** OBS may have composited on the Intel iGPU while Fortnite rendered on the NVIDIA GPU, contributing to the lag. Nothing has established which GPU OBS used for rendering. NVENC use does not prove where compositing happened. The NVIDIA preference set at ~22:10 is untested. **This is a hypothesis, not a diagnosis.**

## 6. Twitch operational notes

Canonical for settings: `docs/CONFIGURATION-HISTORY.md` §5.

- **Spam incident:** during the first stream, a first-time chatter posted unsolicited stream-promotion spam with an obfuscated link [USER].
  - The user deleted it, banned the account, cleared chat, and briefly used Shield Mode.
  - The spammer's identity and intent were not established.
  - No account names or links are recorded anywhere in this workspace, by design.
- **Viewers vs chatters** [CHAT; based on platform documentation]:
  - The chat user list is not a complete viewer list.
  - A first-time chat message does not prove the account watched.
  - Twitch does not generally provide a complete list of viewer identities.
  - The Activity Feed shows supported events (follows, subscriptions, raids).
- **Account:** non-Affiliate, non-Partner, so transcoding (viewer quality options) is not guaranteed (`10` §2).
- **Simulcasting policy** (`10`). Twitch's viewing experience must not be degraded relative to concurrent streams elsewhere. Do not direct viewers away to a concurrent stream. Combined chat for the streamer's own use is acceptable; publicly displaying merged chat on Twitch while simulcasting has separate implications.
  - This does **not** mean every platform needs identical resolution, bitrate, codec and FPS. Read `10` §3 for the reasoned positions.
  - Policies are time-sensitive and must be re-verified before relying on them.
- **Unknown:** analytics were reviewed by the user but their values were not supplied. Do not invent viewer metrics.

## 7. Known conflicts and reconciliations

| # | Topic | Claims and provenance | Resolution |
|---|---|---|---|
| C-1 | Memory units | "76.5 / 80.1 GB", "44.9 GB Chrome" (`02`, `03`, `08`, [CHAT]) vs 71.25 / 74.6 GiB and 43.8 GiB (`13` §1) | Same data in different units; `13` is canonical |
| C-2 | Post-reboot snapshot | [CHAT] 18.3 GiB / 28.9% vs the workspace's 18.60 GiB / 29.39% (config check) and 18.55 GiB / 29.31% (B0 average) | Use the workspace values; the [CHAT] figure was not located |
| C-3 | External display connection | User: one HDMI and one DP to the dock [USER] vs Windows: both DisplayPort [MEASURED] | Both recorded; the dock may convert internally [EST]; unresolved |
| C-4 | Webcam "not detected" (15:52) | `02` vs `08` | Superseded: it was unplugged; C310 connected later |
| C-5 | OBS "not installed" | `02` vs `08` | Superseded: installed in the afternoon |
| C-6 | NVIDIA enforced limit | 129.16 W at 15:53 vs 140 W from 16:40 | Mode change to Performance [USER]; consistent, not directly verified |
| C-7 | Wi-Fi band and PHY rates | 5 GHz ch 44, Rx 1,134 / Tx 721 (link 721–865) at 15:52 vs 6 GHz ch 165, Rx 1,815 / Tx 576 post-reboot. A [CHAT] summary quoted "865/1033 Mbps" initially | Rates vary with time and band; band change measured; link rates are not throughput |
| C-8 | HAGS | dxdiag "enabled" (15:01) vs `HwSchMode` not explicitly set (18:44) | Not contradictory (an OS default may apply); not re-verified |
| C-9 | Microphone level targets | −20 to −10 dB vs −12 to −6 dB (both [RECOMMENDATION]/[CHAT]) | Unresolved; establish by measurement (B22) |
| C-10 | Enhanced Broadcasting after the second wizard run | Wizard test unchecked vs EB still enabled in Output | EB was turned off manually; cause unverified |
| C-11 | "HP App Helper crash, followed by automatic restart" | [CHAT] wording vs `13` §4.3 | It was the **service** that auto-restarted, not the computer |
| C-12 | B2-pre request in `streaming-report.md` §0 | Asks the user to choose vs the user skipped B2-pre (`13` §17) | Superseded; dated status note added to `streaming-report.md` |
| C-13 | Game display for Phase 4 | `11` §5: internal 144 Hz panel vs informal tests: external 60 Hz | Not a conflict; the display choice is undecided (B4 vs B5) |
| C-14 | Separate side project (added 2026-11-27) | `docs/CONTEXT-COVERAGE.md` §1 (2026-11-26): a "separate, unrelated side project" was excluded vs the user, 2026-11-26/27: a separate engineering project "related to this workspace" [USER] | Both kept. They may or may not be the same project. Newer user statements govern the new project; ask the user (`docs/OPEN-ITEMS.md` W-1) |

## 8. Bottleneck and upgrade view (as of B0)

Canonical: `13` §10–§11.

- **Memory and commit:** not a bottleneck in the prepared state.
- **Unknown, [BENCH]:** CPU, GPU, VRAM and NVENC under load.
- **Largest avoidable background cost:** OMEN Light Studio, at ~2% CPU and ~154k soft faults/s at the desktop (94.5% of all process faults). Soft faults are not disk paging, and the effect on game performance is unmeasured.
- **Upgrades:**
  - 64 GB RAM: not justified.
  - Additional SSD: the most plausible future upgrade, as a convenience.
  - Cooling, Ethernet and peripherals: no evidence yet.
