# OpenAI Codex Agent Skills Compatibility Research

**Date:** 2026-12-26 (UTC)
**Target skill:** `ste-humanizer` (canonical path `.agents/skills/ste-humanizer/`)
**Overall Evidence Classification:** **Specification verified** (`codex` CLI is **not installed** on this VM; `which codex` returned not found, so runtime behavior is **not** claimed as `Verified`).

> **Retrieval method note:** Firecrawl REST API (`/v1/search`) returned HTTP `401` on `2026-12-26` (no API key printed or logged). All official OpenAI documentation below was fetched directly via HTTPS `curl` (HTTP `200`, including `.md` documentation endpoints) and `google:browse` / `google_search`. Official OpenAI Codex docs URLs under `developers.openai.com/codex/*` currently redirect to `learn.chatgpt.com/docs/*`.

---

## 1. Evidence Classification & Sources

| Label | Meaning |
| --- | --- |
| **Specification verified** | Confirmed directly from official OpenAI docs or `openai/codex` `main` source fetched on `2026-12-26`. |
| **Source inspected** | Confirmed directly from local read-only upstream checkouts (`asd-ste100-plugin`, `humanizer`). |
| **Community-reported issue** | Documented in open/tracked `openai/codex` GitHub issues; not runtime-reproduced on this VM. |
| **Not runtime verified** | Requires executing `codex` CLI / Desktop app / IDE extension, which are unavailable on this VM. |

### Official Sources Retrieved (`2026-12-26`)

| Title | URL (and redirect target) | Method / Status |
| --- | --- | --- |
| Build skills (Codex & ChatGPT) | `https://developers.openai.com/codex/skills` → `https://learn.chatgpt.com/docs/build-skills` (`.md`) | Direct HTTPS `curl` — HTTP `200` (12,121 B) |
| Custom instructions with AGENTS.md | `https://developers.openai.com/codex/guides/agents-md` → `https://learn.chatgpt.com/docs/agent-configuration/agents-md` (`.md`) | Direct HTTPS `curl` — HTTP `200` (9,149 B) |
| Plugins (Codex & ChatGPT) | `https://developers.openai.com/codex/plugins` → `https://learn.chatgpt.com/docs/plugins` (`.md`) | Direct HTTPS `curl` — HTTP `200` (16,238 B) |
| Build skills — Plugins | `https://developers.openai.com/plugins/build/skills.md` | Direct HTTPS `curl` — HTTP `200` (5,327 B) |
| Package your plugin | `https://developers.openai.com/plugins/build/plugins.md` | Direct HTTPS `curl` — HTTP `200` |
| Configuration Reference | `https://learn.chatgpt.com/docs/config-file/config-reference.md` | Direct HTTPS `curl` — HTTP `200` |
| Hooks | `https://learn.chatgpt.com/docs/hooks.md` | Direct HTTPS `curl` — HTTP `200` |
| Developer commands | `https://learn.chatgpt.com/docs/developer-commands.md` | Direct HTTPS `curl` — HTTP `200` |
| `openai/codex` `skill-creator/SKILL.md` | `https://raw.githubusercontent.com/openai/codex/main/codex-rs/skills/src/assets/samples/skill-creator/SKILL.md` | Direct HTTPS `curl` — HTTP `200` (15,311 B) |
| `openai/codex` `openai_yaml.md` | `https://raw.githubusercontent.com/openai/codex/main/codex-rs/skills/src/assets/samples/skill-creator/references/openai_yaml.md` | Direct HTTPS `curl` — HTTP `200` (2,356 B) |
| `openai/codex` `quick_validate.py` | `https://raw.githubusercontent.com/openai/codex/main/codex-rs/skills/src/assets/samples/skill-creator/scripts/quick_validate.py` | Direct HTTPS `curl` — HTTP `200` (4,265 B) |
| `openai/codex` `skill-installer/SKILL.md` | `https://raw.githubusercontent.com/openai/codex/main/codex-rs/skills/src/assets/samples/skill-installer/SKILL.md` | Direct HTTPS `curl` — HTTP `200` (3,367 B) |

