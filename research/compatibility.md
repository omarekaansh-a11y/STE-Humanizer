# Cross-Platform Compatibility Matrix and Decision Record

- **Target skill:** `ste-humanizer`
- **Canonical path:** `.agents/skills/ste-humanizer/`
- **Synthesis date:** `2026-12-26` (UTC)
- **Overall evidence classification:** `Specification verified` (no target platform CLI is installed on this VM)
- **Source reports:** [agent-skills-specification.md](agent-skills-specification.md), [codex-compatibility.md](codex-compatibility.md), [antigravity-compatibility.md](antigravity-compatibility.md), [claude-code-compatibility.md](claude-code-compatibility.md), [cursor-compatibility.md](cursor-compatibility.md)

---

## 1. Evidence Classification Legend

> **Historical note (`2026-12-26` synthesis snapshot):** Later reports ([README.md](../README.md), `installation/*.md`, and [platform-compatibility-test-report.md](platform-compatibility-test-report.md)) split `Verified` into `Installation verified`, `Runtime activation verified`, and `Functional behavior verified`. See [platform-compatibility-test-report.md](platform-compatibility-test-report.md) for current 4-stage evidence status.

| Label | Meaning |
| --- | --- |
| `Specification verified` | Confirmed from official platform documentation or official reference source code retrieved on `2026-12-26`. |
| `Partially verified` | Some aspects confirmed from official docs or local checks; other surfaces or version details are ambiguous or undocumented. |
| `Verified` | Executed and confirmed directly at runtime on the target platform. |
| `Unsupported` | Explicitly unsupported or absent per official documentation. |
| `Untested` | Requires runtime execution on a target client that is unavailable in this environment. |

Two secondary labels appear in source citations:
- **Source inspected:** Read directly from local read-only upstream checkouts (`JarrodAI/asd-ste100-plugin` at `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`; `blader/humanizer` `v5.0.2` at `772ddef05eaca885ea74a24eb3ff56c96a200a3b`) or local VM files.
- **Community-reported issue:** Tracked in official GitHub issues or vendor forums; not reproduced at runtime on this VM.

### Local VM Runtime Check (`2026-12-26`)

| Binary | Result |
| --- | --- |
| `codex` | `NOT FOUND` |
| `claude` | `NOT FOUND` |
| `cursor`, `cursor-agent`, `grok` | `NOT FOUND` |
| `agy` | `NOT FOUND` |
| `skills-ref` | `NOT FOUND` |

No platform runtime is installed on this VM. Do **not** label runtime skill discovery, slash invocation, or auto-activation as `Verified` until host-side smoke tests run. All four platforms are honestly classified as `Specification verified`.

> **Retrieval note:** Firecrawl REST API returned HTTP `401` on `2026-12-26` (no keys printed or logged). Source reports retrieved official docs directly via HTTPS `curl` (HTTP `200`), `google:browse`, and `google_search`. Official OpenAI Codex docs under `developers.openai.com/codex/*` redirect to `learn.chatgpt.com/docs/*`. Official Cursor docs under `cursor.com/docs/*` serve content branded under SpaceXSI Docs / Grok Build, covering both **Agents Window** (IDE/desktop) and **Terminal UI** (`grok`).

---

## 2. Unified Side-by-Side Compatibility Matrix

