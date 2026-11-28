# 04 — Platform Requirements and Encoding Analysis

**Verification date for all sources: 2026-11-26.**
**Method limitation:** help.twitch.tv articles and legal.twitch.com render their text with JavaScript; a direct page fetch returned only loading shells. Twitch items below were verified via search-engine excerpts of those **official pages**, not by reading the full pages. Where excerpts conflict or are dated, that is noted. Wording marked "per excerpt" should be re-read in a browser before being relied on for compliance.

> **UPDATE 2026-11-26 (pre-reboot):** Twitch policy analysis is updated in [10-platform-policy-update.md](10-platform-policy-update.md) using the official Simulcasting FAQ text supplied by the user. Its official example ("shrinking the size of, or otherwise degrading, the video quality on Twitch so that it's worse than on other platforms … not meet these guidelines") **strengthens** the verdicts below: Twitch 1080p + YouTube 1440p/4K is now rated **likely non-compliant**; separate-encode configurations that make YouTube visibly better are **caution**; personal-use unified chat tools are **allowed**. OBS 33.0.3 is now installed (meets EB ≥ 30.2 and Dual Format ≥ 32.0 version guidance). Sections below are the original analysis.

Labels: **[RULE]** explicit official requirement · **[REC]** official recommendation · **[ACCT]** account-dependent · **[3P]** third-party/unofficial · **[AMBIG]** unresolved.

## 1. Platform requirements

