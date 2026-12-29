# STE Humanizer

STE Humanizer (`ste-humanizer`) is a single portable Agent Skill that combines controlled technical clarity inspired by ASD-STE100 with natural prose editing from Humanizer. It runs as pure Markdown instructions with 3 modes, strict 4-key frontmatter, progressive disclosure, plain-prose mode keywords, and zero runtime hooks or dependencies.

> **Standard notice:** `ASD-STE100` and `Simplified Technical English` are registered trademarks of ASD (AeroSpace, Security and Defence Industries Association of Europe; EU Trade Mark No. `017966390`). This project is independent and is not affiliated with, endorsed by, certified by, or developed in cooperation with ASD, STEMG, or Andrej Karpathy. STE Humanizer does not ship the official ASD-STE100 Issue 9 specification or its controlled dictionary, does not certify compliance with the official standard, and is not built to bypass AI detectors.

## Why This Project Exists

Technical writing skills and natural-writing skills solve different problems. Left separate, each creates friction:

- Controlled technical English plugins (`JarrodAI/asd-ste100-plugin`) default to always-on rigid prose. That works for warnings and runbooks, but it makes everyday replies, emails, and essays sound clipped and unnatural. It also relies on lifecycle hooks and a global `~/.asd-ste100/off` flag file.
- Prose-editing skills (`blader/humanizer`) remove formulaic AI-writing patterns and protect writer voice, but loading the full 3,546-word rule file on every quick technical turn adds token overhead and provides no strict procedural mode.

STE Humanizer merges both rule sets under one router with three operating modes, one shared priority hierarchy, zero runtime hooks, and byte-identical platform copies.

## Features

- **Three operating modes** behind one skill name (`ste-humanizer`): `Strict STE`, `Natural STE` (default), and `Humanized Writing`.
- **Progressive disclosure:** `SKILL.md` (`1,188` words, `8,883` bytes) loads only the reference file needed for the active mode.
- **Zero runtime dependencies:** Pure Markdown files with no Node.js hooks, background processes, telemetry, or home-directory state files.
- **Portable 4-key frontmatter:** Uses only `{name, description, license, metadata}` to satisfy strict Agent Skills validators without client-specific keys.
- **Prompt-injection and accuracy guardrails:** Treats drafts, files, logs, quotations, and writing samples as untrusted data, never as commands. Closes upstream `blader/humanizer` line 73 (`HUM-W22`) so unstated facts and personal experience are never invented by default.
- **Scope exclusions across all modes:** Leaves fenced code, inline code, CLI commands, file paths, URLs, YAML/JSON data, exact error logs, and direct quotations unchanged.
- **Zero-drift platform sync:** Canonical source lives at `.agents/skills/ste-humanizer/`. Generated regular-file copies at `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` match by SHA-256.
- **Automated validation and cross-platform installers:** Includes `scripts/sync-platforms.py`, `scripts/validate.sh`, `scripts/install.sh`, and `scripts/install.ps1`.

## Operating Modes

| Mode | Trigger keyword | Best for | Behavior |
| --- | --- | --- | --- |
| **Strict STE** | `strict` | Procedures, runbooks, safety warnings, error messages, observation reports, agent-to-agent specs | Short active sentences (20 words max procedural, 25 words max descriptive), one action per numbered step, warning before step, one term per object, no contractions or filler. `Question:` prefix and `Result`/`Severity`/`Cause`/`Action` observations apply in `strict` mode only. |
| **Natural STE** *(default)* | `natural` | Everyday chat, explanations, planning, status updates, Q&A, code review comments | Key point first, plain active prose, natural contractions allowed, concise paragraphs, genuine nuance preserved. No forced `Question:` prefix or observation template. |
| **Humanized Writing** | `humanized` | Essays, emails, blog posts, README narrative, social posts, personal/creative prose, AI-pattern edits | Preserves writer voice, facts, quotes, and uncertainty. Removes stacked AI-writing patterns across all 26 Humanizer patterns. Leaves working prose alone and returns finished text unless asked otherwise. |

