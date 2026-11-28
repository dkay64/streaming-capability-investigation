# 09 — OMEN Configuration Analysis

Sources verified 2026-11-26. **Limitation:** HP's official support document "HP PCs – OMEN Gaming Hub" ([support.hp.com ish_3912817-3737596-16](https://support.hp.com/us-en/document/ish_3912817-3737596-16)) timed out when fetched; its content is known only from a search-engine excerpt. Model-specific HP documentation for the 17-cm2xxx power design (CPU PL1/PL2, AC adapter wattage, SPG implementation) was **not found**. Where implementation cannot be verified, it is stated.

Labels: `[USER]` OMEN Gaming Hub observation · `[MEASURED]` · `[DOC]` HP/NVIDIA official · `[DOC-excerpt]` official page seen only via search excerpt · `[3P]` third-party · `[EST]` · `[UNVERIFIED]`.

> **Post-reboot persistence check, 2026-11-26 18:44–18:53 (Phase 2; details in [13 §5.2](13-post-reboot-baseline.md))** [MEASURED]
> - Gaming Hub package is still 1101.2611.2.0.
> - The NVIDIA enforced limit is **140.00 W in all 60 B0 samples**, consistent with Performance mode persisting (indirect).
> - The internal panel is still driven by the Intel iGPU, so **Hybrid persisted** (indirect, strong indicator).
> - The Windows plan is still Balanced, with no power-mode overlay.
> - Thermal Auto, SPG 45 W, MBD 10 %, undervolt 0 V and Network Booster OFF are **not software-readable**, so they remain user-confirmed only.
> - On AC at idle the battery did not discharge (12 samples).
> - Intel XTU service (XTU3SERVICE) is running, as before.
> - New: **OMEN Light Studio** generates ~154,000 soft page faults/s and ~2 % CPU at idle — a candidate to exit during gaming (user decision; impact [BENCH]).

## 1. Current configuration [USER]

| Setting | Value | Range/options |
|---|---|---|
| Gaming Hub version | 1101.2611.2.0 (matches installed Store package [MEASURED]) | — |
| Profile | Default Profile | — |
| Power mode | **Performance** | ECO / Balanced / Performance |
| Thermal control | **Auto** | Max / Auto / Manual |
| Graphics | **Hybrid** | Hybrid / Discrete |
| Smart Performance Gain | **ON, 45 W** (maximum) | 0–45 W |
| Maximum Battery Drain | **10 %** (minimum) | 10–40 % |
| Undervolting | OFF, 0.000 V | 0 to −0.2 V |
| Network Booster | OFF | OFF / AUTO / CUSTOM |

## 2. Power modes (ECO / Balanced / Performance)

**What is documented:** HP describes Performance Control modes as trading performance for heat/noise/battery [DOC-excerpt/3P]. HP's 2023 press release describes **OMEN Dynamic Power** as sensing real-time CPU and GPU load and shifting the power budget between them, allocating more to the CPU when the CPU is stressed [DOC: [HP press release 2023](https://www.hp.com/us-en/newsroom/press-releases/2023/hp-boosts-gaming-solutions.html)].

**What is measured on this laptop:**
| Observation | Original audit (mode unknown) | Now (Performance) |
|---|---|---|
| NVIDIA enforced power limit | 129.16 W | **140.00 W** |
| NVIDIA default / max limit | 115 / 140 W | 115 / 140 W |
| Windows power plan | Balanced | Balanced (unchanged) |

Interpretation [EST]: 115 W is the GPU's base TGP and 140 W the ceiling including NVIDIA Dynamic Boost (+25 W). In Performance mode the full 140 W ceiling is currently enforced. Exact per-mode CPU/GPU limits for ECO/Balanced are **[UNVERIFIED]** — they will be measured in Phase 9 (GPU via nvidia-smi; CPU only with HWiNFO or OMEN UI observations).

**Expected trade-offs [EST, to benchmark]:**
- *Performance:* highest sustained GPU/CPU power, highest fan speed/noise; best for heavy gaming + multi-encode.
- *Balanced:* lower power ceilings, quieter; may deliver near-identical results when the game is FPS-capped (e.g., 60 FPS) because the GPU is not power-bound. **Plausibly the better choice for 60 FPS capped streams and for fan-noise-sensitive mic setups.**
- *ECO:* battery/quiet use; not appropriate for gaming benchmarks.
- *Reproducibility:* Dynamic Power and SPG reallocate power automatically, and Gaming Hub can switch profiles per app; record the mode and the NVIDIA enforced limit at the start and end of every benchmark.

## 3. Smart Performance Gain (SPG) — 45 W

