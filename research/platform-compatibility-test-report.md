# Platform Compatibility Test Report

- **Target skill:** `ste-humanizer` (`v1.0.0`, canonical path `.agents/skills/ste-humanizer/`)
- **Report date:** `2026-12-28` (UTC)
- **Repository base:** `0c40dcc` (`feat/implementation-swarm`) plus Phase 6b documentation edits
- **Build environment:** Linux VM (`pwsh`, `skills-ref`, `codex`, `agy`, `claude`, `cursor`, `cursor-agent`, and `grok` are absent)
- **Source reviews:** Phase 5 independent Codex review, Phase 5 independent platform review, and [compatibility.md](compatibility.md)

## 1. Summary

- **Specification and Linux installation pass** on all four target platforms (`bash scripts/validate.sh` reports `PASS=16 WARN=0 FAIL=0 SKIP=1`).
- **Runtime activation and runtime functional behavior are NOT verified** on any target platform because zero target CLIs exist on this VM.
- **No false runtime claims exist** in the repository. Behavior checks ran only in isolated LLM subagent sessions on `gemini-helium-high`, not in native Codex, Antigravity, Claude Code, or Cursor CLI sessions.
- **Windows installer (`scripts/install.ps1`) is statically audited only** because `pwsh` is absent on the Linux VM.

## 2. Four-Stage Compatibility Evidence Matrix

| Stage | OpenAI Codex | Google Antigravity | Claude Code | Cursor |
| --- | --- | --- | --- | --- |
| **`Specification verified`** | **YES** (`learn.chatgpt.com/docs/build-skills`, `openai/codex` `main`, `SKILL.md` checks) | **YES** (official docs, local `.gemini/skills/` reference patterns, `SKILL.md` checks) | **YES** (official docs, `CLAUDE.md` `@AGENTS.md`, `SKILL.md` checks) | **YES** (official docs for Agents Window + Terminal UI, `SKILL.md` checks) |
| **`Installation verified`** | **YES** (Linux `scripts/install.sh` + SHA-256 parity; `install.ps1` static-only, `pwsh` absent) | **YES** (Linux `scripts/install.sh` + SHA-256 parity; `install.ps1` static-only, `pwsh` absent) | **YES** (Linux `scripts/install.sh` + SHA-256 parity; `install.ps1` static-only, `pwsh` absent) | **YES** (Linux `scripts/install.sh` + SHA-256 parity; `install.ps1` static-only, `pwsh` absent) |
| **`Runtime activation verified`** | **NOT VERIFIED / BLOCKED** (`codex` CLI not installed on VM) | **NOT VERIFIED / BLOCKED** (`agy` CLI not installed on VM) | **NOT VERIFIED / BLOCKED** (`claude` CLI not installed on VM) | **NOT VERIFIED / BLOCKED** (`cursor`, `cursor-agent`, `grok` CLIs not installed on VM) |
| **`Functional behavior verified`** | **NOT VERIFIED ON PLATFORM RUNTIME** (evaluated via isolated `gemini-helium-high` subagents, not native Codex session) | **NOT VERIFIED ON PLATFORM RUNTIME** (evaluated via isolated `gemini-helium-high` subagents, not native Antigravity session) | **NOT VERIFIED ON PLATFORM RUNTIME** (evaluated via isolated `gemini-helium-high` subagents, not native Claude Code session) | **NOT VERIFIED ON PLATFORM RUNTIME** (evaluated via isolated `gemini-helium-high` subagents, not native Cursor session) |

### CLI Availability Check (Build VM)

| Binary | Result | Effect |
| --- | --- | --- |
| `codex` | `MISSING` | Blocks Codex runtime activation and functional tests |
| `agy` | `MISSING` | Blocks Antigravity runtime activation and functional tests |
| `claude` | `MISSING` | Blocks Claude Code runtime activation and functional tests |
| `cursor`, `cursor-agent`, `grok` | `MISSING` | Blocks Cursor runtime activation and functional tests |
| `pwsh`, `powershell` | `MISSING` | Limits `scripts/install.ps1` to static code review |
| `skills-ref` | `MISSING` | Causes `SKIP` on `skills-ref validate` in `scripts/validate.sh` |

## 3. Exact Checks Performed

### 3.1 Shared Bundle, Frontmatter, Rule, and Budget Checks