### Upstream Repositories Inspected (Read-Only)

| Repo | Commit | Relevant Files Inspected |
| --- | --- | --- |
| `JarrodAI/asd-ste100-plugin` | `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` | `.codex-plugin/plugin.json`, `.agents/plugins/marketplace.json`, `hooks/claude-codex-hooks.json`, `AGENTS.md`, `skills/asd-ste100/SKILL.md`, `bin/install.js`, `README.md` |
| `blader/humanizer` (`v5.0.2`) | `772ddef05eaca885ea74a24eb3ff56c96a200a3b` | `.codex-plugin/plugin.json`, `.agents/plugins/marketplace.json`, `agents/openai.yaml`, `AGENTS.md`, `SKILL.md`, `README.md`, `scripts/validate-package.py` |

### Community Issue References (`github.com/openai/codex`)

Retrieved via `google_search` on `2026-12-26` (evidence label: **Community-reported issue**):
- `https://github.com/openai/codex/issues/11314` (Feb 2026) — symlinked `.agents/skills` directory not discovered in CLI v0.98.0.
- `https://github.com/openai/codex/issues/20637` (May 2026) — case-sensitive `SKILL.md` scan misses `SKILL.MD`.
- `https://github.com/openai/codex/issues/21524` (May 2026, updated Nov 2026) — `--add-dir` does not discover skills (measured on CLI `0.166.0`).
- `https://github.com/openai/codex/issues/22275` (May 2026) — recursive scan of nested `SKILL.md` files inside symlinked skill folders (CLI `0.130.0`).
- `https://github.com/openai/codex/issues/28505` (Jun 2026) — Codex desktop app indexing inconsistency with `~/.agents/skills`.
- `https://github.com/openai/codex/issues/44172` (Sep 2026) — duplicate catalog entries when the same skill exists in both `~/.codex/skills` and `~/.agents/skills`.
- `https://github.com/openai/codex/issues/52266` (Oct 2026) — Codex Cloud did not advertise repo `.agents/skills/` skills while advertising plugin skills.
- `https://github.com/openai/codex/issues/67374` (Dec 2026) — CLI `0.177.3` default omission of skill descriptions affecting implicit selection.

---

## 2. Canonical Skill Discovery Paths (`Specification verified`)

From `https://learn.chatgpt.com/docs/build-skills`:

| Scope | Location | Notes |
| --- | --- | --- |
| `REPO` | `$CWD/.agents/skills` | Current working directory where Codex launches. |
| `REPO` | `$CWD/../.agents/skills` | Each parent directory walking up to the Git/repo root. |
| `REPO` | `$REPO_ROOT/.agents/skills` | Repository root; available to any subfolder in the repo. |
| `USER` | `$HOME/.agents/skills` | Canonical documented personal skill directory across repos. |
| `ADMIN` | `/etc/codex/skills` | Machine/container shared location for automation and defaults. |
| `SYSTEM` | Bundled with Codex | Includes `skill-creator` and `skill-installer`. Enabled by default. |

**Critical discrepancy (`~/.agents/skills` vs `~/.codex/skills`):**
- Official user docs (`build-skills.md`) list **only** `$HOME/.agents/skills` as the `USER` scope root.
- OpenAI's own `skill-creator/SKILL.md` (line 151) and `skill-installer/SKILL.md` (line 48) still default to `$CODEX_HOME/skills` (`~/.codex/skills`).
- Community report `openai/codex#44172` shows Codex scans **both** `~/.codex/skills/` (legacy) and `~/.agents/skills/` (current open standard) and does **not** deduplicate them by `name`. Installing `ste-humanizer` in both directories causes duplicate entries in the picker and prompt catalog.
- **Recommendation:** Treat `.agents/skills/ste-humanizer/` (project) and `~/.agents/skills/ste-humanizer/` (user) as canonical. Warn users never to install a duplicate copy in `~/.codex/skills/ste-humanizer/`. Note that Codex does **not** use a project-level `.codex/skills/` directory (only `.agents/skills/`).

