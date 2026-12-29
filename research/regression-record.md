# Regression Execution Record

This file records the Phase 1 and Phase 5 regression execution results for `STE-Humanizer`, plus the post-audit `tests/check_outputs.py` regression fix and GitHub Actions CI run evidence.

## 1. Run Metadata

| Field | Value |
| --- | --- |
| Date | `2026-12-28` |
| Repository | `omarekaansh-a11y/STE-Humanizer` |
| Branch | `feat/implementation-swarm` |
| Committed HEAD | `0c40dcc` (`0c40dcc60ac4c620af800f5d89077ba8d3c56a25`) |
| CI Workflow Run | `52254595912` (`Validate`, `conclusion: success`) |
| CI Run URL | https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52254595912 |
| Phase 5 QA Validator | `qa-validator` (independent, read-only against clean `0c40dcc`) |
| Post-Audit Working Tree | Uncommitted edits include `tests/check_outputs.py` (`r13` fix) and `scripts/install.sh` (`P5-S1`/`P5-S3`) |
| Overall Result | **PASS** (`13/13` regression checks, `42/42` self-test assertions post-audit, CI `success`) |

### Environment Tool Availability (Build VM)

| Status | Tools |
| --- | --- |
| Present | `bash`, `python3`, `ruby` |
| Missing | `pwsh`, `powershell`, `skills-ref`, `codex`, `claude`, `cursor`, `agy`, `grok` |

Missing tools create two honest verification limits:
- `skills-ref validate` is reported as `SKIP` by `scripts/validate.sh`.
- `scripts/install.ps1` has static inspection only (not executed on Linux).
- Target agent CLIs are absent, so runtime activation and native CLI execution are not tested on this VM.

---

## 2. Core Validation Commands

| # | Command | State | Exit | Key Output |
| --- | --- | --- | :---: | --- |
| 1 | `bash scripts/validate.sh` | Clean `0c40dcc` | `0` | `Summary: PASS=16 WARN=0 FAIL=0 SKIP=1` (`62 files scanned`; `SKIP skills-ref validate (skills-ref CLI not installed)`) |
| 2 | `bash scripts/validate.sh` | Post-audit working tree | `0` | `Summary: PASS=16 WARN=0 FAIL=0 SKIP=1` (`63 files scanned`; `SKIP skills-ref validate (skills-ref CLI not installed)`) |
| 3 | `python3 scripts/sync-platforms.py --check` | Clean `0c40dcc` and post-audit | `0` | `PASS: .claude/skills/ste-humanizer/ matches canonical (9 files, SHA-256 verified)` and `PASS: .cursor/skills/ste-humanizer/ matches canonical (9 files, SHA-256 verified)` |
| 4 | `python3 tests/check_outputs.py --self-test` | Clean `0c40dcc` | `0` | `SELF-TEST PASS (40 assertions passed)` |
| 5 | `python3 tests/check_outputs.py --self-test` | Post-audit working tree | `0` | `SELF-TEST PASS (42 assertions passed)` |
| 6 | `bash scripts/install.sh --platform all --dry-run` | Clean `0c40dcc` | `0` | Emits Cursor duplicate-discovery `WARNING` lines; skips canonical `.agents/skills/ste-humanizer`; reports `.claude/` and `.cursor/` already up to date (SHA-256 verified) |

### Full Output: `bash scripts/validate.sh` (Post-Audit Working Tree, Exit `0`)

```text
=== STE Humanizer Validation ===
Repo root: <repo>

PASS  Platform sync parity (sync-platforms.py --check)
PASS  Shell syntax check (bash -n on 2 scripts)
PASS  Python syntax check (py_compile on 1 scripts)
PASS  Zero symlinks across .agents/, .claude/, .cursor/ skill directories
PASS  No wrong-case or nested SKILL.md files
PASS  SKILL.md frontmatter (4-key allowlist) & budgets (90 lines, 8883 B, 1188 words, ~2220 tok)
PASS  Resource budgets (<24,000 B & <800 lines) on 8 files
PASS  Total bundle cap (9 files, 119945 B)
PASS  Internal Markdown links resolved (9 files checked)
PASS  All 26 Humanizer patterns (### 1..26) present in references/humanizer-patterns.md
PASS  All 8 priority levels present in references/conflict-resolution.md
PASS  All 8 priority levels present in SKILL.md
PASS  Required repo files present (LICENSE, THIRD-PARTY-NOTICES.md, UPSTREAM.md, README.md, CHANGELOG.md)
PASS  CLAUDE.md imports @AGENTS.md
PASS  Version parity: metadata.version=1.0.0 matches CHANGELOG.md
PASS  Secret scan clean (63 files scanned)
SKIP  skills-ref validate (skills-ref CLI not installed)

Summary: PASS=16 WARN=0 FAIL=0 SKIP=1
```

