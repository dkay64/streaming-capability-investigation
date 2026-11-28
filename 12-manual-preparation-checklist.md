# 12 — Manual Preparation and Restart Checklist (Phase 1)

> **Status 2026-11-26:** Phase 1 completed by the user (restart 18:01:33). Independently verified in [13 §2](13-post-reboot-baseline.md).
> - **Outstanding, non-blocking:** step 13 (AC adapter label wattage) and step 12 (Ethernet cable reach).
> - Software shows only that AC is online and that both wired adapters are disconnected; neither fact is used to infer wattage or physical reach.
>
> *Redacted for publication (2026-11-27):* the Windows user name in the §E path is replaced with `%USERPROFILE%`. Database software in step 5 is named by category only. That path is also historical: the workspace has since moved (`CURRENT-STATUS.md` §7). The unredacted original is under `private/originals/` (local only).

**You perform every step. Claude Code does nothing in this phase.** Estimated time: 20–30 minutes.

## A. Before restarting
1. **Save all work** in every open app (documents, code, R sessions, Premiere/Photoshop if open).
2. **Preserve Chrome tabs you need later:** bookmark them (Ctrl+Shift+D → "Bookmark all tabs" into a dated folder) or make sure "Continue where you left off" is the setting *you* want. (I did not inspect your tabs.)
3. **Optional but high-value — find the heavy Chrome tab:** open Chrome's Task Manager (**Shift+Esc**), sort by **Memory footprint**. One tab/extension process holds ~11 GB and the GPU process ~8 GB of committed memory (measured). Note which tab it is (for your own knowledge) and close it if you don't need it.
4. **Close unneeded Chrome tabs** — keep only what you need for streaming (target ~5–10).
5. **Close development tools you are not using:** VS Code, R/RStudio, Visual Studio, terminals with running tasks (stop them normally first). The local database server runs as a service — leave it unless you normally stop it.
6. **Close unused games/launchers:** Roblox (it is running in the background now), BlueStacks, Riot Client, Steam if unused. Keep Epic Games Launcher if you will play Fortnite.
7. **Close chat apps you won't use while streaming:** Slack, Amazon Chime, Teams, WhatsApp, Zoom.
8. **Leave running:** Windows Security/Defender, NVIDIA app/containers, OMEN Gaming Hub, Logitech G HUB (if you use Blue VO!CE or G915 lighting), audio drivers.
9. **Do not** close Claude Code mid-command; it is fine to close it at the end (see §D).
10. Confirm the laptop is on **AC power**; keep the vents (bottom/sides/rear) **unobstructed** on a hard surface.
11. **Keep OMEN settings as they are** (Performance, Auto thermal, Hybrid, SPG 45 W, MBD 10 %, undervolt off, Network Booster off).
12. Optional: check whether an **Ethernet** cable can reach the laptop or the dock — just note yes/no; do not reconfigure anything. Not required to proceed.
13. Optional: read the **wattage on your AC adapter label** (e.g., "230 W" / "280 W" / "330 W") and note it — it helps interpret Smart Performance Gain / battery-drain behavior.

## B. Avoid
- Don't use McAfee removal tools or delete McAfee folders manually (the restart finishes removal).
- Don't change Defender, pagefile, startup apps, power/graphics/fan modes, Network Booster, or OBS settings yet.
- Don't move files to Google Drive to free space (it syncs, caches locally on C:, and uses upload bandwidth).
- Don't run disk cleanup tools yet (keeps the post-reboot comparison clean).

## C. Restart
14. **Start → Power → Restart** (Restart, not Shut down, so the McAfee cleanup and pending file operations run).
15. After login, **wait ~10 minutes** before testing so startup activity settles. Don't open extra apps during that time.

## D. After restarting — your quick checks (≈ 5 min)
16. **Windows Security → Virus & threat protection:** "Microsoft Defender Antivirus" active, **Real-time protection On**, no McAfee listed as provider.
17. **Settings → Apps → Installed apps:** McAfee Total Protection and WebAdvisor **absent**.
18. **OMEN Gaming Hub:** still Performance / Auto / Hybrid; SPG ON 45 W; Max Battery Drain 10 %. Note any change.
19. **Webcam:** C310 still plugged in (Device Manager → Cameras shows "Logi C310 HD WebCam"). Don't open the Camera app.
20. **OBS Studio** still in the Start menu (don't need to open it yet).
21. **This PC:** note C: free space.
22. If any check fails (especially Defender not active), tell me first — security issues are handled before any benchmarking.

## E. Resuming the Claude Code session
*(Location note, added 2026-11-27: the folder below is historical. The workspace moved to `%USERPROFILE%\Documents\PersonalProjects\streaming-audit` on 2026-11-26, then to `%USERPROFILE%\Documents\PersonalProjects\streaming-capability-investigation` on 2026-11-27. Use the current location, and do not rely on `claude --continue`; the workspace files are the source of truth (`CLAUDE.md` §1, `CURRENT-STATUS.md` §7).)*
- Open Windows Terminal/PowerShell, then:
  ```
  cd %USERPROFILE%\streaming-audit
  claude --continue
  ```
  (`--continue` resumes the most recent conversation in this folder; `claude --resume` lets you pick it from a list.) If the conversation cannot be resumed, start `claude` in the same folder — all requirements and findings are in `01-requirements-and-plan.md`, `08`–`12`, and `streaming-report.md`, which I will reread.

## F. Prompt to send after restarting
```
Phase 1 complete. I saved my work, trimmed Chrome to the tabs I need, closed unused apps
(list any you kept open: ...), and restarted. Post-reboot checks: Defender real-time = [On/Off],
McAfee in Installed apps = [absent/present], OMEN = [Performance/Auto/Hybrid, SPG 45 W, MBD 10% — or note changes],
C310 in Device Manager = [yes/no], OBS present = [yes/no], C: free = [__ GB], AC adapter label = [__ W or unknown],
Ethernet reachable = [yes/no/unknown]. I waited ~10 minutes after login.

Please reread 01-requirements-and-plan.md, 08-pre-reboot-update.md, 11-prioritized-benchmark-plan.md
and streaming-report.md, then perform Phase 2 only: verify the post-reboot antivirus/McAfee status and
collect the clean post-reboot (B0) baseline now. Then tell me exactly when to set up the moderate State B
so you can sample it (B2). Read-only diagnostics only; no OBS configuration, games, recordings,
network tests, installs or setting changes. Stop after Phase 2 and report.
```