| Dimension | OpenAI Codex | Google Antigravity | Claude Code | Cursor |
| --- | --- | --- | --- | --- |
| **Evidence status** | `Specification verified` (runtime `Untested`) | `Specification verified` (runtime `Untested`; local `.gemini/skills/` observed) | `Specification verified` (runtime `Untested`) | `Specification verified` (runtime `Untested`) |
| **Project discovery path** | `$CWD/.agents/skills/`, parents up to `$REPO_ROOT/.agents/skills/`. No `.codex/skills/` project path. Admin: `/etc/codex/skills/`. | `<workspace>/.agents/skills/` (canonical); legacy `.agent/skills/`, `_agents/skills/`, `_agent/skills/`. Walks upward to `.git`/`.jj` root; no subfolder scan below workspace. Optional `.agents/skills.json`. | `.claude/skills/` at repo root and subdirectories up to repo root (and linked worktrees on v2.1.277+). **Does not read `.agents/`** (`Unsupported`). | **Agents Window:** `.cursor/skills/`, `.agents/skills/`, `.claude/skills/`, `.codex/skills/` (recursive; supports nested monorepo dirs). **Terminal UI (`grok`):** `./.grok/skills/`, plugins, `[skills] paths` (no `.cursor/skills/` or `.agents/skills/` documented at project scope). **Cloud/Automations:** repo `.cursor/skills/` (Cloud also reads `.agents/skills/`). |
| **User discovery path** | `$HOME/.agents/skills/` (documented canonical). Legacy `$CODEX_HOME/skills` (`~/.codex/skills`) still targeted by `skill-creator` / `skill-installer`. | `~/.gemini/config/skills/` (primary for App + CLI + IDE). `~/.agents/skills/` (App + CLI cross-tool; lower priority). CLI-only: `~/.gemini/skills/`, `~/.gemini/antigravity-cli/skills/`. Legacy IDE: `~/.gemini/antigravity/skills/`. Remote Agents: uploaded via **Plugins > Skills** (not local disk). | `~/.claude/skills/` (local projects only; not Cowork or cloud). Synced claude.ai skills: `~/.claude/skills/synced/` (v2.1.273+). | **Agents Window:** `~/.cursor/skills/`, `~/.agents/skills/`, `~/.claude/skills/`, `~/.codex/skills/`. **Terminal UI:** `~/.grok/skills/`, `~/.agents/skills/` (not `~/.cursor/skills/`). **Cloud sync:** `~/.cursor/skills/` only (not `~/.agents/skills/`). |
| **Reads `.agents/skills/` natively?** | Yes (project and user). | Yes (project and App/CLI user). | **No (`Unsupported`).** Explicitly ignores `.agents/`. | Yes in Agents Window (project + user), Cloud Agent (project), and Terminal UI (user only). |
| **Invocation syntax** | CLI/IDE: `$ste-humanizer` or `/skills` picker. ChatGPT web/desktop (plugin/desktop Skills): `@`. | `/ste-humanizer` (App, CLI, IDE extensions, Mobile, Web). Multiple leading commands can chain. Cannot override built-in commands. Clickable skill pill in App. | `/ste-humanizer` at start of message (mid-message mention grants permission only). Up to 6 stacked skills at terminal prompt start. | `/` menu (one-shot attachment for one message). **Custom Mode (sticky):** select in `/` menu + `Option+Enter` / `Alt+Enter` (or **Use as Mode**). |
| **Auto-activation & description limits** | Enabled by default unless `agents/openai.yaml` sets `policy.allow_implicit_invocation: false`. **CLI `0.176.0+` omits `description` by default** (shows `name` + location only). Restore via `[features] omit_skill_descriptions = false`. Catalog cap: **2%** of context window (or **8,000 chars**); override `skills.max_context_tokens` (max `10000`). `description` max **1,024 chars**, no `<` or `>`. | Enabled by default unless `disable-slash-command` or budget eviction applies. Exposes `name`, path, and `description` every turn. Shared **20,000-token** customization budget (skills, subagents, workflows, MCP tools); largest items evicted first to name-only. Recommend third-person `description` with negative trigger, `<= 1,024` chars. | Enabled by default unless `disable-model-invocation: true`. Combined `description` + `when_to_use` capped at **1,536 chars** (`skillListingMaxDescChars`). Total listing budget: **1%** of context window (`skillListingBudgetFraction` / `SLASH_COMMAND_TOOL_CHAR_BUDGET`). Angle brackets escaped to `&lt;`/`&gt;`. | Enabled by default unless `disable-model-invocation: true` or `paths` excludes current files. Injects `name` + `description` at startup. **Silent catalog truncation** with no warning or published char limit (staff-confirmed, `#163761`). Front-load key triggers in the first 1–2 sentences. |
| **Supported frontmatter fields** | `quick_validate.py` allowlist (5): `name`, `description`, `license`, `allowed-tools`, `metadata`. **Rejects `compatibility` and top-level `version`.** Optional harness file: `<skill-dir>/agents/openai.yaml`. | Docs list `name`, `description`, `disable-slash-command`. Does not document `disable-model-invocation` (though 56/58 local VM skills carry it). Open-standard `license` / `metadata` are safe to test; omit `disable-slash-command` and `disable-model-invocation`. | CLI accepts 20 fields (ignores unknown keys). **claude.ai uploads, Skills API, and `package_skill.py` allow ONLY the 6 spec fields:** `name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools` (hard error on any Claude-only key). | **Agents Window:** `name`, `description`, `disable-model-invocation`, `metadata`, `paths` (legacy `globs`), `icon`, `color`. **Terminal UI:** accepts and ignores `license`, `compatibility`, `allowed-tools`; supports `metadata` (`author`, `short-description`), `user-invocable`, `argument-hint`, `when-to-use`. |
| **Mode override mechanism** | Natural-language prose after `$ste-humanizer` (e.g., `$ste-humanizer strict <text>`). No `$ARGUMENTS` substitution. | Natural-language prose after `/ste-humanizer` (everything from first non-command word is the prompt). No `$ARGUMENTS` substitution. | Supports `$ARGUMENTS`, `$ARGUMENTS[N]`, `$N`, and `arguments:`. **Fallback:** when no placeholder exists, Claude Code auto-appends `ARGUMENTS: <your input>`. Plain prose after `/ste-humanizer` works with zero `$ARGUMENTS` syntax. | Natural-language prose after `/ste-humanizer` (no `$ARGUMENTS` documented). Also offers **sticky Custom Mode** (`Option+Enter` / `Alt+Enter`) to keep the skill active across turns. |
| **Reference loading & budgets** | 3-stage progressive disclosure (`references/`, `scripts/`, `assets/`). Relative links from skill dir; state when to read each file. **Avoid nested `SKILL.md` files.** | 3-stage progressive disclosure; keep files one level deep. **Preloaded body limit: 24,000 B** (truncated from bottom). Per-read ceiling: **800 lines / 46,080 B**. Remote upload: **2 MiB / 100 files**. Recommend `< 500` lines. | Progressive disclosure via relative Markdown links. Recommend `< 500` lines. Loaded **once** (not re-read on later turns). **Compaction re-attach:** first **5,000 tokens** per skill inside a **25,000-token** combined budget. | Progressive disclosure via relative paths (`references/`, `scripts/`, `assets/`; extra dirs like `examples/` allowed). Synced `.cursor/skills/` copy must be self-contained. Spec recommendation: `< 5,000` tokens. |
| **Persistent instructions** | `AGENTS.md` / `AGENTS.override.md` in `$CODEX_HOME` and root-down to CWD. Combined cap: `project_doc_max_bytes` (default **32 KiB**). | `AGENTS.md`, `GEMINI.md`, `.agents/AGENTS.md`, `.agents/GEMINI.md` (default `always_on`). Modular rules: `.agents/rules/*.md` and `~/.gemini/config/rules/*.md` (**required YAML `trigger:`**). `24,000 B` per rule file; **20,000-token** rules budget. `@[label](path)` inlines files. | `CLAUDE.md`, `.claude/CLAUDE.md`, `CLAUDE.local.md`. Since v2.1.277, reads `AGENTS.md` only if no `CLAUDE.md` exists (default `claude-md-or-agents-md`). If `CLAUDE.md` exists, **must use `@AGENTS.md`** (prose links are not loaded). | Root and nested `AGENTS.md`. Modular rules: `.cursor/rules/*.mdc` (Agents Window **ignores** plain `.md` in `.cursor/rules/`; Terminal UI reads `.md` and `.mdc`). `@file.md` inside rules is **not** inlined. |
| **Symlink vs real-copy requirement** | Official docs permit symlinked folders, but community issues report broken symlinked `.agents/skills` root (`#11314`) and recursive nested `SKILL.md` scans (`#22275`). **Use real directories/files.** | Use real directories/files for committed repo skills and Remote upload parity. | CLI permits symlinks and deduplicates targets, but GitHub CLI / `npx skills` mishandle symlinks. **Use real files.** | Use real files. Cloud Agent sync moves local `~/.cursor/skills/` contents and breaks symlinks from `~/.claude/skills/` (`#174945`). |
| **Duplicate-discovery risk** | **High at user scope (`#44172`):** Codex scans both `~/.codex/skills/` and `~/.agents/skills/` without deduplicating by `name`. Do **not** install in both. Project scope has no `.codex/skills/` conflict. | Low when using `.agents/skills/` only. Precedence resolves collisions cleanly (`CLI shared/global > personal_customization_dir > workspace .agents/skills > ~/.gemini/config/skills > ~/.agents/skills > built-in`). | Low when using `.claude/skills/` only. Precedence: `Enterprise > personal > project`. Ignores `.agents/skills/`. | **High (`#150137`, `#169575`):** Agents Window scans `.agents/skills/`, `.cursor/skills/`, `.claude/skills/`, and `.codex/skills/` simultaneously. Repo with all 3 shows up to 3 copies depending on version. Multi-root identical names can drop from `/` (`#162287`). |
| **Install / update / uninstall notes** | Project: commit `.agents/skills/ste-humanizer/`. User: copy to `~/.agents/skills/` (if using `$skill-installer`, override default `$CODEX_HOME/skills`). Disable: `[[skills.config]]` (`path` or `name`, `enabled = false`). Optional plugin: `.agents/plugins/marketplace.json` + root `plugin.json` (fallback `.codex-plugin/plugin.json`). Plugins unavailable in IDE extension. | Project: commit `.agents/skills/ste-humanizer/`. Global: copy to `~/.gemini/config/skills/` (App+CLI+IDE) or `~/.agents/skills/` (cross-tool). Remote: commit to attached repo or upload via **Plugins > Skills**. Reload CLI: `/skills reload`. Validate plugin: `agy plugin validate`. | Project: commit `.claude/skills/ste-humanizer/`. User: copy to `~/.claude/skills/`. Validate: `claude plugin validate .claude/skills` (v2.1.233+). Reload: `/reload-skills`. Disable: `/skills` → `Space` (`.claude/settings.local.json`). Avoid `manifest.json` directly in `~/.claude/skills/`. | Project/user: copy one dir (`.cursor/skills/` or `.agents/skills/`), or `npx skills add <owner>/STE-Humanizer [--global] --agent cursor`. Note `npx skills remove` bugs (`#287`, `#1771`). Uninstall manual: `rm -rf`. Plugin GitHub import needs `.cursor-plugin/plugin.json` (with explicit `"skills"` field) + `.cursor-plugin/marketplace.json`. |

