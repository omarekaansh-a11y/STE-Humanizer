# Google Antigravity Compatibility Research

- **Target skill:** `ste-humanizer`
- **Retrieval date:** `2026-12-26` (UTC)
- **Scope:** Google Antigravity App, Antigravity CLI (`agy`), Antigravity IDE & IDE extensions, Antigravity Mobile/Web, and Remote Agents.
- **Evidence legend:**
  - `[SPEC]` Verified from official documentation retrieved on `2026-12-26`.
  - `[LOCAL-VM]` Directly observed on this remote Linux VM (`/home/antigravity`).
  - `[INFERRED / UNVERIFIED]` Not directly testable in this environment or ambiguous between docs and local tooling.

## 1. Sources and Retrieval Method

| # | Title | Exact URL | Retrieval Method | Status | Date (UTC) |
| --- | --- | --- | --- | --- | --- |
| 1 | Agent skills \| Google Antigravity Docs | `https://antigravity.google/docs/skills/` | `google:browse` + `curl -I` status check (`200`) | Retrieved (full content) | `2026-12-26` |
| 2 | Customization discovery \| Google Antigravity Docs | `https://antigravity.google/docs/customization-discovery/` | `google:browse` | Retrieved (content truncated near bottom table; full prose retrieved) | `2026-12-26` |
| 3 | Rules \| Google Antigravity Docs | `https://antigravity.google/docs/rules/` | `google:browse` | Retrieved (full content) | `2026-12-26` |
| 4 | Slash commands overview \| Google Antigravity Docs | `https://antigravity.google/docs/slash-commands/` | `google:browse` | Retrieved (full content) | `2026-12-26` |
| 5 | Plugins \| Google Antigravity Docs | `https://antigravity.google/docs/plugins/` | `google:browse` | Retrieved (full content) | `2026-12-26` |
| 6 | Workflows to skills migration \| Google Antigravity Docs | `https://antigravity.google/docs/migration/workflows-to-skills/` | `google:browse` | Retrieved (full content) | `2026-12-26` |
| 7 | Remote Agents \| Google Antigravity Docs | `https://antigravity.google/docs/remote-agents/` | `google_search` snippets (official domain) | Partial (relevant Rules & Skills excerpts) | `2026-12-26` |
| 8 | CLI commands \| Google Antigravity Docs | `https://antigravity.google/docs/cli/reference/` | `google_search` snippets (official domain) | Partial (`/skills` entry) | `2026-12-26` |
| 9 | Antigravity SDK overview \| Google Antigravity Docs | `https://antigravity.google/docs/sdk/overview/` | `google_search` snippets (official domain) | Partial (`npx skills add` example) | `2026-12-26` |
| 10 | Specification - Agent Skills | `https://agentskills.io/specification` | `google:browse` | Retrieved (full content) | `2026-12-26` |

**Firecrawl status:** Targeted `POST https://api.firecrawl.dev/v1/scrape` calls were attempted against the official Antigravity doc URLs using `$FIRECRAWL_API_KEY` (value never printed or logged). All four calls returned `{"success": false, "error": "Unauthorized: Invalid token"}`. Official docs were retrieved via `google:browse` instead; a body-less `curl` check confirmed `https://antigravity.google/docs/skills/` returned HTTP `200`.

---

## 2. Executive Summary

Google Antigravity adopted the open **Agent Skills standard** (`agentskills.io`) in May 2026, deprecating legacy single-file Markdown workflows (`~/.gemini/config/global_workflows/` and `.agents/workflows/`). `[SPEC]`

- **Canonical workspace path `.agents/skills/ste-humanizer/SKILL.md` is natively supported** across Antigravity App, CLI, IDE, IDE extensions, Mobile/Web, and Remote Agents (for attached GitHub repositories). `[SPEC]`
- **Direct local VM observation** confirms this environment stores 58 installed skills under `/home/antigravity/.gemini/skills/` with a `.skills-sync-manifest.json`, and does **not** have `~/.gemini/config/`, `~/.gemini/antigravity/`, `~/.agents/`, `~/.claude/`, `~/.cursor/`, `~/.codex/`, or an `agy` binary on `PATH`. `[LOCAL-VM]`
- **Key compatibility risk:** Antigravity's documented frontmatter field to hide a skill from the `/` menu while keeping autonomous discovery is `disable-slash-command`, whereas 56 of 58 locally installed skills use `disable-model-invocation: true` (from other ecosystems/conventions). For `ste-humanizer`, **omit both** so both `/ste-humanizer` and automatic activation work cleanly across all platforms. `[SPEC]` / `[LOCAL-VM]`

