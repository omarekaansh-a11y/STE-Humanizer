# Claude Code Agent Skills Compatibility Research

- **Target skill:** `ste-humanizer`
- **Retrieval date:** `2026-12-26` (UTC)
- **Overall evidence classification:** `Specification verified` — the `claude` CLI is **not installed** on this VM (`command -v claude` returned no binary), so no Claude Code runtime behavior was executed or claimed as runtime `Verified`.
- **Upstream inspection classification:** `Source verified` (local read-only clones inspected directly on disk).
- **Secrets check:** Zero API keys, tokens, or credentials recorded in this file.

---

## 1. Documentation Retrieval & Sources

| # | Title | Exact URL | Retrieval Method | Status | Notes |
| --- | --- | --- | --- | --- | --- |
| 1 | Extend Claude with skills (Markdown alternate) | `https://code.claude.com/docs/en/skills.md` | HTTPS `curl` (Firecrawl returned HTTP 401; see note) | HTTP 200 (109,767 B) | Primary normative reference (`Last-Modified: Sat, 26 Dec 2026 04:45:30 GMT`) |
| 2 | Extend Claude with skills (HTML) | `https://code.claude.com/docs/en/skills` | HTTPS `curl` | HTTP 200 (823,097 B) | Advertises `<link rel="alternate" type="text/markdown" href="/docs/en/skills.md">` |
| 3 | Legacy Anthropic docs redirect | `https://docs.anthropic.com/en/docs/claude-code/skills` | HTTPS `curl -I` | HTTP 301 | Redirects to `https://code.claude.com/docs/en/skills` |
| 4 | Legacy Claude docs redirect | `https://docs.claude.com/en/docs/claude-code/skills` | HTTPS `curl -I` | HTTP 301 | Redirects to `https://code.claude.com/docs/en/skills` |
| 5 | Create custom subagents | `https://code.claude.com/docs/en/sub-agents.md` | HTTPS `curl` | HTTP 200 (113,899 B) | Subagent `skills` preloading, startup context, `omitClaudeMd` |
| 6 | How Claude remembers your project (`CLAUDE.md` / `AGENTS.md`) | `https://code.claude.com/docs/en/memory.md` | HTTPS `curl` | HTTP 200 (55,497 B) | `CLAUDE.md` vs `AGENTS.md` precedence and `@AGENTS.md` imports |
| 7 | Explore the `.claude` directory | `https://code.claude.com/docs/en/claude-directory.md` | HTTPS `curl` | HTTP 200 (47,797 B) | Directory map and frontmatter field summary table |
| 8 | Add components to a plugin | `https://code.claude.com/docs/en/plugins/components.md` | HTTPS `curl` | HTTP 200 (39,929 B) | Plugin `skills/` and plugin-root `SKILL.md` conventions |
| 9 | Install and manage plugins | `https://code.claude.com/docs/en/plugins/install.md` | HTTPS `curl` | HTTP 200 (36,739 B) | `/plugin`, enable/disable/update/uninstall flows |
| 10 | Extend Claude Code (overview) | `https://code.claude.com/docs/en/features-overview.md` | HTTPS `curl` | HTTP 200 (29,896 B) | Feature index |
| 11 | Docs index (`llms.txt`) | `https://code.claude.com/docs/llms.txt` | HTTPS `curl` | HTTP 200 | Confirmed canonical page list |

> **Retrieval method note:** Firecrawl REST API (`POST https://api.firecrawl.dev/v1/scrape`) returned `HTTP 401 {"success":false,"error":"Unauthorized: Invalid token"}` on `2026-12-26T23:00:15Z`. Direct HTTPS `curl` against Anthropic's official Markdown endpoints (`code.claude.com/docs/en/*.md`) succeeded with HTTP 200 and full un-truncated content.

---

## 2. How Both Upstream Repos Configure Claude Code

Both upstream repositories use **plugin marketplaces** (`.claude-plugin/`) rather than committing `.claude/skills/`. Neither repo's Claude configuration is identical to STE Humanizer's committed `.claude/skills/ste-humanizer/` layout.

### 2.1 `JarrodAI/asd-ste100-plugin` (`c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`, v1.0.0)