| Check | Result | Measured Evidence |
| --- | --- | --- |
| Canonical layout & mirrors | `PASS` | `9` regular files each under `.agents/skills/ste-humanizer/`, `.claude/skills/ste-humanizer/`, and `.cursor/skills/ste-humanizer/`. `bash scripts/validate.sh` reports `PASS=16 WARN=0 FAIL=0 SKIP=1` (exit `0`). |
| Zero symlinks | `PASS` | `find . -not -path './.git/*' -type l` returns `0` symlinks. Both `scripts/install.sh` and `scripts/install.ps1` reject intermediate and leaf symlinks/reparse points. |
| Zero unexpected always-on rules | `PASS` | No `.agents/rules/`, `.cursor/rules/`, `.claude/rules/`, `.codex/`, `.grok/`, `.agents/workflows/`, `.agents/skills.json`, `*.mdc`, or `rules/*.md` files exist. |
| Exact `SKILL.md` casing & count | `PASS` | Exactly `1` root `SKILL.md` inside each skill directory; zero nested `SKILL.md` files. Opening `---` at byte `0`, LF line endings, no UTF-8 BOM. |
| 4-key frontmatter allowlist | `PASS` | Exact top-level keys: `['name', 'description', 'license', 'metadata']`. Excludes `compatibility`, `allowed-tools`, top-level `version`, and client-only keys. `name` = `ste-humanizer` (`13` chars). Folded `description` = `510` chars (`<= 1,024`, `<= 1,536` Claude combined cap), no `<` or `>`. Quoted string `metadata.version: "1.0.0"`. |
| Bundle & file budgets | `PASS` | Total bundle: `9` files, `119,945 B` (`117.13 KiB`; below `2 MiB / 100 files`). `SKILL.md`: `8,883 B` / `90 L` / `1,188 w` (`~2,221 tok` at `bytes / 4`; `~1,580 tok` at `words * 1.33`; below `24,000 B`, `500 L`, `5,000 tok`). Largest reference file: `references/source-traceability.md` at `23,438 B` / `248 L` (below `24,000 B` and `800 L`). |
| `AGENTS.md` size | `PASS` | `1,053 B` / `16 L` / `129 w` (minimal impact on Codex `32 KiB` and Antigravity `20,000`-token rules budgets). |
| No local state mutation | `PASS` | Mode state remains in conversation context only. No `~/.asd-ste100/off` file is created or read. |

### 3.2 Canonical File Budget Table

| File | Bytes | `< 24,000 B` | Lines | `< 800 L` | Est. Tokens (`B / 4`) |
| --- | ---: | :---: | ---: | :---: | ---: |
| `SKILL.md` | `8,883` | `PASS` | `90` | `PASS` | `2,221` |
| `examples/humanized-writing.md` | `8,572` | `PASS` | `197` | `PASS` | `2,143` |
| `examples/natural-ste.md` | `7,990` | `PASS` | `116` | `PASS` | `1,998` |
| `examples/strict-ste.md` | `8,048` | `PASS` | `153` | `PASS` | `2,012` |
| `references/asd-ste100.md` | `9,506` | `PASS` | `72` | `PASS` | `2,376` |
| `references/conflict-resolution.md` | `21,801` | `PASS` | `217` | `PASS` | `5,450` |
| `references/humanizer-patterns.md` | `20,408` | `PASS` | `240` | `PASS` | `5,102` |
| `references/mode-selection.md` | `11,299` | `PASS` | `135` | `PASS` | `2,825` |
| `references/source-traceability.md` | `23,438` | `PASS` | `248` | `PASS` | `5,860` |
| **Total bundle** | **`119,945`** (`117.13 KiB`) | **`PASS`** | — | **`PASS`** (`9 < 100` files) | — |

### 3.3 Platform-Specific Checks

