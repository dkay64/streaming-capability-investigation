# Configuration History

Configuration states in chronological order, from the first diagnostics to the latest user-reported change.

**No historical state is assumed to be current.** Verify before relying on any of them. Labels follow `docs/ENGINEERING-PRACTICES.md`.

## 1. Summary timeline

| # | State | When (2026-11-26) | Main sources |
|---|---|---|---|
| S0 | Initial / State A (everyday workload) | ~15:01–15:52 | `00`, `02`, `03` |
| S1 | Pre-reboot transitional (T) | 16:39–16:45 | `08`, `09` |
| S2 | Post-reboot baseline (B0) | 18:02 boot; B0 18:50 | `13` §3–§6 |
| S3 | Informal OBS setup and local recording | Evening; recording file 21:07:00 | `tonight-stream-notes.txt` §2–§7 |
| S4 | Informal Twitch livestream | Later that evening | `tonight-stream-notes.txt` §8–§11 |
| S5 | Post-stream changes | After the stream; ~22:10 | `tonight-stream-notes.txt`, clarifications |

## 2. System configuration across states

| Item | S0 Initial | S1 Pre-reboot | S2 B0 | S3/S4 informal tests | S5 latest |
|---|---|---|---|---|---|
| OMEN power mode | Unknown (enforced GPU limit 129.16 W) | **Performance** [USER] (140 W) | Performance [USER]; 140 W [MEASURED] | Not re-verified | Not re-verified |
| OMEN graphics | Hybrid (inferred from routing) | Hybrid [USER] | Hybrid (verified indirectly) | Not re-verified | — |
| Other OMEN (Thermal Auto, SPG 45 W, MBD 10%, UV off, Network Booster off) | Unknown | [USER] | Unchanged [USER]; not readable | — | — |
| Windows power plan | Balanced | Balanced | Balanced | — | — |
| Antivirus | Defender active; McAfee installed, not the primary AV | McAfee uninstalled, restart pending | Defender only; McAfee removed (inert remnants) | — | — |
| Webcam | C310 unplugged | C310 connected | C310 present | No webcam source in OBS | — |
| OBS | Not installed | 33.0.3 installed, never launched | Never launched | **Configured** (§3) | Compatibility and GPU changes (§4) |
| Pagefile allocated | 43,981 MiB | 43,981 MiB | **32,406 MiB** | Unknown | Unknown |
| Chrome | 135 processes, 43,110 MiB private bytes | 142 processes, 44,862 MiB | 22 processes, 2,833 MiB | Unknown | Unknown |
| Wi-Fi | 5 GHz ch 44 | 5 GHz ch 44 | **6 GHz ch 165** | Interface not re-verified | — |
| G HUB | Running | — | Not running | Not measured | — |
| OMEN Light Studio | Running (~1.9% CPU) | Running | Running (~2% CPU, ~154k soft faults/s) | **Exited before both tests** [USER] | Unknown |
| OneDrive / Google Drive sync | Running | Running | Running | **Not paused** [USER] | — |
| Fortnite settings | File from 2026-11-23: DX12, cap 60 (`02` §12) | — | — | Unknown; in-game counter showed ~30 FPS while the user interacted with OBS [SCREENSHOT] | — |
| Game display | — | — | — | **External T24i-10 (60 Hz, NVIDIA via dock)** for both tests [USER] | — |

## 3. OBS configuration in S3/S4 (informal; canonical detail in `tonight-stream-notes.txt` §2–§5)

**Confirmed or observed** [SCREENSHOT/USER]:

- **Setup:** OBS 33.0.3, 64-bit. Twitch account connected through OBS. Auto-Configuration Wizard run twice.
- **Video:** base and output 1920×1080, 60 FPS.
- **Stream:** Twitch, the recommended nearby ingest server (region withheld for publication).
  - Enhanced Broadcasting **turned off manually** in Settings > Stream.
  - Additional Canvas: None. Bandwidth-test mode off. "Ignore streaming service setting recommendations" off.