### Evidence Classification by Platform Area

| Area | OpenAI Codex | Google Antigravity | Claude Code | Cursor |
| --- | --- | --- | --- | --- |
| Discovery paths & precedence | `Specification verified` | `Specification verified` | `Specification verified` | `Specification verified` |
| Invocation & auto-activation | `Specification verified` | `Specification verified` | `Specification verified` | `Specification verified` |
| Frontmatter validation rules | `Specification verified` | `Partially verified` (docs omit open-spec optional keys) | `Specification verified` | `Partially verified` (Agents Window docs omit `license`/`compatibility`) |
| Symlink & duplicate bugs | Community-reported (`#11314`, `#22275`, `#44172`) | `Specification verified` (no bug reports cited) | `Specification verified` + upstream `validate-package.py` | Community / staff-confirmed (`#150137`, `#162287`, `#169575`, `#174945`) |
| Runtime loading on this VM | `Untested` (`codex` absent) | `Untested` (`agy` absent; `list_skills` timed out) | `Untested` (`claude` absent) | `Untested` (`cursor`/`grok` absent) |
| Local repo file checks (`CLAUDE.md`, binaries) | `Verified` | `Verified` (`.gemini/skills/` inspected) | `Verified` (`CLAUDE.md` line 3 inspected) | `Verified` |