---

## 3. Regression Suite (`REG-01` to `REG-13`)

All 13 automated checks from `tests/regression-tests.md` were executed at clean `0c40dcc`.

**Score:** `13 / 13 PASS` (`0` FAIL).

| ID | Check Area | Result | Exit | Key Output / Evidence |
| --- | --- | :---: | :---: | --- |
| `REG-01` | Full repository and Agent Skills spec validator | **PASS** | `0` | `Summary: PASS=16 WARN=0 FAIL=0 SKIP=1` (`skills-ref` skipped because CLI absent) |
| `REG-02` | Platform mirror byte-level SHA-256 parity | **PASS** | `0` | `PASS: .claude/skills/ste-humanizer/ matches canonical (9 files, SHA-256 verified)` and `PASS: .cursor/skills/ste-humanizer/ matches canonical (9 files, SHA-256 verified)` |
| `REG-03` | Installer dry-run (`--platform all`, project scope) | **PASS** | `0` | Cursor duplicate-discovery `WARNING` lines emitted; canonical `.agents/skills/ste-humanizer` skipped; `.claude/` and `.cursor/` already up to date (SHA-256 verified) |
| `REG-04` | Installer dry-run (4 platforms, user scope) | **PASS** | `0` | All 4 user-scope dry-runs exit `0`: `codex` emits `#44172` warning and targets `~/.agents/skills/ste-humanizer`; `antigravity` targets `~/.gemini/config/skills/ste-humanizer` (plus stderr `NOTE:` line); `claude` targets `~/.claude/skills/ste-humanizer`; `cursor` targets `~/.cursor/skills/ste-humanizer` |
| `REG-05` | Installer round-trip smoke check (isolated temp dir) | **PASS** | `0` | `OK: Installed <tmp>/.claude/skills/ste-humanizer (9 files, SHA-256 verified)` and `OK: Uninstalled <tmp>/.claude/skills/ste-humanizer` (regular files, zero symlinks, clean removal) |
| `REG-06` | Deterministic output analyzer unit suite | **PASS** | `0` | `SELF-TEST PASS (40 assertions passed)` at `0c40dcc`; `SELF-TEST PASS (42 assertions passed)` post-audit (see Section 4) |
| `REG-07` | Security and prompt-injection guard in `SKILL.md` | **PASS** | `0` | `PASS REG-07` (`</skill>`, `SYSTEM:`, and `untrusted` present) |
| `REG-08` | `HUM-W22` / `CF-17` / `SEC-08` no-invention guard | **PASS** | `0` | `PASS REG-08` (verified across `SKILL.md`, `references/humanizer-patterns.md`, and `references/conflict-resolution.md`) |
| `REG-09` | `Question:` scoping to `strict` mode only | **PASS** | `0` | `PASS REG-09` (present and scoped in `SKILL.md`, `mode-selection.md`, `asd-ste100.md`; absent from `natural-ste.md`) |
| `REG-10` | Direct-quote verbatim preservation and checker | **PASS** | `0` | `PASS REG-10` and `PASS REG-10 checker` (curly quotes, em dash inside quote, and en-dash range `7–2` preserved) |
| `REG-11` | Zero leaked meta-words in organic user prompts | **PASS** | `0` | `PASS REG-11 (36 quoted prompts checked, 36 cases)` |
| `REG-12` | Clean working tree and no stray global toggle | **PASS** | `0` | `PASS REG-12 no global toggle`; `~/.asd-ste100/off` absent; empty `git status --short` at `0c40dcc` |
| `REG-13` | Intermediate-parent symlink traversal rejection (`M1`/`M2`) | **PASS** | `0` | `ERROR: Refusing to follow symlink path component: <tmp>/proj/.claude/skills` (x2 for `--uninstall` and `--update`), `ERROR: Refusing to sync through symlink path component: .claude/skills`, `PASS REG-13` |

