# Cursor Compatibility Research

- **Target platform:** Cursor (Agents Window / IDE, Legacy CLI `cursor-agent`, Terminal UI `grok`, Cloud Agents)
- **Retrieval date:** `2026-12-26` (UTC)
- **Evidence classification:** **`Specification verified`** (neither `cursor`, `cursor-agent`, nor `grok` is installed on this VM; verified with `command -v cursor cursor-agent grok`, exit status with no matches). Community bug reports from `forum.cursor.com` are cited separately as **Community / staff-confirmed report**, not runtime verification on this VM.
- **Documentation note:** As of `2026-12-26`, fetching official `https://cursor.com/docs/*` URLs returns HTTP 200 content branded under SpaceXSI Docs / Grok Build, splitting guidance between two surfaces: **Agents Window** (IDE / desktop) and **Terminal UI** (`grok`). Both surfaces are documented separately below where they diverge.

---

## 1. Sources & Retrieval Log

| # | Source | URL / Local Path | Last Updated (per page) | Retrieved |
| --- | --- | --- | --- | --- |
| 1 | Official Cursor Agent Skills docs (HTML & Markdown) | https://cursor.com/docs/skills (`https://cursor.com/docs/skills.md`) | November 23, 2026 | `2026-12-26` |
| 2 | Official Cursor Rules docs | https://cursor.com/docs/rules | December 18, 2026 | `2026-12-26` |
| 3 | Official Cursor Customize overview | https://cursor.com/docs/customize-cursor | December 9, 2026 | `2026-12-26` |
| 4 | Official Plugins reference (mirrored surface docs) | https://docs.grok.com/build/agents-window/reference/plugins | December 9, 2026 | `2026-12-26` |
| 5 | Official Prompting / Custom Modes docs | https://docs.grok.com/build/agents-window/agent/prompting | November 23, 2026 | `2026-12-26` |
| 6 | Official Terminal UI Skills, plugins & marketplaces docs | https://docs.grok.com/build/features/skills-plugins-marketplaces | November 23, 2026 | `2026-12-26` |
| 7 | Agent Skills open standard specification | https://agentskills.io/specification | — | `2026-12-26` |
| 8 | Upstream `blader/humanizer` Cursor plugin manifest | `scratch/upstream/humanizer/.cursor-plugin/plugin.json` (lines 1–13, commit `772ddef05eaca885ea74a24eb3ff56c96a200a3b`) | — | `2026-12-26` |
| 9 | Upstream `blader/humanizer` docs & validator | `scratch/upstream/humanizer/AGENTS.md` (lines 19, 29–30), `README.md` (lines 113–117), `scripts/validate-package.py` (lines 34, 75, 99–102, 113) | — | `2026-12-26` |
| 10 | Cursor Forum: Duplicate Skills Loading | https://forum.cursor.com/t/critical-issue-duplicate-skills-loading-causing-context-window-waste-and-confusion/150137 | Jan 28, 2026 | `2026-12-26` |
| 11 | Cursor Forum: Duplicate skills and unknown origins | https://forum.cursor.com/t/duplicate-skills-and-unknown-origins/169575 | Aug 26–28, 2026 | `2026-12-26` |
| 12 | Cursor Forum: Multi-root identical skill name collision | https://forum.cursor.com/t/workspace-skill-resolution-issue-with-identical-skill-names/162287 | Jun 3, 2026 | `2026-12-26` |
| 13 | Cursor Forum: `.agents/skills` in `<available_skills>` | https://forum.cursor.com/t/cursor-agent-skills-in-agents-skills/161142 | May 20, 2026 | `2026-12-26` |
| 14 | Cursor Forum: `.agents/skills` discovery (v2.5.26) | https://forum.cursor.com/t/agents-skills-discovery/151764 | Feb 13, 2026 | `2026-12-26` |
| 15 | Cursor Forum: Skill description truncation | https://forum.cursor.com/t/skill-descriptions-are-truncated-in-initial-agent-context/163761 | Jun 22–27, 2026 | `2026-12-26` |
| 16 | Cursor Forum: Cloud Agent Skills slash menu | https://forum.cursor.com/t/cursor-cloud-agent-skills/164400/11 | Jun 30, 2026 | `2026-12-26` |
| 17 | Cursor Forum: Cloud Agent Sync overwrite bug | https://forum.cursor.com/t/sync-skills-for-cloud-agents-overwrote-local-cursor-skills-with-an-old-snapshot-then-hung-at-50-of-50/174945 | Oct 15, 2026 | `2026-12-26` |
| 18 | `vercel-labs/skills` CLI (`npx skills`) | https://github.com/vercel-labs/skills (and issues #287, #1034, #1771) | Dec 22–23, 2026 | `2026-12-26` |