**Symlinks & collisions:**
- Official docs state Codex supports symlinked skill folders and follows symlink targets.
- If two skills share the same `name` across scopes or directories, Codex **does not merge them**; both can appear in skill selectors.
- Entry filename must be exact case `SKILL.md` (`#20637`).

---

## 3. Invocation & Automatic Selection (`Specification verified`)

From `build-skills.md`:

- **Explicit invocation:**
  - Codex CLI & IDE extension: run `/skills` picker or type `$ste-humanizer` in the prompt.
  - ChatGPT web/desktop (when packaged as a plugin or in desktop Skills): type `@` to select a skill.
  - Mode override in prompt (e.g., `$ste-humanizer [mode: strict-ste]` or natural language "Use `$ste-humanizer` in strict STE mode...").
- **Implicit (automatic) invocation:**
  - Enabled by default unless `agents/openai.yaml` sets `policy.allow_implicit_invocation: false`.
  - **CRITICAL CHANGE (Codex CLI `0.176.0+`):**
    - Through CLI `0.175.0`, the initial model-visible skill catalog included `name`, location, and `description`.
    - **Starting in `0.176.0`, Codex CLI omits `description` from the initial model-visible list by default** and shows only `name` and location (to save tokens and curb false activations).
    - Consequently, automatic selection in Codex CLI `0.176.0+` relies primarily on the skill **name** unless the user invokes `$ste-humanizer` explicitly or opts back in with:
      ```toml
      # ~/.codex/config.toml
      [features]
      omit_skill_descriptions = false
      ```
    - Note: `omit_skill_descriptions` did **not** yet appear in `config-reference.md` on `2026-12-26`, though it is documented in `build-skills.md` and referenced in `openai/codex#67374`.
    - Note on naming: `ste-humanizer` is already reasonably descriptive for both STE and humanizer tasks, though users should still be told to invoke `$ste-humanizer` explicitly on Codex CLI `0.176.0+` for reliable activation on general writing requests.
- **Catalog context budget:**
  - Default limit: **2%** of the model's context window (or **8,000 characters** if window size is unknown) across all skill names, locations, and (when enabled) descriptions.
  - Override via `skills.max_context_tokens` (positive integer, capped at `10000`).
  - If exceeded, Codex shortens descriptions first, then omits some skills with a warning. This limit does **not** apply to the `SKILL.md` body loaded after selection.
- **Toggle/disable without deleting:**
  - In `~/.codex/config.toml`:
    ```toml
    [[skills.config]]
    path = "/abs/path/to/SKILL.md"
    enabled = false
    ```
    (Use exactly one of `path` or `name` per entry; last matching entry wins.)
  - Disable bundled system skills in a trusted project's `.codex/config.toml`: `[skills.bundled]\nenabled = false`.
  - Setting `skills.include_instructions = false` suppresses automatic skills instructions in model context.

---

## 4. Metadata Constraints (`Specification verified`)

### `SKILL.md` YAML Frontmatter

Per `openai/codex` `skill-creator/scripts/quick_validate.py` (lines 40–91):

| Field | Required | Constraints |
| --- | --- | --- |
| `name` | **Yes** | String; hyphen-case (`^[a-z0-9-]+$`); no leading/trailing `-` or `--`; max **64** characters; should match folder name (`ste-humanizer`). |
| `description` | **Yes** | String; max **1024** characters; cannot contain `<` or `>`; must not start with `[TODO:`; explain when to trigger and when to skip. Shown in CLI `/skills` picker if `short_description` is absent. |
| `license` | No | Permitted (e.g., `MIT`). |
| `allowed-tools` | No | Permitted by Codex `quick_validate.py`. (Note: upstream `humanizer/scripts/validate-package.py` forbids `allowed-tools:` and `compatibility:` for cross-tool portability.) |
| `metadata` | No | Permitted map (e.g., `metadata.version: "1.0.0"`, `metadata.short-description: ...`). Do **not** add a top-level `version:` key. |
| `compatibility` | **Not in `quick_validate.py`** | **Important:** `quick_validate.py` line 40 defines `allowed_properties = {"name", "description", "license", "allowed-tools", "metadata"}` and **rejects `compatibility` as an unexpected key**, even though the open Agent Skills spec allows it. Omit `compatibility` from `SKILL.md` frontmatter if strict pass against Codex's `quick_validate.py` is desired. |

