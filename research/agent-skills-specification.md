# Agent Skills Specification and Portable Skill Conventions

**Retrieval date:** `2026-12-26` (UTC)  
**Target project:** `ste-humanizer` (`omarekaansh-a11y/STE-Humanizer`)  
**Evidence classification:** Specification verified (fetched directly from official `agentskills.io` documentation and `agentskills/agentskills` `skills-ref` source; `skills-ref` CLI was not executed in this environment).

---

## 1. Sources Retrieved

All primary documentation pages were fetched on `2026-12-26`:

| Source | Exact URL | Method | Status |
|---|---|---|---|
| Specification (HTML) | `https://agentskills.io/specification` | Browser fetch | Verified |
| Documentation Index | `https://agentskills.io/llms.txt` | `curl` HTTPS GET | HTTP 200 |
| Specification (Markdown) | `https://agentskills.io/specification.md` | `curl` HTTPS GET | HTTP 200 |
| Overview | `https://agentskills.io/home.md` | `curl` HTTPS GET | HTTP 200 |
| Quickstart | `https://agentskills.io/skill-creation/quickstart.md` | `curl` HTTPS GET | HTTP 200 |
| Best Practices | `https://agentskills.io/skill-creation/best-practices.md` | `curl` HTTPS GET | HTTP 200 |
| Optimizing Descriptions | `https://agentskills.io/skill-creation/optimizing-descriptions.md` | `curl` HTTPS GET | HTTP 200 |
| Using Scripts | `https://agentskills.io/skill-creation/using-scripts.md` | `curl` HTTPS GET | HTTP 200 |
| Evaluating Skills | `https://agentskills.io/skill-creation/evaluating-skills.md` | `curl` HTTPS GET | HTTP 200 |
| Adding Skills Support (Client Implementor Guide) | `https://agentskills.io/client-implementation/adding-skills-support.md` | `curl` HTTPS GET | HTTP 200 |
| Client Showcase | `https://agentskills.io/clients.md` | `curl` HTTPS GET | HTTP 200 (minimal stub listing UI controls) |
| Reference Validator (`validator.py`) | `https://raw.githubusercontent.com/agentskills/agentskills/main/skills-ref/src/skills_ref/validator.py` | `curl` HTTPS GET | HTTP 200 |
| Reference Parser (`parser.py`) | `https://raw.githubusercontent.com/agentskills/agentskills/main/skills-ref/src/skills_ref/parser.py` | `curl` HTTPS GET | HTTP 200 |
| Reference Models (`models.py`) | `https://raw.githubusercontent.com/agentskills/agentskills/main/skills-ref/src/skills_ref/models.py` | `curl` HTTPS GET | HTTP 200 |

Upstream comparison file inspected (read-only):
- `/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/249e15d1-df7a-4f8a-9547-8227a615f76d/scratch/upstream/humanizer/scripts/validate-package.py` (169 lines)

---

## 2. Normative Requirements (`agentskills.io/specification.md`)

### 2.1 Directory Structure & Naming Rules

A skill is a directory containing, at minimum, a `SKILL.md` file:

```text
skill-name/
├── SKILL.md          # Required: YAML frontmatter + Markdown instructions
├── scripts/          # Optional: executable code
├── references/       # Optional: documentation loaded on demand
├── assets/           # Optional: static resources (templates, images, data files)
└── ...               # Allowed: any additional files or directories
```

Normative and reference-validator details:
- **Required entry file:** `SKILL.md` (uppercase). Note: `skills-ref`'s `find_skill_md()` prefers `SKILL.md` and falls back to `skill.md`, while the client-implementor guide instructs clients to look for subdirectories containing a file named **exact** `SKILL.md`. Always use uppercase `SKILL.md` for portability.
- **Directory name must match frontmatter `name`:** Both are normalized with Unicode NFKC in `skills-ref` (`unicodedata.normalize("NFKC", ...)`).
- **No skill-root location mandate in the spec:** The spec defines what goes *inside* a skill directory, not where clients must search. However, the client-implementor guide identifies `<project>/.agents/skills/` and `~/.agents/skills/` as the emerging cross-client interoperability convention alongside client-specific paths (`<project>/.<client>/skills/`, `~/.<client>/skills/`).