| Question | Finding | Label |
|---|---|---|
| What it controls | Raises the **shared (CPU+GPU) power budget**, giving headroom for NVIDIA Dynamic Boost; slider sets wattage added to that shared budget | [3P: LaptopMedia OMEN Transcend 14 review] / [DOC-excerpt] |
| Equivalent to +45 W GPU TGP? | **No evidence.** On this PC the GPU limit can only reach 140 W (115 + 25) per nvidia-smi, so SPG cannot add 45 W to the GPU alone | [MEASURED] |
| Equivalent to Dynamic Boost? | **Not equivalent**; it appears to enlarge the platform budget that Dynamic Boost / Dynamic Power then distribute | [EST] |
| Short vs sustained | Unknown; platform budgets typically matter most under sustained combined CPU+GPU load | [UNVERIFIED] |
| Uses battery on AC? | Linked with Maximum Battery Drain (below) — may allow drawing from battery when combined demand exceeds adapter capability | [DOC-excerpt/EST] |
| Persists across restarts / graphics-mode changes | Not documented | [UNVERIFIED] — verify after reboot |
| Would changing it help? | It is already at maximum; lowering it would likely reduce peak performance and heat. No change recommended | [EST] |

## 4. Maximum Battery Drain — 10 %

| Question | Finding | Label |
|---|---|---|
| Meaning | Per HP's description (excerpt): the battery percentage Performance Mode may consume to supply extra power; higher values give more performance over time at the cost of battery consumption. HP's text is internally inconsistent (also mentions extending battery life) | [DOC-excerpt] — wording ambiguous |
| Interpretation | 10 % (minimum) = the smallest allowed supplemental battery draw while on AC | [EST] |
| Can the battery discharge while plugged in? | **Possible** under combined CPU+GPU peaks if the adapter is insufficient; a third-party review saw zero additional drain while gaming at 40 % | [3P/EST] — measure |
| AC adapter rating | **Not exposed** by Windows; not found in docs for this SKU | [UNVERIFIED] — read the label on the adapter |
| Battery wear | Repeated supplemental discharge adds cycles; at 10 % the exposure is minimal | [EST] |
| Current state | AC online, 100 %, not charging/discharging, rates 0 mW, full-charge capacity 79,473 mWh | [MEASURED] |

**Benchmark requirement:** log `root\wmi BatteryStatus` (PowerOnline, Discharging, DischargeRate, RemainingCapacity) every 10 s in every sustained test.

## 5. Thermal control (Auto / Max / Manual)
- *Auto* (current): fan curve follows temperature — reasonable default [EST].
- *Max*: fans at maximum continuously — lowers temperatures, **raises noise reaching the Yeti**; justified only if Auto shows thermal throttling in Phase 9/10 [EST].
- *Manual*: custom curve; not recommended before data exists.
- Fan RPM (2,200 RPM in screenshots [USER]) is not readable via accessible interfaces [MEASURED limitation].

## 6. Graphics Switcher — Hybrid vs Discrete