- **`.claude-plugin/marketplace.json`:** Uses `"$schema": "https://anthropic.com/claude-code/marketplace.schema.json"`, defines plugin `asd-ste100-plugin` with `"source": "./"`, `"category": "productivity"`.
- **`.claude-plugin/plugin.json`:** Declares `"name": "asd-ste100-plugin"`, `"version": "1.0.0"`, and `"hooks": "./hooks/claude-codex-hooks.json"`. Does **not** override `skills`, so Claude Code uses the default `skills/` directory (`skills/asd-ste100/SKILL.md`).
- **`hooks/claude-codex-hooks.json`:** Registers two Node.js command hooks (requires `node` on `PATH`, timeout 5s):
  - `SessionStart` (`startup|resume|clear|compact`): runs `node "${CLAUDE_PLUGIN_ROOT}/hooks/activate.js"`, which calls `rules.js:getRules()` (strips YAML frontmatter from `skills/asd-ste100/SKILL.md`) and emits `{ hookSpecificOutput: { hookEventName: "SessionStart", additionalContext: ... } }`.
  - `UserPromptSubmit`: runs `node "${CLAUDE_PLUGIN_ROOT}/hooks/toggle.js"`, matching `asd on`/`asd off`/`stop asd-ste100`/`start asd-ste100`/`normal mode` via regex in `hooks/state.js` and persisting state in `~/.asd-ste100/off`.
- **Frontmatter in `skills/asd-ste100/SKILL.md`:** Only `name` and `description` (2 fields).
- **Install documented in `README.md`:** Two separate prompts:
  - `/plugin marketplace add JarrodAI/asd-ste100-plugin`
  - `/plugin install asd-ste100-plugin@asd-ste100-plugin`
  - Disable/enable: `/plugin disable asd-ste100-plugin@asd-ste100-plugin`, `/plugin enable asd-ste100-plugin@asd-ste100-plugin`.
  - Explicitly states the npm package (`npx @threegroup/asd-ste100-plugin`) does **not** install into Claude Code.

### 2.2 `blader/humanizer` (`772ddef05eaca885ea74a24eb3ff56c96a200a3b`, v5.0.2)

- **`.claude-plugin/marketplace.json`:** Uses `"$schema": "https://json.schemastore.org/claude-code-marketplace.json"`, plugin `humanizer`, `"source": "./"`, MIT license, keywords. (Note: `CHANGELOG.md` records removing `$schema` from `plugin.json` in an earlier release to avoid a sync warning; `marketplace.json` still retains it.)
- **`.claude-plugin/plugin.json`:** Declares `"name": "humanizer"`, `"version": "5.0.2"`, `"license": "MIT"`, and **`"skills": ["./"]`** — pointing the Claude plugin loader directly at the **repo root `SKILL.md`**.
- **Duplicate CLI copy:** `skills/humanizer/SKILL.md` is a **byte-identical regular file** copy of root `SKILL.md` (verified via `cmp`: `IDENTICAL`). Not a symlink, because GitHub CLI reads blobs directly and would install a symlink's target path as text (`scripts/validate-package.py`). `.gitattributes` marks `/skills export-ignore` so ZIP downloads for Claude Desktop include only root `SKILL.md`.
- **Frontmatter in `SKILL.md`:** Uses `name`, `description`, `license: MIT`, `metadata: { version: "5.0.2" }`.
- **Notable upstream validator rule (`scripts/validate-package.py:58-60`):** Explicitly **rejects** `version:`, `compatibility:`, and `allowed-tools:` as unsupported YAML fields — even though both the Agent Skills spec and Claude Code official docs allow `compatibility` and `allowed-tools`. (Humanizer enforces `metadata.version` instead of top-level `version`.)
- **Install documented in `README.md`:**
  - `/plugin marketplace add blader/humanizer`
  - `/plugin install humanizer@humanizer` (states Claude Code 2.1.142+ required)
  - Older versions fallback: `npx skills add blader/humanizer --global --agent claude-code`.
  - Claude.ai / Claude Desktop: upload GitHub ZIP in Settings.

---

## 3. Verification Matrix — Claude Code Skill Behavior

All rows below are **`Specification verified`** from `code.claude.com/docs/en/*.md` retrieved `2026-12-26`.