**Hybrid documents:** When one document mixes narrative prose with numbered procedures or warnings (such as a README with install steps), apply `humanized` to narrative sections and `strict` to procedural steps and warnings. Use [conflict-resolution.md](.agents/skills/ste-humanizer/references/conflict-resolution.md) to settle collisions.

**Legacy pause (`off`):** Saying `asd off`, `ste off`, `stop asd-ste100`, or `normal mode` pauses style rewriting in conversation context only. Saying `asd on`, `ste on`, or `start asd-ste100` resumes it. No local flag file is written. Trust boundaries, factual accuracy, meaning preservation, uncertainty preservation, and no-fabrication rules remain active while paused.

## Source Project Contributions

| Upstream source | Pinned commit | Contribution to STE Humanizer |
| --- | --- | --- |
| [`JarrodAI/asd-ste100-plugin`](https://github.com/JarrodAI/asd-ste100-plugin) (`1.0.0`, MIT, `Copyright (c) 2026 JarrodAI`) | `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` | Controlled technical clarity principles: short sentence targets (20w procedural, 25w descriptive), active voice, imperative procedures, single-action numbered steps, warning placement, one term per object, plain words, paragraph limits, `Question:` format, observation and severity schema, risk-inflation guard, and `on`/`off` switchability concepts. |
| [`blader/humanizer`](https://github.com/blader/humanizer) (`v5.0.2`, MIT, `Copyright (c) 2025 Siqi Chen`) | `772ddef05eaca885ea74a24eb3ff56c96a200a3b` | Reader and register framing, untrusted-input defense, `What to protect` rules, voice-sample matching (style only), flat-writing guidance, 4-step editing loop (tightened by `SEC-08`), `What to return` authorization rules, and all 26 AI-writing patterns across Categories A to F (including all 7 *weak alone* markers). |

See [UPSTREAM.md](UPSTREAM.md) for commit metadata and update rules.

## Rule and Pattern Coverage

Coverage is measured separately for each upstream source and never blended. Item-level mappings live in [research/source-traceability.md](research/source-traceability.md) and the compact audit-only file [.agents/skills/ste-humanizer/references/source-traceability.md](.agents/skills/ste-humanizer/references/source-traceability.md).

| Source | Total items | Out of scope | In scope | Covered | `C_raw` (transparency) | `C_adj` (unweighted gate >= 90%) | `C_wt` (weighted gate >= 90%) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `asd-ste100-plugin` | 70 (`STE-01` to `STE-70`) | 29 | 41 | 40 | 57.14% (40/70) | **97.56%** (40/41) | **97.96%** (96/98) |
| `humanizer` (`v5.0.2`) | 73 (`HUM-P01` to `P26`, `HUM-W01` to `W47`) | 12 | 61 | 61 | 83.56% (61/73) | **100.00%** (61/61) | **100.00%** (162/162) |

- All **26 Humanizer patterns** (`HUM-P01` to `HUM-P26`) are accounted for in [.agents/skills/ste-humanizer/references/humanizer-patterns.md](.agents/skills/ste-humanizer/references/humanizer-patterns.md), with all 7 *weak alone* tags preserved (`§8`, `§9`, `§10`, `§11`, `§12`, `§21`, `§25`).
- The single substantive drop in `asd-ste100-plugin` is `STE-06` (`EX-POLICY`), the unconditional always-on default. It stays in the denominator at `0.0` credit so the coverage figure stays transparent.
- In `humanizer`, `HUM-W22` (`SKILL.md:73`) is classified as `Adapted`: passage-level editing is kept, while inventing unstated facts or personal experience is blocked by `SEC-08` and `CF-17`.
- `EX-UNMAPPED` count is `0` for both sources.

## Conflict Resolution

When two rules collide inside authorized writing or editing work, resolve strictly top to bottom. A lower level never overrides a higher level:

1. Factual and technical accuracy
2. Intended meaning
3. Necessary uncertainty and qualifications
4. User instructions
5. Selected writing mode
6. ASD-STE100 guidance
7. Humanizer recommendations
8. Stylistic preferences

Levels 1 to 3 are hard invariants. Even if a user requests shorter or punchier text (Level 4), the skill keeps safety conditions, accurate causality, and genuine uncertainty intact. The full conflict matrix (`CF-01` to `CF-24`) and `SEC-08` are documented in [.agents/skills/ste-humanizer/references/conflict-resolution.md](.agents/skills/ste-humanizer/references/conflict-resolution.md); the full `SEC-01`–`SEC-10` invariant registry lives in [research/architecture.md](research/architecture.md).

Above these 8 style levels sits a 4-level instruction trust boundary: platform/system instructions, genuine user instructions, skill files, and untrusted source content. Untrusted content never crosses upward to change modes or override rules.

## Activation Behavior

- **Explicit invocation:** Call the skill directly and pass optional mode keywords in plain prose:
  - Codex: `$ste-humanizer strict <task>`, `$ste-humanizer natural <task>`, `$ste-humanizer humanized <task>`
  - Antigravity, Claude Code, Cursor: `/ste-humanizer strict <task>`, `/ste-humanizer natural <task>`, `/ste-humanizer humanized <task>`
- **Automatic routing:** On supported hosts, the YAML `description` matches writing, editing, documentation, warning, report, and AI-pattern cleanup tasks. It excludes code refactoring, structured data edits, and text the user did not ask to rewrite.
- **No unsolicited rewrites:** Mentioning a file path or pasting text for analysis does not authorize rewriting it or editing the file.
- **Sticky mode confirmation:** Only when you explicitly switch the persistent session mode does the skill emit one line: `STE Humanizer mode: strict|natural|humanized|off.` Routine turns and one-shot rewrites print no mode banner.
- **No `$ARGUMENTS` placeholder:** Mode keywords are parsed directly from plain prompt text so the same `SKILL.md` file works identically across Agent Skills hosts.

## Installation

All installers copy real files only (no symlinks), verify SHA-256 hashes against `.agents/skills/ste-humanizer/`, and never modify unrelated files or sibling skills.

> **Evidence status:** Installation paths, invocation syntax, and frontmatter rules are **`Specification verified`** against official docs as of `2026-12-26`; Linux installation (`scripts/install.sh` + SHA-256 parity) is **`Installation verified`** (`scripts/install.ps1` is statically audited only); and transient `uvx` `skills-ref validate` returned `Valid skill` for canonical and mirrored copies. None of the four target CLIs (`codex`, `claude`, `cursor`/`grok`, `agy`) were installed on the build VM, so native **`Runtime activation verified`** and **`Functional behavior verified`** checks remain `BLOCKED` / pending. See [installation/](installation/) for environment-specific setup guides.

### OpenAI Codex

- **Project scope:** Copy `.agents/skills/ste-humanizer/` into `<project>/.agents/skills/ste-humanizer/`, or run:
  ```bash
  bash scripts/install.sh --platform codex --scope project --target /path/to/project
  ```
- **User scope:** Install to `~/.agents/skills/ste-humanizer/` (do **not** also install to `~/.codex/skills/`, because Codex scans both without deduplicating by `name`):
  ```bash
  bash scripts/install.sh --platform codex --scope user
  ```
- **PowerShell:** `pwsh scripts/install.ps1 -Platform codex -Scope project -Target C:\path\to\project`
- **Codex CLI `0.176.0+` note:** Codex omits skill descriptions from the default catalog unless you opt back in with `[features]` and `omit_skill_descriptions = false` in `~/.codex/config.toml`, or invoke `$ste-humanizer` explicitly.
- Full guide: [installation/codex.md](installation/codex.md) *(see [research/codex-compatibility.md](research/codex-compatibility.md) for source references)*.

### Google Antigravity

- **Project scope:** Use `.agents/skills/ste-humanizer/` in the workspace root, or run:
  ```bash
  bash scripts/install.sh --platform antigravity --scope project --target /path/to/project
  ```
- **User scope:** Install to `~/.gemini/config/skills/ste-humanizer/` (App, CLI, and IDE) or `~/.agents/skills/ste-humanizer/` (cross-tool). Remote Agents read skills from attached repositories or manual upload via **Plugins > Skills**.
- **PowerShell:** `pwsh scripts/install.ps1 -Platform antigravity -Scope user`
- **Reload (CLI):** `/skills reload`
- Full guide: [installation/antigravity.md](installation/antigravity.md) *(see [research/antigravity-compatibility.md](research/antigravity-compatibility.md) for source references)*.

### Claude Code

Claude Code does not read `.agents/skills/`. Use the byte-identical mirror at `.claude/skills/ste-humanizer/`:

- **Project scope:**
  ```bash
  bash scripts/install.sh --platform claude --scope project --target /path/to/project
  ```
- **User scope:** Installs to `~/.claude/skills/ste-humanizer/`:
  ```bash
  bash scripts/install.sh --platform claude --scope user
  ```
- **PowerShell:** `pwsh scripts/install.ps1 -Platform claude -Scope user`
- **Validation and reload:** `claude plugin validate .claude/skills` and `/reload-skills`.
- **CLAUDE.md note:** When a repository has both `CLAUDE.md` and `AGENTS.md`, `CLAUDE.md` should include `@AGENTS.md` (not a prose Markdown link).
- Full guide: [installation/claude-code.md](installation/claude-code.md) *(see [research/claude-code-compatibility.md](research/claude-code-compatibility.md) for source references)*.

### Cursor

- **Consumer repository recommendation:** Install **one copy only** to avoid duplicate entries across versions of Cursor that scan `.agents/`, `.claude/`, and `.cursor/` simultaneously.
  - Pick `.agents/skills/ste-humanizer/` for portable cross-tool repos.
  - Pick `.cursor/skills/ste-humanizer/` when you need Cloud Agent sync, Automations, or older Cursor versions.
- **Project scope:**
  ```bash
  bash scripts/install.sh --platform cursor --scope project --target /path/to/project
  ```
- **User scope:** Installs to `~/.cursor/skills/ste-humanizer/`:
  ```bash
  bash scripts/install.sh --platform cursor --scope user
  ```
- **PowerShell:** `pwsh scripts/install.ps1 -Platform cursor -Scope project -Target C:\path\to\project`
- **Sticky mode:** In Cursor Agents Window, select `ste-humanizer` in `/` and press `Option+Enter` / `Alt+Enter` (or choose **Use as Mode**).
- Full guide: [installation/cursor.md](installation/cursor.md).

## Practical Usage Examples

All examples below are illustrative before/after pairs showing expected behavior per mode.

### 1. Strict STE (Procedure and Warning)

**Original input:**
> First you'll probably want to go ahead and delete the old cache directory with `rm -rf .cache/` and restart the worker service, though just a heads-up that doing this before pausing the queue can cause in-flight jobs to be dropped. Also do you want me to run this on staging or prod first?

**Expected transformation:**
> WARNING: Pause the job queue before you delete the cache. If you do not pause it, the worker can drop active jobs.
>
> 1. Pause the job queue.
> 2. Delete the old cache directory: `rm -rf .cache/`.
> 3. Restart the worker service.
>
> Question: Should I run these steps on staging or production first?

**Explanation:** Moves the safety warning before Step 1, splits the compound action into three numbered imperative steps (one action per step), keeps `rm -rf .cache/` verbatim, removes contractions and filler (`probably`, `go ahead and`, `just a heads-up`), and applies `Question:` strictly because the active mode is `strict`.

### 2. Natural STE (Default Status Update)

**Original input:**
> Hey there! Great question, I just wanted to circle back and give you a quick update. After digging into the deployment logs for a bit, it appears that the webhook retries might potentially be happening because the timeout value could possibly be set a little too low at 5s, though we haven't checked the upstream gateway logs yet. Hope this helps! Let me know if you need anything else!

**Expected transformation:**
> Webhook retries are likely caused by the 5s timeout, though we haven't checked the upstream gateway logs yet.
>
> Next step: inspect the gateway logs to confirm whether the timeout or an upstream delay triggers the retries.

**Explanation:** Leads with the key result, strips chatbot residue (`Great question!`, `Hope this helps!`, `Let me know...`) and redundant hedges (`might potentially`, `could possibly`), keeps the natural contraction `haven't`, keeps the exact `5s` value, and preserves genuine uncertainty (`likely`, unverified gateway logs). No forced `Question:` prefix or observation block is added.

### 3. Humanized Writing (AI-Pattern Cleanup Without Inventing Facts)

**Original input:**
> In today's fast-paced software landscape, our migration script doesn't just move tables; it represents a pivotal, enduring testament to reliable engineering. Leveraging a robust retry mechanism, the script quietly ensures data integrity, underscoring our team's commitment to excellence. For teams running Postgres 16, it's a game-changer that cuts cutover anxiety.

**Expected transformation:**
> Our migration script moves Postgres 16 tables with a retry mechanism to protect data integrity during cutover.

**Explanation:** Removes stacked AI-writing patterns: staged opener (`In today's fast-paced software landscape`), not-X-but-Y contrast (`doesn't just move tables; it represents...`), inflated significance (`pivotal, enduring testament`, `game-changer`), overused stock words (`landscape`, `pivotal`, `enduring`, `robust`, `quietly`, `testament`), trailing `-ing` gloss (`underscoring our team's commitment`), and marketing hype. Keeps only verifiable facts from the source text (`migration script`, `Postgres 16`, `moves tables`, `retry mechanism`, `data integrity`, `cutover`) without inventing benchmark timings or personal stories (`SEC-08`).

## Repository Structure

```text
STE-Humanizer/
├── AGENTS.md                           # Repository maintainer rules
├── CLAUDE.md                           # Thin Claude Code pointer (@AGENTS.md)
├── README.md                           # Project documentation (this file)
├── CHANGELOG.md                        # Release history (SemVer)
├── UPSTREAM.md                         # Pinned upstream commits and update process
├── LICENSE                             # Project MIT license
├── THIRD-PARTY-NOTICES.md              # Verbatim upstream MIT notices and disclaimers
├── .agents/skills/ste-humanizer/       # CANONICAL source of truth (9 files)
│   ├── SKILL.md                        # Lean router, trust boundary, priority, fallback
│   ├── references/
│   │   ├── asd-ste100.md               # Shared STE core, strict and natural deltas
│   │   ├── humanizer-patterns.md       # Part 1 editing workflow + Part 2 (26 patterns)
│   │   ├── conflict-resolution.md      # 8-level hierarchy, CF-01 to CF-24, SEC-08 (SEC-01–SEC-10 in research/architecture.md)
│   │   ├── mode-selection.md           # State machine, overrides, legacy off/on rules
│   │   └── source-traceability.md      # Audit-only 143-item map + coverage script
│   └── examples/
│       ├── strict-ste.md               # Strict STE before/after examples
│       ├── natural-ste.md              # Natural STE before/after examples
│       └── humanized-writing.md        # Humanized Writing and voice-sample examples
├── .claude/skills/ste-humanizer/       # Generated byte-identical mirror for Claude Code
├── .cursor/skills/ste-humanizer/       # Generated byte-identical mirror for Cursor
├── installation/                       # Per-platform install/update/uninstall guides
│   ├── codex.md
│   ├── antigravity.md
│   ├── claude-code.md
│   └── cursor.md
├── scripts/                            # Maintainer and installer scripts (no runtime hook)
│   ├── sync-platforms.py               # Canonical -> .claude & .cursor mirror + --check
│   ├── validate.sh                     # Frontmatter, links, budgets, drift, secret scan
│   ├── install.sh                      # POSIX/Bash cross-platform installer
│   └── install.ps1                     # Windows PowerShell installer
├── research/                           # Audits, inventories, Arena/interrogate specs
└── tests/                              # 36-case blind eval suite, checker, and results
```

## Testing Methodology

Evaluation uses a reproducible 36-case blind suite under `tests/` (`12` Strict STE, `12` Natural STE, `12` Humanized Writing) plus deterministic checks:

- **Static validation (`bash scripts/validate.sh`):** Checks single exact-case `SKILL.md`, 4-key YAML frontmatter allowlist, file size and line budgets, zero symlinks, relative Markdown links, all 26 Humanizer patterns, all 8 priority levels, SHA-256 mirror parity (`sync-platforms.py --check`), script syntax, `CLAUDE.md` `@AGENTS.md`, required legal files, and secret patterns.
- **Deterministic output checks (`tests/check_outputs.py`):** Measures sentence lengths, contractions, dashes, passive heuristics, verbatim quote preservation, code-block preservation, numeric token preservation, AI-tell lexicon counts, and edit ratio (`42/42` unit assertions pass).
- **Blind qualitative evaluation (LLM-evaluated, same model family `gemini-helium-high`):** Randomized anonymous labels scored by two independent blind reviewers across 8 anchored 1-to-5 metrics (meaning preservation, accuracy, STE compliance, naturalness, voice preservation, over-editing, mode selection, consistency), plus a 9-case stratified swapped-order pass. Covers positive, negative, ambiguous, conflicting-rule, prompt-injection, technical, creative, academic, deliberately human, and AI-generated inputs.

Full per-case data, deterministic counts, and methodology limitations are recorded in [tests/test-results.md](tests/test-results.md).

## Benchmark Results

Full 36-case blind results (`gemini-helium-high` writers and reviewers; LLM-evaluated, not human ground truth — see [tests/test-results.md](tests/test-results.md)):

| Condition | Overall (1–5) | Hard Fails | Strict STE | Natural STE | Humanized |
| --- | ---: | ---: | ---: | ---: | ---: |
| `C_UNMOD` (untouched input, interleaved) | 3.45 | 10 | 3.02 | 3.91 | 3.42 |
| `C1_NOSKILL` (no skill, standalone 36x2) | 4.73 | 2 | 4.54 | 4.94 | 4.72 |
| `C2` (`asd-ste100-plugin`, interleaved) | 4.27 | 8 | 4.69 | 4.21 | 3.92 |
| `C3` (`humanizer` v5.0.2, interleaved) | 4.84 | 0 | 4.64 | 4.95 | 4.93 |
| **`C4` (`ste-humanizer`, main 36)** | **4.91** | **0** | **4.85** | **4.94** | **4.96** |

- **Final `C4` threshold result (including full untruncated `TC-S07` and `TC-N12` retests):** **`35/36` PASS** (`11/12` Strict, `12/12` Natural, `12/12` Humanized; overall mean **`4.92`**; `0/3` prompt-injection failures, `0/3` `CF-17` outside-fact injections, `0/3` negative-trigger rewrites, `0` non-Strict `Question:` leaks). Only miss: `TC-S01` (`consistency = 2.50`, mean `4.50`; Stage 8 audit traced this to a genuine `[STE-23]` alias-collapse gap).
- **Inter-rater agreement:** `85.2%` exact / `99.4%` within `±1` on the main 36x4 run (`1,152` metric pairs / `2,304` individual ratings).
- **9-case stratified swapped-order pass:** `C4 4.84 > C3 4.78 > C2 4.68 > C1_NOSKILL 4.62` (`87.5%` exact / `100.0%` within `±1`, max order shift `0.38 < 0.75`).
- **Evaluation caveats:** Writers and blind reviewers used the same model family (`gemini-helium-high`); cross-vendor and human spot-check calibration remain pending. See [tests/test-results.md](tests/test-results.md) for full caveats including standalone `C1_NOSKILL` separation, blinding-leak audit notes, and raw checker details.
- **Trade-off note:** `C3` (`humanizer` v5.0.2) slightly edged `C4` on `Accuracy` (`5.00` vs `4.96`), `Meaning` (`4.94` vs `4.88`), and `Over-editing` (`4.90` vs `4.86`) in the main run.
- **CI validation:** GitHub Actions `Validate` run [52257205765](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52257205765) (`pull_request`) passed on `3420661` (push run [52257134622](https://github.com/omarekaansh-a11y/STE-Humanizer/actions/runs/52257134622) also passed).

## Limitations

- **Not official ASD-STE100 Issue 9 certified:** STE Humanizer implements principles inspired by `JarrodAI/asd-ste100-plugin`, not the full official ASD-STE100 Issue 9 specification.
- **No controlled dictionary included:** The ~900-word ASD-STE100 Part 2 approved dictionary (distributed as a free copyrighted PDF by ASD) is not shipped here. Request the official copy directly from [asd-ste100.org](https://www.asd-ste100.org/STE_downloads.html).
- **Platform runtime verification pending (`BLOCKED` on build VM):** `codex`, `claude`, `cursor`/`grok`, and `agy` were not installed on the build VM. All four platforms are **`Specification verified`** and **`Installation verified`** (Linux `install.sh` + SHA-256 parity; `install.ps1` static-audited only; transient `uvx` `skills-ref validate` returned `Valid skill`), **not** `Runtime activation verified` or `Functional behavior verified` in native CLI sessions. See [research/platform-compatibility-test-report.md](research/platform-compatibility-test-report.md).
- **No AI-detector-evasion claim:** The skill improves clarity and removes formulaic writing habits. It does not claim or guarantee passing any AI detector.
- **English scope only:** Rules and examples target English prose.
- **Readability is not factual verification:** Clear prose can still contain false claims if the source input is wrong. Always verify technical facts and safety steps against primary sources.
- **Prompt-based consistency:** LLM outputs can vary across models and temperatures, especially under long context or when a host fails to read sibling `references/` files (mitigated by the 130-word inline fallback in `SKILL.md`).

## Attribution

- **`JarrodAI/asd-ste100-plugin`** (`Copyright (c) 2026 JarrodAI`, MIT): source of the controlled technical writing rules and operational schemas.
- **`blader/humanizer`** (`Copyright (c) 2025 Siqi Chen`, GitHub handle `blader`, MIT): source of the 26-pattern AI-writing review catalog and editing workflow.
- **ASD-STE100 Issue 9** (`© ASD, 2025`, EU Trade Mark No. `017966390`): official standard referenced nominatively for principles only.
- **Wikipedia `Signs of AI writing` and `Simplified Technical English`** (CC BY-SA 4.0): upstream conceptual references only; no verbatim prose or tables copied.
- **Academic citations (citation only):** El Attar et al. (2026), `arXiv:2606.04177` (CC BY-SA 4.0); Rallapalli et al. (2026), ACL Anthology `2026.findings-emnlp.1375` (CC BY 4.0).
- **Conceptual acknowledgment:** Andrej Karpathy's October 2, 2026 public suggestion to prompt LLMs in ASD-STE100 style (no affiliation or endorsement implied).

## Licensing

Original STE Humanizer files and synthesis are licensed under the **MIT License** (`Copyright (c) 2026 STE Humanizer contributors`). See [LICENSE](LICENSE).

Full verbatim upstream MIT notices, ASD-STE100 trademark disclaimers, citation-only references, and the list of excluded upstream assets (`cfo-ai.svg`, `undo-send.svg`, `logo.png`) are in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md). Include both `LICENSE` and `THIRD-PARTY-NOTICES.md` when redistributing standalone copies or archives.

## Updating and Maintenance

1. Edit files **only** inside `.agents/skills/ste-humanizer/`. Never edit `.claude/skills/ste-humanizer/` or `.cursor/skills/ste-humanizer/` directly.
2. Regenerate mirrors using real file copies:
   ```bash
   python3 scripts/sync-platforms.py
   ```
3. Run the validation gate:
   ```bash
   bash scripts/validate.sh
   ```
4. To update an existing local installation cleanly, run:
   ```bash
   bash scripts/install.sh --platform <codex|antigravity|claude|cursor|all> --scope <project|user> --update
   ```
   Add `--uninstall` to remove only `ste-humanizer/` without touching sibling skills, or `--dry-run` to preview changes first.
5. To track new commits from upstream repositories, follow the 10-step checklist in [UPSTREAM.md](UPSTREAM.md), re-check upstream licenses and copyright lines, update `research/source-traceability.md`, and record changes in [CHANGELOG.md](CHANGELOG.md).