### Twitch
| Item | Finding | Label | Source |
|---|---|---|---|
| Standard ingest codec | H.264 (AVC) for 1080p and below | [REC]/[RULE per excerpt] | Twitch blog 2026-06-17; Broadcasting Guidelines |
| Bitrate | 1080p60 ≈ 6,000 kbps; 1080p30 / 720p60 ≈ 4,500; 720p30 ≈ 3,000 (guidelines page ~4 years old) | [REC] | [Broadcasting Guidelines](https://help.twitch.tv/s/article/broadcasting-guidelines?language=en_US) |
| Max bitrate | Broadcast Health guide: stay at or below 6,000 kbps (standard ingest) | [REC] | [Guide to Broadcast Health](https://help.twitch.tv/s/article/guide-to-broadcast-health?language=en_US) |
| Rate control | CBR | [REC] | Broadcasting Guidelines |
| Keyframe interval | 2 s | [REC] (widely documented; table not directly read) | Broadcasting Guidelines |
| Upload headroom | Keep upload ~30 % above bitrate | [REC] | [How Do I Stream FAQ](https://help.twitch.tv/s/article/how-do-i-stream-faq?language=en_US) |
| **Transcoding for non-Affiliates** | Server transcodes guaranteed only for Partners; others (incl. Affiliates and non-Affiliates) get them **only when resources allow**; no workarounds | [RULE]/[ACCT] | [Transcoding Options FAQ](https://help.twitch.tv/s/article/transcoding-options-faq?language=en_US) |
| **Enhanced Broadcasting (EB)** | Open to any streamer; the broadcaster's GPU encodes several renditions locally; Twitch's suggested way to get consistent quality options | [RULE per excerpt] | Transcoding Options FAQ; [Enhanced Broadcasting](https://help.twitch.tv/s/article/multiple-encodes) |
| EB software | OBS Studio 30.2+ (or XSplit 4.5.2406+); Dual Format guides cite OBS 32.0+ | [REC]/[3P] | [2k Streaming](https://help.twitch.tv/s/article/stream-quality?language=en_US); Elgato guide |
| EB GPU | NVIDIA NVENC GPU (GeForce 900 series+ per OBS 30.2 coverage) | [3P] | Wccftech/Tom's Hardware 2024; XSplit docs |
| EB tracks / codecs | Up to ~5 H.264 renditions at max 1080p60 (2024 coverage); now H.264 + HEVC ingest (HEVC used for 2K) | [3P]/[DOC blog] | Tom's Hardware 2024; [Twitch blog 2026-06-17](https://blog.twitch.tv/en/2026/06/17/introducing-dual-format-and-2k-streaming-on-twitch/) |
| EB settings | "Maximum Streaming Bandwidth" (aggregate across all encodes) and "Maximum Video Tracks", Auto recommended; for simulcasting set Max Video Tracks to 3–4 to avoid encoder overload | [REC per excerpt] | NVIDIA OBS guide; Twitch help excerpt |
| EB bandwidth | Reported **12 Mbps upload** requirement; connection must support 3+ streams | [3P] | StreamingMedia |
| **2K (1440p) streaming** | **Partners and Affiliates only**; HEVC; 9 Mbps with server transcode support / up to 20 Mbps without (excerpt); recommended raised to 7.5 Mbps (older excerpt) | [ACCT]/[AMBIG figures] | 2k Streaming article; Twitch blog |
| **Dual Format (horizontal + vertical)** | Available to **all streamers** since 2026-06-17; requires EB; OBS + Aitum Vertical canvas (1080×1920) | [RULE per blog]/[3P setup] | [Dual Format](https://help.twitch.tv/s/article/dual-format-vertical-video?language=en_US); Twitch blog |
| AV1 | Tested in 2024 EB beta; **no current evidence it is a live ingest option** | [AMBIG] | Twitch blog 2024-01-08 |
| User eligibility | Neither Affiliate nor Partner → **no 2K; no guaranteed transcodes; EB and Dual Format available** | [ACCT] | — |

### Twitch Simulcasting rules
Per excerpts of the current Terms of Service (section 11) and the [Simulcasting Guidelines FAQ](https://help.twitch.tv/s/article/simulcasting-guidelines?language=en_US):
1. **Simulcasting is permitted** subject to conditions (the older blanket ban on "Twitch-like services" was replaced) [RULE per excerpt].
2. Creators must "ensure that the quality of Twitch users' experience of your Simulcast is, at a minimum, no less than the experience on other platforms or services, including by your engagement with the Twitch community, for example, via chat" [RULE, excerpt wording].
3. Creators may not provide links or otherwise direct the community to leave Twitch for the simulcast elsewhere (mentioning presence on other platforms is allowed) [RULE].
4. Creators may not use third-party services that **combine activity from other platforms on the Twitch stream during the simulcast, such as merged chat** [RULE].
5. Enforcement: a warning precedes enforcement action [RULE per FAQ excerpt].
6. Front Page promotion: simulcasting while promoted removes the promotion [RULE, Partner program].
7. No excerpt found differentiating non-Affiliates from Affiliates for the simulcast permission itself [AMBIG — appears to apply to all].

**What the found wording does and does not say:**
- It does **not** define "quality of experience" in technical terms (resolution, bitrate, frame rate, codec) in any excerpt found [AMBIG].
- It explicitly includes engagement (chat) as part of experience.
- It does **not** explicitly prohibit 1440p60/4K60 on YouTube with 1080p60 on Twitch; but a visibly higher resolution elsewhere is the most direct reading of "experience … less than other platforms" [AMBIG → conservative interpretation].
- Cloud restreaming services are not singled out; the conditions apply to the outcome regardless of tool [interpretation].
- Merged chat displayed on the Twitch stream and combined cross-platform alerts on the Twitch stream are restricted during simulcasts [RULE for merged chat; alerts by extension — AMBIG].
- Vertical/Dual Format: no separate simulcast rule found [AMBIG]; the same conditions logically apply.

**Policy-compliant approach adopted in this audit (conservative):** when simulcasting, give Twitch the **same resolution and frame rate** as other platforms (1080p60 or lower), comparable visual quality, active Twitch chat engagement, no "go watch elsewhere" prompts, and **no merged chat/combined alerts** on the Twitch output. Configurations that send YouTube 1440p/4K while Twitch gets 1080p are flagged **"potentially inconsistent — avoid while simulcasting"**; they remain fine when streaming to YouTube alone.

### YouTube Live — [Choose live encoder settings](https://support.google.com/youtube/answer/2853702)
| Item | Finding | Label |
|---|---|---|
| Codecs | H.264, **H.265 (HEVC)**, **AV1** via RTMP/RTMPS (HLS also supported) | [RULE] |
| 1080p60 | AV1/HEVC: min 4, recommended 12 Mbps; H.264 figures differ by locale (excerpt cites ~6–17 Mbps range) | [REC]/[AMBIG locale tables] |
| 4K60 | AV1/HEVC recommended ~35 Mbps (EN) / max 40 (DE/JA) | [REC] |
| Frame rate | Up to 60 fps | [RULE] |
| Keyframe | ~2 s, not exceeding 4 s | [REC] |
| Rate control | CBR | [REC] |
| Audio | AAC or MP3; 48 kHz recommended; 5.1 at 384 kbps | [REC] |
| HDR | HEVC only (AV1 not for HDR) | [RULE] |
| Latency | Low/ultra-low latency modes do not support 4K | [RULE] |
| Vertical | Native **Dual stream** toggle; vertical can be a center crop or a separate RTMP(S) key from an encoder; must be enabled before start | [RULE] [Get started with live streaming](https://support.google.com/youtube/answer/2474026) |
| Transcoding | YouTube transcodes all streams (no account tier limits found) | [DOC general] |
| Account | Live streaming requires channel verification / eligibility (not re-checked) | [ACCT] |

### Kick — [How to stream on Kick](https://help.kick.com/en/articles/7066931-how-to-stream-on-kick-com), [OBS not connecting](https://help.kick.com/en/articles/14994318-obs-or-streamlabs-not-connecting-to-kick)
Max **1920×1080, 60 fps, 8,000 kbps**, stereo 48 kHz [RULE]; bitrate should be under half your upload [REC]; CBR [3P]. Codec H.264 [ASSUMED — not stated in excerpt].

### TikTok LIVE
18+ and ~1,000 followers commonly cited; stream key **not guaranteed** and region-dependent; LIVE Studio (Windows) does not need a key [3P only — TikTok official pages not retrieved]. **Treat as unavailable to this account until the user confirms eligibility.**

### Cloud multistreaming (Restream as representative)
Free: **2 channels**, Restream branding, no custom RTMP; paid from ~$19/mo (3 channels), $49/mo (5) [3P — official pricing page not read]. Cloud relays forward one upload to several platforms; they do not raise Twitch's quality or provide Twitch transcodes (Twitch warns against third-party post-transcode services).

## 2. Encoder capabilities (this PC)

| Encoder | Hardware/driver evidence | Practical role |
|---|---|---|
| NVENC H.264 | Registered [MEASURED] | Twitch, Kick, recording compatibility |
| NVENC HEVC | Registered [MEASURED] | YouTube; Twitch EB (HEVC ingest); efficient recording |
| NVENC AV1 | Registered [MEASURED]; Ada supports AV1 encode [SPEC] | YouTube (best quality/bit); recording for editing (check editor support) |
| QuickSync H.264 / HEVC | Registered [MEASURED] | Optional secondary encoder (offload a second stream/recording from NVENC) |
| QuickSync AV1 | MFT registered, but Intel docs indicate no AV1 encode on Raptor Lake iGPU | **[AMBIG] — assume unavailable** |
| x264 | Software | Not recommended while gaming on a laptop (CPU heat shared with GPU); viable for non-gaming streams [EST] |

**Physical engines vs sessions:**
- Physical NVENC engines: Ada AD106 (RTX 4070 Laptop) is widely reported to have **one** NVENC engine; NVIDIA's support-matrix page could not be retrieved → **[UNVERIFIED]**.
- Concurrent sessions: NVIDIA's NVENC Application Note (Video Codec SDK 13.1) caps non-qualified GPUs at **12 concurrent sessions per system** (8 in SDK 13.0 docs) [DOC: [NVENC Application Note 13.1](https://docs.nvidia.com/video-technologies/video-codec-sdk/13.1/nvenc-application-note/index.html)]. Driver 610.91 should be at or beyond that SDK [ASSUMED].
- **Sessions share one engine's throughput.** The session limit is a license cap; the real constraint is pixel throughput of the single engine (e.g., 1080p60 + 1080p60 + 720p60 + vertical 1080×1920 + high-bitrate recording all share it). Capacity must be measured [BENCH].
- OBS can **reuse one encode** for multiple outputs (e.g., recording "same as stream", or identical outputs via multistream plugins sharing an encoder) which costs **no extra NVENC sessions** [DOC/OBS behavior, ASSUMED per plugin].

## 3. Session and bandwidth budgets by scenario (preliminary)

| Scenario | Encodes (NVENC sessions) [EST] | Upload (video+audio+~5 % overhead) [EST] |
|---|---|---|
| Twitch only, 1080p60 H.264 6 Mbps | 1 | ~6.5 Mbps |
| Twitch EB (e.g., 1080p60 + 720p60 + 480p30, auto) | 3 (up to ~5) | ~9–12 Mbps (Twitch-side Auto) |
| YouTube only, 1080p60 AV1 10 Mbps | 1 | ~10.5 Mbps |
| YouTube only, 1440p60 AV1 16 Mbps (from 1080p canvas, upscaled) | 1 | ~17 Mbps |
| Twitch 6 Mbps H.264 + YouTube 1080p60 (shared H.264 encode) | 1 | ~13 Mbps |
| Twitch 6 Mbps H.264 + YouTube 1080p60 AV1 8–10 Mbps (separate) | 2 | ~15–17 Mbps |
| Twitch EB + YouTube AV1 1080p60 | 4 (EB tracks + 1) | ~20–23 Mbps — **compatibility of EB with simultaneous non-Twitch outputs is uncertain** [3P reports of conflicts] |
| Twitch + YouTube + Kick (Kick shares Twitch's H.264 6 Mbps encode) | 1–2 | ~19–24 Mbps |
| Cloud relay (one 6–8 Mbps upload to Restream → 2–3 platforms) | 1 | ~6.5–8.5 Mbps |
| Twitch Dual Format (EB horizontal + vertical) | 4–6 | ~12+ Mbps (Twitch states 12 Mbps upload class [3P]) |
| YouTube dual stream (horizontal 1080p60 + vertical 1080×1920) | 2 | ~16–20 Mbps |
| Any above + local recording | +1 (or +0 if "same as stream") | 0 (local) |

## 4. Policy-compliance summary

| Configuration | Status |
|---|---|
| Twitch 1080p60 + YouTube 1080p60 (any codec), engaged Twitch chat, no merged chat | **Compliant (conservative)** |
| Twitch 1080p60 + YouTube **1440p60/4K60** simultaneously | **Potentially inconsistent with quality-parity wording — avoid** |
| Twitch 720p/936p + YouTube 1080p simultaneously | **Potentially inconsistent — avoid** |
| Twitch 1080p60 H.264 6 Mbps + YouTube 1080p60 AV1 10 Mbps | **[AMBIG]** — same resolution/fps; YouTube likely looks somewhat cleaner in fast motion. Conservative option: share one H.264 encode, or keep YouTube bitrate/quality comparable |
| Twitch EB (multiple renditions) + YouTube 1080p60 | Compliant by policy; **technical compatibility uncertain** |
| Merged chat overlay / combined alerts on the Twitch stream during simulcast | **Not compliant** (merged chat explicitly prohibited) |
| "Come watch me on YouTube" during a Twitch simulcast | **Not compliant** |
| Kick at 1080p60 8 Mbps while Twitch gets 1080p60 6 Mbps | **[AMBIG]**; conservative: same encode for both |
| Cloud relay distributing one identical encode | Compliant regarding video parity; chat rules still apply |
| Vertical on TikTok/YouTube while Twitch horizontal | **[AMBIG]**; no explicit rule found; keep Twitch experience equal or better (e.g., Twitch Dual Format) |

## 5. Remaining ambiguities
1. Exact current Simulcasting Guidelines FAQ text (not directly readable) — user should read it in a browser.
2. Whether codec/bitrate differences at equal resolution affect "quality of experience".
3. EB + simultaneous YouTube output compatibility in current OBS.
4. NVENC engine count on AD106 laptop (NVIDIA matrix not retrieved).
5. Intel QuickSync AV1 encode on this iGPU.
6. Kick codec support beyond H.264; TikTok LIVE eligibility for this account.
7. Restream current free-tier resolution/branding terms (third-party only).
8. Whether unlisted/private YouTube or Twitch test streams are fully private (Twitch has no true private mode; Twitch Inspector / bandwidth-test mode should be verified).