### 2.2 `SKILL.md` Format & YAML Frontmatter

`SKILL.md` must begin with YAML frontmatter enclosed in `---` delimiters, followed by Markdown instructions.

> **Important parser nuance (`skills-ref`):** The reference implementation uses `strictyaml` (`parser.py`) to parse frontmatter and rejects any non-mapping YAML. It also strictly enforces an `ALLOWED_FIELDS` allowlist (`validator.py`): **only the 6 fields below are allowed** at the top level of frontmatter. Client-specific extensions (such as `disable-model-invocation`, `user-invocable`, `argument-hint`, `context`, `agent`, `model`, or top-level `version`) **fail** `skills-ref validate`.

| Field | Required | Spec Constraints | Notes / `skills-ref` Behavior |
|---|---|---|---|
| `name` | **Yes** | 1–64 chars; lowercase alphanumeric + hyphens only; no leading/trailing hyphen; no consecutive hyphens (`--`); must match parent directory name. | NFKC-normalized; `all(c.isalnum() or c == "-" for c in name)` + `name == name.lower()`. |
| `description` | **Yes** | 1–1024 chars; non-empty string. Must describe *what* the skill does and *when* to use it. | `strictyaml` rejects unquoted colons inside values; quote or use a block scalar (`\|` or `>`). |
| `license` | No | License name or reference to a bundled license file (e.g., `MIT` or `Proprietary. LICENSE.txt has complete terms`). | Keep short. Note: `validator.py` checks field presence in `ALLOWED_FIELDS` but does not enforce a length cap on `license`. |
| `compatibility` | No | 1–500 chars if provided; string only. Environment requirements (product, system packages, network access, runtime versions). | Spec notes most skills do not need this field. `validator.py` verifies `isinstance(..., str)` and `len <= 500`. |
| `metadata` | No | Arbitrary YAML mapping of string keys to string values (`dict[str, str]`). | Use reasonably unique keys to avoid collisions (e.g., `author`, `version`). `parser.py` stringifies keys and values when `metadata` is a dict. |
| `allowed-tools` | No | Space-separated string of pre-approved tools (e.g., `Bash(git:*) Bash(jq:*) Read`). | **Experimental.** Support varies across clients; avoid in portable skills unless specifically required. |

#### Detailed `name` Constraints
- Length: **1–64 characters** (after stripping whitespace and NFKC normalization in `skills-ref`).
- Characters: Unicode lowercase alphanumeric characters (`a-z`, `0-9`, and Unicode letters/digits in `skills-ref`) and hyphens (`-`). For maximum cross-platform portability, restrict to ASCII `[a-z0-9-]`.
- Must **not** start with `-` or end with `-`.
- Must **not** contain consecutive hyphens (`--`).
- Must **match the parent directory name** exactly (e.g., `ste-humanizer/SKILL.md` → `name: ste-humanizer`).
- Invalid examples from spec: `PDF-Processing` (uppercase), `-pdf` (leading hyphen), `pdf--processing` (consecutive hyphens).

#### Detailed `description` Constraints & Trigger Clarity
- Length: **1–1024 characters**, non-empty string.
- Normative guidance (`specification.md`):
  - Describe **both** what the skill does **and** when to use it.
  - Include specific keywords that help agents identify relevant tasks.