| Platform | Discovery Paths Verified (Spec + Installer) | Key Platform Checks Performed |
| --- | --- | --- |
| **OpenAI Codex** | Project: `.agents/skills/ste-humanizer/` (no `.codex/skills/` created). User: `~/.agents/skills/ste-humanizer/` (NOT `~/.codex/skills/`, duplicate warning `#44172` emitted by `install.sh` and `install.ps1`). | Confirmed `scripts/sync-platforms.py` skips `.codex/skills/`. Confirmed Codex CLI `0.176.0+` `omit_skill_descriptions = false` note in `installation/codex.md`, `research/codex-compatibility.md`, `README.md`, and `references/mode-selection.md` (with `config-reference.md` lag noted). Isolated `install.sh` tests passed: project install (exit `0`, `9` files, `0` symlinks, exact SHA-256 parity), idempotent re-run, `--update --yes` with `mode 700` backup dir, user `--dry-run` (zero writes), canonical self-target skip, clean uninstall preserving sibling skill, and symlinked `.agents/skills` rejection. `install.ps1` statically verified only (`pwsh` absent). |
| **Google Antigravity** | Project: `<workspace>/.agents/skills/ste-humanizer/`. User: `~/.gemini/config/skills/ste-humanizer/` (App + CLI + IDE) vs `~/.agents/skills/ste-humanizer/` (cross-tool) vs CLI-only `~/.gemini/skills/`. | Confirmed bundle `119,945 B` / `9` files fits Remote Agents `2 MiB / 100 files` upload limit. Confirmed `SKILL.md` (`8,883 B`) fits `24,000 B` body preload limit. Confirmed zero `.agents/rules/*.md` files (so no missing snake_case `trigger:` risk). Confirmed `install.sh` maps project to `.agents/skills/ste-humanizer` and user to `~/.gemini/config/skills/ste-humanizer`. Confirmed `install.ps1` static-audit notice in `installation/antigravity.md:130`. |
| **Claude Code** | Project: `.claude/skills/ste-humanizer/` (Claude Code ignores `.agents/`). User: `~/.claude/skills/ste-humanizer/`. | Confirmed `CLAUDE.md:3` contains standalone `@AGENTS.md` import (`validate.sh` PASS). Confirmed `ARGUMENTS:` auto-append fallback, `5,000` / `25,000`-token compaction docs (`SKILL.md` fits inside `5,000` tokens), `manifest.json` hazard note, and `allowed-tools` omission. Confirmed `install.sh` maps project and user to `.claude/skills/ste-humanizer`. |
| **Cursor** | Project: `.cursor/skills/ste-humanizer/` (Agents Window also reads `.agents/skills/`, `.claude/skills/`, `.codex/skills/`; Terminal UI `grok` reads `./.grok/skills/`). User: `~/.cursor/skills/ste-humanizer/` (Agents Window + Cloud sync; Terminal UI reads `~/.grok/skills/` + `~/.agents/skills/`). | Confirmed single-copy consumer recommendation and duplicate-discovery warnings (`#150137`, `#169575`) in `installation/cursor.md` and `scripts/install.sh` (`--platform all` / `cursor`). Confirmed multi-root `#162287`, silent truncation `#163761`, Cloud Agent sync symlink break `#174945`, Automations caveat, `grok` surface asymmetry, `alwaysApply: true` warning, and `npx skills remove` cautions (`#287`, `#1771`). |

## 4. Host-Side Smoke Tests Required for Promotion

Run these tests on machines with each platform CLI installed. Pass both columns to promote a platform from `Specification verified` / `Installation verified` to `Runtime activation verified` and `Functional behavior verified`.

| Platform | Required for `Runtime activation verified` | Required for `Functional behavior verified` |
| --- | --- | --- |
| **OpenAI Codex** | Run `/skills` and confirm exactly one `ste-humanizer` entry at project and user scope (with no copy in `~/.codex/skills/`). Run Codex `quick_validate.py` on `.agents/skills/ste-humanizer/`. | Invoke `$ste-humanizer strict <text>` and `$ste-humanizer humanized <text>`. Test auto-activation on a general writing prompt both with default CLI `0.176.0+` settings and with `[features] omit_skill_descriptions = false`. Confirm zero invented facts and mode switching works in prose. |
| **Google Antigravity** | Confirm `ste-humanizer` appears in **Settings > Projects > Customizations** (App) and `/skills` (CLI) after `/skills reload`. Run `agy plugin validate` if applicable. Verify Remote Agents discovery from the attached GitHub repo. | Invoke `/ste-humanizer` and confirm the clickable pill (App). Test `strict`, `natural`, and `humanized` prose overrides and natural-language auto-activation. Confirm reference files load on demand and negative triggers (code refactoring) do not fire. |
| **Claude Code** | Run `claude plugin validate .claude/skills`. Confirm `/skills` lists `ste-humanizer` once after `/reload-skills`. Confirm `@AGENTS.md` loads in session context. | Invoke `/ste-humanizer strict <text>` and confirm the `ARGUMENTS:` fallback applies the requested mode. Test natural-language auto-activation, subagent `skills: [ste-humanizer]` preloading, and retention after auto-compaction. |
| **Cursor** | Open a single-copy consumer repo and confirm exactly one `ste-humanizer` entry in **Customize → Skills**. Also open `STE-Humanizer` directly and record duplicate-entry behavior with and without the third-party config toggle. | Test `/` one-shot invocation, `Option+Enter` / `Alt+Enter` sticky Custom Mode across multiple turns, and natural-language auto-activation in Agents Window. Confirm prose mode overrides work and no Cloud Agent symlink error occurs. |
| **Reference validator & Windows** | Run `skills-ref validate .agents/skills/ste-humanizer` (expect exit `0`). | Run `scripts/install.ps1` lifecycle tests (`-DryRun`, install, idempotency, `-Update`, `-Uninstall`, symlink/reparse rejection) on Windows PowerShell 5.1 / PowerShell 7 (`pwsh`). |

