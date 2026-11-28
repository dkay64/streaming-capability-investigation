# 10 — Platform Policy Update (Twitch simulcasting and related)

**Verification date:** 2026-11-26.
**Access status:** Twitch's Terms of Service (`legal.twitch.com`, all URL variants) and help-center pages still return only JavaScript shells to automated fetching — **independent retrieval of ToS §11 verbatim failed again** (also a 302 from twitch.tv/p/… to the same shell). The FAQ wording below was **supplied by the user from the official page** and is labeled as such. ToS conditions remain known from search-engine excerpts of the official ToS (see [04](04-platform-and-encoding-analysis.md)).

Labels: **[FAQ-USER]** official FAQ text supplied by the user · **[TOS-EXCERPT]** official ToS via search excerpt · **[DOC]** other official source · **[INTERP]** practical interpretation · **[AMBIG]** unresolved · **[3P]** unofficial.

Sources: [Simulcasting Guidelines FAQ](https://help.twitch.tv/s/article/simulcasting-guidelines?language=en_US) · [Terms of Service §11](https://legal.twitch.com/legal/terms-of-service/#11-simulcasting) · [Transcoding Options FAQ](https://help.twitch.tv/s/article/transcoding-options-faq?language=en_US) · [Enhanced Broadcasting](https://help.twitch.tv/s/article/multiple-encodes) · [Twitch blog: Dual Format and 2K, 2026-06-17](https://blog.twitch.tv/en/2026/06/17/introducing-dual-format-and-2k-streaming-on-twitch/) · [Dual Format help](https://help.twitch.tv/s/article/dual-format-vertical-video?language=en_US) · [2K help](https://help.twitch.tv/s/article/stream-quality?language=en_US) · [YouTube encoder settings](https://support.google.com/youtube/answer/2853702) · [YouTube live / dual stream](https://support.google.com/youtube/answer/2474026) · [Kick OBS help](https://help.kick.com/en/articles/14994318-obs-or-streamlabs-not-connecting-to-kick).

## 1. Official wording

### FAQ [FAQ-USER]
- Definition: "Simulcasting, or multistreaming, refers to the act of broadcasting the same stream to multiple platforms at once. Creators must follow our Simulcasting Guidelines in our Terms of Service when simulcasting on Twitch and other services."
- Enforcement: "If you fail to adhere to the Simulcasting Guidelines, Twitch will send you a warning prior to taking any enforcement action."
- Applicability: "Yes, unless you have an agreement with Twitch that requires exclusivity."
- **Official example of non-compliance:** "For example, shrinking the size of, or otherwise degrading, the video quality on Twitch so that it's worse than on other platforms would make the user's experience on Twitch less than other services and, therefore, not meet these guidelines."
- Links: creators may provide information about their presence on other platforms but cannot actively encourage Twitch viewers to leave Twitch for a concurrent livestream elsewhere; ordinary social/platform links are distinguished from actively promoting a concurrent livestream through banners, messages, QR codes, broadcast titles, go-live notifications, chat commands, or other means (user's paraphrase of the official FAQ).
- Personal tools: "Yes, you are free to use tools that are for your personal use."

### Terms of Service §11 [TOS-EXCERPT]
1. Ensure the quality of Twitch users' experience of the simulcast is, at a minimum, no less than on other platforms, including engagement with the Twitch community (e.g., chat).
2. Do not provide links or otherwise direct the community to leave Twitch for the simulcast elsewhere.
3. Do not use third-party services that combine activity from other platforms on the Twitch stream during the simulcast, such as merged chat.

**Warning-before-enforcement is not permission to violate the guidelines.** This audit treats every guideline as binding.

## 2. Account-dependent features (non-Affiliate, non-Partner)

| Feature | Availability | Basis | Account-verified? |
|---|---|---|---|
| Simulcasting | Allowed (no exclusivity agreement) | [FAQ-USER] | Applies |
| Server transcodes | Not guaranteed (Partners guaranteed; others when resources allow) | [DOC] | — |
| Enhanced Broadcasting | Open to any streamer | [DOC excerpt] | **No** — confirm in OBS (Settings → Stream → Twitch) |
| Dual Format | All streamers since 2026-06-17; requires EB | [DOC blog] | **No** — confirm in OBS/dashboard |
| 2K (1440p, HEVC) | Partners and Affiliates only | [DOC] | **Not available** |
| AV1 ingest | No evidence it is live | [AMBIG] | — |

## 3. Reassessment of configurations

| # | Configuration | Verdict | Reasoning |
|---|---|---|---|
| 1 | Twitch 1080p60 + YouTube 1080p60, same encode | **Compliant** | Identical video; keep Twitch chat engagement |
| 2 | Twitch 1080p60 H.264 6 Mbps + YouTube 1080p60 AV1 8–12 Mbps (separate encodes) | **[AMBIG] — caution** | Same resolution/fps, but AV1 at higher bitrate is likely visibly cleaner in motion. The official example names "degrading the video quality on Twitch so that it's worse" — a deliberate quality gap risks this. Safer: share one encode, or match YouTube's perceived quality to Twitch (e.g., H.264 6 Mbps or AV1 at a modest bitrate) [INTERP] |
| 3 | Twitch 1080p60 + YouTube **1440p60** | **Likely non-compliant — avoid** | Higher resolution elsewhere makes Twitch's video quality worse by the FAQ's own example; this account cannot use Twitch 2K to match [FAQ-USER/INTERP] |
| 4 | Twitch 1080p60 + YouTube **4K60** | **Non-compliant — avoid** | Same reasoning, larger gap |
| 5 | Twitch 720p/936p + YouTube 1080p | **Non-compliant — avoid** | "Shrinking the size of … the video quality on Twitch" [FAQ-USER] |
| 6 | Different codecs at equal resolution/fps and comparable quality | **Probably compliant** | No codec requirement in the official text; outcome-based test [INTERP/AMBIG] |
| 7 | Different bitrates per platform | **Depends on resulting quality** | Twitch's 6 Mbps standard-ingest guidance vs other platforms' higher limits creates a structural gap; don't exploit it to make another platform look better [INTERP] |
| 8 | Different frame rates (Twitch 30, elsewhere 60) | **Non-compliant — avoid** | Degraded Twitch experience [INTERP] |
| 9 | Twitch Enhanced Broadcasting + YouTube 1080p60 | **Compliant by policy** (EB improves Twitch viewer options); **technical compatibility unverified** | EB top rendition should be ≥ the YouTube output [INTERP] |
| 10 | Twitch Dual Format (horizontal + vertical on Twitch) + vertical elsewhere | **Compliant-leaning** | Twitch offers both formats [INTERP] |
| 11 | Horizontal on Twitch only, vertical on TikTok/YouTube Shorts live | **[AMBIG]** | Whether a vertical crop is "the same stream" and how experiences compare is not addressed. Safer: also provide vertical on Twitch (Dual Format) or keep horizontal quality on Twitch ≥ other horizontal outputs [INTERP] |
| 12 | Cloud relay (Restream etc.) sending one identical stream | **Compliant for video parity**; chat/promotion rules still apply | Policy is tool-agnostic [INTERP]. A relay does not provide Twitch transcodes; Twitch warns against third-party post-transcode services [DOC] |
| 13 | Local OBS multistream plugin | **Same as 1/2** depending on encodes | Tool-agnostic [INTERP] |
| 14 | Personal unified chat dashboard (only you see it) | **Compliant** | "free to use tools that are for your personal use" [FAQ-USER] |
| 15 | Merged chat displayed **on the Twitch broadcast** | **Non-compliant** | ToS: no third-party services combining activity from other platforms on the Twitch stream, such as merged chat [TOS-EXCERPT] |
| 16 | Combined alerts (YouTube/Kick follows/subs shown on the Twitch stream) | **Non-compliant-leaning — avoid** | "Combine activity from other platforms on your Twitch stream" [TOS-EXCERPT/INTERP] |
| 17 | Social links / "I'm also on YouTube" in panels | **Compliant** | Presence information allowed [FAQ-USER] |
| 18 | Banners, QR codes, titles, chat commands, go-live notifications promoting the concurrent YouTube stream | **Non-compliant** | [FAQ-USER] |
| 19 | Twitch-only streams at any supported setting; YouTube-only at 1440p/4K | **Compliant** (no simulcast) | Parity applies only while simulcasting |

## 4. Practical compliant patterns for this user
1. **Default multistream:** one NVENC H.264 1080p60 6 Mbps encode → Twitch + YouTube (+ Kick), Twitch chat engaged, personal-only unified chat.
2. **Twitch quality options:** Enhanced Broadcasting (top rendition 1080p60) + YouTube receiving a stream of equal resolution/fps and comparable quality — after technical compatibility testing.
3. **Best YouTube quality (1440p/4K):** stream to YouTube **alone**, not simulcast.
4. **Vertical:** Twitch Dual Format if available to the account; otherwise keep vertical simulcasts out of scope until the ambiguity is resolved.
5. Alerts on the Twitch output should come only from Twitch events.

## 5. Other platforms (unchanged from [04](04-platform-and-encoding-analysis.md))
YouTube: H.264/HEVC/AV1, up to 60 fps, 2 s keyframes, CBR, native dual (vertical) stream; no simulcast restrictions found. Kick: max 1080p60, 8,000 kbps, CBR; no simulcast rules found in retrieved excerpts [AMBIG]. TikTok LIVE: eligibility (age, followers, region, stream key) **unverified for this account** [3P].

## 6. Unresolved ambiguities
1. Exact ToS §11 wording (still not independently retrievable).
2. Whether codec/bitrate differences at equal resolution/fps are judged on perceived quality.
3. Whether vertical outputs elsewhere trigger parity obligations when Twitch is horizontal-only.
4. Whether EB/Dual Format appear for this specific account (verify in OBS when signed in — Phase 6).
5. EB + simultaneous non-Twitch outputs in OBS 33 (technical, not policy).
