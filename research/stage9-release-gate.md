# Stage 9 Release Gate

- **Date:** `2026-12-29` (UTC)
- **Repository / branch:** `omarekaansh-a11y/STE-Humanizer` (`main`)
- **PR #2:** `MERGED` (`2026-12-29T21:20:47Z`, commit `888c54f`)
- **License on `main`:** `MIT License` (confirmed via GitHub API)
- **Tag / GitHub Release decision:** **`HOLD` (NO `v1.0.0` tag or GitHub Release created)**

## Gate Status

| Gate | Status | Evidence |
| --- | :---: | --- |
| Static validation & syntax (`validate.sh`, `bash -n`, `py_compile`, `YAML`) | **PASS** | `PASS=16 WARN=0 FAIL=0 SKIP=1` (`75` files scanned); `YAML OK` |
| Mirror parity & SHA-256 consistency | **PASS** | `9` regular files each in `.claude/` and `.cursor/`, zero drift |
| Output checker self-test | **PASS** | `88/88` assertions passed |
| Linux `install.sh` lifecycle | **PASS** | Fresh 11-file install, repeat, `--update` + backup, `--uninstall` |
| Post-merge CI on `main` (`888c54f`) | **PASS** | Run [`52616339373`](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52616339373) (`success`) |
| Comment removal from all 6 code files | **PASS** | Only 4 required `#!/usr/bin/env ...` shebang lines remain |
| MIT license detection & notices | **PASS** | GitHub API reports `licenseInfo.key = "mit"`; `LICENSE` & `THIRD-PARTY-NOTICES.md` intact |
| Native host activation & functional testing | **`BLOCKED`** | `codex`, `claude`, `cursor`/`cursor-agent`/`grok`, `agy`, `gemini`, `antigravity` absent/unauthenticated on VM |
| Independent cross-vendor AI evaluation | **`BLOCKED`** | No dedicated second-provider API key set; paid gateway not authorized |
| Human blind evaluation (`64`-item packet) | **`NOT RUN`** | No human reviewer available |

## Exact Actions Required to Clear Blocked Gates

1. **Native host testing:** Execute the smoke tests in `installation/{codex,antigravity,claude-code,cursor}.md` on an authenticated local host machine and record the real outputs (discovery, explicit invocation, auto-activation, negative triggers, reference loading, `asd off`/`asd on`).
2. **Cross-vendor AI evaluation:** Supply a dedicated second-provider API key through secure credential storage (do **not** paste secrets in chat), or explicitly authorize a specific gateway/model/budget for running the blind evaluation.
3. **Human evaluation:** Have one or more independent human reviewers score the prepared `64`-item blind calibration packet (`seed=20261229`) using `tests/scoring-rubric.md`.
4. **Release:** Only after those gates pass (or are explicitly waived), create the `v1.0.0` tag and publish the GitHub Release.