### Optional `agents/openai.yaml`

Per `openai_yaml.md` and `build-skills.md`, placed at `<skill-dir>/agents/openai.yaml` (i.e., `.agents/skills/ste-humanizer/agents/openai.yaml`). It is read by the harness/UI, not injected as model instructions.

Formatting rules (`openai_yaml.md` lines 30–34):
- Quote **all** string values; keep keys unquoted.
- `interface.display_name`: Human-facing title (e.g., `"STE Humanizer"`).
- `interface.short_description`: **25–64 characters** for quick UI scanning.
- `interface.icon_small` / `interface.icon_large`: Relative paths inside `./assets/`.
- `interface.brand_color`: Hex color string (e.g., `"#3B82F6"`).
- `interface.default_prompt`: Short (~1 sentence) starting prompt; **must** mention the skill as `$ste-humanizer`.
- `policy.allow_implicit_invocation`: Boolean (default `true`). Set `false` only for explicit-only skills.
- `dependencies.tools[]`: Optional MCP server declarations (`type: "mcp"` only). Not needed for instruction-only `ste-humanizer`.

Example compatible with `ste-humanizer`:
```yaml
interface:
  display_name: "STE Humanizer"
  short_description: "Write clear technical prose or natural human-sounding text"
  default_prompt: "Use $ste-humanizer to rewrite this text in clear, natural prose without changing its facts."
```
*(58 chars in `short_description`, within 25–64 char guideline; quotes all strings; omits `policy` so implicit invocation stays at default `true`.)*

---

## 5. Reference Loading & Relative Paths (`Specification verified`)

From `build-skills.md`, `skill-creator/SKILL.md` (lines 54–145), and `plugins/build/skills.md`:

- **3-stage progressive disclosure:**
  1. Initial catalog: `name` + location (plus `description` only if `omit_skill_descriptions = false` or pre-`0.176.0`).
  2. Full `SKILL.md` Markdown body: loaded when the skill is selected.
  3. Supporting resources (`references/`, `scripts/`, `assets/`): loaded or executed **only** when the current task needs them.
- **Directory conventions:**
  - `references/`: mode-specific guides, rule sets, examples, conflict policies.
  - `scripts/`: optional deterministic executable helpers (not required for instruction-only writing skills; `approval_policy.granular.skill_approval` controls script approval prompts).
  - `assets/`: templates/icons/resources used in generated output — **never** load as instructions.
- **Relative path rules:**
  - Link supporting files from `SKILL.md` using clean relative paths from the skill directory (e.g., `[references/natural-ste.md](references/natural-ste.md)`).
  - State explicitly **when** each reference should be read (e.g., "When in Strict STE mode, read `references/strict-ste.md`; do not load `references/humanized.md`").
  - Keep `SKILL.md` concise; do not duplicate reference content in `SKILL.md` or add extraneous `README.md`/`CHANGELOG.md` inside the skill folder.

---

## 6. `AGENTS.md` Interaction (`Specification verified`)

From `https://learn.chatgpt.com/docs/agent-configuration/agents-md`:

- `AGENTS.md` is loaded **before any work** as a persistent instruction chain (rebuilt per run / TUI session, no manual cache):
  1. Global: `$CODEX_HOME/AGENTS.override.md` else `$CODEX_HOME/AGENTS.md` (default `~/.codex`).
  2. Project: walk from project/Git root down to CWD; per directory, pick at most one of `AGENTS.override.md` → `AGENTS.md` → `project_doc_fallback_filenames`.
  3. Concatenated root-down (deeper files appear later and override broader files).