**Verified facts:**
- Hybrid (current): internal 144 Hz panel is driven by the **Intel iGPU**; both external T24i-10 monitors (via the dock's USB-C DP Alt Mode) are driven by the **NVIDIA GPU** [MEASURED].
- Discrete is offered by OMEN Gaming Hub [USER].
- HP: changing modes requires a **restart**; the setting persists until changed; Discrete brings "higher power consumption, increased heat generation, and louder fan noise"; HP recommends Discrete for competitive gaming when plugged in [DOC: [HP Tech Takes, Aug 2025](https://www.hp.com/us-en/tech-takes/gaming/how-to/hp-omen-graphics-settings-hybrid-discrete-mode.html)].

**Implementation:** HP's page does not say "MUX". A restart-required switch that makes the dGPU drive the internal panel is characteristic of a **hardware MUX** (Advanced Optimus switches without restart) [EST]. Third-party review lists a MUX on the sibling 17-ck2000 [3P]. → **MUX likely, not verified.** Reading HP BIOS graphics settings needs admin (HP_BIOSEnumeration: access denied).

| Question | Expected effect of Discrete [EST unless noted] |
|---|---|
| Internal panel routing | Driven directly by NVIDIA → removes the Optimus copy (iGPU scan-out) |
| Intel iGPU | Typically disabled/hidden from Windows in MUX discrete mode → **Intel Quick Sync likely unavailable** [3P/EST] — verify in Device Manager/OBS if ever switched |
| External monitors via dock | Already NVIDIA-driven → no routing change expected; dock compatibility should be re-checked after switching [EST] |
| Resolutions / refresh | Internal 1080p144 and T24i-10 1080p60 are panel limits → unchanged |
| HDR | No connected HDR display → unchanged |
| VRR / G-SYNC on internal panel | May become available only in Discrete (common on MUX laptops) [UNVERIFIED] |
| Gaming FPS / 1 % lows / latency on **internal** panel | Possible improvement (no cross-GPU copy) — size unknown [BENCH] |
| Gaming on **external** monitors | Little or no change expected (already direct) [EST] |
| OBS Game Capture | Simplifies capture (single adapter); Display Capture of internal panel becomes straightforward [EST] |
| Idle power / heat / battery | Higher (dGPU always active) [DOC: HP] |
| Non-gaming content creation | Hybrid preferable (lower idle power, QuickSync retained) [EST] |

**Quick Sync value in Hybrid:** QuickSync H.264/HEVC can take one encode (e.g., a second platform or a recording) off the single NVENC engine. Its value is **only meaningful if Phase 4/8 tests show NVENC saturation** (encoding lag) with multiple outputs. Otherwise Discrete's benefits for competitive play on the internal panel may outweigh it.

**Recommendation:** keep **Hybrid** for Phases 2–8 (consistent baseline); run the **Hybrid vs Discrete comparison in Phase 9** with identical game settings on the internal panel, one variable changed (graphics mode), reboot in between.

## 7. OMEN Dynamic Power ↔ Intel / NVIDIA power management
- Intel: CPU package limits (PL1/PL2/Tau) are set by firmware/EC; OMEN modes and Dynamic Power adjust them [DOC-excerpt/EST]. Not readable here.
- NVIDIA: Dynamic Boost moves power from CPU to GPU when the GPU is the bottleneck; enforced limit 115–140 W [MEASURED limits].
- Combined: under CPU-heavy streaming (x264, browser sources, AI agents) Dynamic Power may favor the CPU and lower the GPU's share [DOC press-release/EST]. **Benchmark logging must include NVIDIA enforced power limit and power draw at 1 s, plus CPU package power (HWiNFO) if approved.**

## 8. Undervolting
Off. Interface range 0 to −0.2 V; CPU 4.26 GHz @ 1.25 V at 56 °C in one screenshot [USER]. Consider only if Phase 10 shows CPU thermal/power throttling that limits performance; requires separate authorization; stability testing needed. **No action.**

## 9. Network Booster
- HP describes it as prioritizing gaming traffic for reduced lag; "Dual Force" splits gaming onto one connection and other apps onto another [DOC: [HP OMEN networking guide](https://www.hp.com/us-en/tech-takes/gaming/how-to/omen-pc-networking-guide.html)].
- **Risk for streamers:** OBS is not a game; prioritizing game traffic could deprioritize OBS's sustained upload, the traffic that most needs stability [EST]. No documentation of OBS/streaming handling.
- VPN/cloud sync interaction: undocumented [UNVERIFIED].
- Resource use while OFF: HPNetworkCap service running; NetworkCap process ~7 MB private, 0 CPU seconds [MEASURED] → negligible.
- **Keep OFF for all baselines.** An optional Phase 9 comparison (AUTO vs OFF during a stream with game traffic) only if network issues appear.

## 10. OMEN telemetry vs accessible interfaces
| Telemetry | OMEN Gaming Hub | Accessible to this audit without admin/new software |
|---|---|---|
| CPU temperature | Yes [USER] | **No** (no Windows counter; HP_BIOSNumericSensor and MSAcpi zones access denied; ACPI \_TZ.TZ01 is not CPU package) |
| CPU clock | Yes | **Yes, partially** — `\Processor Information(*)\Actual Frequency`, `% Processor Performance`, `Performance Limit Flags` |
| CPU voltage | Yes | No |
| Fan RPM | Yes | No |
| GPU temp/power/clocks/limits/throttle | Yes | **Yes** (nvidia-smi) |

→ Retain OMEN screenshots as supplementary evidence. For Phase 4 the user can keep OMEN's Performance Control page visible on a secondary screen and note CPU temperature at fixed times; HWiNFO (optional, approval) for logged CPU telemetry in Phase 5+.

## 11. Recommended future controlled comparisons (Phase 9)
1. Balanced vs Performance (Hybrid, internal panel, same capped game + OBS recording, 20 min each, cool-down between).
2. Hybrid vs Discrete (Performance, internal panel, uncapped and 144-capped; reboot between; verify QuickSync presence).
3. Auto vs Max thermal (only if throttling observed), including mic noise floor.
4. Network Booster OFF vs AUTO (only if network issues occur), during an approved test stream.
Change one variable at a time; log mode, NVIDIA enforced limit, battery status, temperatures at start/end.

## 12. Remaining model-specific uncertainties
CPU PL1/PL2 per mode; AC adapter wattage; exact SPG and Battery Drain semantics; MUX vs Advanced Optimus; QuickSync availability in Discrete; internal panel VRR/G-SYNC; persistence of SPG/MBD across reboots and graphics switches.