---

## 3. Portable Frontmatter Decision Record

### Decision: Use the 4-Field Intersection `{name, description, license, metadata}`

Canonical `.agents/skills/ste-humanizer/SKILL.md` (and all byte-identical synced copies) MUST use **only** these four top-level YAML frontmatter fields:

```yaml
---
name: ste-humanizer
description: >
  Write or rewrite text in Strict STE, Natural STE, or Humanized Writing mode
  without changing facts. Use this skill when drafting, editing, simplifying,
  or humanizing documentation, instructions, reports, emails, essays, or
  messages. Do not use for code refactoring or changing factual claims.
license: MIT
metadata:
  version: "1.0.0"
---
```

*(Example shows frontmatter schema only; final description copy is owned by the `SKILL.md` author.)*

### Frontmatter Field Compatibility Matrix

| Field | `agentskills.io` / `skills-ref` | Codex `quick_validate.py` | Humanizer `validate-package.py` | Google Antigravity | Claude Code (CLI / API+Upload) | Cursor (Win / Term) | Decision |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `name` | Required (`1–64`, matches dir) | Required (`1–64`, `[a-z0-9-]`, matches dir) | Not checked | Optional (defaults to dir) | Required/dir default | Required (Win) / optional (Term) | **KEEP** |
| `description` | Required (`1–1024`, non-empty) | Required (`<= 1024`, no `<` or `>`) | Required (`description: \|`) | Required (`<= 1024` rec.) | Required (combined `<= 1536`) | Required (Win) / optional (Term) | **KEEP** |
| `license` | Optional | Allowed | Allowed | Undocumented (open spec) | Allowed / API-valid | Undocumented (Win) / ignored (Term) | **KEEP** |
| `metadata` | Optional (`dict[str, str]`) | Allowed | Required (`metadata.version`) | Undocumented (local: 1/58) | Allowed / API-valid | Allowed (Win) / UI fields (Term) | **KEEP** |
| `compatibility` | Optional (`1–500`, str) | **REJECTED** | **REJECTED** | Undocumented | Allowed / API-valid | Undocumented (Win) / ignored (Term) | **EXCLUDE** |
| `allowed-tools` | Optional (experimental) | Allowed | **REJECTED** | Undocumented | Allowed (applies in `-p`!) | Undocumented (Win) / ignored (Term) | **EXCLUDE** |
| `version` (top-level) | **REJECTED** | **REJECTED** | **REJECTED** | Undocumented | Ignored (CLI) / **ERROR** (API) | Extra/ignored | **EXCLUDE** (use `metadata.version`) |
| `disable-model-invocation` | **REJECTED** | **REJECTED** | Not in allowlist | Undocumented (local: 56/58) | CLI only / **ERROR** (API) | Supported | **EXCLUDE** |
| `disable-slash-command` | **REJECTED** | **REJECTED** | Not in allowlist | Supported (`false` default) | Ignored (CLI) / **ERROR** (API) | Undocumented | **EXCLUDE** |
| `argument-hint` | **REJECTED** | **REJECTED** | Not in allowlist | Undocumented | CLI only / **ERROR** (API) | Term only | **EXCLUDE** |
| `context` (`agent`/`background`) | **REJECTED** | **REJECTED** | Not in allowlist | Undocumented | CLI only / **ERROR** (API) | Undocumented | **EXCLUDE** |
| Other client keys (`user-invocable`, `when_to_use`, `paths`, `icon`, `color`, `model`, `effort`, `hooks`, `shell`, `arguments`, `disallowed-tools`) | **REJECTED** | **REJECTED** | Not in allowlist | Undocumented | CLI subset / **ERROR** (API) | Subset (`paths`, `icon`, `color`, Term keys) | **EXCLUDE** |