## 5. Phase 6b Documentation Fixes Status

Phase 5 reviews raised `F-01`–`F-08` (platform review) and `L1`–`L4` (Codex review). All blocking parity issues are resolved (`bash scripts/validate.sh` exits `0`). Exact status on disk at the time of this report:

| ID | Issue | Status | Notes |
| --- | --- | --- | --- |
| `F-01` | Mirror drift in `.claude/` and `.cursor/` (`validate.sh` exit `1`) | **Resolved** | Mirrors synced; `bash scripts/validate.sh` passes (`PASS=16 WARN=0 FAIL=0 SKIP=1`). |
| `F-02` | Missing ASD-STE100 non-certification / AI-detector notice | **Resolved** | Added to `installation/claude-code.md:389` and `installation/cursor.md:357`. |
| `F-03` | Evidence taxonomy collapsed into generic `Verified` | **Resolved (install guides)** | Updated headings in `installation/antigravity.md:349`, `installation/claude-code.md:392`, and `installation/cursor.md:362`. Note: `research/compatibility.md:11-19,249` still carries the `2026-12-26` synthesis legend. |
| `F-04` | Stale `DR-04` heading (`CLAUDE.md` `@AGENTS.md`) | **Resolved (heading)** | `research/compatibility.md:175` updated to `DR-04 (Resolved in CLAUDE.md:3)`. Lines `177-182` and `238` still quote the historical pre-fix text. |
| `F-05` | Stale `SKILL.md` size (`8,826 B` / `1,184 w`) | **Resolved** | Updated to `8,883 B` / `1,188 w` in `README.md:19`, `CHANGELOG.md:16`, and `installation/claude-code.md:344`. (`installation/claude-code.md:344` still reads `~1,575` est. tokens; `words * 1.33` is `~1,580` and `bytes / 4` is `~2,221`.) |
| `F-06` | Stale backup dir pattern in `installation/claude-code.md:238` | **Resolved (minor typo remains)** | Updated to `ste-humanizer-backup.XXXXXXXX/`, but line `238` repeats `${TMPDIR:-/tmp}/${TMPDIR:-/tmp}/`. |
| `F-07` | Stale `AGENTS.md` size (`1,042 B`) | **Resolved** | Updated to `1,053 bytes` in `research/compatibility.md:194`. |
| `F-08` | Missing AI-detector non-evasion note in `installation/antigravity.md:347` | **Resolved** | Added AI-detector non-evasion clause at `installation/antigravity.md:347`. |
| `L1` | Codex guide collapses tiers into `Upgrade to Verified` | **Open (`LOW`)** | `installation/codex.md:282` still reads `To Upgrade to Verified` (non-blocking). |
| `L2` | `short_description` length typo (`59 chars`) | **Resolved** | Corrected to `58 chars` in `research/codex-compatibility.md:158`. |
| `L3` | `allowed-tools` wording & `install.ps1` static-audit note | **Open (`LOW`)** | `installation/codex.md:69-80,270` can clarify `allowed-tools:` portability and `pwsh` absence on the Linux build VM (non-blocking). |
| `L4` | `"Verified compatible:"` wording in `hooks.md` table | **Resolved** | Updated to `"Specification verified:"` in `research/codex-compatibility.md:207`. |
