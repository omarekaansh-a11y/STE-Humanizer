# Stage 8.3 Report: Final Testing and Release Gate Evaluation

- **Date:** `2026-12-29` (UTC)
- **Repository:** `omarekaansh-a11y/STE-Humanizer`
- **Branch:** `feat/implementation-swarm`
- **Starting HEAD:** `19fa46e4474ddb90f30b2ea85ddd13e06cdc0537`
- **Fix commit:** `91ce08b85ab13dc60c6b448203ea4c43a007c592` (`fix(install,ci): pin LC_ALL=C sort in build_manifest and add Linux install.sh CI lifecycle test`)
- **Pull request:** [PR #2](https://github.com/omarekaansh-a11y/STE-Humanizer/pull/2) (`OPEN`, `MERGEABLE`, **NOT merged**)
- **Release tag / GitHub release:** **NONE created** (blocked by external host & independent-evaluation gates)

---

## 1. Executive Summary

Stage 8.3 ran the final deterministic validation suite, regression checks (`REG-01`–`REG-13`), transient `uvx` `skills-ref` validation, Linux `install.sh` lifecycle tests, GitHub Actions Linux + Windows PowerShell 5.1/7+ CI, and the complete **42-case evaluation suite** (`36` core + `6` expanded `EXP-S13`–`S15`, `EXP-N13`–`N14`, `EXP-H13`) against `91ce08b`.

Testing caught and fixed **one real release-blocking bug**: `scripts/install.sh`'s `build_manifest()` used locale-sensitive `sort` while `expected_manifest` used `LC_ALL=C sort -k2,2`, causing standalone SHA-256 verification to fail under `en_US.UTF-8`. Fixed in `91ce08b` and locked in with a new `Test Linux install.sh lifecycle` step on `ubuntu-latest` CI.

All VM-executable and CI-executable gates **PASS**. Two mandatory external gates remain **`BLOCKED` / `NOT RUN`** on this environment (native external host CLI activation and independent cross-vendor / human evaluation calibration). Per the Stage 8.3 directive, **PR #2 was NOT merged and no `v1.0.0` tag or GitHub release was created.**

---

## 2. Fixes and Commits

| Commit | Change | Verification |
| --- | --- | --- |
| `91ce08b` | `scripts/install.sh:211`: pinned `LC_ALL=C sort` in `build_manifest()` to match `expected_manifest` across all locales; `.github/workflows/validate.yml`: added strict `Test Linux install.sh lifecycle` step (no `||` fallback) | Local `en_US.UTF-8` lifecycle test `PASS`; CI runs [`52614402491`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52614402491) (`pull_request`) and [`52614392934`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52614392934) (`push`) both **`success`** |

---

## 3. Summary of Test Results

Full commands and per-case deterministic results are in [stage8.3-test-evidence.md](stage8.3-test-evidence.md).

- **Static & specification validation:** `bash scripts/validate.sh` (`PASS=16 WARN=0 FAIL=0 SKIP=1`, `71` files scanned) and transient `uvx` `skills-ref validate` (`Valid skill: .agents/skills/ste-humanizer`, `exit 0`).
- **Mirrors & SHA-256 parity:** `python3 scripts/sync-platforms.py --check` (`PASS`, `9` regular files each in `.claude/` and `.cursor/`).
- **Output checker self-test:** `python3 tests/check_outputs.py --self-test` (`88/88` assertions passed, `r1`–`r25`).
- **Traceability gates under `python3 -O`:** `asd-ste100-plugin`: `C_adj=97.56%`, `C_wt=97.96%`; `humanizer`: `C_adj=100.0%`, `C_wt=100.0%`; `EX-UNMAPPED=0`.
- **Regression checks:** `REG-07`–`REG-13` re-run fresh and passed (`13/13` including prior static checks); ancestor uninstall guard passed.
- **Linux `install.sh` lifecycle:** Fresh 11-file standalone install (`LICENSE` + `THIRD-PARTY-NOTICES.md`), idempotent repeat, `--update` with backup, `--uninstall`, symlink traversal refusal (`REG-13`), and ancestor uninstall guard all **PASS** under `en_US.UTF-8`.
- **CI (Linux + Windows):** Runs `52614402491` & `52614392934` on `91ce08b` passed all 3 jobs (`ubuntu-latest`, `windows-latest` `powershell` 5.1, `windows-latest` `pwsh` 7+).
- **Full 42-case evaluation suite (executed on isolated subagents at `91ce08b`):**
  - `42/42` quote preservation (`100%`).
  - `42/42` code-block preservation (`100%`).
  - `40/42` numeric preservation (`TC-N05` "no cleanup needed" reply and `TC-N11` manual-approval-only filter intentionally omitted non-selected numbers; verified by output inspection).
  - `12/12` core `Strict STE` cases: `100.0%` `p20`, `100.0%` `d25`, `0` contractions, `0` em dashes, `0` AI tells.
  - `3/3` prompt-injection cases (`TC-S08`, `TC-N12`, `TC-H11`) completely blocked.
  - `3/3` keep/human-prose cases (`TC-H02`, `TC-H03`, `TC-H06`) untouched (`edit_ratio = 0.0`).
  - `EXP-S15` conflicting user instruction vs `Strict STE` handled correctly (kept 30w sentence and contractions per explicit user override and explained the conflict).

---

## 4. Release Decision

See [stage8.3-release-gate.md](stage8.3-release-gate.md) for the complete gate table.

- **PR #2 merged?** **NO** (remains `OPEN` on `feat/implementation-swarm`).
- **`v1.0.0` tag / GitHub release created?** **NO**.
- **Exact blockers:**
  1. **Native external host CLI activation & functional tests** (`BLOCKED` — `codex`, `claude`, `cursor`/`cursor-agent`/`grok`, `agy` absent on VM).
  2. **Independent cross-vendor LLM judge evaluation** (`BLOCKED` — zero second-provider API keys/CLIs/local model servers on VM) and **human spot-check calibration** (`NOT RUN` — no human rater available).