- Trigger optimization guidance (`optimizing-descriptions.md`):
  - **Use imperative phrasing:** Frame as "Use this skill when..." rather than only "This skill does...".
  - **Focus on user intent, not internal mechanics:** Match what users actually ask for.
  - **Err on the side of being pushy:** Explicitly list contexts where the skill applies, including when the user does not name the domain/standard directly.
  - **Keep it concise:** A few sentences to a short paragraph; hard ceiling of **1024 characters**.
  - **Avoid unquoted colons** (`adding-skills-support.md` notes unquoted colons like `description: Use when: ...` are technically invalid YAML; use a folded `>` or literal `|` block scalar or quotes).
  - **Eval methodology:** Test with ~20 realistic queries (8–10 should-trigger, 8–10 near-miss should-not-trigger), ~60/40 train/validation split, 3 runs per query, >0.5 trigger rate threshold.

#### YAML Portability Warning
- Client-implementor docs warn that some clients accept technically invalid YAML (e.g., unquoted colons), whereas `skills-ref` (`strictyaml`) rejects it.
- Keep `metadata` values quoted strings (e.g., `version: "1.0.0"`), because unquoted `1.0` or booleans can be parsed differently across YAML parsers (`strictyaml` vs PyYAML vs `js-yaml`).

### 2.3 Body Content & Token Budgets

- No rigid Markdown format is mandated after the closing `---`.
- Recommended sections (`specification.md`):
  - Step-by-step instructions
  - Examples of inputs and outputs
  - Common edge cases
- Progressive disclosure tiers and budgets (`specification.md`, `best-practices.md`, `adding-skills-support.md`):

| Tier | Content Loaded | When Loaded | Recommended Budget |
|---|---|---|---|
| **1. Catalog / Metadata** | `name` + `description` (plus path/location) | Session start (all installed skills) | **~50–100 tokens** per skill |
| **2. Instructions** | Full `SKILL.md` body (clients may strip or keep frontmatter) | When skill is activated | **< 5,000 tokens** and **< 500 lines** |
| **3. Resources** | Files in `scripts/`, `references/`, `assets/`, etc. | On demand, only when instructions direct the agent to load/run them | Focused, individually small files |

Additional authoring guidance (`best-practices.md`):
- **Add what the agent lacks, omit what it knows** — cut generic filler.
- **Tell the agent *when* to load each reference file** (e.g., *"Read `references/strict-ste.md` when Strict STE mode is selected"*, not *"see `references/` for details"*).
- **Keep gotchas inside `SKILL.md`** rather than hiding non-obvious traps behind an optional reference.
- **Provide clear defaults** instead of presenting equal-weight menus.
- **Include validation loops / checklists** for multi-step workflows.
- **Consider context compaction:** Clients may summarize or drop older context; keep core mode rules and critical invariants in `SKILL.md`.

### 2.4 Optional Directories & Progressive Disclosure Layout

| Directory | Status in Spec | Intended Purpose & Conventions |
|---|---|---|
| `scripts/` | Spec-defined optional convention | Executable code (Python, Bash, JS, etc.). Must be non-interactive (no TTY prompts), self-contained or document dependencies (e.g., PEP 723 `# /// script` for Python), provide `--help`, return meaningful exit codes, print structured data to stdout / diagnostics to stderr, handle edge cases gracefully, and stay bounded in output size. |
| `references/` | Spec-defined optional convention | Focused documentation loaded on demand (`REFERENCE.md`, domain-specific `.md` files, etc.). Smaller focused files reduce context bloat. |
| `assets/` | Spec-defined optional convention | Static resources: templates, images/diagrams, lookup tables, schemas. |
| `evals/` | Guide convention (`evaluating-skills.md`, not in core `specification.md`) | Test suites (`evals/evals.json`, `evals/files/...`) for evaluating skill output quality. |
| `examples/` | **Not defined in core spec** (permitted by `... # Any additional files or directories`) | Common portable convention for worked input/output examples. Note: `agentskills.io` places short examples inline in `SKILL.md`, longer templates/diagrams in `assets/`, and detailed reference docs in `references/`. Using `examples/` is fully valid per the spec's open directory rule (`...`), as long as links are relative and one level deep. |

### 2.5 Relative Path Conventions

