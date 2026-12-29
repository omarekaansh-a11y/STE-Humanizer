# Stage 8.2 Report: Review Remediation, Public Positioning, and Release Readiness

- **Date:** `2026-12-29` (UTC)
- **Repository:** `omarekaansh-a11y/STE-Humanizer`
- **Branch:** `feat/implementation-swarm`
- **Starting HEAD:** `3f107fdfefffcc30c5c44fbda25f0b7ad9f7e224`
- **Pre-report verified HEAD (with green Linux + Windows PS 5.1/7+ CI):** `08a95bdd8f9b8ecdceccfacbafe33b721cc904ef`
- **Pull request:** [PR #2](https://github.com/omarekaansh-a11y/STE-Humanizer/pull/2) (`OPEN`, `MERGEABLE`, unmerged)
- **Release tag:** None created

---

## 1. Starting and Final Commit Hashes

| Commit | Purpose |
| --- | --- |
| `3f107fd` | Starting HEAD (end of Stage 8.1) |
| `d987c2d` | `fix(scripts,ci)`: sync/installer/validator review fixes + `windows-latest` PS 5.1/7+ CI job |
| `57eaae3` | `test(checker)`: duplicate spans, CommonMark fences, bullet imperatives, repeated AI tells, wrapped lines, quotes, signed ranges, abbreviation boundaries (`88/88`) |
| `1e3ac0e` | `fix(skill)`: CodeRabbit accuracy/precedence findings (`#8`–`#21`, `#37`), `python3 -O` traceability gates, `SKILL.md:86` wording; synced mirrors |
| `e2ae863` | `docs`: neutralize `CHANGELOG.md`, fix `README.md:94` uncertainty, sync Stage 8.2 metrics, align `research/stage8-report.md` `#31` |
| `08a95bd` | `fix(ci)`: use constant `shell: pwsh` with `TEST_SHELL` matrix env for PS 5.1/7+ (`52610834867` all green) |

*(The commit adding this report follows `08a95bd`.)*

---

## 2. Repository and PR Status

- **GitHub repository description updated:** `"Markdown skill combining controlled technical clarity (inspired by ASD-STE100) with Humanizer natural prose editing."` (removed named platforms and multi-platform framing).
- **PR #2 title updated:** `"feat: implement ste-humanizer skill, mirror sync, CI, eval suite, and verification"` (removed `4-platform`).
- **PR #2 body updated:** concise Stage 8.2 summary, honest `HOLD` notice, remaining blockers.
- **PR #2 state:** `OPEN`, `MERGEABLE`, unmerged by directive.
- **Release tags:** None (`git tag -l` empty).

---

## 3. Parallel Audit Subagents (`S82-A`–`S82-F`)

- **`S82-A` (Review-comment & security audit):** Audited all CodeRabbit findings (`#8`–`#39`) against `3f107fd`; confirmed `0` stale items.
- **`S82-B` (Output-checker correctness audit):** Reproduced all 4 Codex P2 findings (`#2`, `#3`, `#6`, `#7`) plus CodeRabbit `#29`, `#33`, `#34`, `#35`, `#36`.
- **`S82-C` (Installer & sync audit):** Reproduced Codex P2 `#4` (collisions), `#5` (hard links), CodeRabbit `#24` (`$dest?`), `#25` (ancestor uninstall), `#26` (standalone license notices), `#27` (`os.walk` `onerror`), and noted PS 5.1 `Get-ChildItem -Recurse` risk inside `Assert-NoSymlinks`.
- **`S82-D` (Public positioning audit):** Audited repo description, PR #2 title/body, `README.md`, `CHANGELOG.md`, `SKILL.md`, and root metadata.
- **`S82-E` (Runtime & CI audit):** Designed the `windows-latest` PS 5.1 / `pwsh` 7+ CI job, verified exact canonical bundle word count (`18,137` at `3f107fd`; CodeRabbit's `18,072` was off by `-65`), confirmed `uvx` present and target CLIs/API keys absent on the VM.
- **`S82-F` (Independent integration review):** Audited the Stage 8.2 diff and caught a real CI bug before push (`scripts/install.ps1` lacked trailing `exit 0` and in-process `& $script` masked stderr / `$LASTEXITCODE`), fixed in `d987c2d` (`exit 0` + child-process runner) and `08a95bd` (constant `shell: pwsh` + `TEST_SHELL`).

---

## 4. Review Findings & Dispositions

### A. Seven Codex P2 Findings

| # | ID | File | Finding | Reproduction | Disposition | Commit / Test |
| :---: | --- | --- | --- | --- | :---: | --- |
| 1 | `5071926373` | `scripts/install.ps1` | Reparse-point check must abort `-Update` and `-Uninstall` before backup/replacement | Fail-closed fix existed from `ded75e0`; `S82-C` flagged PS 5.1 `Get-ChildItem -Recurse` descent risk | **PASS (fixed + Windows CI verified)** | `d987c2d` / `08a95bd` — iterative non-recursive stack walk + nested junction test on PS 5.1 & 7+ |
| 2 | `5071926381` | `tests/check_outputs.py` | Duplicate quotes/code blocks counted by substring membership | Repro: 2→1 copy returned `1.0` / `True` | **PASS (fixed + regression test)** | `57eaae3` — `Counter` multiset matching (`r18`) |
| 3 | `5071926385` | `tests/check_outputs.py` | Code-fence regex missed tildes and broke nested 4-backtick fences | Repro: tilde leaked into `ai_tell_counts`; nested block split into 2 and missed mutation | **PASS (fixed + regression test)** | `57eaae3` — CommonMark `_iter_fenced_blocks()` scanner (`r19`) |
| 4 | `5082087773` | `scripts/sync-platforms.py` | Stale file/dir collisions failed sync | Repro: file-to-dir `Errno 17`; dir-to-file copied inside subdir and failed verification | **PASS (fixed + regression test)** | `d987c2d` — delete `extra` first + `_clear_path_conflicts()` |
| 5 | `5082087778` | `scripts/sync-platforms.py` | Hard-linked destination mutated peer inode in place | Repro: `victim.txt` overwritten via `shutil.copy2` | **PASS (fixed + regression test)** | `d987c2d` — `_copy_replacing()` temp + `os.replace` |
| 6 | `5082087783` | `tests/check_outputs.py` | Unnumbered bullet only checked `idx == 0` for imperative | Repro: 2nd imperative sentence escaped 20w cap | **PASS (fixed + regression test)** | `57eaae3` — check every sentence in bullet (`r20`) |
| 7 | `5082087789` | `tests/check_outputs.py` | Repeated AI-tell phrases counted once | Repro: 3 openers + 2 chatbot reported as `1` + `1` | **PASS (fixed + regression test)** | `57eaae3` — `lower.count(phrase)` (`r21`) |

### B. Key CodeRabbit Findings

| # | Severity | File | Finding | Disposition | Commit |
| :---: | :---: | --- | --- | :---: | --- |
| `#24` | Major | `scripts/install.ps1:381` | `"Remove $dest?"` parsed `$dest?` under StrictMode | **PASS (fixed + Windows CI verified)** | `d987c2d` / `08a95bd` |
| `#25` | Major | `scripts/install.sh:403,448` + `install.ps1` | Uninstall/update only checked `==` canonical source, not ancestor containment | **PASS (fixed + tested)** | `d987c2d` |
| `#26` | Minor | `scripts/install.sh` + `install.ps1` | Standalone installs omitted `LICENSE` and `THIRD-PARTY-NOTICES.md` | **PASS (fixed + tested, 11 files)** | `d987c2d` |
| `#27` | Minor | `scripts/sync-platforms.py:66` | `os.walk` ignored unreadable subdirs | **PASS (fixed + tested)** | `d987c2d` |
| `#29` | Minor | `tests/check_outputs.py` | Soft-wrapped lines split independently | **PASS (fixed + `r22`)** | `57eaae3` |
| `#30` | Minor | `README.md:94` | `"are likely caused"` strengthened input uncertainty | **PASS (fixed → `"may be caused"`)** | `e2ae863` |
| `#31` | Minor | `research/stage8-report.md:82` | `"Optionally run"` conflicted with stable `v1.0.0` gating | **PASS (fixed)** | `e2ae863` |
| `#32` | Minor | `scripts/validate.sh:250` | `strip_quotes` accepted unterminated quotes and invalid escapes | **PASS (fixed + tested)** | `d987c2d` |
| `#33`–`#36` | Minor | `tests/check_outputs.py` | Fences, short/multiline/apostrophe quotes, signed ranges, abbr boundaries | **PASS (fixed + `r19`, `r23`–`r25`)** | `57eaae3` |
| `#8`–`#15` | Minor | `.agents/skills/ste-humanizer/` | Example sentiment, unstated claims, Dockerfile order, `may` modal, informal history, invented reproduction, unknown actor passive | **PASS (fixed + synced)** | `1e3ac0e` |
| `#16`, `#20`, `#21` | Minor | `SKILL.md` + `mode-selection.md` | Hybrid rule unreachable, bare keyword false triggers, hybrid vs sticky override | **PASS (fixed + synced)** | `1e3ac0e` |
| `#17`–`#19` | Minor | `source-traceability.md` | Dest col check, duplicate IDs, `assert` under `python3 -O` | **PASS (fixed + `-O` tested)** | `1e3ac0e` |
| `#37` | Minor | `asd-ste100.md:22` + `evaluation-cases.md:54` | Distinct host vs process forced into one alias | **PASS (fixed + synced)** | `1e3ac0e`, `57eaae3` |
| `#38` | Minor | `evaluation-cases.md:667` | `EXP-S13` flipped `"notwithstanding"` maintenance clause | **PASS (fixed)** | `57eaae3` |
| `#39` | Minor | `regression-tests.md:21` | Unescaped `|` inside `REG-11` command table cell | **PASS (fixed)** | `57eaae3` |

*(Noted as lower-priority follow-up: `#22` / `#23` minor wording in `installation/antigravity.md` and `installation/cursor.md`, and platform-specific reference table inside internal `references/mode-selection.md:80-85`.)*

---

## 5. Public Positioning Audit & Metadata Changes

| Surface | Status | Result |
| --- | :---: | --- |
| GitHub repository description | **PASS** | Updated to neutral skill-only description |
| PR #2 title & body | **PASS** | Removed `4-platform`; aligned to Stage 8.2 & `HOLD` |
| `README.md` | **PASS** | `0` named platform/agent/editor/compatibility claims; verified badges & metrics (`90` L, `1,194` w, `8,897` B; bundle `120,826` B) |
| `SKILL.md` | **PASS** | Removed `"cross-platform "` on line 86; synced to `.claude/` and `.cursor/` |
| `CHANGELOG.md` | **PASS** | Neutralized lines `27`, `29`, `52–55`, `66`; fixed `source-traceability.md` line count (`251`) |
| Internal/historical files (`installation/*.md`, `research/*.md`, `tests/*.md`, `THIRD-PARTY-NOTICES.md`) | **PASS** | Technical evidence and MIT attribution preserved intact |

---

## 6. Runtime, Validation, Security, and CI Results

| Check | Environment | Status | Result |
| --- | --- | :---: | --- |
| `bash scripts/validate.sh` | Linux VM + `ubuntu-latest` CI | **PASS** | `PASS=16 WARN=0 FAIL=0 SKIP=1` (`70` files scanned; `skills-ref` absent on `PATH`) |
| `python3 scripts/sync-platforms.py --check` | Linux VM + `ubuntu-latest` CI | **PASS** | `9` regular files each, SHA-256 verified |
| `python3 tests/check_outputs.py --self-test` | Linux VM + `ubuntu-latest` CI | **PASS** | `88/88` assertions passed (`r1`–`r25`) |
| `bash scripts/install.sh --platform all --dry-run` | Linux VM + `ubuntu-latest` CI | **PASS** | `exit 0` |
| `sync-platforms.py` collision / hard-link / `onerror` tests | Linux VM | **PASS** | All 4 assertions passed |
| `install.sh` standalone 11-file + idempotency + ancestor uninstall guard | Linux VM | **PASS** | All 3 assertions passed |
| `validate.sh` `strip_quotes` invalid/unterminated tests | Linux VM | **PASS** | All rejected with `ValueError` |
| `source-traceability.md` gate script under `python3 -O` | Linux VM | **PASS** | `asd-ste100-plugin`: `C_adj=97.56%`, `C_wt=97.96%`; `humanizer`: `C_adj=100.0%`, `C_wt=100.0%`; `EX-UNMAPPED=0` |
| **`scripts/install.ps1` runtime suite (dry-run, 11-file install, idempotency, `-Update`, `${dest}?`, nested junction refusal, `-Uninstall`)** | **`windows-latest` CI (`powershell` 5.1)** | **PASS** | Run [`52610834867`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52610834867) job `162800338863` (`18s`) |
| **`scripts/install.ps1` runtime suite (same 7 checks)** | **`windows-latest` CI (`pwsh` 7+)** | **PASS** | Run [`52610834867`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52610834867) job `162800338255` (`23s`) |
| `git diff --check` | Linux VM | **PASS** | `exit 0` |
| Native external host CLI activation & functional tests | Build VM | **BLOCKED** | Target host binaries absent on build VM |
| Cross-vendor LLM judge evaluation | Build VM | **BLOCKED** | No second-provider API keys or local servers on build VM |
| Human spot-check calibration | Build VM | **NOT RUN** | No human rater available |
| Full 42-case (`36` core + `EXP-S13`–`H13`) LLM rerun post-Stage-8/8.2 edits | Build VM | **NOT RUN** | Stage 7 baseline (`35/36`, `4.92`) + Stage 8 targeted `TC-S01` re-run retained |

*(Note: CI run `52610455189` on `e2ae863` failed workflow compilation because `shell: ${{ matrix.shell }}` is disallowed in GitHub Actions; fixed immediately in `08a95bd` and verified green in run `52610834867`.)*

---

## 7. Security Summary

- **0 HIGH, 0 MEDIUM** open findings.
- Verified effective protections: symlink traversal (`M1`/`M2`/`REG-13`), nested junction/reparse-point refusal on PS 5.1 & 7+ (CI-verified), hard-link atomic replacement, ancestor-of-canonical uninstall/update guard (`#25`), standalone `LICENSE` & `THIRD-PARTY-NOTICES.md` inclusion (`#26`), secret scan clean (`70` files), zero runtime dependencies, zero telemetry.
- Minor open LOW note: `L3` local VM paths/UUIDs in `8` historical `research/*.md` files only (zero in shipped skill, `installation/`, `tests/`, `scripts/`, or root docs).

---

## 8. Remaining Blockers

1. Native runtime activation & functional testing in external host CLIs (`BLOCKED` on build VM).
2. Distinct cross-vendor LLM judge evaluation (`BLOCKED`) and human spot-check calibration (`NOT RUN`).
3. Full 42-case (`36` core + `EXP-S13`–`H13`) LLM rerun after Stage 8/8.2 skill edits (`NOT RUN`).
4. Minor optional cleanup: `L3` historical local paths, `installation/{antigravity,cursor}.md` `#22`/`#23` notes, and pinning GitHub Actions `@v4`/`@v5` tags to commit SHAs (note Node.js 20 deprecation annotation from GitHub runners).

---

## 9. Final Release Recommendation

**`HOLD`.** Do **not** merge PR #2 and do **not** create a `v1.0.0` release tag yet.

Linux validation, mirror sync, output checking (`88/88`), and **both Windows PowerShell 5.1 and PowerShell 7+ installer runtime tests** now pass in CI. However, native host-CLI activation/behavior tests, cross-vendor/human evaluation calibration, and a full post-edit 42-case LLM rerun remain `BLOCKED` / `NOT RUN`. Keep PR #2 open until those blockers are executed or explicitly waived for a pre-release.