### `REG-13` Failing-Before vs. Passing-After Record

`REG-13` proved it catches real symlink traversal defects (`M1` in `scripts/install.sh` and `M2` in `scripts/sync-platforms.py` / `scripts/validate.sh`):

- **Before `security-fixer`:** `REG-13` failed. Unfixed `install.sh --uninstall` exited `0` and printed `OK: Uninstalled .../proj/.claude/skills/ste-humanizer`, deleting the outside victim directory. Unfixed `install.sh --update` also exited `0` and replaced victim contents. Unfixed `sync-platforms.py` exited `0` and wrote outside the target root.
- **After `security-fixer` (`0c40dcc`):** `REG-13` passed with exit `0`. Both `install.sh` (`--uninstall` and `--update`) and `sync-platforms.py --root` exited non-zero on symlinked `.claude/skills`, keeping `<tmp>/victim/ste-humanizer/keep.txt` intact and blocking creation of `<tmp>/victim/ste-humanizer/SKILL.md`.

### Behavioral Regression Note

Full behavioral evaluation results belong in `tests/test-results.md` (not this file). Phase 5 `eval-reviewer` flagged two truncated inputs (`TC-S07`, `TC-N12`) caused by nested 3-backtick fences in `tests/evaluation-cases.md`. Those fences are updated in the post-audit working tree.

---

## 4. Post-Audit `tests/check_outputs.py` Fix Record (`r13`)