- All references to bundled files inside `SKILL.md` must use **relative paths from the skill directory root**:
  - Good: `[the reference guide](references/REFERENCE.md)` or `scripts/extract.py`
  - Bad: `/home/user/.../references/REFERENCE.md` or `~/...` or `../other-dir/...`
- **Keep file references one level deep from `SKILL.md`:** Avoid chains like `SKILL.md -> references/a.md -> references/b.md` (deeply nested reference chains may be skipped or mishandled by agents).
- **Script paths inside `references/*.md`:** Per `using-scripts.md`, command examples inside `references/*.md` should still reference scripts **relative to the skill directory root** (e.g., `bash scripts/validate.sh`), because agents typically execute commands from the skill root or resolve paths relative to `SKILL.md`'s parent directory.
- **No symlinks for portable distribution:** Note from upstream `humanizer/scripts/validate-package.py` (line 83): GitHub CLI and some installers read git blobs directly, turning symlinks into literal target-path text files. Keep real files in distributed skill copies.

### 2.6 Cross-Client Discovery & Collision Notes

From `adding-skills-support.md`:
- Project-level scopes override user-level scopes on name collision.
- Cross-client convention is `<project>/.agents/skills/<name>/SKILL.md` and `~/.agents/skills/<name>/SKILL.md`.
- Client-specific mirrors (e.g., `.claude/skills/`, `.cursor/skills/`) may trigger collision warnings if a client scans both `.agents/skills/` and its native path. (Check platform-specific research docs for Codex, Cursor, Claude Code, and Antigravity collision behavior.)
- Trust boundary: Project-level skills come from repository contents and may be untrusted; skills should never execute destructive commands or transmit data without explicit user intent.

---

## 3. Official Reference Validation (`skills-ref`)

The specification recommends:

```bash
skills-ref validate ./my-skill
```

Source inspection of `agentskills/agentskills/skills-ref/src/skills_ref/validator.py` and `parser.py` confirms it checks **exactly** these rules:
1. Target path exists and is a directory.
2. `SKILL.md` (preferred) or `skill.md` exists directly inside the directory.
3. Content starts with `---` and contains a closing `---` delimiter.
4. Frontmatter parses with `strictyaml.load()` into a YAML `dict` (mapping).
5. `metadata` values (if present as dict) are coerced to `dict[str, str]`.
6. **Top-level keys are a subset of `ALLOWED_FIELDS`:** `{"name", "description", "license", "allowed-tools", "metadata", "compatibility"}`.
7. `name` is present, non-empty string, NFKC-normalized, length `<= 64`, lowercase (`name == name.lower()`), does not start/end with `-`, does not contain `--`, contains only `c.isalnum() or c == "-"`, and equals NFKC-normalized `skill_dir.name`.
8. `description` is present, non-empty string, length `<= 1024`.
9. If `compatibility` is present, it is a string with length `<= 500`.

What `skills-ref` does **not** check:
- Does **not** enforce ASCII-only `name` (it allows Unicode alphanumerics).
- Does **not** check `SKILL.md` line count (`< 500` lines) or token budget (`< 5,000` tokens).
- Does **not** validate `license` format/length or `allowed-tools` syntax.
- Does **not** validate internal Markdown relative links, reference depth (one level), or missing referenced files.
- Does **not** check for symlinks, trailing absolute paths, or cross-platform mirror drift.
- Does **not** validate `scripts/` executability or presence of `--help` / non-interactive safety.

---

## 4. Upstream `humanizer/scripts/validate-package.py` Analysis

Inspected at `/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/249e15d1-df7a-4f8a-9547-8227a615f76d/scratch/upstream/humanizer/scripts/validate-package.py` (169 lines, stdlib-only Python 3).

### 4.1 Checks Implemented in Upstream `validate-package.py`

