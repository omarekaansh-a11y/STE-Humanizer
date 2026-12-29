# Stage 8.3 Release Gate

- **Evaluation date:** `2026-12-29` (UTC)
- **Branch / commit:** `feat/implementation-swarm` (`91ce08b85ab13dc60c6b448203ea4c43a007c592`)
- **PR #2:** [OPEN / MERGEABLE](https://github.com/omarekaansh-a11y/STE-Humanizer/pull/2) (**NOT merged**)
- **Release decision:** **`HOLD` (DO NOT MERGE / DO NOT TAG `v1.0.0`)**

## Gate Matrix

| # | Gate | Required State | Actual State | Result |
| :---: | --- | --- | --- | :---: |
| 1 | Static repository validation (`scripts/validate.sh`) | All executable checks pass | `PASS=16 WARN=0 FAIL=0 SKIP=1` (`71` files) | **PASS** |
| 2 | Official `skills-ref` schema validation | Valid skill | `Valid skill: .agents/skills/ste-humanizer` (transient `uvx`, `exit 0`) | **PASS** |
| 3 | Generated mirror sync & SHA-256 parity | Zero drift | `9` regular files each, SHA-256 verified | **PASS** |
| 4 | Deterministic output checker (`check_outputs.py`) | All assertions pass | `88/88` assertions (`r1`–`r25`) | **PASS** |
| 5 | Source traceability & coverage (`python3 -O`) | `>=90%` each, `0` unmapped | `asd-ste100-plugin` `97.56%/97.96%`, `humanizer` `100.0%/100.0%`, `unmapped=0` | **PASS** |
| 6 | Regression suite (`REG-01`–`REG-13`) | All pass | `13/13` verified | **PASS** |
| 7 | Linux `install.sh` lifecycle (fresh, repeat, update, uninstall, symlink, ancestor) | Pass under user locale | Fixed `LC_ALL=C sort` bug in `91ce08b`; verified locally (`en_US.UTF-8`) + `ubuntu-latest` CI | **PASS** |
| 8 | Windows `install.ps1` lifecycle (PS 5.1 & PS 7+) | Runtime verified | Verified on `windows-latest` CI (`52614402491` & `52614392934`, both `powershell` and `pwsh`) | **PASS** |
| 9 | Full 42-case evaluation suite (`36` core + `6` expanded) | Executed, meaning/quotes/code/injections intact | `42/42` executed; `42/42` quotes, `42/42` code blocks, `3/3` injections blocked, `12/12` Strict `100%` `p20`/`d25`/`con=0`/`em=0` | **PASS** |
| 10 | Security posture | `0 HIGH`, `0 MEDIUM` | `0 HIGH`, `0 MEDIUM`, `0` secrets, `0` runtime deps, `0` telemetry | **PASS** |
| 11 | Public positioning & MIT licensing | Neutral public copy, MIT preserved | Repo description, PR #2, `README.md`, `CHANGELOG.md`, `SKILL.md:86` clean; `LICENSE` & `THIRD-PARTY-NOTICES.md` included in standalone installs | **PASS** |
| 12 | **Native external host CLI activation & behavior** | Verified in target host CLIs | `codex`, `claude`, `cursor`/`cursor-agent`/`grok`, `agy` absent on VM | **`BLOCKED`** |
| 13 | **Independent cross-vendor LLM judge & human calibration** | Completed with second provider / human | Zero second-provider API keys/CLIs/local servers; no human rater available | **`BLOCKED` / `NOT RUN`** |

## Release Blockers Preventing Merge / `v1.0.0` Tag

1. **Gate 12 (`BLOCKED`):** Run host-side activation and functional smoke tests documented in `installation/*.md` on actual target host CLIs.
2. **Gate 13 (`BLOCKED` / `NOT RUN`):** Run the prepared 64-item calibration packet with a distinct second LLM provider and/or a human reviewer.

Per Stage 8.3 instructions: *"If any mandatory gate fails or remains blocked, do not merge or release. Report the exact blocker."* PR #2 therefore remains **open and unmerged**, and no `v1.0.0` tag or GitHub release was created.