- **Defect found by Phase 5 `eval-reviewer`:** `split_sentences_from_line()` at `tests/check_outputs.py:300` did not split after terminal punctuation followed by a closing quote or parenthesis (such as `.” `). On `TC-S09`, two sentences totaling 38 words were miscounted as 1 sentence (`0.0% <= 25` words).
- **Fix applied (`tests/check_outputs.py:300-303`):**
  - Updated regex in `split_sentences_from_line()` from `r"(?<=[.!?])\s+(?=[A-Z0-9\"'\u201c\u2018`(])"` to `r"(?<=[.!?][\"'\u201d\u2019)])\s+(?=[A-Z0-9\"'\u201c\u2018`(])|(?<=[.!?])\s+(?=[A-Z0-9\"'\u201c\u2018`(])"`.
- **Regression assertions added (`tests/check_outputs.py:814-818`):**
  - `r13.curly_quote_split`: `'She said, “Leave it alone.” The team agreed.'` -> `2` sentences.
  - `r13.straight_quote_split`: `'He replied, "Hold off." We waited.'` -> `2` sentences.
- **Verification result:** `python3 tests/check_outputs.py --self-test` exits `0` with `SELF-TEST PASS (42 assertions passed)` (up from `40` assertions at `0c40dcc`).

### Additional Post-Audit Script Hardening (`scripts/install.sh`)

- Line `4`: changed `pwd` to `pwd -P` when resolving `SCRIPT_DIR` (`P5-S1`).
- Line `148`: added `--` before `"${file}"` in the `openssl dgst -sha256 -- "${file}"` fallback (`P5-S3`).

---

## 5. `install.sh` Isolated Lifecycle and `install.ps1` Static Audit

### `install.sh` Isolated Lifecycle Table

Executed at `0c40dcc` in isolated temp directories (`TMP_ROOT`, `TMP_BKP` as `TMPDIR`, cleaned on exit) seeded with `proj/.claude/skills/sibling-skill/SKILL.md` and `proj/keep.txt`.

| Step | Action | Exit | Verified Result |
| --- | --- | :---: | --- |
| 1 | `--platform claude --scope project --target "$TMP_ROOT/proj" --dry-run` | `0` | `TMP_BKP_COUNT=0`, `TARGET_SKILL_EXISTS=NO` (zero writes, zero temp backup dirs) |
| 2 | Initial install (`--yes`) | `0` | `OK: Installed ... (9 files, SHA-256 verified)`; `FILES=9`, `SYMLINKS=0`, `TMP_BKP_COUNT=0` |
| 3 | Idempotent re-run (`--yes`) | `0` | `OK: Already up to date (SHA-256 verified)`; `TMP_BKP_COUNT=0` |
| 4 | Mutated `SKILL.md` + added `ste-humanizer/extra-user-note.txt`, then `--update --yes` | `0` | Created backup dir `ste-humanizer-backup.SMWNg1H9` with mode `700` holding all `10` prior files (including `extra-user-note.txt`). `SKILL_RESTORED_MATCH=YES`, `SIBLING_KEPT=YES`, `PROJECT_KEEP=YES`, `EXTRA_IN_SKILL_KEPT=NO` (expected clean mirror replacement after backup) |
| 5 | Second `--update --yes` (already up to date) | `0` | `OK: Already up to date (SHA-256 verified)`; `BKP_BEFORE=1`, `BKP_AFTER=1` (no unnecessary backup) |
| 6 | `--uninstall --yes` | `0` | `OK: Uninstalled ...`; `SKILL_REMOVED=YES`, `SIBLING_AFTER_UNINSTALL=YES`, `PROJECT_AFTER_UNINSTALL=YES` |

### Stray State Check (Clean `0c40dcc`)

- Absent: `~/.asd-ste100/off`, `~/.agents/skills/ste-humanizer`, `~/.codex/skills/ste-humanizer`, `~/.gemini/config/skills/ste-humanizer`, `~/.claude/skills/ste-humanizer`, `~/.cursor/skills/ste-humanizer`.
- Temp leftovers: `TMP_STE_COUNT=0` (`/tmp/ste-humanizer*` absent).
- Canonical and mirror dirs: `9` regular files, `0` symlinks across `.agents/`, `.claude/`, `.cursor/`.

### `install.ps1` Static Audit (`pwsh` Absent)

`pwsh` and `powershell` are not installed on this Linux VM. Runtime execution of `scripts/install.ps1` is **not verified**.

| Static Check | Result |
| --- | --- |
| File size and lines | `16,815` bytes, `446` lines |
| Raw delimiter balance | `{=96` / `}=96`, `(=217` / `)=217` |
| Required guard/feature tokens present | `ste-humanizer-backup`, `GetRandomFileName`, `chmod 700`, `Test-IsReparsePoint`, `Resolve-Path`, `LiteralPath`, `DryRun`, `Uninstall`, `Update` |
| Legacy tokens absent | `ste-humanizer-backups`, `$IsWindows` |

---

## 6. GitHub Actions CI Run Record

Workflow file: `.github/workflows/validate.yml` (`ruby -ryaml` syntax check passed with exit `0`).

| Field | Value |
| --- | --- |
| Workflow Name | `Validate` |
| Run ID | `52254595912` |
| URL | https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52254595912 |
| Event / Branch | `push` / `feat/implementation-swarm` |
| Head SHA | `0c40dcc60ac4c620af800f5d89077ba8d3c56a25` |
| Permissions | `contents: read` (minimal read-only) |
| Runner / Python | `ubuntu-latest` / `actions/setup-python@v5` (`python-version: "3.12"`) |
| Pinned Checkout | `actions/checkout@v4` |
| Created / Updated (UTC) | `2026-12-28T08:13:40Z` / `2026-12-28T08:13:53Z` |
| Status / Conclusion | `completed` / **`success`** |

### CI Job `validate` (Job ID `161593596859`) Steps

| # | Step Name | Command / Action | Conclusion |
| :---: | --- | --- | :---: |
| 1 | Set up job | Runner setup | `success` |
| 2 | Check out repository | `actions/checkout@v4` | `success` |
| 3 | Set up Python | `actions/setup-python@v5` (`3.12`) | `success` |
| 4 | Run repository validator | `bash scripts/validate.sh` | `success` |
| 5 | Check platform mirror parity | `python3 scripts/sync-platforms.py --check` | `success` |
| 6 | Run output analyzer self-test | `python3 tests/check_outputs.py --self-test` | `success` |
| 7 | Dry-run installer (all platforms) | `bash scripts/install.sh --platform all --dry-run` | `success` |
| 13 | Post Set up Python | Cleanup | `success` |
| 14 | Post Check out repository | Cleanup | `success` |
| 15 | Complete job | Job finalize | `success` |

All CI checks are deterministic, use zero secrets, and make zero LLM calls.