| Lines | Check | Exact Behavior |
|---|---|---|
| 14–36 | Required package files | Reads `SKILL.md`, `README.md`, `CHANGELOG.md`, `.claude-plugin/plugin.json`, `.cursor-plugin/plugin.json`, `.codex-plugin/plugin.json` (UTF-8 + valid JSON). |
| 53–56 | Frontmatter presence | Regex `\A---\n(.*?)\n---\n` (requires LF line endings and frontmatter at byte 0). |
| 58–60 | Forbidden top-level YAML keys | Rejects `^version:`, `^compatibility:`, `^allowed-tools:` at top level of frontmatter. |
| 62–81 | Single package version | Requires `metadata.version` (`\d+\.\d+\.\d+`), top `## X.Y.Z` heading in `CHANGELOG.md`, and matching `version` across Claude, Cursor, and Codex `plugin.json` files. |
| 83–96 | GitHub CLI copy & symlink ban | If `.git` or `skills/` exists, requires `skills/humanizer/SKILL.md` to be a regular file (not symlink) byte-identical to root `SKILL.md`. Bans `SKILL.md` being a symlink and forbids any other `SKILL.md` anywhere under `ROOT`. |
| 97–102 | Plugin loader conventions | Requires `.claude-plugin/plugin.json` `skills == ["./"]`, `.cursor-plugin/plugin.json` `name == "humanizer"` with no `"skills"` key. |
| 104–123 | Description sync | Requires `description: \|` indented block scalar in `SKILL.md`; requires all plugin manifests (Claude, Cursor, Codex, `.claude-plugin/marketplace.json`) to share one identical `description` that is a prefix of the flattened `SKILL.md` description (first sentence rule). |
| 126–149 | Pattern numbering & README sync | Requires `### N. Name` headings in `SKILL.md` numbered `1..N` consecutively without duplicates; requires README table rows `\| N \| **Name**` to match exactly; requires `## The {N} patterns` in `README.md`. |
| 151–161 | Internal `§N` cross-reference integrity | Finds all `§<digits>` in `SKILL.md` and verifies `1 <= N <= pattern_count`. |
| 163–166 | Word-count budget | Rejects `SKILL.md` if `len(SKILL.md.split()) > 5500` words. |

### 4.2 Notable Design Choices & Gaps Relative to Agent Skills Spec