- Empty files are skipped. Combined size cap: **`project_doc_max_bytes`** (default **32 KiB**).
- **Interaction with skills:**
  - `AGENTS.md` is always-on project/user policy (e.g., repo conventions, canonical source rules, or delegating/reminding Codex when to use `$ste-humanizer`).
  - Skills are opt-in/on-demand workflows loaded only when invoked (saving context budget).
  - **Best practice for STE Humanizer:** Do **not** dump the full skill rules into `AGENTS.md` (wastes the 32 KiB cap and overrides user intent on unrelated tasks). Instead, keep repo `AGENTS.md` focused on repo engineering rules and optionally mention `$ste-humanizer` if a project wants explicit reminders.
  - Note: OpenAI's `plugins/build/skills.md` ("Review instruction following") recommends explicitly stating priority of **user instructions over skill guidelines**, which matches STE Humanizer's 8-level priority hierarchy.

---

## 7. Upstream Repository Codex Configuration (`Source inspected`)

| Aspect | `JarrodAI/asd-ste100-plugin` | `blader/humanizer` (`v5.0.2`) |
| --- | --- | --- |
| `.codex-plugin/plugin.json` | Yes — `"skills": "./skills/"`, `"hooks": "./hooks/claude-codex-hooks.json"`, `interface` metadata, `"capabilities": ["Instructions", "Lifecycle hooks"]`. | Yes — `"skills": "./"`, `interface` metadata incl. `logo` & `defaultPrompt` using `$humanizer`. No hooks. |
| `.agents/plugins/marketplace.json` | Yes — git URL source (`https://github.com/JarrodAI/asd-ste100-plugin.git`, `ref: "main"`). | Yes — local source (`"path": "./"`). |
| `agents/openai.yaml` | **Not present.** | Present at repo root (`agents/openai.yaml`, NOT inside `skills/humanizer/`). Quotes all strings; sets `display_name`, `short_description` (39 chars), `default_prompt` (`Use $humanizer ...`). |
| `.agents/skills/` | **Not used** (uses `.agents/rules/asd-ste100.md` generated copy for Antigravity IDE). | **Not used** (root `SKILL.md` + `skills/humanizer/SKILL.md` copy for `gh skill`). |
| `AGENTS.md` | Generated copy of always-on STE rules (via `scripts/sync.js`), installed with HTML marker block `<!-- asd-ste100-plugin -->`. | Contributor/maintenance guide (how to edit, validate, sync without breaking package). |
| Hooks | `hooks/claude-codex-hooks.json` uses `SessionStart` + `UserPromptSubmit` with `${CLAUDE_PLUGIN_ROOT}` and `node`. **Specification verified:** official `hooks.md` (lines 406–413) confirms Codex sets `CLAUDE_PLUGIN_ROOT` and `CLAUDE_PLUGIN_DATA` alongside `PLUGIN_ROOT` and `PLUGIN_DATA`. Requires `node` on `PATH` and user trust via `/hooks`. | None (pure Markdown skill). |
| `SKILL.md` frontmatter | `name`, `description` only. | `name`, `description`, `license: MIT`, `metadata.version: "5.0.2"`. `validate-package.py` forbids `version:`, `compatibility:`, `allowed-tools:`. |
| Install docs | `codex plugin marketplace add` + `codex plugin add` + `/hooks` trust + restart. Remove: `codex plugin remove asd-ste100-plugin`. | `npx skills add blader/humanizer --global --agent codex` **or** `codex plugin marketplace add blader/humanizer` + `codex plugin add humanizer@humanizer`. |
| Upstream test claim | README states "Plugin install tested in a temporary Codex home." | No Codex runtime test claim in README; CI runs `validate-package.py`. |

**Modern plugin manifest note (`plugins/build/plugins.md` lines 24–26):** OpenAI now uses root `plugin.json` with `extensions.com.openai` as the primary manifest format; `.codex-plugin/plugin.json` remains supported as a compatibility fallback.

---

## 8. Install, Update & Uninstall Steps (`Specification verified`)

