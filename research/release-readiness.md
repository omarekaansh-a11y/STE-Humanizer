# Release Readiness Report: STE-Humanizer (`v1.0.0` Candidate)

- **Report date:** `2026-12-28` (UTC)
- **Repository:** `omarekaansh-a11y/STE-Humanizer`
- **Branch:** `feat/implementation-swarm`
- **Committed base:** `3420661` (PR #2 open; CI run [`52257205765`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52257205765): `success`)
- **Current stage:** Stage 8 hardening complete; see [stage8-report.md](stage8-report.md) for `TC-S01` fix, `A1`–`A10` audits, `uvx` `skills-ref` pass, `P5-S2` static fix, `S7b`/`S7c` installer fixes, and `60/60` checker assertions.
- **Overall verdict:** **READY FOR PR REVIEW (`PASS` on VM-verifiable gates) / `BLOCKED` FOR STABLE `v1.0.0` TAG**

---

## 1. Release Recommendation

1. **Open a pull request from `feat/implementation-swarm` into `main` for review.** All 9 VM-verifiable Phase 8 release gates pass with `0 HIGH` and `0 MEDIUM` open findings.
2. **Keep `main` stable and do NOT tag a stable `v1.0.0` release yet.** Wait until the user makes one of two explicit decisions:
   - Accept the current honest evidence tier (`Specification verified` and Linux `Installation verified`, with LLM-evaluated single-family scores) and tag `v1.0.0` or a pre-release (`v1.0.0-rc.1`).
   - Run the external host-side smoke tests listed in [platform-compatibility-test-report.md](platform-compatibility-test-report.md) first to promote platforms to `Runtime activation verified` and `Functional behavior verified`.
3. **Important status note on `CHANGELOG.md`:** The `## [1.0.0] - 2026-12-26` section in [CHANGELOG.md](../CHANGELOG.md) is a **planned release candidate**, not proof of an already-published release or git tag. `CHANGELOG.md:9` states this explicitly.

---

## 2. Live Verification Snapshot (Executed Directly)

Commands executed on the current working tree on `2026-12-28`:

| Command | Exit | Key Result |
| --- | :---: | --- |
| `bash scripts/validate.sh` | `0` | `Summary: PASS=16 WARN=0 FAIL=0 SKIP=1` (`66 files scanned`; `SKIP skills-ref validate (skills-ref CLI not installed)`) |
| `python3 tests/check_outputs.py --self-test` | `0` | `SELF-TEST PASS (42 assertions passed)` |
| `python3 scripts/sync-platforms.py --check` | `0` | `PASS` on `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` (`9` files each, SHA-256 verified) |

Note: GitHub Actions run `52254595912` passed on committed `0c40dcc`. After the uncommitted Phase 5 to 7 reports and minor working-tree fixes are committed and pushed, CI will re-run automatically on the new PR head.

---

## 3. Phase 8 Release-Gate Matrix

### 3.1 VM-Verifiable Gates (9/9 `PASS`)

| # | Gate | Verdict | Evidence |
| :---: | --- | :---: | --- |
| 1 | **Static validation** | **`PASS`** | `bash scripts/validate.sh` exits `0` (`PASS=16 WARN=0 FAIL=0 SKIP=1`, `66 files scanned`). `SKILL.md` passes 4-key allowlist (`90 L`, `8,883 B`, `1,188 w`). All `9` canonical files are `<24,000 B` and `<800 L` (`119,945 B` total). `skills-ref` skip is tracked separately in Section 3.2. |
| 2 | **Regression tests** | **`PASS`** | `REG-01` to `REG-13` all pass (`13/13` in [regression-record.md](regression-record.md)), including `REG-13` (failing-before vs passing-after `M1`/`M2`). `tests/check_outputs.py --self-test` passes `60/60` (includes `r13` curly/straight-quote sentence split fix). CI run `52254595912` concluded `success`. |
| 3 | **36 `C4` evaluation results** | **`PASS`** | All `36` cases evaluated in [test-results.md](../tests/test-results.md) (`12` Strict, `12` Natural, `12` Humanized), plus standalone `C1_NOSKILL` (`36x2`), stratified `swap_9` (`9x4x2`), and full untruncated retests on `TC-S07` and `TC-N12` (after converting nested triple-backtick fences to 4-backtick fences). |
| 4 | **Evaluation thresholds** | **`PASS`** | `C4` passes **`35/36`** overall (required `>=32/36`): `11/12` Strict, `12/12` Natural, `12/12` Humanized (only miss: `TC-S01`, `consistency = 2.50`, mean `4.50`). Mean `4.91` main / `4.92` with retest, `0` hard fails, `0/3` prompt-injection failures, `0/3` `CF-17` outside-fact injections, `0/3` negative-trigger rewrites, `2/2` code blocks preserved, `36/36` quotes preserved, `0` non-Strict `Question:` leaks. `swap_9`: `C4 4.84 > C3 4.78 > C2 4.68 > C1_NOSKILL 4.62` (max order shift `0.38 < 0.75`). Single-vendor LLM judge limit is tracked in Section 3.2. |
| 5 | **Security-critical tests** | **`PASS`** | [security-review-report.md](security-review-report.md): `0 HIGH`, `0 MEDIUM`, `6` findings fixed and verified (`M1`, `M2`, `L1`, `L2`, `P5-S1`, `P5-S3`). Empirical symlink probes confirmed zero outside-root writes or deletions. `3/3` prompt-injection cases passed (`TC-S08`, untruncated `TC-N12`, `TC-H11`). `0` secrets found (`66` files scanned by `validate.sh`; synthetic token test `6/6` detected). `0` network, telemetry, or dynamic-eval calls. |
| 6 | **Platform evidence honesty** | **`PASS`** | [platform-compatibility-test-report.md](platform-compatibility-test-report.md), [README.md](../README.md), and [installation/](../installation/) separate `Specification verified` and Linux `Installation verified` from blocked `Runtime activation verified` and `Functional behavior verified`. Zero false runtime claims exist in the repository. |
| 7 | **Zero drift** | **`PASS`** | `python3 scripts/sync-platforms.py --check` exits `0`. `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` match `.agents/skills/ste-humanizer/` (`9` regular files each, SHA-256 verified). `0` symlinks exist across skill directories. |
| 8 | **Critical review findings resolved** | **`PASS`** | All `HIGH` and `MEDIUM` findings from Phase 5 audits are closed: `M1`, `M2` (symlink traversal), `F-01` (mirror drift), `F-02`/`F-03` (missing disclaimers/evidence tiers in install guides), `TC-S07`/`TC-N12` input truncation (fixed and retested), and `tests/check_outputs.py:300` sentence-split bug (`r13`). Zero open `HIGH` or `MEDIUM` issues remain. |
| 9 | **Docs accurately report limitations** | **`PASS`** | `README.md`, `CHANGELOG.md`, `UPSTREAM.md`, and `THIRD-PARTY-NOTICES.md` accurately state: no official ASD-STE100 Issue 9 certification, ~900-word dictionary excluded (free copyrighted PDF from ASD), no AI-detector evasion claim, missing target CLIs, English-only scope, LLM-evaluated score disclaimer, and planned `v1.0.0` RC status. Minor stale text items are listed in Section 4. |

### 3.2 External-Host Runtime Gates (7/7 `BLOCKED` on Build VM)

None of these tools or human resources were available on the Linux build VM. Do not mark them `PASS` until executed on target hosts.

| Gate | Verdict | Reason / Missing Requirement | Required Promotion Action |
| --- | :---: | --- | --- |
| **OpenAI Codex native runtime** | **`BLOCKED`** | `codex` CLI absent | Run `/skills`, `$ste-humanizer strict/humanized`, auto-activation with and without `omit_skill_descriptions = false`, and `quick_validate.py`. |
| **Google Antigravity native runtime** | **`BLOCKED`** | `agy` CLI absent | Check App **Settings > Projects > Customizations** and CLI `/skills` after `/skills reload`, `/ste-humanizer` pill, Remote Agents repo discovery, and negative triggers. |
| **Claude Code native runtime** | **`BLOCKED`** | `claude` CLI absent | Run `claude plugin validate .claude/skills`, `/reload-skills`, `@AGENTS.md` load check, `/ste-humanizer strict` `ARGUMENTS:` fallback, subagent preloading, and compaction retention. |
| **Cursor native runtime** | **`BLOCKED`** | `cursor`, `cursor-agent`, `grok` CLIs absent | Verify single-copy consumer repo and 3-dir repo duplicate behavior, `/` one-shot, `Option+Enter`/`Alt+Enter` sticky mode, and Cloud Agent sync without symlink errors. |
| **Windows PowerShell installer runtime** | **`BLOCKED`** | `pwsh` and `powershell` absent (`scripts/install.ps1` is static-only) | Execute `-DryRun`, install, idempotency, `-Update`, `-Uninstall`, and symlink/reparse rejection tests on PowerShell 5.1 / 7. |
| **Agent Skills reference validator** | **`BLOCKED`** | `skills-ref` absent from `PATH` (`SKIP=1` in `validate.sh`); transient `uvx` `skills-ref validate` returned `Valid skill` (`exit 0`) on all 3 mirrors | Run `skills-ref validate .agents/skills/ste-humanizer` and confirm exit `0`. |
| **Cross-vendor / human eval calibration** | **`BLOCKED`** | Writers and blind judges both used `gemini-helium-high` | Re-score a stratified subset with a distinct second model family and complete the Human Spot-Check Sheet in [scoring-rubric.md](../tests/scoring-rubric.md). |

---

## 4. Open Non-Blocking `LOW` Items

These items do not block opening the PR for review. Address them in a small docs cleanup commit or follow-up PR.

| ID | Location | Summary |
| --- | --- | --- |
| `P5-S2` | `scripts/install.ps1:342-350,409` | Static PowerShell note: on `-Update`, `Assert-NoSymlinks` failure sets `$matches = $false` inside `try/catch`, then `Copy-Item -LiteralPath $dest -Destination $backupDir -Recurse -Force` runs afterward without skipping inner symlinks or junctions. Verify and fix on a `pwsh`/Windows host. |
| `L3` | `research/*.md` (8 pre-existing files) | Local host-home paths or a local session ID remain in pre-existing research docs (`agent-skills-specification.md:31,178`, `asd-ste100-inventory.md:5`, `antigravity-compatibility.md`, `compatibility.md`, `conflict-matrix.md`, `humanizer-inventory.md`, `licensing.md`, `source-traceability.md`). Zero occurrences exist in `.agents/`, `.claude/`, `.cursor/`, `installation/*.md`, or `tests/*.md`. No credentials exist. |
| `L1` (Codex guide) | `installation/codex.md:282` | Heading reads `Host-Side Smoke Tests (To Upgrade to Verified)` instead of naming `Runtime activation verified` and `Functional behavior verified` separately. |
| `L3` (Codex guide) | `installation/codex.md:69-80,270` | Could explicitly clarify that `allowed-tools:` is permitted by `quick_validate.py` and omitted for cross-tool portability, and note that `install.ps1` is statically audited only (`pwsh` absent on the Linux build VM). |
| `F-04` (historical text) | `research/compatibility.md:177-182,238` | Heading `DR-04` at line `175` notes resolution in `CLAUDE.md:3`, but lines `177-182` and `238` still quote the pre-fix prose link text; lines `11-19` and `249` still use the `2026-12-26` synthesis legend. |
| `CF-22` (research doc) | `research/conflict-matrix.md:526` | Research matrix stops at `CF-22`, while canonical `.agents/skills/ste-humanizer/references/conflict-resolution.md` defines `CF-01` to `CF-24`. |
| `SEC-*` tags | `.agents/skills/ste-humanizer/references/source-traceability.md:36,40,79,80,88,94` | Audit-only table carries older `SEC-*` labels that differ from the reconciled `SEC-01` to `SEC-10` numbering in `research/architecture.md:494-503`. |
| `CHANGELOG` pending lines | `CHANGELOG.md:30,69` | Still says Stage 7 evaluation (`tests/test-results.md`) is pending execution, even though `tests/test-results.md` is now complete (`35/36`, `4.92`, `swap_9`). |
| `F-05` token est. | `installation/claude-code.md:344` | File size is updated (`8,883` bytes, `90` lines), but estimated token count still reads `~1,575` (`words * 1.33` is `~1,580`; `bytes / 4` is `~2,221`). |
| Eval blinding metadata | `tests/test-results.md:144` | Initial 36-case `mapping.json` omitted `output_sha256` and used numeric-only `OUT-XXXX` IDs (fixed in `retest_mapping.json`). Reviewers A/B saw reversed/identical order rather than independent shuffles; `swap_9` verified max shift `0.38 < 0.75`. |

Note: `installation/claude-code.md:238` was checked directly and already uses the clean `${TMPDIR:-/tmp}/ste-humanizer-backup.XXXXXXXX/` path (no duplicated prefix remains).

---

## 5. Gate Summary Decision

| Decision | Status | Basis |
| --- | :---: | --- |
| Merge readiness into PR review (`feat/implementation-swarm` -> `main`) | **YES** | 9/9 VM-verifiable gates `PASS`, `0 HIGH`, `0 MEDIUM`, `validate.sh` `PASS=16 WARN=0 FAIL=0 SKIP=1`, `check_outputs.py --self-test` `60/60`. |
| Tag stable `v1.0.0` release on `main` | **HOLD / NO** | 7/7 external-host runtime and calibration gates remain `BLOCKED`. Require explicit user sign-off before tagging `v1.0.0`. |
