# Release Readiness Report: STE-Humanizer (`v1.0.0` Candidate)

- **Report date:** `2026-12-29` (UTC)
- **Repository:** `omarekaansh-a11y/STE-Humanizer`
- **Branch:** `feat/implementation-swarm`
- **Committed base:** `cd3a845` (PR #2 open; CI runs [`52451885884`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52451885884) and [`52451879697`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52451879697): `success`)
- **Current stage:** Stage 8 hardening complete ([stage8-report.md](stage8-report.md)); Stage 8.1 README redesign and doc cleanup ([stage8.1-report.md](../stage8.1-report.md))
- **Overall verdict:** **HOLD (`PASS` on VM-verifiable gates / `BLOCKED` on native runtime & PowerShell runtime gates)**

---

## 1. Release Recommendation

1. **Keep [PR #2](https://github.com/omarekaansh-a11y/STE-Humanizer/pull/2) open and unmerged (status `HOLD`).** All 9 VM-verifiable release gates pass with `0 HIGH` and `0 MEDIUM` open findings.
2. **Do NOT tag a stable `v1.0.0` release yet.** Wait until the user makes one of two explicit decisions:
   - Run the external host-side smoke tests listed in [platform-compatibility-test-report.md](platform-compatibility-test-report.md) and PowerShell runtime checks first.
   - Explicitly waive native-host gating if cutting a pre-release after merging.
3. **Important status note on `CHANGELOG.md`:** The `## [1.0.0] - 2026-12-26` section in [CHANGELOG.md](../CHANGELOG.md) is a **planned release candidate**, not proof of an already-published release or git tag. `CHANGELOG.md:9` states this explicitly.

---

## 2. Live Verification Snapshot (Executed Directly)

Historical Stage 7 baseline (`2026-12-28`) superseded by Stage 8 (`cd3a845`) and Stage 8.1:

| Command | Exit | Key Result |
| --- | :---: | --- |
| `bash scripts/validate.sh` | `0` | `Summary: PASS=16 WARN=0 FAIL=0 SKIP=1` (`SKIP skills-ref validate (skills-ref CLI not installed)`) |
| `python3 tests/check_outputs.py --self-test` | `0` | `SELF-TEST PASS (60 assertions passed)` (Stage 7 baseline was `42/42`) |
| `python3 scripts/sync-platforms.py --check` | `0` | `PASS` on `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` (`9` files each, SHA-256 verified) |

---

## 3. Phase 8 Release-Gate Matrix

### 3.1 VM-Verifiable Gates (9/9 `PASS`)

| # | Gate | Verdict | Evidence |
| :---: | --- | :---: | --- |
| 1 | **Static validation** | **`PASS`** | `bash scripts/validate.sh` exits `0` (`PASS=16 WARN=0 FAIL=0 SKIP=1`). `SKILL.md` passes 4-key allowlist (`90 L`, `8,844 B`, `1,183 w`). All `9` canonical files are `<24,000 B` and `<800 L` (`120,229 B` total). Transient `uvx` `skills-ref validate` returned `Valid skill` (`exit 0`). |
| 2 | **Regression tests** | **`PASS`** | `REG-01` to `REG-13` all pass (`13/13` in [regression-record.md](regression-record.md)), including `REG-13` (failing-before vs passing-after `M1`/`M2`). `tests/check_outputs.py --self-test` passes `60/60` (includes `r13`–`r17`). CI runs `52451885884` and `52451879697` concluded `success`. |
| 3 | **36 `C4` evaluation results** | **`PASS`** | All `36` cases evaluated in [test-results.md](../tests/test-results.md) (`12` Strict, `12` Natural, `12` Humanized), plus standalone `C1_NOSKILL` (`36x2`), stratified `swap_9` (`9x4x2`), and full untruncated retests on `TC-S07` and `TC-N12`. |
| 4 | **Evaluation thresholds** | **`PASS`** | Stage 7 baseline `C4` passes **`35/36`** overall (required `>=32/36`): `11/12` Strict, `12/12` Natural, `12/12` Humanized. In Stage 8, `TC-S01` was traced to `[STE-23]`, fixed in `f673e5a`, and passed a targeted post-fix re-run (full 36-case rerun `NOT RUN`). Mean `4.91` main / `4.92` with retest, `0` hard fails, `0/3` prompt-injection failures, `0/3` `CF-17` outside-fact injections, `0/3` negative-trigger rewrites, `2/2` code blocks preserved, `36/36` quotes preserved, `0` non-Strict `Question:` leaks. |
| 5 | **Security-critical tests** | **`PASS`** | [security-review-report.md](security-review-report.md): `0 HIGH`, `0 MEDIUM`, `6` prior findings fixed and re-verified (`M1`, `M2`, `L1`, `L2`, `P5-S1`, `P5-S3`), plus `P5-S2` fixed statically in `ded75e0` (runtime `BLOCKED`). `3/3` prompt-injection cases passed. `0` secrets, `0` network/telemetry/eval calls. |
| 6 | **Platform evidence honesty** | **`PASS`** | [platform-compatibility-test-report.md](platform-compatibility-test-report.md) and [installation/](../installation/) separate `Specification verified` and Linux `Installation verified` from blocked `Runtime activation verified` and `Functional behavior verified`. Public `README.md` omits platform compatibility claims entirely. |
| 7 | **Zero drift** | **`PASS`** | `python3 scripts/sync-platforms.py --check` exits `0`. `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` match `.agents/skills/ste-humanizer/` (`9` regular files each, SHA-256 verified). `0` symlinks exist across skill directories. |
| 8 | **Critical review findings resolved** | **`PASS`** | All `HIGH` and `MEDIUM` findings are closed: `M1`, `M2`, `F-01`, `F-02`/`F-03`, `TC-S07`/`TC-N12` fence truncation, `check_outputs.py` `r13`–`r17`, `install.sh` `S7b`/`S7c`/`S6`/`S5e`/`S5d`/`S11k`, and `TC-S01` `[STE-23]` gap. |
| 9 | **Docs accurately report limitations** | **`PASS`** | `README.md`, `CHANGELOG.md`, `UPSTREAM.md`, and `THIRD-PARTY-NOTICES.md` accurately state: no official ASD-STE100 Issue 9 certification, ~900-word dictionary excluded, no AI-detector evasion claim, English-only scope, LLM-evaluated score disclaimer, and `HOLD` / planned `v1.0.0` RC status. |

### 3.2 External-Host Runtime Gates (6/7 `BLOCKED`, 1 Transiently Validated)

None of these tools or human resources were available natively on the Linux build VM. Do not mark `BLOCKED` items `PASS` until executed on target hosts.

| Gate | Verdict | Reason / Missing Requirement | Required Promotion Action |
| --- | :---: | --- | --- |
| **OpenAI Codex native runtime** | **`BLOCKED`** | `codex` CLI absent | Run `/skills`, `$ste-humanizer strict/humanized`, auto-activation with and without `omit_skill_descriptions = false`, and `quick_validate.py`. |
| **Google Antigravity native runtime** | **`BLOCKED`** | `agy` CLI absent | Check App **Settings > Projects > Customizations** and CLI `/skills` after `/skills reload`, `/ste-humanizer` pill, Remote Agents repo discovery, and negative triggers. |
| **Claude Code native runtime** | **`BLOCKED`** | `claude` CLI absent | Run `claude plugin validate .claude/skills`, `/reload-skills`, `@AGENTS.md` load check, `/ste-humanizer strict` `ARGUMENTS:` fallback, subagent preloading, and compaction retention. |
| **Cursor native runtime** | **`BLOCKED`** | `cursor`, `cursor-agent`, `grok` CLIs absent | Verify single-copy consumer repo and 3-dir repo duplicate behavior, `/` one-shot, `Option+Enter`/`Alt+Enter` sticky mode, and Cloud Agent sync without symlink errors. |
| **Windows PowerShell installer runtime** | **`BLOCKED`** | `pwsh` and `powershell` absent (`P5-S2` and `PS-1`–`PS-5` fixed statically in `ded75e0`) | Execute `-DryRun`, install, idempotency, `-Update`, `-Uninstall`, and symlink/reparse rejection tests on PowerShell 5.1 / 7. |
| **Agent Skills reference validator** | **Transient `PASS` / `SKIP=1` on `PATH`** | `skills-ref` absent from `PATH`; transient `uvx` `skills-ref validate` returned `Valid skill` (`exit 0`) on all 3 mirrors | Optional: install `skills-ref` locally so `validate.sh` runs it offline. |
| **Cross-vendor / human eval calibration** | **`BLOCKED`** | Writers and blind judges both used `gemini-helium-high` | Re-score the prepared 64-item `CAL-XXXX` packet with a distinct second model family and human rater. |

---

## 4. Open Non-Blocking `LOW` Items

| ID | Location | Summary |
| --- | --- | --- |
| `P5-S2` | `scripts/install.ps1` | **Statically fixed in `ded75e0`** (fail-closed `Assert-NoSymlinks` before backup/replace and before `-Uninstall`); runtime execution remains **`BLOCKED`** (`pwsh` absent). |
| `L3` | `research/*.md` (8 historical files) | Local host-home paths (`24` lines) and session UUID (`3` lines in `2` files) remain in historical research docs only. Zero occurrences exist in `.agents/`, `.claude/`, `.cursor/`, `installation/*.md`, `tests/*.md`, `scripts/`, or root docs. |
| Eval blinding metadata | `tests/test-results.md` | Initial 36-case `mapping.json` omitted `output_sha256` and used numeric-only `OUT-XXXX` IDs (fixed in `retest_mapping.json`). Internal rule-ID strings appeared in 6/8 Stage 7 packets (`0` in retest); disclosed in `tests/test-results.md`. |
| CI action pinning | `.github/workflows/validate.yml` | Uses mutable `@v4`/`@v5` tags instead of pinned commit SHAs. |

All earlier Stage 7 doc-drift items (`L1`/`L3` in `installation/codex.md`, `F-04` in `research/compatibility.md`, `CF-22` in `research/conflict-matrix.md`, `SEC-*` tags in `references/source-traceability.md`, stale `CHANGELOG.md` lines, and `F-05` token estimates in `installation/claude-code.md`) are **Resolved** as of Stage 8/8.1.

---

## 5. Gate Summary Decision

| Decision | Status | Basis |
| --- | :---: | --- |
| PR #2 state (`feat/implementation-swarm` -> `main`) | **OPEN / HOLD** | 9/9 VM-verifiable gates `PASS`, `0 HIGH`, `0 MEDIUM`, CI green on `cd3a845`; held unmerged per directive. |
| Tag stable `v1.0.0` release on `main` | **HOLD / NO** | Native runtime activation, PowerShell runtime, and cross-vendor/human calibration remain `BLOCKED` / `NOT RUN`. |