- **Streaming output:** Simple mode, NVENC H.264, 6000 Kbps, P5 Slow (Good Quality); AAC at 160 Kbps.
- **Recording:** High Quality, Medium File Size; Hybrid MP4; NVENC H.264; AAC; track 1; `%USERPROFILE%\Videos`; Replay Buffer off. The destination is not the G: drive.
- **Audio:** 48 kHz stereo; Desktop Audio = Default; Mic/Aux = Yeti Classic; Monitoring = Default; Windows ducking disabled; no low-latency buffering; no push-to-talk; RNNoise on the mic. No C310 microphone, no webcam.
- **Scene:** one scene with one Game Capture source.
  - Target: the Fortnite executable window, matching on title, otherwise on the same executable.
  - Options: anti-cheat hook on, cursor on, capture-framerate limit on, audio capture off, overlays off, sRGB, Fit to Screen.

**Not confirmed as applied** [RECOMMENDATION] (see `docs/DECISIONS-LOG.md` §2):
- Advanced Output mode.
- CBR.
- 2-second keyframe interval.
- High profile, tuning, multipass, look-ahead, psycho-visual tuning and B-frames.
- A `Videos\OBS` subfolder.

**Lesson about the wizard:** unchecking "Test Enhanced Broadcasting" when re-running the wizard did **not** disable Enhanced Broadcasting; it was still enabled in the settings afterwards. Disabling it required the explicit Settings > Stream checkbox. Why the wizard behaved this way is [UNVERIFIED].

**Differences from the formal Phase 4 plan** (`11` §5). Reconcile these in Phase 3; do not treat either side as wrong:

| Setting | Formal plan | Informal tests |
|---|---|---|
| Output mode / rate control | Advanced Output, explicit CBR | Simple Output |
| Recording format | MKV, "same as stream" encoder, in `Videos\obs-tests\` | Hybrid MP4, "High Quality, Medium File Size" |
| Game display | Internal 144 Hz panel, cap 144 | External 60 Hz monitor |
| Mic filters | None initially | RNNoise added |

## 4. S5 — changes after the tests

| Change | When | Label | Status |
|---|---|---|---|
| "Run this program as an administrator" checked on `C:\Program Files\obs-studio\bin\64bit\obs64.exe` (Compatibility tab) | **Between** the recording and the stream; OBS reopened before the stream | [USER]; checkbox [SCREENSHOT] | Persistent setting. Whether OBS actually ran elevated during the stream is **unverified**. No performance effect established |
| Windows Graphics preference for `obs64.exe` = High performance (NVIDIA) | **After both tests**, ~22:10 | [USER] | **Untested.** It was not set during either test |
| Twitch "Hold Hyperlinks for Review" = On | After the stream | [USER] | "Block Hyperlinks" was **not** on during the stream; these are different settings |
| Twitch Shield Mode turned on, then off | During and after the stream | [USER] | Off |

**Security note on persistent elevation:** plugins, scripts and any other code running inside an elevated OBS process inherit administrator rights [EST/CHAT]. Use only trusted components, and reassess whether elevation is needed during controlled work. Do not elevate Fortnite or other apps automatically.

## 5. Twitch channel settings (S4/S5)

Observed in the Creator Dashboard [SCREENSHOT], with later changes reported by the user:

| Setting | Value |
|---|---|
| Chatter email verification | All chatters |
| Chatter phone verification | Off |
| Followers-only mode | Off (at the later observation) |
| Non-mod chat delay | Off |
| AutoMod | ~Level 2 |
| Harmful Chatter Detection | Level 2 (possible and likely evaders or harassers) |
| Follower email / phone verification | Off / Off |
| Stop banned users from viewing | Off at the observation; turning it on was recommended but not confirmed |
| Block Hyperlinks | Not enabled during the stream |
| Hold Hyperlinks for Review | **On** (after the stream) [USER] |
| Shield Mode | Briefly on (it applied 1-month followers-only and 30 s slow mode), then **off** [USER] |
| VOD storage | Enabled [USER]. Whether the first stream's VOD was retained is unverified |

Not every chat setting was independently re-checked after Shield Mode was turned off.