| Area | Verified Behavior | Source Section |
| --- | --- | --- |
| **Project skill path** | `.claude/skills/ste-humanizer/SKILL.md`. Loads for sessions started in the repo or any subdirectory up to the repo root (and in linked git worktrees lacking their own `.claude/skills/` on v2.1.277+). Commit to git to share with the team. | `skills.md` § *Choose where skills load*, § *Load skills in monorepos and subdirectories* |
| **User (personal) skill path** | `~/.claude/skills/ste-humanizer/SKILL.md`. Available in all local projects on that machine. **Not** read by Cowork or cloud sessions (use claude.ai account upload or repo `.claude/skills/` there). | `skills.md` § *Choose where skills load*, § *Use skills in Cowork and cloud sessions* |
| **Enterprise / additional-dir / plugin / synced / MCP** | Also loads from managed settings dir `.claude/skills/`, `--add-dir` / `/add-dir` `.claude/skills/` (prefixed `/<dir>:<name>` on clash in v2.1.309+), plugins (`<plugin>/skills/<name>/SKILL.md` as `/plugin-name:skill-name`, or plugin-root `SKILL.md`), claude.ai synced skills (`~/.claude/skills/synced/`, terminal sync in v2.1.273+), and MCP server skills (v2.1.331+). | `skills.md` § *Choose where skills load*, § *Skills synced from claude.ai*, § *Skills from MCP servers* |
| **Does Claude Code read `.agents/skills/`?** | **No.** `memory.md` explicitly states under *When Claude Code reads AGENTS.md* that Claude does **not** read `AGENTS.local.md`, `AGENTS.override.md`, or **anything under a `.agents/` directory**. Therefore, STE Humanizer **must** keep `.claude/skills/ste-humanizer/` synced from canonical `.agents/skills/ste-humanizer/`. | `memory.md` § *When Claude Code reads AGENTS.md* (line 404); `skills.md` § *Choose where skills load* |
| **Slash invocation (`/ste-humanizer`)** | Both the directory name (`ste-humanizer`) and frontmatter `name` invoke the skill. Must be at the **start** of the message to run directly (`/ste-humanizer strict ...`). Mid-message `/ste-humanizer` (as a separate word without attached punctuation) only grants Claude *permission* to invoke it. Multiple inline skills can be stacked at the start of a terminal prompt (first + up to 5 more). | `skills.md` § *How a skill gets its command name*, § *Where you write the skill's name*, § *Stack several skills in one message* |
| **Name collision precedence** | Enterprise > personal (`~/.claude/skills/`) > project (`.claude/skills/`). Custom skills override `.claude/commands/` and most built-in commands/bundled skills (except reserved `ship`, `ship-local`, `steward`). Plugin skills namespace as `/plugin-name:skill-name` so both load. | `skills.md` § *Resolve skills that share a name* |
| **Reserved names & forbidden chars** | Reserved folder names: `synced` (case-insensitive), `anthropic-skills`, `anthropic-skills:*`. Forbidden chars in command/frontmatter `name`: zero-width spaces, control chars, private-use/unassigned glyphs, bidi chars, non-plain/double/edge spaces, `<`, `>`. `ste-humanizer` is completely clean. | `skills.md` § *Choose where skills load*, § *Characters a skill name can't hold* |
| **Auto-selection via `description`** | Claude loads every active skill's `name` + `description` (+ `when_to_use`) into the system skill listing. Combined `description` + `when_to_use` is **capped at 1,536 characters** (configurable via `skillListingMaxDescChars`). The total listing budget scales at **1% of the model's context window** (`skillListingBudgetFraction` or `SLASH_COMMAND_TOOL_CHAR_BUDGET`). On overflow, least-used skill descriptions are dropped first. Angle brackets `<`/`>` are escaped as `&lt;`/`&gt;`. | `skills.md` § *Frontmatter reference*, § *Skill descriptions are cut short*, § *Angle brackets in a skill description* |
| **Frontmatter parsing quirk** | Opening `---` must be line 1. Unknown keys are silently ignored in Claude Code CLI (no error). Malformed YAML causes the skill to load with empty metadata — `/ste-humanizer` still works, but auto-selection via `description` fails silently (detectable via `--debug` or `claude plugin validate .claude/skills`). | `skills.md` § *Frontmatter reference*, § *Skill not triggering* |
| **Outside-Claude hard error** | **Critical:** claude.ai skill uploads, the Skills API, and `package_skill.py` (`anthropics/skills`) allow **only** the 6 Agent Skills spec fields: `name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools`. Any Claude-only key causes a **hard error** (`Unexpected key(s) in SKILL.md frontmatter: ...`). | `skills.md` § *Using skill frontmatter outside Claude Code* |
| **`$ARGUMENTS` substitution** | `$ARGUMENTS` = full arg string; `$ARGUMENTS[N]` / `$N` = 0-based shell-quoted arg; `$name` = named arg from `arguments` frontmatter. **Key fallback:** if *no* placeholder receives an argument, Claude Code automatically **appends `ARGUMENTS: <your input>`** to the end of the rendered skill content. Passed arguments are inserted literally (no recursive expansion of `$1`/`$ARGUMENTS`). Use `\$` to escape a literal `$` before digits/`ARGUMENTS`/declared names. | `skills.md` § *Available string substitutions*, § *Pass arguments to skills* |
| **Dynamic path variables** | `${CLAUDE_SKILL_DIR}`, `${CLAUDE_PROJECT_DIR}`, `${CLAUDE_SESSION_ID}`, `${CLAUDE_EFFORT}`, and (plugins only) `${CLAUDE_PLUGIN_ROOT}`, `${CLAUDE_PLUGIN_DATA}`. | `skills.md` § *Available string substitutions* |
| **Reference loading & progressive disclosure** | Supporting files (`references/`, `examples/`, `scripts/`) live inside the skill directory and are referenced from `SKILL.md` with relative Markdown links (`[file](references/foo.md)`). They are not loaded until Claude opens them. Recommended `SKILL.md` length: **under 500 lines**. | `skills.md` § *Add supporting files* |
| **Context lifecycle & compaction** | Rendered `SKILL.md` enters the conversation once and persists across turns (Claude Code does **not** re-read it on later turns; identical re-invocations add a short "already loaded" note). On auto-compaction, Claude Code re-attaches the **first 5,000 tokens** of each invoked skill, sharing a **25,000-token combined budget** (most-recently-invoked first). Put critical rules/mode logic near the top of `SKILL.md`. | `skills.md` § *Skill content lifecycle*, § *Claude stops following a skill* |
| **Dynamic context injection** | `` !`<command>` `` and fenced ```` ```! ```` run shell commands before sending skill content to Claude (not applicable to `ste-humanizer`; disabled via `disableSkillShellExecution: true`; blocked in Cowork desktop). | `skills.md` § *Inject dynamic context* |
| **Settings overrides** | `skillOverrides` in settings (`.claude/settings.local.json`, written via `/skills` menu) accepts `"on"`, `"name-only"`, `"user-invocable-only"`, `"off"` — lets users tune visibility without editing `SKILL.md`. Does not affect marketplace plugins. | `skills.md` § *Override skill visibility from settings* |
| **`CLAUDE.md` vs `AGENTS.md`** | Starting in **v2.1.277**, Claude Code natively reads `AGENTS.md` when no `CLAUDE.md`, `.claude/CLAUDE.md`, or `CLAUDE.local.md` exists in the cwd or above it (default `claude-md-or-agents-md`). If a `CLAUDE.md` **does** exist, Claude reads `CLAUDE.md` **only** unless `CLAUDE.md` uses an `@AGENTS.md` import or the user sets `instructionFiles: "claude-md-and-agents-md"`. Prose links like `See [AGENTS.md](./AGENTS.md)` are **not** auto-loaded! | `memory.md` § *AGENTS.md*, § *Remove an earlier AGENTS.md workaround*, § *Share one file with other coding tools* |
| **Subagent compatibility** | Two directions: (1) Skill with `context: fork` + `agent` runs in an isolated subagent (no conversation history; `background: true` by default; `Explore`/`Plan` omit `CLAUDE.md`) — **unsuitable** for `ste-humanizer` because guideline-only skills return no meaningful output and need conversation context. (2) Custom subagent (`.claude/agents/*.md`) with `skills: [ste-humanizer]` preloads the **full `SKILL.md` content** at startup (up to 32 distinct skills). Preloading requires `disable-model-invocation` to be `false`/omitted! Subagents can also invoke unlisted skills via the `Skill` tool. | `skills.md` § *Run skills in a subagent*; `sub-agents.md` § *Preload skills into subagents* |
| **Symlinks** | Enterprise, personal, and project `<skill-name>` directories may be symlinks; Claude Code deduplicates targets so the skill loads once. (However, avoid symlinks in git because GitHub CLI / `npx skills` may mishandle them.) | `skills.md` § *Choose where skills load*; `humanizer/scripts/validate-package.py` |
| **Live reload & validation CLI** | Watches `~/.claude/skills/`, project `.claude/skills/`, and `--add-dir` `.claude/skills/` for `SKILL.md` edits (except bare mode); manual refresh via `/reload-skills`. Frontmatter validation: `claude plugin validate .claude/skills` (v2.1.233+). Usage/cost audit: `/skill-doctor` (v2.1.252+) and `/doctor prompt-audit` (v2.1.283+). | `skills.md` § *Edit a skill during a session*, § *Find unused skills*, § *Skill not triggering* |

---

## 4. Complete Claude Code Frontmatter Reference (20 Fields)

Verified from `code.claude.com/docs/en/skills.md` § *Frontmatter reference* and `claude-directory.md` § *Frontmatter fields by file*:

| Field | Agent Skills Spec (Portable)? | Claude Code Purpose | Relevant to `ste-humanizer`? |
| --- | --- | --- | --- |
| `name` | **Yes** | Command name in `/` menu; defaults to dir name | **Yes** (`ste-humanizer`) |
| `description` | **Yes** | Auto-selection trigger text (combined w/ `when_to_use` ≤ 1,536 chars) | **Yes** (concise, trigger-rich) |
| `license` | **Yes** | License identifier (ignored by Claude runtime) | **Yes** (`MIT`) |
| `compatibility` | **Yes** | Environment notes (≤ 500 chars; ignored by Claude runtime) | Optional (note: upstream `humanizer` validator rejects it) |
| `metadata` | **Yes** | Free-form YAML map (ignored by Claude runtime; drops non-maps) | **Yes** (`version: "1.0.0"`, etc.) |
| `allowed-tools` | **Yes** | Pre-approved tools while active (applies even in `-p` untrusted dirs!) | **No** (pure writing skill; omit for least privilege) |
| `when_to_use` | No (Claude-only) | Extra trigger phrases appended to `description` (shares 1,536-char cap) | No (keep triggers in `description`) |
| `argument-hint` | No (Claude-only) | Autocomplete hint in `/` menu (e.g. `[strict\|natural\|humanized]`) | Tempting, but **omit** (see §6) |
| `arguments` | No (Claude-only) | Named positional `$name` arguments | No (auto-appended `ARGUMENTS:` handles it) |
| `disable-model-invocation` | No (Claude-only) | `true` blocks auto-selection, subagent preloading, & scheduled runs | **No** (must remain auto-selectable & preloadable) |
| `user-invocable` | No (Claude-only) | `false` hides from `/` menu | **No** (must remain invocable via `/ste-humanizer`) |
| `disallowed-tools` | No (Claude-only) | Denies listed tools for the rest of the turn | No |
| `model` | No (Claude-only) | Model override on `/name` invocation | No (respect user's model choice) |
| `effort` | No (Claude-only) | Effort level override (`low`..`max`) for rest of turn | No |
| `context` | No (Claude-only) | `fork` runs in isolated subagent | **No** (breaks conversation-aware writing & inline edits) |
| `agent` | No (Claude-only) | Subagent type when `context: fork` is set | No |
| `background` | No (Claude-only) | `false` waits for forked subagent result | No |
| `hooks` | No (Claude-only) | YAML hook definitions scoped to skill | No (zero runtime hooks needed) |
| `paths` | No (Claude-only) | File-glob activation filter | No (applies to prose/messages/docs broadly) |
| `shell` | No (Claude-only) | `bash` or `powershell` for `` !`cmd` `` injection | No (no shell injection used) |

> **Hard-error reminder:** Any field outside the top 6 rows causes `package_skill.py`, claude.ai uploads, and the Skills API to fail with `Unexpected key(s) in SKILL.md frontmatter: ...`.

---

## 5. High-Value Finding on Current `STE-Humanizer/CLAUDE.md`

During repo inspection (`local file inspected`, not edited), `STE-Humanizer/CLAUDE.md` currently contains:

```markdown
# CLAUDE.md — STE Humanizer

See [AGENTS.md](./AGENTS.md) for repository conventions.
```

Because `CLAUDE.md` exists at the repository root, Claude Code's default `claude-md-or-agents-md` mode reads **`CLAUDE.md` instead of `AGENTS.md`** (`memory.md` lines 382–384, 461). A prose Markdown link (`See [AGENTS.md](./AGENTS.md)`) is **not** automatically imported — Claude only sees `AGENTS.md` if it chooses to read it.

**Recommended follow-up (for the coordinator / implementation phase):** Replace line 3 with `@AGENTS.md` (official import syntax) so Claude Code always loads `AGENTS.md` automatically alongside the Claude-specific skill notes, even on versions before v2.1.277 or when `instructionFiles` is set to `claude-md`.

---

## 6. Recommendation: Byte-Identical vs. Claude-Specific Frontmatter

### Decision: **Keep `.claude/skills/ste-humanizer/` BYTE-IDENTICAL to canonical `.agents/skills/ste-humanizer/`**

Do **not** inject Claude-specific frontmatter fields into the generated `.claude/skills/ste-humanizer/SKILL.md` in v1.0.0. Restrict `SKILL.md` frontmatter to the portable Agent Skills spec subset (`name`, `description`, `license`, `metadata`).

### Justification (Especially Against A3 Hash / Drift Validation)

1. **A3 Zero-Drift & SHA-256 Hash Integrity:**
   - `AGENTS.md` and `CLAUDE.md` mandate that `.agents/skills/ste-humanizer/` is the single canonical source and `.claude/skills/ste-humanizer/` is a generated copy verified by `scripts/validate.sh`.
   - Keeping all generated files byte-identical lets A3 validation run a **trivial, deterministic SHA-256 / byte-equality check** (`diff -ru` or per-file SHA-256 manifest, matching `blader/humanizer`'s `cli_skill.read_bytes() == SKILL_PATH.read_bytes()` invariant).
   - Adding Claude-only frontmatter breaks byte-identity and forces A3 to maintain a fragile YAML-rewrite/stripping parser or per-platform hash allowlist — turning a strict zero-drift invariant into an exception-prone transform.
2. **Cross-Surface Claude Compatibility (claude.ai, Cowork, Skills API):**
   - Official docs explicitly warn that `argument-hint` (and every other Claude-only key) **hard-errors** when the skill is uploaded to claude.ai, used via the Skills API, or packaged with `package_skill.py`. A byte-identical spec-compliant `SKILL.md` works unchanged across Claude Code CLI, VS Code, Desktop, Cowork, cloud sessions, claude.ai upload, and the Skills API.
3. **Mode Selection Works Cleanly Without `$ARGUMENTS` or `arguments:`:**
   - Official docs guarantee that when a skill body contains no `$ARGUMENTS` placeholder, Claude Code automatically appends `ARGUMENTS: <your input>` to the rendered prompt when a user invokes `/ste-humanizer strict ...` or `/ste-humanizer humanized`.
   - Writing mode-override parsing instructions in plain prose in the canonical `SKILL.md` (without literal `$ARGUMENTS` syntax that other platforms would leave unexpanded) gives identical UX on Claude Code, Codex, Cursor, and Antigravity.
4. **No Behavioral Need for Claude-Only Flags:**
   - `ste-humanizer` must be both user-invocable (`/ste-humanizer`) and model-invocable (auto-selected via `description`), and preloadable into custom subagents (`skills: [ste-humanizer]`). Default frontmatter (both `disable-model-invocation` and `user-invocable` omitted) delivers all three.
   - `context: fork` would break conversation-context access; `allowed-tools` is unnecessary (and adds security review burden since Claude Code honors it even in untrusted `-p` runs); `hooks` and `` !`cmd` `` add runtime execution dependencies that contradict the pure-skill design.
5. **Tradeoff Check — `argument-hint`:**
   - The sole cosmetic gain of Claude-specific frontmatter is autocomplete hint text (`argument-hint: "[strict|natural|humanized] [text]"`) in the `/` menu.
   - Giving up A3 byte-identity *and* claude.ai / Skills API upload compatibility for a minor autocomplete hint is a poor trade. Users who want local visibility tweaks already have `.claude/settings.local.json` (`skillOverrides`). If a future release adds a dedicated Claude Code marketplace plugin (`.claude-plugin/`), plugin-level packaging belongs outside the synced `.claude/skills/` copy.
6. **Regular Files, Not Symlinks:**
   - Commit `.claude/skills/ste-humanizer/` as regular copied files (consistent with `decisions.tsv` and `humanizer/scripts/validate-package.py`), not symlinks, so GitHub-based installers and archive downloads always materialize real content.

---

## 7. Install, Update, and Uninstall Workflows (`installation/claude-code.md` inputs)

- **Project install (recommended for teams):** Commit `.claude/skills/ste-humanizer/` (already present in repo) — Claude Code discovers it automatically in local sessions, subdirectories, worktrees (v2.1.277+), and cloud sessions.
- **Personal (global) install:** Copy `.claude/skills/ste-humanizer/` to `~/.claude/skills/ste-humanizer/` (works across all local projects; **not** loaded in Cowork or cloud sessions).
  - Update: replace directory contents from the latest release tag (or re-run install script). Live change detection picks up `SKILL.md` edits immediately, or run `/reload-skills`.
  - Uninstall: `rm -rf ~/.claude/skills/ste-humanizer` (or remove `.claude/skills/ste-humanizer` for project scope).
- **Verify installation:** Run `claude plugin validate .claude/skills` (v2.1.233+) or `claude plugin validate ~/.claude/skills`, check `/skills` inside a session, or ask `What skills are available?`.
- **Disable temporarily without deleting:** Run `/skills` → select `ste-humanizer` → `Space` to cycle to `user-only` (`user-invocable-only`) or `off`, persisted in `.claude/settings.local.json`.
- **Cowork / cloud / claude.ai Desktop:** Upload a ZIP containing the `ste-humanizer/` directory (with spec-only frontmatter) via **claude.ai → Settings / Customize → Skills**, or commit `.claude/skills/ste-humanizer/` into the repository for cloud coding sessions.
- **Preloading in a custom subagent (optional):** Add `skills: [ste-humanizer]` in `.claude/agents/<name>.md` frontmatter.

---

## 8. Known Limitations & Edge Cases

1. **No native `.agents/skills/` discovery:** Claude Code explicitly ignores `.agents/` — the synced `.claude/skills/ste-humanizer/` copy is mandatory.
2. **Description truncation & budget:** `description` + `when_to_use` capped at 1,536 chars; total listing budget is 1% of context window. Keep `description` crisp with key triggers front-loaded.
3. **Compaction truncation:** After auto-compaction, Claude Code re-attaches only the **first 5,000 tokens** of each skill within a **25,000-token combined budget**. Keep core rules, priority hierarchy, and mode selection near the top of `SKILL.md`, and keep `SKILL.md` under 500 lines.
4. **No re-read across turns:** Once invoked, `SKILL.md` stays as one conversation message and is not re-read on later turns. Guidance must read as standing instructions.
5. **Pre-v2.1.280 `manifest.json` hazard:** Never place a file named `manifest.json` directly inside `~/.claude/skills/` (older Claude Code versions moved listed folders into `~/.claude/skills/.trash/`).
6. **Sandbox nested-skill limit:** When sandbox mode is enabled, nested subdirectory `.claude/skills/` do not auto-load on file touch (root `.claude/skills/ste-humanizer/` is unaffected when sessions start at repo root).
7. **Security surface of `allowed-tools`:** Project skills' `allowed-tools` apply even in `-p` mode in untrusted folders — omitting `allowed-tools` eliminates this risk completely.
8. **Environment gap on this VM:** `claude` CLI is not installed, so slash invocation, `ARGUMENTS:` appending, `claude plugin validate`, and subagent preloading remain `Specification verified` until tested on a machine with Claude Code installed.