---

## 3. Skill Discovery Paths & Precedence

### 3.1 Workspace (Repository) Scope `[SPEC]`

| Path | Surfaces | Notes |
| --- | --- | --- |
| `<workspace-root>/.agents/skills/ste-humanizer/SKILL.md` | App, CLI, IDE, IDE extensions, Remote Agents (committed in attached GitHub repos) | **Canonical default.** Recommended for all new projects. |
| `<dir>/.agent/skills/`, `_agents/skills/`, `_agent/skills/` | App, CLI, IDE | Backward-compatible aliases recognized by Antigravity. Prefer `.agents/`. |
| `<parent>/.agents/skills/<name>/SKILL.md` | App, CLI, IDE | Antigravity walks upward from the workspace folder to the repository root (`.git` or non-colocated `.jj`, including `jj workspace add`). It stops at the repo root and does **not** scan subfolders below the workspace root. |
| `<repo>/<personal_customization_dir>/.agents/skills/` | App, CLI, IDE | Opt-in per-user repo folder configured via `.gemini/config.json` at repo root (`{"personal_customization_dir": "people/{user}"}`). |

### 3.2 Global / User Scope `[SPEC]`

| Path | App | CLI (`agy`) | IDE / Extensions | Precedence & Notes |
| --- | --- | --- | --- | --- |
| `~/.gemini/config/skills/<skill-folder>/` | Yes | Yes | Yes | Primary shared global path (`%USERPROFILE%\.gemini\config\` on Windows). Wins over `~/.agents/skills/`. |
| `~/.agents/skills/<skill-folder>/` | Yes | Yes | Not listed in IDE table | Cross-tool Agent Skills global path; lower priority than `~/.gemini/config/skills/`. |
| `~/.gemini/skills/<skill-folder>/` | **No** | **Yes** | No | CLI "Shared" location. **Directly observed populated on this VM.** `[LOCAL-VM]` |
| `~/.gemini/antigravity-cli/skills/<skill-folder>/` | **No** | **Yes** | No | CLI "Global" location. |
| `~/.gemini/antigravity/skills/<skill-folder>/` | No | No | Yes (legacy) | Listed as legacy global path for standalone Antigravity IDE. |
| `~/.gemini/config/plugins/<plugin>/skills/` | Yes | Yes | Yes | Bundled inside installed plugins (managed via Plugins UI or `agy plugin`). |

> **Remote Agents note `[SPEC]`:** Local machine global skills (`~/.gemini/config/skills/`, `~/.gemini/skills/`, etc.) are **not** automatically available in cloud Remote Agents sessions. Remote sessions load only: (1) skills committed under `.agents/skills/` in attached GitHub repos, (2) personal skills uploaded via **Plugins > Skills > + (Add Skill)** (stored in account; limits: **2 MiB and 100 files** per skill folder), and (3) built-in/supported Marketplace plugins (e.g., `/env-setup`).

### 3.3 Name-Conflict Precedence (Highest to Lowest) `[SPEC]`

1. *(CLI only)* `~/.gemini/antigravity-cli/skills/` and `~/.gemini/skills/` (also immune to manifest `exclude` lists in CLI).
2. Repository personal folder (`personal_customization_dir` in `.gemini/config.json`), if configured.
3. Workspace `.agents/skills/` (including `.agents/skills.json` manifests).
4. Personal `~/.gemini/config/skills/` (including `~/.gemini/config/skills.json` manifests).
5. Personal `~/.agents/skills/` (cross-tool global skills).
6. Built-in skills.

Plugin skills are internally namespaced as `<plugin>:<skill>` to avoid collisions with user/workspace skills, though they appear in the `/` menu as `/<skill-name>` without the prefix. `[SPEC]`

### 3.4 Scan Depth & Discovery Manifests `[SPEC]`

- Standard scanning is **one level deep** inside `skills/`: each skill folder must sit directly inside `skills/` (e.g., `.agents/skills/ste-humanizer/SKILL.md`). Deeper folders like `.agents/skills/writing/ste-humanizer/SKILL.md` are skipped unless registered.
- Exception: versioned skill directories (`skills/<package>/<version>/SKILL.md`, where `<version>` is SemVer like `1.0.0` or `v2.1.0`) resolve automatically to the `stable` channel or highest SemVer version.
- External or nested directories can be registered via `.agents/skills.json` (workspace) or `~/.gemini/config/skills.json` (global):
  - Top-level fields: `entries`, `inherits`, `exclude`.
  - Per-entry fields: `path` (required; supports absolute paths and leading `~` / `~/` expansion, not `~user/...`), `include_only`, `exclude`. Wildcards are **not** supported.

---

## 4. Invocation & Progressive Disclosure

### 4.1 Explicit Invocation (`/ste-humanizer`) `[SPEC]`

- Any discovered skill without `disable-slash-command: true` is automatically exposed in the `/` menu as `/<skill-name>` across App, CLI, IDE extensions, Mobile, and Web.
- Users can type `/ste-humanizer` (or chain multiple leading slash commands separated by spaces or newlines, e.g., `/ste-humanizer <mode> <prompt>`). Everything starting at the first non-command word is treated as the prompt.
- Invoking `/ste-humanizer` directs the agent to read and follow `.agents/skills/ste-humanizer/SKILL.md`.
- Skills **cannot** override built-in system commands or `/plugin`.
- In the Antigravity App, invoked and referenced skills render as clickable skill pills (hover previews `name` + `description`; click opens `SKILL.md`).
- Legacy workflows vs skills: if both `.agents/skills/<name>/` and `.agents/workflows/<name>.md` exist, the **skill wins**.

### 4.2 Automatic Activation from `description` `[SPEC]`

- Every turn, Antigravity exposes a list of available skills with only their `name` and `description` (and path).
- When a user request matches the skill's `description`, the agent reads the full `SKILL.md` on demand and follows it.
- Official best practices for `description`:
  - Write in **third person** with concrete trigger keywords.
  - Include brief **negative triggers** (`"Don't use for..."` / `"Don't trigger when..."`) to prevent over-triggering on look-alike tasks.
  - Keep `description` concise because it counts toward the shared 20,000-token customization budget on every turn.

### 4.3 Progressive Disclosure & Reference Loading `[SPEC]`

Three-stage lifecycle:
1. **Discovery:** Load only `name`, path, and `description` into the customization index on every turn (~100 tokens per skill per Agent Skills spec).
2. **Activation:** Read the full `SKILL.md` body when invoked explicitly (`/ste-humanizer`) or autonomously matched.
3. **Execution:** Read optional supporting files from `references/`, `examples/`, `resources/`, or execute helper tools in `scripts/` **only when needed**.

Design guidance from both official docs:
- Keep `SKILL.md` concise and under **500 lines** (and well under **24,000 bytes**).
- Keep supporting files **one level deep** from `SKILL.md` and link them via relative paths with a short note explaining when to read each file (e.g., `references/ste-rules.md`).
- Instruct the agent to run scripts as black boxes (e.g., `--help` first) instead of reading entire script sources into context.
- Include compact decision trees for multi-mode skills (directly applicable to `ste-humanizer`'s three modes: `strict`, `natural`, `humanized`).

---

## 5. `SKILL.md` Frontmatter Compatibility

Comparison across (a) Antigravity official docs, (b) Agent Skills open standard (`agentskills.io`), and (c) locally observed skills in `/home/antigravity/.gemini/skills/`:

| Field | Antigravity Docs `[SPEC]` | Agent Skills Spec `[SPEC]` | Local VM `.gemini/skills/` `[LOCAL-VM]` | Recommendation for `ste-humanizer` |
| --- | --- | --- | --- | --- |
| `name` | Optional (defaults to folder name; lowercase + hyphens) | **Required** (1–64 chars, `a-z`, `0-9`, `-`, no leading/trailing/`--`, matches folder name) | Present on all 58 skills | **Include** (`ste-humanizer`, matches folder name) |
| `description` | **Required** (third person, keywords, negative triggers) | **Required** (1–1,024 chars, non-empty) | Present on all 58 skills | **Include** (concise, third-person, <= 1,024 chars, include modes + brief negative trigger) |
| `disable-slash-command` | Optional bool (default `false`); hides from `/` menu & disables `/<name>` while keeping auto-discovery | Not in spec | Absent on all 58 skills | **Omit** (or set `false`) so `/ste-humanizer` works |
| `disable-model-invocation` | **Not documented** on Antigravity skills docs page | Not in spec (used by Claude Code / other clients) | Present as `true` on **56/58** skills; absent on `reverse-engineer-anything` and `setup-pstack` | **Omit** so auto-activation works across all platforms |
| `license` | Not listed (open standard field) | Optional (license name or bundled file) | Absent | Optional (`MIT`) — verify cross-platform tolerance during build/validation |
| `compatibility` | Not listed (open standard field) | Optional (1–500 chars) | Absent | Omit unless environment constraints exist |
| `metadata` | Not listed (open standard field) | Optional (`string -> string` map) | Present on 1/58 (`reverse-engineer-anything`: `version: "64"`) | Optional (e.g., `version`) |
| `allowed-tools` | Not listed (open standard field) | Optional (experimental space-separated tool list) | Absent | Omit (experimental, prose skill needs no pre-approved shell tools) |
| `icon`, `color` | Not documented | Not in spec | Present on 1/58 (`poteto-mode`) | Omit (non-standard UI metadata) |

---

## 6. Persistent Instructions (`AGENTS.md`, `GEMINI.md`, and Rules)

Antigravity separates **Rules** (always-on or conditionally injected persistent constraints/invariants) from **Skills** (on-demand multi-step workflows). Rules are **cumulative** (all discovered rules combine; they do not shadow each other). `[SPEC]`

### 6.1 Rule Locations `[SPEC]`

| Scope | Paths | Frontmatter |
| --- | --- | --- |
| Workspace (walked up to repo root) | `<dir>/AGENTS.md`, `<dir>/GEMINI.md`, `<dir>/.agents/AGENTS.md`, `<dir>/.agents/GEMINI.md` | Optional (`description` / `summary` used if demoted under budget); defaults to `always_on` |
| Workspace modular rules | `<dir>/.agents/rules/*.md` (legacy `.agent/rules/*.md`), flat scan only unless listed in `.agents/rules.json` | **Required** YAML frontmatter with valid `trigger` (silently discarded if missing/invalid!) |
| Global standalone | `~/.gemini/AGENTS.md`, `~/.gemini/GEMINI.md`, `~/.gemini/config/AGENTS.md`, `~/.gemini/config/GEMINI.md` | Optional; defaults to `always_on` |
| Global modular rules | `~/.gemini/config/rules/*.md` | **Required** YAML frontmatter with valid `trigger` |
| Plugin rules | `~/.gemini/config/plugins/<plugin>/rules/` | Loaded while plugin is enabled |

### 6.2 Rule Activation Modes (`trigger`) `[SPEC]`

- `always_on` — full body injected every turn (use `AGENTS.md` when no frontmatter is needed).
- `model_decision` — only path + `description` injected upfront; full file read on demand when relevant (`description` required).
- `glob` — activated when interacting with files matching comma-separated `globs` (or `glob:`) pattern (quote patterns starting with `*`).
- `manual` — injected only when explicitly `@`-mentioned (**not supported in Antigravity CLI**).

### 6.3 File Includes & Budgets `[SPEC]`

- `@[label](path)` inlines target file contents before size-limit checks (strips YAML frontmatter from included file; relative to rule file; `~/` supported).
- `@filename` rewrites the token to a canonical absolute workspace path (`@/workspace/path`) without inlining.
- **24 KB (24,000 bytes) per-file limit** (after expanding `@[label](path)` includes); truncated beyond 24,000 bytes.
- **20,000-token aggregate rules budget** (separate from the 20,000-token customization/skills budget). If exceeded, Antigravity automatically demotes the largest rule files from inline text to `- <path>: <description>` pointers.

> **Impact on `STE-Humanizer`:** The repository root already contains `AGENTS.md` (1,042 bytes) `[LOCAL-VM]`, which Antigravity automatically loads as an `always_on` workspace rule in repo sessions. Keep `AGENTS.md` brief so it does not consume the 20,000-token rules budget, and keep detailed writing/editing rules inside `.agents/skills/ste-humanizer/` rather than duplicating them into `AGENTS.md`.

---

## 7. Size Limits, Token Budgets & Operational Limits

| Constraint | Threshold | Behavior When Exceeded | Source |
| --- | --- | --- | --- |
| Per-read file ceiling | **800 lines or 45 KiB (`46,080` bytes)** | On-demand reads return at most 800 lines / 46,080 bytes; trailing content needs extra read calls and risks being missed. | `[SPEC]` |
| Preloaded body limit | **24 KB (`24,000` bytes)** | Directly inlined/preloaded skill bodies are truncated after YAML frontmatter from the bottom at 24,000 bytes. `agy plugin validate` also warns above 24,000 bytes. | `[SPEC]` |
| Aggregate customization budget | **20,000 tokens** | Shared across all active user skills (`name`, path, `description`), custom subagents, workflows, and MCP tools (separate from rules budget). Largest items are evicted first to name-only entries without descriptions. | `[SPEC]` |
| Rules file limit | **24 KB (`24,000` bytes)** | Truncated per rule file after `@[label](path)` expansion. | `[SPEC]` |
| Aggregate rules budget | **20,000 tokens** | Largest rule files demoted to `- <path>: <description>` pointers. | `[SPEC]` |
| Remote personal skill upload | **2 MiB and 100 files** | Account-level upload cap in **Plugins > Skills > + (Add Skill)**. | `[SPEC]` |
| Agent Skills open standard recommendation | `name <= 64` chars, `description <= 1,024` chars, `SKILL.md` body `< 500` lines | Portability & single-read reliability recommendation. | `[SPEC]` |

---

## 8. Installation, Updating, Uninstallation & Reloading

| Action | Workspace (Repo) | Global (Local Workstation) | Plugin Bundle | Remote Agents |
| --- | --- | --- | --- | --- |
| **Install** | Commit `.agents/skills/ste-humanizer/` to repo (or register via `.agents/skills.json`). | Copy folder to `~/.gemini/config/skills/ste-humanizer/` (App+CLI+IDE) or `~/.agents/skills/ste-humanizer/` (cross-tool). Also compatible with `npx skills add <repo> --skill <name> --global`. | Place in `.agents/plugins/` or `~/.gemini/config/plugins/`, or run `agy plugin install <github-url-or-local-path>`. Validate via `agy plugin validate [--strict] [--json] ./my-plugin`. | Commit under `.agents/skills/` in attached GitHub repo, **or** upload folder via **Plugins > Skills > + (Add Skill)** (max 2 MiB / 100 files). |
| **Update** | `git pull` / update `.agents/skills/ste-humanizer/` and resync generated copies. | Replace folder in `~/.gemini/config/skills/` (or `~/.agents/skills/`). | Reinstall or update plugin directory (cross-surface sync between App and CLI). | Pull/merge updated commit on attached repo, or re-upload personal skill bundle. |
| **Reload / Effect** | Antigravity rereads rules/skills before each turn. **CLI:** run `/skills reload` or start a new conversation. | Same: next turn in App; `/skills reload` or new session in CLI. | Re-enable or restart session (newly added Remote plugins apply in new conversations). | New commit available on repo sync / fresh conversation. |
| **Uninstall** | Delete `.agents/skills/ste-humanizer/` (or add folder name to `exclude` in `skills.json`). | Delete folder from `~/.gemini/config/skills/` (or `~/.agents/skills/`). Note: CLI `~/.gemini/skills/` ignores manifest `exclude`. | `agy plugin uninstall <plugin_name>` or Plugins > Installed > `⋮` > Uninstall. | Remove from repo or delete from **Plugins > Skills**. |

**Inspection commands:** `[SPEC]`
- **Antigravity App:** *Settings > Projects > [project] > Customizations* (shows token count + Skills/Rules/Plugins/Agents lists) and *Plugins > Installed > Skills & Rules* (hover `Global` badge for source path).
- **Antigravity CLI:** `/skills` (browse loaded skills, paths, descriptions; `/skills reload` reloads from disk), `/agy-customizations` (built-in reference), `agy plugin list --json`.
- **Antigravity IDE:** Agent side panel `...` menu > *Customizations*.

---

## 9. Limitations & Gotchas

1. **Flat one-level scan:** Nested skills beyond `skills/<name>/SKILL.md` (other than SemVer `skills/<package>/<version>/SKILL.md`) are silently skipped unless declared in `skills.json`. `[SPEC]`
2. **No subfolder discovery below workspace root:** Opening a repo root does **not** load `packages/foo/.agents/skills/` or `packages/foo/AGENTS.md`. `[SPEC]`
3. **CLI-only vs App-only global paths:** `~/.gemini/skills/` and `~/.gemini/antigravity-cli/skills/` are read by CLI only, **not** by the Antigravity App. Use `~/.gemini/config/skills/` for App + CLI + IDE parity. `[SPEC]`
4. **Silent rule discard:** `.agents/rules/*.md` files without YAML frontmatter or with camelCase triggers (e.g., `alwaysOn` instead of `always_on`) are silently dropped. `[SPEC]`
5. **`manual` rules unsupported in CLI:** `@`-mentioning `trigger: manual` rules works in App/IDE, not CLI. `[SPEC]`
6. **Budget eviction on verbose descriptions:** With many active skills/MCP tools sharing 20,000 tokens, long `description` fields get evicted first (reduced to name-only entries), crippling auto-activation. `[SPEC]`
7. **Frontmatter mismatch:** Official Antigravity docs specify `disable-slash-command`, while local `.gemini/skills/` files carry `disable-model-invocation` (56/58 files). Do not rely on either field inside `ste-humanizer`. `[SPEC]` / `[LOCAL-VM]`
8. **Restricted Mode / Workspace Trust:** In the Antigravity App, rules, agent skills, and legacy Markdown workflows **do** load without trusting the folder; executable customizations (MCP servers, JSON hooks, workspace custom agents, Python workflows, executable plugin components) stay blocked until trusted. `[SPEC]`
9. **Remote Agents isolation:** Skills installed only on a local workstation are invisible in cloud Remote Agents sessions unless committed to `.agents/skills/` in an attached repo or uploaded via Plugins > Skills. `[SPEC]`
10. **No built-in command override:** Skills cannot shadow built-in slash commands or `/plugin`. (`ste-humanizer` does not collide with any documented built-in command.) `[SPEC]`

---

## 10. Direct Local VM Observations (`[LOCAL-VM]`)

Observed directly on `2026-12-26T23:01Z` in `/home/antigravity` without reading any tokens or secrets:

- `/home/antigravity/.gemini/` contains: `jetski/`, `skills/`, and `.skills-sync-manifest.json` (JSON top-level keys: `files` and `modes`, mapping relative paths under `skills/` to SHA-256 hashes and octal file modes).
- `/home/antigravity/.gemini/config/` and `/home/antigravity/.gemini/antigravity/` do **not** exist in this container.
- `/home/antigravity/.agents/`, `~/.claude/`, `~/.cursor/`, and `~/.codex/` do **not** exist.
- `/home/antigravity/.gemini/skills/` contains **58 skill directories**, every one containing a `SKILL.md`:
  - Observed frontmatter keys across all 58 skills: `color`, `description`, `disable-model-invocation`, `icon`, `metadata`, `name`.
  - `disable-model-invocation: true`: 56 skills; `false`: 0; absent: 2 (`reverse-engineer-anything`, `setup-pstack`).
  - Subdirectory conventions observed: `agents/` (56 skills, containing `openai.yaml`), `references/` (7 skills), `scripts/` (3 skills), `playbooks/` (1 skill: `poteto-mode`).
  - Size distribution: 57 of 58 `SKILL.md` files are under 24,000 bytes and 500 lines (top 5: `reverse-engineer-anything` 35,348 B / 510 lines — **note this exceeds both the 24 KB preloaded body limit and 500-line guideline**; `poteto-help` 16,222 B / 164 lines; `poteto-mode` 15,682 B / 122 lines; `statechart` 13,293 B / 137 lines; `setup-pstack` 12,909 B / 117 lines).
  - Relative reference links are used inside `SKILL.md` (e.g., `poteto-mode/SKILL.md` links `playbooks/<title>.md`).
- `/home/antigravity/STE-Humanizer/` already has scaffolded directories:
  - `.agents/skills/ste-humanizer/{examples,references}/` (empty — no `SKILL.md` yet)
  - `.claude/skills/ste-humanizer/` (empty)
  - `.cursor/skills/ste-humanizer/` (empty)
  - `AGENTS.md` (1,042 bytes), `CLAUDE.md` (808 bytes), `UPSTREAM.md` (1,840 bytes).
- `agy`, `antigravity`, and `gemini` CLI binaries are **not** installed on `PATH`.
- Calling this session's `list_skills` tool timed out with `context deadline exceeded`.

---

## 11. Runtime Loading Testability & Next-Step Verification Plan

**Can runtime loading of `ste-humanizer` be tested directly in this worker turn?** **No** `[LOCAL-VM]` — for three concrete reasons:
1. `.agents/skills/ste-humanizer/SKILL.md` has not been created yet (only empty scaffold dirs exist).
2. `agy` CLI is not installed on `PATH`, so `/skills` and `/skills reload` cannot be executed from bash.
3. The session's `list_skills` tool returned `context deadline exceeded`, and live `/` slash-command resolution happens inside the Antigravity App/CLI host UI, not inside bash.

**What CAN be verified locally once `SKILL.md` is authored:**
1. Validate directory layout: `.agents/skills/ste-humanizer/SKILL.md` sits one level inside `.agents/skills/`, with `references/` and `examples/` one level below it.
2. Validate YAML frontmatter: `name: ste-humanizer` matches directory name, lowercase/hyphenated, `<= 64` chars; `description` non-empty, `<= 1,024` chars, third-person with negative trigger; no `disable-slash-command: true` or `disable-model-invocation: true`.
3. Validate size budgets: `SKILL.md` `< 500` lines and `< 24,000` bytes; entire bundle `< 2 MiB` and `< 100` files (Remote Agents upload ceiling); every linked file `< 800` lines and `< 46,080` bytes (single-read ceiling).
4. Validate relative links: every `references/...` and `examples/...` link resolves to an existing file.
5. **Host-side live smoke test (post-commit/PR):** Open the repo in Antigravity App, Antigravity CLI (`agy`), or a new Remote Agents session with this GitHub repo attached, then confirm:
   - Skill appears in *Settings > Projects > Customizations* (App) or `/skills` (CLI).
   - Typing `/ste-humanizer` invokes `SKILL.md` and displays the clickable skill pill (App).
   - A natural-language rewrite prompt triggers auto-activation from `description` without `/ste-humanizer`.
   - `agy plugin validate` passes if wrapped as a plugin in the future.

---

## 12. Recommendations for `ste-humanizer`

1. Keep `.agents/skills/ste-humanizer/SKILL.md` as the single canonical source (no separate Antigravity fork needed — Antigravity reads `.agents/skills/` natively).
2. Keep YAML frontmatter strictly portable: `name`, `description`, optional `license: MIT` / `metadata`. Do **not** set `disable-slash-command: true` or `disable-model-invocation: true`.
3. Keep `SKILL.md` under 500 lines and well under 24,000 bytes; move detailed ASD-STE100 rules, 26 Humanizer patterns, conflict matrix, and mode examples into one-level-deep `references/` and `examples/` files linked via relative paths.
4. Keep the entire `.agents/skills/ste-humanizer/` bundle well under 2 MiB and 100 files so Remote Agents personal upload works as well as repo commit discovery.
5. Keep root `AGENTS.md` short and focused on repo conventions (it is already 1,042 bytes), leaving writing-mode rules inside the skill for progressive disclosure.
6. Document `~/.gemini/config/skills/` as the primary global install path for Antigravity (App + CLI + IDE), `~/.agents/skills/` as the cross-tool alternative, and committed `.agents/skills/` (or Plugins > Skills upload) for Remote Agents. Note `/skills reload` for CLI users updating in place.
