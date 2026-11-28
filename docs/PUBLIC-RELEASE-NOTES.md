# Public Release Notes

**Prepared:** 2026-11-27, before the first publication of this repository.
**Purpose:** say exactly what was reviewed for privacy and security, what was changed, and what was deliberately kept, so that readers can judge the completeness of the published record. Withheld values are described by category only; they are never reproduced here.

## 1. What was reviewed

**Every file in the workspace (63 files) was reviewed. None was skipped.**

- **Prose and scripts, read in full:**
  - `00-initial-diagnostics.txt`, reports `01`–`13`, `streaming-report.md`, `tonight-stream-notes.txt`;
  - the root documents;
  - everything in `docs/`, `tasks/` and `procedures/`;
  - the three scripts in `scripts/`.
- **Evidence data (`evidence/`):** every cell of every CSV was checked programmatically for non-numeric content, and every text file was read in full.
- **Pattern scans** over all files: the Windows user name and host name, home-directory paths, email addresses, IPv4/IPv6 addresses, MAC addresses, GUIDs, SSID/BSSID and serial-number keywords, plus location, provider and household terms.

**What the review found:**
- No credentials, stream keys, tokens, account or channel names, email addresses, IP or MAC addresses, Wi-Fi network names or serial numbers. The diagnostic scripts filtered these out when the data was collected (`07` header, §5b).
- All IPv4-like strings are software version numbers, or the public DNS address `1.1.1.1` named in a test plan.
- The only GUID is Windows' standard "Balanced" power-plan identifier, which is the same on every PC.

## 2. What was withheld (redacted in this public copy)

| File | Withheld (category) | Replaced with |
|---|---|---|
| `RESUME-FULL-INVESTIGATION.md` | Windows user name in two historical folder paths | `%USERPROFILE%` |
| `12-manual-preparation-checklist.md` §E | Windows user name in a historical folder path | `%USERPROFILE%` |
| `01-requirements-and-plan.md` §2 #12, §4 | Internet provider's name; speed-test server cities; household device counts | Generic wording ("home cable ISP", "nearby server", counts withheld) |
| `docs/SYSTEM-AND-ENVIRONMENT.md` §7 | Internet provider's name; household device counts | Generic wording |
| `tonight-stream-notes.txt` §2, §3, §9, §13 | Twitch ingest region (rough location); the first stream's title (could help identify the channel); a description of a separate side project | Generic wording |
| `docs/CONFIGURATION-HISTORY.md` §3 | Twitch ingest region | Generic wording |
| `docs/CONTEXT-COVERAGE.md` §1, `docs/FINDINGS-AND-LIMITATIONS.md` C-14, `docs/OPEN-ITEMS.md` W-1 | A description of a separate side project | "an unrelated side project" |
| `evidence/2026-11-26_post-reboot-clean/config-check-pre-B0.txt` (2 lines) | A household printer's model name, reported as an imaging device | `<network printer, model withheld>` |
| `CURRENT-STATUS.md` §7 | Locations of private backups | "private backups exist outside the repository" |
| `00-initial-diagnostics.txt`, all eight process CSVs in `evidence/`, `config-check-pre-B0.txt`, reports `01`–`03`, `05`, `07`, `08`, `11`–`13`, `streaming-report.md`, `docs/SYSTEM-AND-ENVIRONMENT.md`, `docs/SCOPE-AND-REQUIREMENTS-MAP.md` (added 2026-11-27) | Product names and versions of the **VPN client, remote-access host, web servers and database software** (an attack-surface detail) | Categories ("a VPN client", "a remote-access host", "a local database server"); in data tables, placeholders such as `<vpn-service>`, `<remote-access-host>`, `<web-server>`, `<database-server>` |

Each changed historical file carries a dated note saying so. Everything else in those files, including every measurement, is unchanged.

## 3. What was deliberately kept

These are ordinary, non-identifying technical facts, and they are central to the investigation:
- Hardware models and part numbers, firmware and driver versions, OS build.
- USB vendor and product IDs, monitor EDID model codes.
- Process names and installed-software lists, **except** the VPN, remote-access, web-server and database software, which are named only by category (§2).
- Security-software status at the time.
- Twitch moderation settings (without any channel or account names).
- Measurement values and timestamps.

No part number in this repository is a unique serial number.

## 4. What is not published

- **`private/`** (excluded by `.gitignore`) exists only on the author's machine. It holds the unredacted originals, the map of withheld values and internal checklists.
- **`.claude/`** (excluded): Claude Code's machine-specific settings, if the tool creates them. None existed at the first publication.
- **Recordings** (the informal test recording and any future captures) are never stored in the repository.

## 5. Integrity notes

- **`00-initial-diagnostics.txt`** differs from the original only in the generalized software names (17 lines) and a dated publication note. The SHA-256 prefix `2A40A3C6CB44CB80` cited in the reports identifies the **unmodified original**, which is kept privately; the public copy has a different hash.
- **`evidence/`:** the eight process CSVs differ only in the 11 generalized process names; every row, count and number is unchanged, so totals still add up. `config-check-pre-B0.txt` differs only in the two printer lines and the VPN adapter's name. All other evidence files are unchanged.
- `.gitattributes` keeps `evidence/` and `00-initial-diagnostics.txt` byte-exact in Git (no line-ending conversion).

## 6. Limits of this review

- The review covered the files as they existed on 2026-11-27. Any later addition must be written privacy-safe from the start (`CLAUDE.md` rule 8).
- Combinations of public facts (hardware, software list, dates) describe this one laptop. They are not believed to identify its owner or to expose it to attack, because no network identifiers, account names or locations finer than "home internet connection" remain.
- Git history: none existed before this release, so there was no history to review.

## 7. Publication (added 2026-11-27)

- **First published:** 2026-11-27, as a single commit (`5acdcdb`, 68 files), pushed by the owner by hand.
- **Checks before the push:**
  - the staged file list was reviewed;
  - nothing under `private/` or `.claude/` was staged;
  - a search for withheld values, an email-address search and a recording/archive search all returned nothing.
- **Commit author:** commits use GitHub's private "noreply" address, not a personal email.
- **Later changes:** each update is published by a new commit after the same checks (`tasks/public-repository-preparation.md` §6). Files in this repository can therefore be newer than the copy on GitHub until the owner pushes.