### A. Project-Scoped Standalone Skill (Recommended for Repos)
- **Install:** Ensure `.agents/skills/ste-humanizer/SKILL.md` (and its `references/`, optional `examples/`, optional `agents/openai.yaml`) exists in the repo root as a real directory (not a symlinked `.agents/skills` root). Restart Codex if it does not auto-detect.
- **Update:** Pull latest repo changes (`git pull`) or replace `.agents/skills/ste-humanizer/` cleanly (do not leave stale files).
- **Uninstall:** Delete `.agents/skills/ste-humanizer/` or disable without deleting via `[[skills.config]]` in `~/.codex/config.toml`.

### B. User-Scoped Standalone Skill (Personal, All Repos)
- **Install (canonical):** Copy `.agents/skills/ste-humanizer` to `~/.agents/skills/ste-humanizer`. (Alternatively, invoke `$skill-installer` with the GitHub repo URL/path — note `$skill-installer` writes to `$CODEX_HOME/skills` / `~/.codex/skills` by default, so pass `--dest ~/.agents/skills` or keep only one location.)
- **Third-party CLI option (unverified on this VM):** `npx skills add <owner/repo> --global --agent codex` (used by `blader/humanizer` README).
- **Update:** Re-copy the updated folder over `~/.agents/skills/ste-humanizer` (or re-run `$skill-installer` after removing the old folder, since `skill-installer` aborts if the destination exists).
- **Uninstall:** Remove `~/.agents/skills/ste-humanizer` (and check `~/.codex/skills/ste-humanizer` to ensure no duplicate copy remains).

### C. Optional Plugin Distribution (Not Required for Standalone MVP)
- Uses `.agents/plugins/marketplace.json` + root `plugin.json` (with `extensions.com.openai`) or compatibility fallback `.codex-plugin/plugin.json` pointing `"skills"` at the skill directory.
- **CLI commands (per `developer-commands.md` & `plugins/build/plugins.md`):**
  - Add marketplace: `codex plugin marketplace add <owner/repo>` (supports `--ref`, `--sparse`, Git URLs, or local path).
  - List / upgrade / remove marketplace: `codex plugin marketplace list`, `codex plugin marketplace upgrade [name]`, `codex plugin marketplace remove <name>`.
  - Manage plugin: `codex plugin list`, `codex plugin add <plugin@marketplace>`, `codex plugin remove <plugin>`.
  - Interactive TUI: run `/plugins` inside `codex` (Space toggles enabled/disabled).
- **Note:** Plugins are **not** available in the Codex IDE extension (use CLI or ChatGPT desktop app). Plugin hooks do not run in cloud-coordinated ChatGPT tasks.

---

## 9. Known Limitations & Risks

