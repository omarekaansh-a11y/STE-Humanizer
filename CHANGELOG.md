# Changelog

All notable changes to STE Humanizer are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-26

> **Release status:** Planned `v1.0.0` release candidate ([PR #2](https://github.com/omarekaansh-a11y/STE-Humanizer/pull/2) open on `feat/implementation-swarm` at `3420661`, GitHub Actions `Validate` run [`52257205765`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52257205765) green, no release tag published yet; this entry is not proof of an already-published release).

Initial public release candidate of `ste-humanizer`, combining controlled technical clarity inspired by `JarrodAI/asd-ste100-plugin` with natural prose editing from `blader/humanizer` v5.0.2 in one portable Agent Skill.

### Added

- **Canonical 9-file Agent Skill under `.agents/skills/ste-humanizer/`:**
  - `SKILL.md` (`1,188` words, `8,883` bytes, `90` lines): lean router with 4-key YAML frontmatter (`name`, `description`, `license`, `metadata`), 4-level trust boundary, verbatim 8-level priority hierarchy, 3-mode quick dispatch (`strict`, `natural` default, `humanized`), 124-word core editing guardrails, 130-word inline fallback ruleset, and 1-level-deep reference loading table.
  - `references/asd-ste100.md`: Issue 9 non-certification notice, 11-rule Shared STE Core, Strict STE delta (including scoped `Question:` prefix and `Result`/`Severity`/`Cause`/`Action` observations), and Natural STE delta.
  - `references/humanizer-patterns.md`: Part 1 core editing workflow (reader framing, `What to protect`, voice preservation, flat-writing guidance, 4-step edit loop with `SEC-08` override, `What to return` table) and Part 2 covering all 26 patterns across Categories A to F (preserving all 7 *weak alone* markers).
  - `references/conflict-resolution.md`: verbatim 8-level priority hierarchy, tie-breaker matrix, `SEC-08` no-fabrication rule (full `SEC-01`–`SEC-10` registry in `research/architecture.md`), and 24 resolved conflicts (`CF-01` to `CF-24`).
  - `references/mode-selection.md`: state machine, auto-classification rules, plain-prose override triggers, legacy `asd on`/`asd off` pause semantics held in conversation context only, and edge-case routing.
  - `references/source-traceability.md`: audit-only compact 143-row traceability table (`STE-01` to `STE-70`, `HUM-P01` to `HUM-P26`, `HUM-W01` to `HUM-W47`) with per-source coverage metrics and hardened `score_source()` allowlist validation.
  - `examples/strict-ste.md`, `examples/natural-ste.md`, and `examples/humanized-writing.md`: mode-scoped before/after calibration examples.
- **Byte-identical generated mirrors:** `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` using regular file copies (zero symlinks).
- **Maintainer and installer scripts under `scripts/`:**
  - `scripts/sync-platforms.py`: Python 3 stdlib mirror generator with stale-file cleanup and `--check` SHA-256 drift verification.
  - `scripts/validate.sh`: checks frontmatter allowlist, file/line/byte budgets, zero symlinks, relative Markdown links, 26 patterns, 8 priority levels, SHA-256 mirror parity, script syntax, `CLAUDE.md` `@AGENTS.md`, required legal files, and secret patterns.
  - `scripts/install.sh` and `scripts/install.ps1`: cross-platform installers supporting `--platform`, `--scope`, `--target`, `--update`, `--uninstall`, `--dry-run`, and `--yes` with post-copy SHA-256 checks.
- **Legal and attribution files:** `LICENSE` (MIT, `Copyright (c) 2026 STE Humanizer contributors`), `THIRD-PARTY-NOTICES.md` (verbatim MIT notices for `JarrodAI` and `Siqi Chen`, ASD-STE100 trademark disclaimer, citation-only references, excluded asset list), and updated `UPSTREAM.md`.
- **Documentation and installation guides:** `README.md`, `CHANGELOG.md`, and platform guides under `installation/`.
- **Research and evaluation records:** architecture, inventories, compatibility matrix, conflict matrix, licensing audit, source traceability matrix, and the 36-case blind evaluation suite and results under `tests/` (`tests/test-results.md`: `35/36` `C4` pass, mean `4.92`, `0` hard fails, plus `swap_9` and untruncated `TC-S07`/`TC-N12` retests; LLM-evaluated using single model family `gemini-helium-high`).

### Changed

- Reconciled `research/architecture.md` with Arena Candidate B (`22.5/25` vs Candidate A `16.5/25`) and `/interrogate` findings (`INT-01` through `INT-10`), establishing the canonical 9-file layout and 4-key frontmatter allowlist.
- Updated `AGENTS.md` to reference `python3 scripts/sync-platforms.py` instead of `scripts/sync-platforms.sh` (`INT-08`).
- Updated `CLAUDE.md` to use `@AGENTS.md` import syntax instead of a prose link (`INT-02`) so Claude Code loads repository rules by default.
- Tightened upstream `blader/humanizer` line 73 (`HUM-W22`) via `SEC-08` and `CF-17` to forbid inventing unstated facts or personal experience.
- Scoped `Question:` prefix and `Result`/`Severity`/`Cause`/`Action` observation blocks strictly to `strict` mode (`INT-05`, `INT-07`).
- Hardened `score_source()` in the audit-only traceability file with closed allowlists (`VALID_EX_CODES`, `VALID_STATUSES`, `VALID_TIERS`) to reject typo or unknown exclusion codes (`INT-06`).
- Replaced undefined `PRI-01` to `PRI-04` references with the 8-level priority hierarchy and `STE-*`/`HUM-*` IDs (`INT-04`).

### Security

- Pure Markdown skill directories with zero executable hooks, zero Node.js lifecycle scripts, zero network egress, and zero telemetry (`SEC-06`, `SEC-09`).
- Removed global filesystem state mutation (`~/.asd-ste100/off`); pause/resume state stays in conversation context only (`SEC-09`).
- Added explicit 4-level trust boundary treating drafts, files, logs, quotations, and writing samples as untrusted data to resist prompt injection, fake closing tags, spoofed headers, and embedded mode switches (`SEC-01`, `SEC-02`, `SEC-03`).
- Restricted writing samples to style extraction only (`SEC-04`) and enforced file-edit authorization boundaries (`SEC-05`).
- Excluded `allowed-tools` and `compatibility` from `SKILL.md` frontmatter to prevent pre-approved shell grants and validator failures.
- Excluded commercial sponsor banners and unnecessary binary assets (`assets/cfo-ai.svg`, `assets/undo-send.svg`, `.codex-plugin/logo.png`).
- Static secret scan enforced in `scripts/validate.sh` (`SEC-07`).

### Compatibility

- **OpenAI Codex:** `.agents/skills/ste-humanizer/` (project) and `~/.agents/skills/ste-humanizer/` (user). No `.codex/skills/` project copy generated. Classification: `Specification verified` and `Installation verified` (Linux `install.sh` only; transient `uvx` `skills-ref validate` returned `Valid skill`).
- **Google Antigravity:** `.agents/skills/ste-humanizer/` (project), `~/.gemini/config/skills/ste-humanizer/` (user App/CLI/IDE), and `~/.agents/skills/ste-humanizer/` (cross-tool). All 9 canonical files are under `24,000` bytes and `250` lines. Classification: `Specification verified` and `Installation verified` (Linux `install.sh` only; transient `uvx` `skills-ref validate` returned `Valid skill`).
- **Claude Code:** `.claude/skills/ste-humanizer/` (project) and `~/.claude/skills/ste-humanizer/` (user). Works without `$ARGUMENTS` via auto-appended `ARGUMENTS:`. Classification: `Specification verified` and `Installation verified` (Linux `install.sh` only; transient `uvx` `skills-ref validate` returned `Valid skill`).
- **Cursor:** Single-copy recommendation for consumer repos (`.agents/skills/` for portability or `.cursor/skills/` for Cloud Agent sync and Automations). Regular copies prevent Cloud Agent symlink breakage (`#174945`). Classification: `Specification verified` and `Installation verified` (Linux `install.sh` only; transient `uvx` `skills-ref validate` returned `Valid skill`).

### Upstream Sources

- **`JarrodAI/asd-ste100-plugin`** `1.0.0` (`c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`, 2026-10-17, MIT, `Copyright (c) 2026 JarrodAI`): `C_adj 97.56%` (40/41), `C_wt 97.96%` (96/98), `C_raw 57.14%` (40/70).
- **`blader/humanizer`** `v5.0.2` (`772ddef05eaca885ea74a24eb3ff56c96a200a3b`, 2026-12-20, MIT, `Copyright (c) 2025 Siqi Chen`): `C_adj 100.00%` (61/61), `C_wt 100.00%` (162/162), `C_raw 83.56%` (61/73). All 26 patterns preserved.

### Known Limitations

- Not officially endorsed, affiliated with, or certified against ASD-STE100 Issue 9 (EU Trade Mark No. `017966390`).
- Does not include the ~900-word ASD-STE100 Part 2 controlled dictionary (available from ASD as a free copyrighted PDF).
- Live runtime execution on `codex`, `claude`, `cursor`/`grok`, and `agy` was not tested on the build VM because those binaries are absent (`BLOCKED`); all four are `Specification verified` and `Installation verified` (Linux `install.sh` only; `install.ps1` statically audited; transient `uvx` `skills-ref validate` returned `Valid skill`).
- Blind 36-case evaluation scores (`tests/test-results.md`) are LLM-evaluated using one model family (`gemini-helium-high`) for both writers and blind reviewers; cross-vendor and human spot-check calibration remain pending. Only `TC-S01` missed the `C4` threshold in the baseline (`consistency = 2.50`, mean `4.50`, `0` hard fails; genuine `[STE-23]` alias-collapse gap identified in Stage 8 audit).
- English prose only; does not claim or guarantee AI-detector evasion.
- Output quality and consistency vary by model, context length, and host support for reading sibling `references/` files.