### Why Excluded Fields Are Rejected

1. **Why `compatibility` is excluded:** Although `agentskills.io` allows `compatibility` (`<= 500` chars), **Codex `quick_validate.py`** defines `allowed_properties = {"name", "description", "license", "allowed-tools", "metadata"}` and **rejects `compatibility` as an unexpected key**. Upstream **`blader/humanizer/scripts/validate-package.py`** (lines 58–60) also explicitly forbids `^compatibility:`. Pure Markdown prose skills have no special runtime requirements, so omitting `compatibility` satisfies every validator.
2. **Why `allowed-tools` is excluded:** It is experimental in the Agent Skills spec, rejected by `humanizer/scripts/validate-package.py`, ignored for permission grants in Cursor Terminal UI, and adds security risk in Claude Code (project skills' `allowed-tools` apply even in `-p` mode inside untrusted folders). `ste-humanizer` is a writing skill and needs zero pre-approved shell tools.
3. **Why top-level `version` is excluded:** Rejected by `skills-ref`, Codex `quick_validate.py`, Humanizer `validate-package.py`, and claude.ai / Skills API uploads. Store the version as a quoted string under `metadata.version` (for example, `version: "1.0.0"`).
4. **Why `disable-model-invocation`, `disable-slash-command`, `argument-hint`, and `context` are excluded:**
   - **Strict `skills-ref` compliance:** `skills-ref/src/skills_ref/validator.py` uses `strictyaml` and enforces a 6-field `ALLOWED_FIELDS` allowlist. Any client-specific field fails `skills-ref validate`.
   - **Claude API / upload hard errors:** claude.ai uploads, the Skills API, and `package_skill.py` fail with `Unexpected key(s) in SKILL.md frontmatter` on any key outside the 6 spec fields.
   - **Cross-platform auto + slash support:** `ste-humanizer` must work both via explicit slash command (`/ste-humanizer` / `$ste-humanizer`) and via automatic selection from `description`. Setting `disable-model-invocation: true` disables auto-activation (and blocks Claude Code subagent preloading); setting `disable-slash-command: true` hides the skill from Antigravity's `/` menu. Note that Antigravity's docs list `disable-slash-command`, whereas 56/58 local VM skills under `/home/antigravity/.gemini/skills/` carry `disable-model-invocation: true`. Omitting both guarantees uniform behavior everywhere.
   - **`argument-hint` tradeoff:** Adds only minor `/` autocomplete text in Claude Code CLI while breaking byte-identical sync parity and failing claude.ai / Skills API uploads.
   - **`context: fork` breaks writing workflows:** Runs the skill in an isolated subagent without conversation history. `ste-humanizer` needs conversation context and inline rewrite capability.

### Strict YAML Formatting Rules

- Put opening `---` at byte `0` with LF line endings and no UTF-8 BOM.
- Keep `name` strictly ASCII lowercase/digits/hyphens (`^[a-z0-9]+(?:-[a-z0-9]+)*$`, `<= 64` chars) matching folder name `ste-humanizer`.
- Use a folded (`>`) or literal (`|`) YAML block scalar for `description` to prevent unquoted-colon failures under `strictyaml` (note: check compatibility with any custom validator regexes).
- Avoid `<` and `>` inside `description` (Codex rejects them; Claude Code escapes them).
- Quote all `metadata` values as strings (e.g., `version: "1.0.0"`) so `strictyaml`, PyYAML, and `js-yaml` parse identically.
- Note: verify `description` stays well under `1,024` chars (ideal startup footprint ~50–100 tokens; hard ceiling 1,024 chars ≈ 256 tokens).

---

## 4. Key Verified Findings and Decision Records

### DR-01: Byte-Identical Regular-File Mirrors (No Symlinks, No `.codex/skills/`)

- **Canonical source:** `.agents/skills/ste-humanizer/` (read natively by Codex, Antigravity, and Cursor Agents Window / Cloud Agent).
- **Generated mirrors:** `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` (regular copied files, **byte-identical** to canonical).
- **Do NOT generate `.codex/skills/ste-humanizer/`.** Codex has no project-level `.codex/skills/` discovery root. A second copy would be dead at project scope and harmful if copied to `~/.codex/skills/` alongside `~/.agents/skills/`.
- **Why `.claude/skills/` is mandatory:** Claude Code explicitly ignores `.agents/` (`memory.md` line 404).
- **Why `.cursor/skills/` is kept:** Supports Cloud Agent sync, Automations, self-hosted worker `/` menu, and older Cursor versions (`v2.5.26` / `v3.3.27` historical gaps).
- **Why regular files (no symlinks):** GitHub CLI and some installers read git blobs directly and write symlink target paths as plain text (`humanizer/scripts/validate-package.py`). Codex has reported symlinked-root (`#11314`) and recursive-symlink (`#22275`) issues. Cursor Cloud Agent sync moves `~/.cursor/skills/` contents and breaks symlinks (`#174945`).
- **Why byte-identical:** Enables deterministic SHA-256 / `diff -ru` zero-drift checks with no fragile YAML-rewrite transforms.

### DR-02: Duplicate-Discovery Warnings (Cursor and Codex)

- **Cursor consumer repos (`#150137`, `#169575`, `#174945`):** Agents Window scans `.agents/skills/`, `.cursor/skills/`, `.claude/skills/`, and `.codex/skills/` simultaneously. **Consumer repos should install only one copy for Cursor:**
  - Choose `.agents/skills/ste-humanizer/` for portable cross-tool repos (Codex + Antigravity + Cursor Agents Window).
  - Choose `.cursor/skills/ste-humanizer/` when Cloud Agent sync, Automations, self-hosted worker `/` menu, or older Cursor versions are required.
- **Inside the `STE-Humanizer` source repo itself:** Contributors opening this repo in Cursor may see up to three `ste-humanizer` entries in `Customize → Skills` or `/`. Deduplication varies by Cursor version. Document the UI toggle `Settings → Rules, Skills and Subagents → Include Third-Party Plugins, Skills, and Other Configs` for hiding `.claude/skills/`. Because all three copies are byte-identical, there is zero version or behavior conflict even if Cursor shows duplicates.
- **Cursor multi-root workspaces (`#162287`):** Two repos in one multi-root workspace with identical `.cursor/skills/<same-name>/` can cause `/` autocomplete to drop the skill.
- **Codex user scope (`#44172`):** Codex scans both `~/.codex/skills/` (legacy default of `skill-creator` / `skill-installer`) and `~/.agents/skills/` (documented canonical) without deduplicating by `name`. Warn users **never** to install `ste-humanizer` in both user directories.
- **`npx skills remove` warning (`vercel-labs/skills` `#287`, `#1771`):** Automated removal flags can delete shared files under `~/.agents/skills/` or `<cwd>/skills/` in skill repos. Document manual `rm -rf` as the safe fallback.

### DR-03: Codex CLI `0.176.0+` `omit_skill_descriptions` Caveat and `agents/openai.yaml`

- **Critical Codex CLI change (`0.176.0+`):** Codex CLI now omits `description` from the initial model-visible skill catalog by default, displaying only `name` and location (`build-skills.md`, `#67374`). Automatic activation relies primarily on the skill name (`ste-humanizer`) unless users:
  1. Invoke `$ste-humanizer` explicitly (recommended for general writing tasks), **or**
  2. Opt back into descriptions in `~/.codex/config.toml`:
     ```toml
     [features]
     omit_skill_descriptions = false
     ```
  *(Note: `omit_skill_descriptions` was documented in `build-skills.md` and `#67374` on `2026-12-26`, though not yet listed in `config-reference.md`.)*
- **Optional nested `agents/openai.yaml`:** Path is `.agents/skills/ste-humanizer/agents/openai.yaml`. It is read by the Codex harness/UI, not injected as model instructions. Constraints:
  - Quote **all** string values; keep keys unquoted.
  - `interface.short_description`: **25–64 characters**.
  - `interface.default_prompt`: short starting prompt; **must** mention `$ste-humanizer`.
  - Omit `policy.allow_implicit_invocation` (default stays `true`).
  - Sync decision: if added to canonical `.agents/skills/ste-humanizer/agents/openai.yaml`, copy it byte-identically into `.claude/skills/` and `.cursor/skills/` (harmless static metadata) so SHA-256 parity checks need zero exception rules.
- **Exact casing & no nested `SKILL.md`:** Codex ignores `SKILL.MD` (`#20637`) and can recursively register stray nested `SKILL.md` files inside symlinked packages (`#22275`). Assert exactly one `SKILL.md` at the skill root.
- **Other Codex caveats:** `--add-dir` does not discover skills (`#21524`); Codex Cloud repo-skill gap reported (`#52266`); Codex desktop `~/.agents/skills` indexing drift reported (`#28505`); Codex IDE extension supports standalone skills but not plugins.

### DR-04 (Resolved in `CLAUDE.md:3`): `CLAUDE.md` Must Use `@AGENTS.md` Import Syntax

- **Historical inspection (`2026-12-26`, pre-fix):** `CLAUDE.md` line 3 previously read:
  ```markdown
  See [AGENTS.md](./AGENTS.md) for repository conventions.
  ```
- **Why this failed:** Because `CLAUDE.md` exists at the repository root, Claude Code's default `claude-md-or-agents-md` mode loads **`CLAUDE.md` only** and skips `AGENTS.md` (`memory.md` lines 382–384, 461). A prose Markdown link is **not** auto-loaded.
- **Resolution (implemented in `202d5e7`):** Replaced line 3 with `@AGENTS.md` (official Claude Code import syntax). This guarantees `AGENTS.md` loads automatically across Claude Code versions (including pre-v2.1.277 and `instructionFiles: "claude-md"`).

### DR-05: Google Antigravity Budgets and `.agents/rules/` YAML `trigger:` Rule

- **Skill body preload limit:** **24,000 bytes** (after YAML frontmatter; truncated from the bottom). `agy plugin validate` warns above 24,000 bytes.
- **Aggregate customization budget:** **20,000 tokens** shared across all active user skills (`name`, path, `description`), custom subagents, workflows, and MCP tools. Largest items are evicted first to name-only entries.
- **Per-read file ceiling:** **800 lines or 46,080 bytes** (`45 KiB`) for on-demand reads.
- **Remote Agents personal skill upload cap:** **2 MiB and 100 files** per skill folder (local machine global skills do **not** sync to Remote Agents; commit `.agents/skills/` to attached GitHub repos or upload via **Plugins > Skills**).
- **Rules budgets (separate from customization budget):** **24,000 bytes** per rule file (after `@[label](path)` expansion) and **20,000 tokens** aggregate across all rules (largest rule files demoted to `- <path>: <description>` pointers on overflow).
- **`.agents/rules/*.md` mandatory YAML frontmatter:** Every modular rule under `.agents/rules/*.md` (and `~/.gemini/config/rules/*.md`) **must** have YAML frontmatter with a valid snake_case `trigger:` value (`always_on`, `model_decision`, `glob`, or `manual`). Files missing frontmatter or using camelCase (for example `alwaysOn`) are **silently discarded**. `trigger: manual` is **unsupported** in Antigravity CLI.
- **Scan limits:** Flat one-level scan inside `skills/` (except SemVer `skills/<package>/<version>/SKILL.md`). Opening a repo root does not load subfolder `.agents/skills/` or subfolder `AGENTS.md`.
- **Local VM observation:** 57 of 58 skills in `/home/antigravity/.gemini/skills/` are `< 24,000 B` and `< 500` lines (only `reverse-engineer-anything` exceeds both at 35,348 B / 510 lines).
- **Note on root `AGENTS.md`:** Keep `AGENTS.md` short (currently 1,053 bytes) so it consumes minimal space in Antigravity's 20,000-token rules budget and Codex's 32 KiB `project_doc_max_bytes` cap.

### DR-06: Runtime CLIs Unavailable — Honest `Specification verified` Status

- Direct check on `2026-12-26` confirmed zero installed runtimes (`codex`, `claude`, `cursor`, `cursor-agent`, `grok`, `agy`, `skills-ref` all `NOT FOUND`).
- Antigravity's session `list_skills` tool also timed out (`context deadline exceeded`).
- **Policy:** Documentation, `README.md`, and `installation/*.md` must label platform compatibility as **`Specification verified (not runtime-tested in CI)`** until real host-side smoke tests pass. Never claim runtime `Verified` without executed evidence.

---

## 5. Cross-Platform Authoring Rules Derived from This Matrix

| Authoring Rule | Why It Matters Across Platforms |
| --- | --- |
| Keep `SKILL.md` `< 400` lines (hard max `< 500` lines), `< 24,000 B`, and `< 4,000` est. tokens (hard max `< 5,000` tokens). | Passes Agent Skills spec (`< 500` lines / `< 5,000` tokens), Antigravity preload cap (`24,000 B`), and Claude Code compaction budget (`5,000` tokens). |
| Place priority hierarchy, mode selection, and critical rules near the top of `SKILL.md`. | Survives Claude Code's first-5,000-token auto-compaction re-attachment and Antigravity's bottom-truncation at 24,000 B. |
| Front-load core purpose and trigger phrases in the first 1–2 sentences of `description` (plus a brief negative trigger). | Survives Cursor's silent catalog truncation and Claude Code's 1% listing budget while reducing over-triggering in Antigravity. |
| Parse mode overrides from **plain prose** after the command (no `$ARGUMENTS` syntax). | Works identically in Codex (`$ste-humanizer strict ...`), Antigravity (`/ste-humanizer strict ...`), Cursor (`/ste-humanizer strict ...` or sticky Custom Mode), and Claude Code (auto-appends `ARGUMENTS: ...`). |
| Keep supporting files **one level deep** (`references/*.md`, `examples/*.md`) with relative links from skill root. | Supported by all 4 platforms; avoids skipped nested chains and keeps Cursor/global copies self-contained. |
| Keep entire `.agents/skills/ste-humanizer/` bundle well under **2 MiB and 100 files**. | Meets Google Antigravity Remote Agents personal upload limit. |
| Do **not** add `manifest.json` inside `~/.claude/skills/` or stray `SKILL.md` files inside subdirectories. | Avoids pre-v2.1.280 Claude Code `.trash/` hazard and Codex recursive nested-skill registration (`#22275`). |
| Do **not** commit an `alwaysApply: true` Cursor rule or duplicate full skill rules in `AGENTS.md`. | Saves Codex's 32 KiB cap and Antigravity's 20,000-token rules budget; avoids hijacking coding tasks. |

---

## 6. Downstream Implementation Requirements

### `scripts/sync-platforms.py`
1. Copy `.agents/skills/ste-humanizer/` byte-identically to `.claude/skills/ste-humanizer/` and `.cursor/skills/ste-humanizer/` using regular files (no symlinks).
2. Do **not** generate `.codex/skills/ste-humanizer/`.
3. Sync all subdirectories (`references/`, `examples/`, optional `agents/openai.yaml`) so generated copies work standalone when copied to `~/.claude/skills/` or `~/.cursor/skills/`.
4. Remove stale files in generated copies that no longer exist in canonical source.

### `scripts/validate.sh`
1. Enforce exact-case `SKILL.md` (no `SKILL.MD`, exactly one `SKILL.md` inside each skill directory, UTF-8, LF endings, no BOM, no symlinks).
2. Enforce the 4-field frontmatter allowlist `{name, description, license, metadata}` (fail on `compatibility`, `allowed-tools`, top-level `version`, and client-only fields).
3. Validate `name` (`^[a-z0-9]+(?:-[a-z0-9]+)*$`, `<= 64` chars, equals folder name), `description` (`1–1,024` chars, no `<` or `>`, non-empty), and `metadata` (string keys and quoted string values).
4. Enforce size budgets: `SKILL.md` `< 500` lines, `< 24,000` bytes, `< 5,000` estimated tokens; each reference/example file `< 800` lines and `< 46,080` bytes; total bundle `< 2 MiB` and `< 100` files.
5. Validate relative links (resolve inside skill root, no absolute/`~/`/`../` paths, one level deep from `SKILL.md`).
6. Validate zero-drift byte-identical SHA-256 parity across `.agents/skills/ste-humanizer/`, `.claude/skills/ste-humanizer/`, and `.cursor/skills/ste-humanizer/`.
7. If `agents/openai.yaml` exists: verify quoted string values, unquoted keys, `short_description` `25–64` chars, and `$ste-humanizer` in `default_prompt`.
8. Optionally invoke `skills-ref validate` if installed on `PATH`.

### `CLAUDE.md`
- **Implemented (`202d5e7`):** Replaced `See [AGENTS.md](./AGENTS.md) for repository conventions.` with `@AGENTS.md`.

### `installation/*.md`
- Label every platform as `Specification verified (not runtime-tested in CI)`.
- **`codex.md`:** Document `.agents/skills/` and `~/.agents/skills/`; warn against `~/.codex/skills/` duplicates (`#44172`); document CLI `0.176.0+` `omit_skill_descriptions = false` snippet and `$ste-humanizer` explicit invocation; note `[[skills.config]]` disable option.
- **`antigravity.md`:** Document `.agents/skills/`, `~/.gemini/config/skills/` (App+CLI+IDE), `~/.agents/skills/` (cross-tool), Remote Agents upload/repo rules, and `/skills reload`.
- **`claude-code.md`:** Document `.claude/skills/` and `~/.claude/skills/`, `ARGUMENTS:` auto-append, `claude plugin validate .claude/skills`, `/reload-skills`, and `/skills` disable toggle. Note `.agents/` is ignored.
- **`cursor.md`:** Document choosing **one** path for consumer repos (`.agents/skills/` vs `.cursor/skills/`), duplicate-discovery warning for repos with all 3 dirs, `Option+Enter` / `Alt+Enter` sticky Custom Mode, Cloud Agent sync symlink warning (`#174945`), Automations caveat, and `npx skills remove` caution (`#287`, `#1771`).

---

## 7. Host-Side Verification Plan (Historical `2026-12-26`: Upgrade `Specification verified` → `Runtime activation verified` / `Functional behavior verified`)

Execute these checks manually on machines where each client is installed:

| Platform | Runtime Smoke Tests Required |
| --- | --- |
| **OpenAI Codex** | Run `/skills` and confirm single `ste-humanizer` entry. Invoke `$ste-humanizer strict ...` and `$ste-humanizer humanized ...`. Test auto-selection both with default CLI `0.176.0+` settings and with `omit_skill_descriptions = false`. Run `quick_validate.py` against `.agents/skills/ste-humanizer/`. |
| **Google Antigravity** | Confirm skill appears in *Settings > Projects > Customizations* (App) and `/skills` (CLI). Run `/ste-humanizer` and check clickable pill (App). Test natural-language auto-activation. Test Remote Agents discovery from attached GitHub repo. |
| **Claude Code** | Run `claude plugin validate .claude/skills`. Confirm `/skills` lists `ste-humanizer` once. Run `/ste-humanizer strict ...` to verify `ARGUMENTS:` fallback. Verify `@AGENTS.md` loads in session context. Test auto-selection and subagent `skills: [ste-humanizer]` preloading. |
| **Cursor** | Open a single-copy consumer repo and verify one entry in `Customize → Skills`. Test `/` one-shot invocation, `Option+Enter` / `Alt+Enter` sticky Custom Mode, and natural-language auto-activation. Verify duplicate-entry behavior on the `STE-Humanizer` source repo with and without the third-party config toggle. |
| **Reference validator** | Run `skills-ref validate .agents/skills/ste-humanizer` and confirm exit code `0`. |