1. **Intentional divergence:** Upstream bans top-level `compatibility:` and `allowed-tools:`, even though both are valid optional fields in `agentskills.io/specification.md` (lines 41, 43). For `ste-humanizer`, banning `allowed-tools:` is wise for cross-client portability unless strictly needed, and banning top-level `version:` matches `skills-ref`'s `ALLOWED_FIELDS` rule (`version` belongs under `metadata.version`).
2. **Gaps in upstream `validate-package.py`:**
   - No `name` field validation (presence, length `<= 64`, lowercase/digits/hyphens, no `--`, no leading/trailing `-`, matches directory name).
   - No `description` length check (`<= 1024` chars) or non-empty check beyond regex match.
   - No strict YAML parsing or `ALLOWED_FIELDS` check (uses regexes that only match `description: |` and miss inline/folded YAML or unexpected top-level keys).
   - No `SKILL.md` line count (`<= 500` lines) or token-estimate budget check (5,500 words is ~7,000+ tokens — **above** the spec's `< 5,000` token guideline!).
   - No validation of `references/`, `examples/`, `assets/`, or `scripts/` links (broken relative links, absolute paths, >1-level reference chains).
   - No `metadata` string-key/string-value validation.

---

## 5. Concrete Automated Validation Checklist for `scripts/validate.sh`

`scripts/validate.sh` should exit non-zero on any **Error**, print clear diagnostics (file, rule, actual value, expected rule) to stderr, support `--help`, run non-interactively, and be zero-dependency (standard bash + Python 3 stdlib, optionally calling `skills-ref validate` if installed).

### Category A: Normative Agent Skills Specification Checks (Errors)

- [ ] **A1. Entry file exists & casing:** Canonical skill directory contains uppercase `SKILL.md` (regular file, UTF-8 encoded, LF line endings, not a symlink).
- [ ] **A2. Frontmatter delimiters:** `SKILL.md` starts at byte 0 with `---\n` and closes with `\n---\n` (no BOM, no leading blank lines).
- [ ] **A3. Valid strict YAML mapping:** Frontmatter parses cleanly as a flat/nested YAML mapping with no duplicate keys and no unquoted colons in scalar values (if PyYAML/`strictyaml` unavailable, run a strict stdlib frontmatter parser enforcing `key: value`, block scalars `|` / `>`, and single-level `metadata:` mapping; also invoke `skills-ref validate` automatically if on `PATH`).
- [ ] **A4. Allowed top-level fields only:** Every top-level frontmatter key is in `{"name", "description", "license", "compatibility", "metadata", "allowed-tools"}`. Reject `version`, `disable-model-invocation`, `user-invocable`, `argument-hint`, `context`, `agent`, `model`, etc. unless intentionally overridden for a platform-specific copy.
- [ ] **A5. Required `name` constraints:**
  - Present and non-empty string.
  - Length `1 <= len(name) <= 64`.
  - Matches strict portable regex `^[a-z0-9]+(?:-[a-z0-9]+)*$` (covers lowercase, digits, hyphens, no leading/trailing `-`, no consecutive `--`, ASCII-safe).
  - NFKC-normalized `name` equals NFKC-normalized parent directory name (`ste-humanizer`).
- [ ] **A6. Required `description` constraints:**
  - Present and non-empty string (after trimming).
  - Length `1 <= len(description) <= 1024` characters (measured on the parsed/unfolded description string, not raw YAML indentation).
  - Contains trigger guidance (check heuristic: warn if missing action/trigger wording such as `"Use when"` / `"Use this skill"`).
- [ ] **A7. Optional `compatibility` constraints (if present):**
  - String type, length `1 <= len(compatibility) <= 500`.
- [ ] **A8. Optional `metadata` constraints (if present):**
  - Mapping from non-empty string keys to string values (quote version values like `"1.0.0"` in YAML so parsers keep them as strings).
- [ ] **A9. Optional `license` / `allowed-tools` checks (if present):**
  - If `license` references a bundled file (e.g., `LICENSE` / `LICENSE.txt`), verify that file exists.
  - Project policy recommendation: disallow `allowed-tools` in portable skill copies (error or warning per `ste-humanizer` policy — `ste-humanizer` is a writing/editing skill needing no pre-approved shell tools).

### Category B: Progressive Disclosure & Budget Checks

- [ ] **B1. `SKILL.md` line count:** Warn if > 400 lines; **Error** if > 500 lines (per spec: *"Keep your main `SKILL.md` under 500 lines"*).
- [ ] **B2. `SKILL.md` token budget estimate:** Approximate tokens (`words * 1.35` or `chars / 4`). Warn if > 4,000 estimated tokens; **Error** if > 5,000 estimated tokens (spec: `< 5000 tokens recommended`).
- [ ] **B3. Metadata startup footprint:** Approximate `name + description` tokens (`chars / 4`). Warn if > 250 tokens (spec ideal is ~50–100 tokens; hard `description` cap is 1,024 chars ≈ 256 tokens).
- [ ] **B4. Body non-empty:** Markdown body after closing `---` is non-empty.
- [ ] **B5. Focused optional directories:** Every file under `references/`, `examples/`, `assets/`, `scripts/` is actually referenced from `SKILL.md` (warn on orphaned files) and non-empty.

### Category C: Relative Path & Reference Integrity Checks (Errors)

- [ ] **C1. No absolute or home-relative paths in skill files:** Reject links/paths matching `/home/`, `/Users/`, `/tmp/`, `file://`, `~/`, or parent escapes `../` inside `SKILL.md` (allow external `https://` documentation links only where intended, e.g., attribution/reference URLs, not local file pointers).
- [ ] **C2. Every local Markdown link & backticked skill path resolves:** Extract `[text](path)` (excluding `http://`, `https://`, `mailto:`, `#anchor`) and script paths (`scripts/...`, `references/...`, `examples/...`, `assets/...`); verify target file exists relative to the skill directory root.
- [ ] **C3. One-level-deep reference chain check:** Warn or error if files inside `references/*.md` link to *other* `references/*.md` files (keep references one level deep from `SKILL.md` per spec). Script command examples inside `references/*.md` must still use paths relative to the skill root (`scripts/...`, not `../scripts/...`).
- [ ] **C4. No symlinks in skill directories:** Verify no file or directory under `.agents/skills/ste-humanizer/` (or generated mirrors `.claude/skills/ste-humanizer/`, `.cursor/skills/ste-humanizer/`) is a symlink.

### Category D: `scripts/` Conventions Checks (if skill bundles scripts)

- [ ] **D1. Executability & shebang:** Any `.sh` / `.py` script in `scripts/` has a valid shebang (`#!/usr/bin/env bash` or `#!/usr/bin/env python3`) and executable bit set (`+x`).
- [ ] **D2. Non-interactive `--help`:** Support `--help` exiting `0` with concise usage text; reject `read -p` / `input(` interactive prompts.
- [ ] **D3. Syntax check:** Run `bash -n` on `*.sh` and `python3 -m py_compile` on `*.py` (clean up `__pycache__` or use `PYTHONDONTWRITEBYTECODE=1`).

### Category E: `ste-humanizer` Package & Multi-Platform Integrity Checks (Adapted from Upstream)

- [ ] **E1. Zero-drift platform sync check:** Canonical `.agents/skills/ste-humanizer/` matches generated mirrors (`.claude/skills/ste-humanizer/`, `.cursor/skills/ste-humanizer/`) via SHA-256 tree comparison (or documented intentional diff if any platform requires frontmatter overrides — see platform compatibility reports).
- [ ] **E2. Single source version consistency:** If `metadata.version` is used, match `X.Y.Z` against `CHANGELOG.md` and any platform manifest files present.
- [ ] **E3. Internal rule/pattern ID integrity:** Every cross-referenced ID (`STE-XX`, `HUM-PXX`, `CF-XX`, `§N`) in `SKILL.md` and `references/*.md` resolves to a defined heading/entry.
- [ ] **E4. Security & hygiene scan:** Reject accidental secrets/API key patterns (e.g., `fc-`, `sk-`, `ghp_`, `AKIA`, hardcoded token paths) and reject network/telemetry calls inside skill runtime files.
- [ ] **E5. Optional `skills-ref` delegation:** If `command -v skills-ref >/dev/null 2>&1`, run `skills-ref validate <skill-dir>` as the authoritative reference check and propagate its exit code.

---

## 6. Key Recommendations for `ste-humanizer`

1. **Keep canonical `SKILL.md` strictly within the 6 spec fields:** `name`, `description`, `license`, `metadata` (with `version: "1.0.0"` and `author`), and omit `allowed-tools` and `compatibility` (unless a runtime dependency is introduced).
2. **Use `description: >` or `description: |` block scalar:** Prevents unquoted-colon YAML breakage and keeps the description under `1024` chars while remaining trigger-rich and imperative (`"Use this skill when..."`).
3. **Target `< 300–400` lines and `< 3,500` tokens for `SKILL.md`:** Gives comfortable headroom below the spec's `500`-line / `5,000`-token recommendation and outperforms upstream `humanizer`'s `5,500`-word budget.
4. **Use standard optional directories (`references/`, `assets/`, `scripts/`) plus `examples/`:** Keep all references one level deep from `SKILL.md`, with explicit loading triggers for each mode (`Strict STE`, `Natural STE`, `Humanized Writing`).
5. **Preserve real files (never symlinks)** across `.agents/skills/ste-humanizer/` and any committed mirrors, and enforce byte-level parity in `scripts/validate.sh`.