---

## 2. Skill Discovery Paths

**Evidence:** `Specification verified` (Source #1, #3, #6).

Cursor discovers skills recursively from skill root directories, identifying each skill by the folder directly containing `SKILL.md` (intermediate category subfolders are purely organizational).

### 2.1 Discovery Matrix by Surface

| Scope | Agents Window / IDE & Legacy CLI (`cursor-agent`) | Terminal UI (`grok`) | Hosted Cloud Agent | Self-Hosted Worker |
| --- | --- | --- | --- | --- |
| **Project (native)** | `.cursor/skills/` | `./.grok/skills/`, plugin skills, `[skills] paths` | Committed repo `.cursor/skills/` and `.agents/skills/` | Committed repo `.cursor/skills/` and `.agents/skills/` |
| **Project (portable / compat)** | `.agents/skills/`, `.claude/skills/`, `.codex/skills/` | Not listed in Terminal UI docs at project scope (Claude Code compat section notes it reads Claude skills alongside `.grok/`, no `.agents/skills/` project path documented) | Same as repo checkout | Same as repo checkout |
| **User (native)** | `~/.cursor/skills/` | `~/.grok/skills/` | **No** (unless **Sync Skills for Cloud Agents** is enabled) | Yes — worker's own `~/.cursor/skills/` (shown in `/` menu) |
| **User (portable / compat)** | `~/.agents/skills/`, `~/.claude/skills/`, `~/.codex/skills/` | `~/.agents/skills/` | **No** (not synced) | Agent can read worker's `~/.agents/skills/`, but **not** listed in `/` menu |

Key details from Sources #1 and #3:
- For **Agents Window**, `.cursor/skills/ste-humanizer/SKILL.md` and `.agents/skills/ste-humanizer/SKILL.md` are both first-class project discovery paths.
- For compatibility, Agents Window **also** loads `.claude/skills/`, `.codex/skills/`, `~/.claude/skills/`, and `~/.codex/skills/`.
- `~/.agents/skills/` is documented as *"the only directory both surfaces read, so put a skill there when you want it in both."*
- **Nested monorepo discovery:** Any `.cursor/skills/` or `.agents/skills/` inside a subdirectory is discovered and automatically scoped to files inside that subdirectory (similar to `paths` frontmatter).
- **Automations caveat:** Automation runs do **not** load synced personal skills (even when set to Run as Me); commit skills to the repo's `.cursor/skills/` folder for automations.
- **Sync caveat:** Only `~/.cursor/skills/` is synced when **Sync Skills for Cloud Agents** is enabled (`Settings → Agents → Context and Tools`). Project skills and `~/.agents/skills/` stay local.
- **Third-party toggle (Community/staff-confirmed, Source #11):** `Settings → Rules, Skills and Subagents → Include Third-Party Plugins, Skills, and Other Configs` disables third-party config detection (Claude/Codex directories).

---

## 3. Invocation, Auto-Selection, and Custom Modes

**Evidence:** `Specification verified` (Sources #1, #5, #6).

| Mechanism | Behavior |
| --- | --- |
| **Automatic selection** | On startup, Cursor injects discovered skill `name` and `description` into agent context. The agent selects a skill automatically when the user's request matches its `description` (unless `disable-model-invocation: true` or scoped out via `paths`). |
| **Manual `/` invocation** | Type `/` in Agent chat and search by skill folder `name` (e.g., `/ste-humanizer`). Attaches the skill to **one message** and fades as the conversation continues. |
| **Custom Mode (sticky session)** | Select the skill in the `/` menu and press `Option+Enter` / `Alt+Enter` (Mac) or `Alt+Enter` (Windows), or click **Use as Mode**. Keeps the skill active on **every turn** until exited. Available in both Agents Window and Terminal UI. |
| **Viewing discovered skills** | Open **Customize → Skills** in the sidebar. Skills from plugins or projects appear alongside rules in the *Agent Decides* section. |
| **Built-in skills** | Cursor ships built-ins including `/create-skill`, `/create-rule`, `/migrate-to-skills`, `/review`, `/loop`, etc., which share the `/` menu. |

**Note for `ste-humanizer` mode selection:** Cursor does not document `$ARGUMENTS` substitution like Claude Code; explicit mode overrides (e.g., `strict`, `natural`, `humanize`) must work as natural-language prompt text after `/ste-humanizer` (e.g., `/ste-humanizer strict <text>` or *"use ste-humanizer in humanize mode"*).

---

## 4. `SKILL.md` Frontmatter Compatibility

**Evidence:** `Specification verified` (Sources #1, #4, #6, #7).

### 4.1 Field-by-Field Matrix

| Field | Agent Skills Spec (`agentskills.io`) | Cursor Agents Window (`cursor.com/docs/skills`) | Cursor Terminal UI (`grok`) | Recommendation for `ste-humanizer` |
| --- | --- | --- | --- | --- |
| `name` | **Required.** 1–64 chars, lowercase `a-z`, `0-9`, `-`; no leading/trailing/consecutive `-`; must match parent folder name. | **Required.** Lowercase letters, numbers, and hyphens only. Must match parent folder name. | Optional (defaults to directory name). | **Include** (`ste-humanizer`). |
| `description` | **Required.** 1–1024 chars; what it does + when to use it. | **Required.** Used for auto-selection. Cloud Agents warn if missing/unparseable. | Optional (defaults to first body paragraph). | **Include** — keep trigger keywords front-loaded (see truncation risk §8.3). |
| `disable-model-invocation` | Not in core spec table | Optional boolean (`true` = explicit `/skill-name` only, no auto-apply). | Supported (default `false`). | **Omit** (or `false`) so auto-selection works. |
| `license` | Optional (short license name or file ref). | Not documented on Agents Window page. | Accepted and **ignored** (per Source #6: *"Extra keys are ignored"* / *"accepts model, effort, license, and compatibility and does not apply them"*). | Safe to include if desired for open-standard compliance; verify no parse warning. |
| `compatibility` | Optional (1–500 chars, env requirements). | Not documented on Agents Window page. | Accepted and **ignored**. | Optional; note upstream `blader/humanizer` validator rejects `compatibility:` (Source #9). |
| `metadata` | Optional string→string map. | Optional arbitrary key-value mapping. | String map; `author` and `short-description` shown in UI. | **Include** (e.g., `version`, `author`). |
| `paths` | Not in core spec | Optional glob(s) (list or comma-separated string) scoping when skill surfaces. (Legacy `globs` fallback still accepted.) | Gitignore globs; hidden until matching file touched. | **Omit** — `ste-humanizer` should apply regardless of open file type. |
| `icon` / `color` | Not in core spec | Optional badge styling for Custom Modes (`beaker`, `book-open`, `green`, `blue`, etc.). | Not listed on Terminal UI page. | **Omit** from canonical portable file to stay minimal and cross-platform clean. |
| `allowed-tools` | Optional (experimental) | Not documented on Agents Window page. | Accepted; *does not grant or restrict tools*. | **Omit** (upstream `humanizer` also forbids it). |
| `user-invocable` / `argument-hint` / `when-to-use` | Not in core spec | Not documented on Agents Window page. | Supported on Terminal UI. | **Omit** from canonical portable file. |

**Important validation detail:** Agents Window docs explicitly warn that in Cloud Agents, a skill whose `SKILL.md` can't be read, has unparseable YAML frontmatter, or lacks `description` triggers a run warning naming the skill (and disables auto-selection).

---

## 5. Progressive Disclosure & Reference Loading

**Evidence:** `Specification verified` (Sources #1, #7).

Cursor explicitly documents the Agent Skills optional directory layout:
- `scripts/` — executable code (Bash, Python, JS, etc.), referenced using **relative paths from the skill root** (e.g., `scripts/validate.py`).
- `references/` — additional documentation loaded **on demand** when the agent needs it.
- `assets/` — static resources (templates, images, data files).

Cursor keeps context efficient by loading resources progressively: the agent reads `SKILL.md` when invoked/selected and then uses its file-read/shell tools to load referenced files under `references/`, `scripts/`, or `assets/` only as needed.

**Note:** Because the generated `.cursor/skills/ste-humanizer/` copy must be self-contained if copied standalone into `~/.cursor/skills/`, `scripts/sync-platforms.py` must sync `SKILL.md` **plus** `references/` (and `examples/` if used — note Cursor allows any relative file path even though only `scripts/`, `references/`, `assets/` are listed as canonical optional directories).

---

## 6. Cursor Rules (`.cursor/rules/*.mdc`) & `AGENTS.md` vs Skills

**Evidence:** `Specification verified` (Sources #1, #2).

| Aspect | Skills (`.cursor/skills/` or `.agents/skills/`) | Project Rules (`.cursor/rules/*.mdc`) | `AGENTS.md` |
| --- | --- | --- | --- |
| **File format** | Directory `<name>/SKILL.md` + optional `references/`, `scripts/`, `assets/` | Single `.mdc` file with YAML frontmatter (`description`, `globs`, `alwaysApply`) | Plain Markdown (no frontmatter) |
| **Activation** | Auto-selected by `description`, manual `/name`, or sticky Custom Mode (`Option/Alt+Enter`) | 4 types (table below) | Always applied for directory & children (supports **nested** `AGENTS.md`) |
| **Progressive disclosure** | Built-in (`references/`, `scripts/`, `assets/` loaded on demand) | Manual `@file` mention (tells agent where to look; **NOT inlined**) | Manual file reads only |
| **Size guidance** | Keep `SKILL.md` focused (<5,000 tokens per Agent Skills spec) | Keep under 500 lines | Concise project instructions |
| **Agents Window vs Terminal UI** | Both support Skills (different dirs, see §2.1) | Agents Window **ignores** plain `.md` in `.cursor/rules/`; Terminal UI reads **both** `.md` and `.mdc` (except `.mdc` in subfolders) | Both support root & nested `AGENTS.md` |
| **Precedence** | — | Team Rules → Project Rules → User Rules | More specific nested `AGENTS.md` overrides parent |

### 6.1 `.cursor/rules/*.mdc` Frontmatter Matrix (Agents Window)

| Rule Type | `alwaysApply` | `description` | `globs` | Behavior |
| --- | --- | --- | --- | --- |
| **Always Apply** | `true` | ignored | ignored | Included in every chat session |
| **Apply to Specific Files** | `false` | omitted | provided | Auto-attached when matching file is in context |
| **Apply Intelligently** | `false` | provided | omitted | Agent reads description and pulls in when relevant |
| **Apply Manually** | `false` | omitted | omitted | Included only via `@rule-name` mention |

*(Note: Terminal UI behaves differently — `.md` and `alwaysApply: true` `.mdc` rules load every session in full; `.mdc` rules with `globs` or `description` load as a pointer; manual rules don't load.)*

### 6.2 Relationship to Skills & Migration
- Cursor provides a built-in `/migrate-to-skills` skill (since 2.4) that converts:
  - **Dynamic rules** (`alwaysApply: false`/undefined, no `globs`) → standard skills in `.cursor/skills/`.
  - **Slash commands** (user & workspace) → skills in `.cursor/skills/` with `disable-model-invocation: true`.
  - It does **not** migrate `alwaysApply: true` rules, `globs`-scoped rules, or User Rules.
- **File references in rules:** `@file.md` inside a `.mdc` rule is **not** inlined into the prompt (same across editor, Terminal UI, and Cloud Agents); the agent must read it with tools when needed.
- **When to use each in STE-Humanizer:** Ship `ste-humanizer` as an **Agent Skill** (not an `alwaysApply: true` rule, which would waste context on coding tasks). Optionally, users who want persistent STE writing enforcement on `docs/**/*.md` only can add a lightweight **Apply to Specific Files** `.cursor/rules/ste-docs.mdc` pointing to the skill — do **not** commit an `alwaysApply: true` rule by default.

---

## 7. Upstream `blader/humanizer` `.cursor-plugin/` Inspection

**Evidence:** Directly inspected local read-only upstream checkout at commit `772ddef05eaca885ea74a24eb3ff56c96a200a3b` (Sources #8, #9).

- **Manifest:** `.cursor-plugin/plugin.json` (13 lines):
  ```json
  {
    "name": "humanizer",
    "description": "Rewrite AI-sounding text so it reads like the writer without changing what it says.",
    "version": "5.0.2",
    "author": { "name": "blader" },
    "homepage": "https://github.com/blader/humanizer",
    "repository": "https://github.com/blader/humanizer",
    "license": "MIT",
    "keywords": ["writing", "editing", "humanize", "prose", "style"]
  }
  ```
- **Crucial design pattern (confirmed against Source #4):** Upstream intentionally **omits** a `"skills"` field in `.cursor-plugin/plugin.json`. Per official Cursor plugin docs (Source #4):
  > *Root Skill: `SKILL.md` at plugin root — Treated as a single-skill plugin (only if no `skills/` dir and no manifest `skills` field).*
  And upstream's `AGENTS.md` (line 19) and `scripts/validate-package.py` (lines 101–102) explicitly enforce: *"Omit skills from the Cursor plugin so it loads the root SKILL.md"*.
- **Constraint for `STE-Humanizer`:** Because `STE-Humanizer` keeps its canonical skill at `.agents/skills/ste-humanizer/SKILL.md` (not at repo root `SKILL.md`), if `STE-Humanizer` later adds a `.cursor-plugin/plugin.json`, it **must** explicitly specify `"skills": "./.agents/skills/"` (or `"./.cursor/skills/"`) — omitting `"skills"` would fail to discover the skill because there is no root `SKILL.md`! Also note that importing directly from GitHub in Cursor Customize requires `.cursor-plugin/marketplace.json` (Source #1).
- **Upstream `README.md` install command (lines 113–117):**
  ```bash
  npx skills add blader/humanizer --global --agent cursor
  ```
- **Upstream `asd-ste100-plugin`:** Contains **no** Cursor files or references (`rg -in cursor` returned zero matches).

---

## 8. Install, Update, Uninstall

**Evidence:** `Specification verified` (Sources #1, #4, #9, #18).

| Action | Method A: `npx skills` CLI (recommended for end users) | Method B: Manual Copy (project or user) | Method C: Cursor Plugin Marketplace |
| --- | --- | --- | --- |
| **Install (user)** | `npx skills add <owner>/STE-Humanizer --global --agent cursor` (installs to `~/.cursor/skills/ste-humanizer/` or symlinks from `~/.agents/skills/`) | Copy `.cursor/skills/ste-humanizer/` → `~/.cursor/skills/ste-humanizer/` | Requires `.cursor-plugin/plugin.json` + `.cursor-plugin/marketplace.json`; import via **Customize → From GitHub Repository** or team marketplace |
| **Install (project)** | `npx skills add <owner>/STE-Humanizer --agent cursor` (omit `--global`) | Copy `.cursor/skills/ste-humanizer/` → `<repo>/.cursor/skills/ste-humanizer/` (or use `.agents/skills/` if sharing with Codex/Antigravity) | Team marketplace `Default On` / `Required` |
| **Update** | `npx skills update ste-humanizer` (or `-g` / `-p`) | Re-copy updated folder and overwrite existing directory | Update repo / plugin marketplace entry |
| **Uninstall** | `npx skills remove ste-humanizer --agent cursor` (add `--global` for user scope). **Warning:** Known `vercel-labs/skills` bugs (#287, #1771): `-a <agent>` could delete shared source files in `~/.agents/skills/`, and `remove --all` can delete `<cwd>/skills/` in skill repos. | `rm -rf .cursor/skills/ste-humanizer` or `rm -rf ~/.cursor/skills/ste-humanizer` | Uninstall in **Customize → Plugins** |

*(Note: Verify `npx skills` flags against the installed version before quoting verbatim in `installation/cursor.md`; `npx` CLI was not run against `STE-Humanizer` because the skill has not yet been created.)*

---

## 9. Known Limitations & High-Value Risks

### 9.1 HIGH-VALUE FINDING: Duplicate Skill Discovery Risk Across `.agents/skills/`, `.cursor/skills/`, and `.claude/skills/`

**Risk Level: HIGH** (`Specification verified` + `Community / staff-confirmed report`, Sources #1, #10, #11).

Official Cursor documentation (Source #1) states that Agents Window discovers skills from **all** of these project directories simultaneously:
1. `.agents/skills/`
2. `.cursor/skills/`
3. `.claude/skills/`
4. `.codex/skills/`

Because `STE-Humanizer` plans to commit **all three** of:
- `.agents/skills/ste-humanizer/SKILL.md`
- `.claude/skills/ste-humanizer/SKILL.md`
- `.cursor/skills/ste-humanizer/SKILL.md`

into the same repository, Cursor can discover **up to three copies** of `ste-humanizer` when opening the `STE-Humanizer` repo itself (or any downstream repo that copies all three directories).

**Evidence on deduplication behavior is mixed across Cursor versions:**
- **Jan 2026 staff-confirmed bug (#150137, v2.4.21):** Cursor scanned multiple directories without deduplicating by `name`, injecting duplicate metadata entries into context and showing duplicates in the UI.
- **Aug 2026 staff reply (#169575):** Cursor detects Claude Code and Codex folders; having separate installs in both Claude plugin and `~/.cursor/skills/` shows duplicate copies in the UI. Workaround: keep one install or toggle off `Settings → Rules, Skills and Subagents → Include Third-Party Plugins, Skills, and Other Configs`.
- **Oct 2026 staff note (#174945):** Staff stated *"Cursor treats skills with the same name in both folders as one skill"* regarding `~/.cursor/skills` + `~/.claude/skills` overlap during sync.

**Actionable Mitigations for `STE-Humanizer`:**
1. **`installation/cursor.md` must explicitly warn users** *not* to copy `.agents/skills/`, `.cursor/skills/`, and `.claude/skills/` all into the same consumer repo unless they understand the overlap risk — install **one** copy for Cursor (`.agents/skills/ste-humanizer/` for portable cross-tool use including Codex/Antigravity/Agents Window/Terminal UI user scope, **or** `.cursor/skills/ste-humanizer/` if Cloud Agent sync / Automations / self-hosted worker `/` menu is required).
2. **In the `STE-Humanizer` source repo itself**, document for contributors using Cursor that they may see duplicate `ste-humanizer` entries in `Customize → Skills` or `/`, and point to `Settings → Rules, Skills and Subagents → Include Third-Party Plugins, Skills, and Other Configs` as the UI toggle (for `.claude/skills/`), noting `.agents/skills/` and `.cursor/skills/` are both native Cursor paths so Cursor behavior depends on IDE version deduplication.
3. **Keep all three committed copies byte-identical** (per zero-drift sync) so even if a Cursor version picks an arbitrary copy or displays duplicates, there is **zero behavioral divergence or version conflict** between copies.

### 9.2 Multi-Root Workspace Identical Name Collision
- **Confirmed bug (#162287, v3.5.38, Jun 2026):** In a multi-root workspace where two repositories both define `.cursor/skills/<same-name>/SKILL.md`, the `/` autocomplete menu drops the skill instead of disambiguating it. Workaround: unique folder names per repo (or single user-level install).

### 9.3 Silent Description Truncation
- **Staff-confirmed intended behavior (#163761, Jun 2026):** Cursor silently caps total skill catalog text injected into initial context with no warning or documented limit.
- **Implication for `ste-humanizer`:** Front-load the core purpose and strongest trigger phrases in the **first 1–2 sentences** of `description` so truncation does not destroy auto-selection accuracy.

### 9.4 Historical `.agents/skills/` Discovery Inconsistencies
- Users reported `.agents/skills/` not being discovered in v2.5.26 (#151764, Feb 2026) and missing from `<available_skills>` in v3.3.27 (#161142, May 2026). Current official docs (updated Nov 23, 2026) explicitly list `.agents/skills/` as supported in Agents Window (and `~/.agents/skills/` in Terminal UI), but older Cursor versions may require `.cursor/skills/`.

### 9.5 Cloud Agent Sync & Automations Gaps
- `~/.agents/skills/` does **not** sync to Cloud Agents; only `~/.cursor/skills/` does.
- Automations do **not** load synced personal skills — repo-committed `.cursor/skills/` is required.
- Reported bug (#174945, Oct 2026): Turning on **Sync Skills for Cloud Agents** moves local `~/.cursor/skills/` contents out (breaking symlinks from `~/.claude/skills/`) and could stall/overwrite local edits if toggled off after editing. **Recommendation:** Tell users in `installation/cursor.md` not to symlink `~/.claude/skills/` to `~/.cursor/skills/` if enabling Cloud Agent sync, and back up local edits first.
- Reported bug (#164400, Jun 2026): User-level skills on Cloud Agent VMs under `~/.cursor/skills/` may not appear in `/` autocomplete on follow-up turns even though prose invocation works.

### 9.6 Terminal UI vs Agents Window Asymmetry
- Project-level Terminal UI (`grok`) docs list `./.grok/skills/`, plugins, and `[skills] paths` — **not** `.cursor/skills/` or `.agents/skills/`.
- User-level Terminal UI reads `~/.grok/skills/` and `~/.agents/skills/` — **not** `~/.cursor/skills/`.
- Rule loading also differs (see §6).

---

## 10. Requirements Summary for Downstream Deliverables

- **For `SKILL.md` (canonical):** Keep frontmatter strictly portable (`name`, `description`, `metadata`, optional `license`). Omit Cursor-only `icon`, `color`, `paths` (unless scoping is wanted — it is not). Keep `description` front-loaded and concise to survive silent catalog truncation.
- **For `scripts/sync-platforms.py`:** Sync full directory (`SKILL.md`, `references/`, `examples/`) from `.agents/skills/ste-humanizer/` to `.cursor/skills/ste-humanizer/` byte-identically (no divergent Cursor-only edits, preventing version conflict if duplicate discovery occurs).
- **For `installation/cursor.md`:**
  1. Document both `.cursor/skills/ste-humanizer/` (best for Cloud Agents sync, Automations, self-hosted worker `/` menu, older Cursor versions) and `.agents/skills/ste-humanizer/` (best single portable path across modern Cursor Agents Window, Terminal UI user scope, Codex, Antigravity).
  2. Warn explicitly against installing **both** (plus `.claude/skills/`) into the same consumer project due to duplicate discovery risk (§9.1).
  3. Explain `/` one-shot invocation, `Option+Enter` / `Alt+Enter` Custom Mode (sticky session), and natural-language mode override (`/ste-humanizer strict ...`).
  4. Document `npx skills` install/update/remove plus manual copy/delete, with warnings about Cloud Agent sync moving `~/.cursor/skills/` files and Automations requiring repo-committed skills.
  5. Note Cursor plugin marketplace caveat: `.cursor-plugin/plugin.json` is not used for single-path skill folders unless `"skills"` is explicitly set (unlike upstream `blader/humanizer`, which uses root `SKILL.md`), and GitHub import requires `.cursor-plugin/marketplace.json`.
  6. Keep evidence label honestly as **`Specification verified`**.