1. **CLI `0.176.0+` omits `description` by default** — Implicit invocation cannot match keywords that appear only in `description` unless the user sets `[features] omit_skill_descriptions = false` or invokes `$ste-humanizer` explicitly (`build-skills.md`, `#67374`).
2. **Duplicate discovery across `~/.codex/skills` and `~/.agents/skills`** — No deduplication by `name`; both roots register independent entries (`#44172`).
3. **Desktop app `~/.agents/skills` indexing drift** — Reported inconsistency in June 2026 (`#28505`); verify on target desktop version.
4. **No `.codex/skills/` project root** — Codex reads `.agents/skills/` only for repo scope.
5. **Case-sensitive `SKILL.md`** — `SKILL.MD` is silently ignored (`#20637`).
6. **Recursive scan of symlinked skill folders** — Nested `SKILL.md` files inside symlinked packages can register as separate skills (`#22275`). Never place nested `SKILL.md` files inside `references/` or `examples/`.
7. **Symlinked `.agents/skills` root directory** — Older CLI (`v0.98.0`) failed to discover skills if `.agents/skills` itself was a symlink (`#11314`). Use real directories.
8. **Codex Cloud repo skill gap** — Community report (`#52266`, Oct 2026) notes Codex Cloud may omit repo `.agents/skills/` skills while advertising plugin skills.
9. **`--add-dir` does not discover skills** (`#21524`).
10. **IDE extension lacks plugins** — Use standalone `.agents/skills/` if IDE extension users need support.
11. **`quick_validate.py` rejects `compatibility:`** — Keep frontmatter restricted to `{name, description, license, allowed-tools, metadata}` (and avoid `allowed-tools:` if matching `humanizer`'s portability policy).
12. **2% / 8,000-char catalog budget** — Large skill collections can truncate descriptions or drop skills with a warning.
13. **Not runtime verified on this VM** — `codex` CLI is absent here. All claims above are `Specification verified`, `Source inspected`, or `Community-reported issue`.

---

## 10. Exact Requirements for `installation/codex.md`

When authoring `installation/codex.md`, include:
1. **Recommended install path:** Project `.agents/skills/ste-humanizer/` (checked into repo, real directory, not symlinked).
2. **User-global install path:** `~/.agents/skills/ste-humanizer/` — with explicit warning **not** to duplicate into `~/.codex/skills/ste-humanizer/` (duplicate discovery bug `#44172`) and note about `$skill-installer` defaulting to `$CODEX_HOME/skills`.
3. **Invocation section:**
   - Explicit: `$ste-humanizer` and `/skills` (plus mode override examples for Strict STE, Natural STE, Humanized Writing).
   - Automatic/implicit: explain **Codex CLI `0.176.0+` behavior** (`omit_skill_descriptions = true` by default) and show the optional `~/.codex/config.toml` snippet (`[features]\nomit_skill_descriptions = false`) to restore description-based auto-selection.
4. **Update & uninstall:** Clean directory replace for updates; delete folder or disable via `[[skills.config]]` (`path` or `name`, `enabled = false`).
5. **Verification check:** Restart Codex after install/config change; run `/skills` (or `$ste-humanizer`) to confirm it appears once; verify mode switching. Do **not** claim runtime verification unless actually executed.
6. **Note on plugins & `AGENTS.md`:** State that STE Humanizer works as a standalone skill without hooks or Node.js; note `AGENTS.md` is complementary and should not duplicate the full skill body; note IDE extension supports standalone skills but not plugins.
7. **Evidence status badge:** Label compatibility as `Specification verified (not runtime-tested in this repo's CI)`.

---

## 11. Exact Requirements for `scripts/sync-platforms.py`

1. **Do NOT generate `.codex/skills/ste-humanizer/`** — Codex reads the canonical `.agents/skills/ste-humanizer/` directory directly. Generating a second copy for Codex would be dead/ignored at project scope (and harmful if installed to `~/.codex/skills/` alongside `~/.agents/skills/`).
2. **Preserve `SKILL.md` frontmatter portability:**
   - Required keys: `name` (`ste-humanizer`), `description` (≤1024 chars, no `<` or `>`, concise trigger + non-trigger scope).
   - Allowed optional keys compatible with **both** Codex `quick_validate.py` and `humanizer/scripts/validate-package.py`: `license`, `metadata` (including `metadata.version`).
   - Reject top-level `version:` and **warn/reject `compatibility:`** if Codex `quick_validate.py` compatibility is enforced.
3. **If `agents/openai.yaml` is included in canonical `.agents/skills/ste-humanizer/agents/openai.yaml`:**
   - Validate all string values are quoted and keys are unquoted.
   - Validate `interface.short_description` is 25–64 chars.
   - Validate `interface.default_prompt` contains `$ste-humanizer`.
   - Decide explicitly whether `agents/openai.yaml` is synced to `.claude/skills/` and `.cursor/skills/` (harmless static metadata) or excluded from generated copies — if excluded, document the intentional diff in `scripts/validate.sh` so byte-identical hash checks stay accurate. Keeping it in all copies keeps A3 byte-identical parity simple and drift-free.
4. **Prevent nested `SKILL.md` files:** Assert that `.agents/skills/ste-humanizer/` contains **exactly one** `SKILL.md` (at its root) so Codex's recursive scan (`#22275`) cannot register stray nested skills from `references/` or `examples/`.
5. **Exact filename casing & real directories:** Assert exact uppercase-stem `SKILL.md` (never `SKILL.MD`) and write real directories/files (no symlinks inside generated skill copies).
6. **Optional cross-check:** Keep relative links valid across `references/` and `examples/` so Codex progressive disclosure resolves cleanly.
