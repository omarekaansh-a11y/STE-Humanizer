# External Documentation Index — STE Humanizer

**Retrieval date:** `2026-12-26` (UTC, `~23:00Z–23:03Z`)  
**Scope:** Targeted verification of authoritative external specifications and platform docs for `ste-humanizer`.  
**Tooling role:** Firecrawl is a **build-time research tool only**. It is **not** a runtime dependency of STE Humanizer, and the final skill requires zero API keys, network calls, or external services.

---

## 1. Retrieval Method & Firecrawl Status Summary

- **Firecrawl REST API (`/v1/scrape` and `/v1/search`):** **FAILED (HTTP 401 `Unauthorized: Invalid token`)** on all 6 targeted calls (`5` `/v1/scrape` calls + `1` `/v1/search` call) using the environment's configured `$FIRECRAWL_API_KEY`. No key value was printed, logged, or stored.
- **Fallback methods used (labeled honestly per source below):**
  - `curl` HTTP GET/HEAD (redirect-following `-L`) for live HTTP status codes, final resolved URLs, and direct Markdown fetch of `https://code.claude.com/docs/en/skills.md` (1,124 lines / 109,767 bytes).
  - `google_search` for official URL discovery (Google Antigravity, OpenAI Codex, Cursor/Grok Build, ASD-STE100 Issue 9, Agent Skills).
  - `google:browse` for readable full-page content extraction of official documentation pages.
- **No full-site crawls** were performed.
- **Summary counts:** `20` URLs checked (`20/20` returned HTTP `200` after redirects); `12` pages had their full/substantial content extracted and verified (`1` via `curl` Markdown GET, `11` via `google:browse`); `8` additional URLs were verified for HTTP `200` reachability/redirect destination via `curl` (including `3` redirect aliases).

---

## 2. Source Index

### 2.1 Agent Skills Specification & Best Practices

#### SRC-01: Specification - Agent Skills
- **Exact URL:** `https://agentskills.io/specification`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** `FAILED` — `POST /v1/scrape` returned HTTP `401` (`Unauthorized: Invalid token`).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Minimum structure: a directory containing `SKILL.md` with YAML frontmatter and Markdown instructions; optional `scripts/`, `references/`, `assets/`.
  - Required frontmatter fields:
    - `name`: 1–64 chars; lowercase `a-z`, `0-9`, and hyphens (`-`) only; cannot start/end with `-` or contain `--`; must match parent directory name.
    - `description`: 1–1024 chars; non-empty; describes what the skill does and when to use it.
  - Optional spec frontmatter fields: `license`, `compatibility` (max 500 chars), `metadata` (string→string map), `allowed-tools` (experimental, space-separated).
  - Progressive disclosure targets: metadata ~100 tokens at startup; `SKILL.md` body < 5,000 tokens and < 500 lines; resources loaded on demand.
  - File references must use relative paths from the skill root and stay **one level deep** from `SKILL.md`.
  - Validation reference tool: `skills-ref validate ./my-skill`.
  - Copyright: Agent Skills, a Series of LF Projects, LLC (repository `github.com/agentskills/agentskills`, Apache-2.0).
- **Discrepancies / notes:** None with `blader/humanizer` frontmatter (uses spec-valid `name`, `description`, `license`, `metadata`). `asd-ste100-plugin` uses minimal `name` + `description` (also spec-valid).

#### SRC-02: Best practices for skill creators - Agent Skills
- **Exact URL:** `https://agentskills.io/skill-creation/best-practices`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Reaffirms keeping `SKILL.md` under 500 lines / 5,000 tokens, moving deep reference material to `references/`.
  - Recommends explicit load triggers in `SKILL.md` (e.g., *"Read `references/api-errors.md` if..."*) rather than generic *"see references/ for details"*.
  - Recommends "gotchas" sections in `SKILL.md`, defaults over menus, procedures over declarations, output templates, checklists, and validation loops.
- **Discrepancies / notes:** Reinforces hub-and-spoke progressive disclosure for `ste-humanizer`.

---

### 2.2 ASD-STE100 Official Standard (`asd-ste100.org`)

#### SRC-03: ASD-STE100 HOME PAGE
- **Exact URL:** `https://www.asd-ste100.org/`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** `FAILED` — `POST /v1/scrape` returned HTTP `401` (`Unauthorized: Invalid token`).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Current release: **ASD-STE100 Simplified Technical English, Issue 9 — January 15, 2025**.
  - Subtitle transitioned in 2025 from specification to **"Standard for Technical Documentation"**.
  - Owned by ASD (Aerospace, Security and Defence Industries Association of Europe, Brussels, Belgium); operational site maintained by STEMG.
  - **European Union Trade Mark No. 017966390**.
  - Footer notice: `© Copyright 2026 STEMG - All Rights Reserved`.
- **Discrepancies / notes:** Matches `asd-ste100-plugin/README.md` calling it an "international standard" and disclaiming ASD/STEMG affiliation.

#### SRC-04: ABOUT STE - ASD-STE100
- **Exact URL:** `https://www.asd-ste100.org/about_STE.html`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Consists of **53 writing rules in 9 sections** and a controlled dictionary of **~900 approved words** (generally one meaning, one part of speech) plus **~1,200 unapproved words** with alternatives.
  - Issue 9 (January 15, 2025) refined more than half of the 53 writing rules, updated 555 dictionary entries, and aligned terminology with ISO 1087-1:2019 (explicitly designating *technical nouns* and *technical verbs*).
  - Referenced in ATA iSpec 2200, ATA 104, S1000D, EDSTAR, and ISO 24620-4:2023.
  - Issue 9 is published as a FAIR resource via Zenodo under **CC BY-NC-ND 4.0** (Non-Commercial, No Derivatives); ownership and Special Usage Rights remain with ASD.
- **Discrepancies / notes:** Because of ASD copyright and the **CC BY-NC-ND 4.0** Zenodo license, STE Humanizer must **not** redistribute or copy verbatim the official ASD-STE100 PDF specification or dictionary; summarizing general principles independently (as upstream `asd-ste100-plugin` does) is required.

#### SRC-05: FAQ - ASD-STE100
- **Exact URL:** `https://www.asd-ste100.org/STE_faq.html`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Standard has two parts: writing rules (Part 1) and controlled dictionary (Part 2); spelling/meanings follow American English and Merriam-Webster.
  - Procedural text uses imperative/command voice; descriptive text uses active voice, allowing passive voice **only when the agent/actor is unknown** (e.g., *"During the transmission, the data was corrupted."*).
  - Conditional clauses needed before an action go at the start of the sentence.
  - `-ing` forms are generally restricted due to part-of-speech ambiguity, except inside technical nouns or specific dictionary entries (`opening`, `remaining`, `something`, `during`).
  - Current Issue 9 (January 2025); next **Issue 10 scheduled for January 2028**.
  - Explicitly states: ASD and STEMG **do not endorse or certify** any third-party tool (including AI-based tools) claiming to be "fully compliant" with ASD-STE100.
  - Note: Legacy `https://www.asd-ste100.org/faq.html` still appeared in search snippets citing Issue 9 as "scheduled in 2024"; `STE_faq.html` is the current page.
- **Discrepancies / notes:** `asd-ste100-plugin` README simplifies the passive-voice rule to *"Use the active voice"* without explicitly highlighting the official STE descriptive-text exception when the actor is unknown (important for our conflict matrix and Natural/Strict STE rules).

#### SRC-06: STE Downloads - ASD-STE100
- **Exact URL:** `https://www.asd-ste100.org/STE_downloads.html`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Official "Notice regarding the use of ASD-STE100" for tool builders (including AI tools):
    - STEMG/ASD do not issue individual permissions or authorizations.
    - No third-party tool, product, or AI output is endorsed, certified, validated, or affiliated.
    - Trademark, logo, and STEMG/ASD names may not imply endorsement, certification, or affiliation.
  - Official **STE and AI White Paper** warning: *"AI-generated text can appear clear, authoritative, and consistent with STE, even when it does not correctly apply the rules and vocabulary of the standard. Plausibility must not be confused with verified compliance."*
- **Discrepancies / notes:** Reinforces that `ste-humanizer` must explicitly state it is an **independent, uncertified style guide**, not a certified ASD-STE100 checker.

#### SRC-07: ASD-STE100 Simplified Technical English Issue 9 (PDF)
- **Exact URL:** `https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf`
- **Retrieval timestamp:** `2026-12-26T23:02Z`
- **Firecrawl status:** Not attempted (binary PDF, not copied to repo).
- **Fallback method:** `curl` HTTP HEAD (`200`, no redirect).
- **Key verified facts:** Reachable live official PDF URL for Issue 9 (January 15, 2025). Not downloaded or quoted to respect ASD copyright / CC BY-NC-ND 4.0 terms.
- **Discrepancies / notes:** None. Reference link only.

---

### 2.3 OpenAI Codex Skills Documentation

#### SRC-08: Build skills | ChatGPT Learn (OpenAI Codex)
- **Requested URL:** `https://developers.openai.com/codex/skills`
- **Resolved URL (after redirect):** `https://learn.chatgpt.com/docs/build-skills`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** `FAILED` — `POST /v1/scrape` on `developers.openai.com/codex/skills` returned HTTP `401` (`Unauthorized: Invalid token`).
- **Fallback method:** `curl` HTTP GET (`200` after redirect to `https://learn.chatgpt.com/docs/build-skills`) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Builds on the Agent Skills open standard (`SKILL.md` with required `name` and `description`; optional `scripts/`, `references/`, `assets/`, plus Codex-specific `agents/openai.yaml`).
  - Local skill discovery locations:
    - Repo: `$CWD/.agents/skills`, parent folders up to `$REPO_ROOT/.agents/skills` (supports symlinks).
    - User: `$HOME/.agents/skills`.
    - Admin: `/etc/codex/skills`.
    - System: bundled (`skill-creator`, `skill-installer`).
  - Invocation: explicit via `@skill` (ChatGPT) or `/skills` / `$skill` (Codex CLI/IDE); implicit selection by model.
  - **Major CLI 0.176.0+ change:** Starting in Codex CLI `0.176.0`, Codex **omits skill `description` from the model's initial skill list by default** (only `name` and location are listed). Users must re-enable descriptions with `omit_skill_descriptions = false` under `[features]` in `~/.codex/config.toml` if needed. Naming the skill descriptively (`ste-humanizer`) and documenting explicit `$ste-humanizer` invocation is therefore essential.
  - Context budget: up to **2%** of context window (fallback `8,000` chars if unknown; configurable via `skills.max_context_tokens` up to `10,000` tokens).
  - Optional `agents/openai.yaml`: configures UI metadata (`display_name`, `short_description`, `default_prompt`), `policy.allow_implicit_invocation` (default `true`), and tool/MCP dependencies.
  - Distribution: plugins for sharing across users/marketplaces; `[[skills.config]]` in `~/.codex/config.toml` to enable/disable skills locally.
- **Discrepancies / notes:** `developers.openai.com/codex/skills` and `developers.openai.com/codex/build-skills` now redirect to `learn.chatgpt.com/docs/build-skills`. Upstream `blader/humanizer` includes `agents/openai.yaml` and documents `$humanizer` and `codex plugin marketplace add`; upstream `asd-ste100-plugin` uses `codex plugin marketplace add` + session-start hook trust step (`/hooks`).

#### SRC-09: `developers.openai.com/codex/build-skills` (Redirect Alias)
- **Exact URL:** `https://developers.openai.com/codex/build-skills` → `https://learn.chatgpt.com/docs/build-skills`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (alias of SRC-08).
- **Fallback method:** `curl` HTTP GET (`200` after redirect).
- **Key verified facts:** Resolves to the exact same canonical page as SRC-08.
- **Discrepancies / notes:** Docs URL migration from `developers.openai.com/codex/*` to `learn.chatgpt.com/docs/*`.

#### SRC-10: `openai/codex` GitHub `docs/skills.md`
- **Exact URL:** `https://github.com/openai/codex/blob/main/docs/skills.md`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:** Now a 3-line stub (115 bytes, commit `d281bcf`) stating *"For information about skills, refer to this documentation"* and pointing to the web docs.
- **Discrepancies / notes:** Do not cite the GitHub markdown file as the canonical Codex skills spec; use SRC-08 (`learn.chatgpt.com/docs/build-skills`).

---

### 2.4 Google Antigravity Documentation

#### SRC-11: Agent skills | Google Antigravity Docs
- **Exact URL:** `https://antigravity.google/docs/skills/`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (URL discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Open standard bundle: `SKILL.md` (required) + optional `references/`, `scripts/`, `examples/`, `resources/`.
  - Default repo path: `.agents/skills/<skill-folder>/` (backward compatibility for `.agent/skills/`); global paths: `~/.gemini/config/skills/` (takes precedence) and `~/.agents/skills/` (cross-tool); CLI also reads `~/.gemini/antigravity-cli/skills/` and `~/.gemini/skills/`.
  - Remote Agents automatically load repository skills under `.agents/skills` in attached GitHub repos.
  - Frontmatter fields documented: `name` (optional, defaults to folder name), `description` (required), `disable-slash-command` (optional boolean, default `false`). Recommends adding brief **negative triggers** (*"Don't use for..."*) in `description`.
  - **Runtime size limits and token budgets:**
    - Per-read file ceiling: **800 lines or 45 KiB (46,080 bytes)**.
    - **Preloaded body limit: 24 KB (24,000 bytes)** — truncates Markdown body after frontmatter from the bottom if exceeded; plugin validation warns above 24,000 bytes.
    - **Aggregate customization budget: 20,000 tokens** (shared across user skills, subagents, workflows, and MCP tools; separate from 20,000-token rules budget). Evicts largest items to name-only entries first.
    - Standard portability recommendation: `name` ≤ 64 chars, `description` ≤ 1,024 chars, body < 500 lines.
  - Scanning is **one level deep** inside `skills/` (versioned `<pkg>/<semver>/SKILL.md` also supported; deeper layouts require `.agents/skills.json` or `~/.gemini/config/skills.json`).
  - Invocation: autonomous (based on description) or explicit `/<skill-name>`; CLI supports `/skills reload`.
- **Discrepancies / notes:** Concatenating both upstream `SKILL.md` files verbatim produces **485 lines / 24,533 bytes** (`asd-ste100`: 78 lines / 2,822 B; `humanizer`: 409 lines / 21,711 B), which **exceeds Antigravity's 24,000-byte preloaded body limit**. Progressive disclosure is technically mandatory for Antigravity compatibility.

#### SRC-12: Rules | Google Antigravity Docs
- **Exact URL:** `https://antigravity.google/docs/rules/`
- **Retrieval timestamp:** `2026-12-26T23:02Z`
- **Firecrawl status:** Not attempted (discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Rules are for persistent constraints/invariants; skills are for multi-step workflows.
  - Discovery: `AGENTS.md`, `GEMINI.md`, `.agents/rules/*.md` (workspace and parent dirs to repo root; flat one-level scan unless listed in `.agents/rules.json`).
  - `AGENTS.md` / `GEMINI.md` require **no frontmatter** and are always active (`always_on`).
  - **CRITICAL:** Every `.md` file inside `.agents/rules/` **MUST** start with YAML frontmatter declaring a valid `trigger` (`always_on`, `model_decision`, `glob`, or `manual`). Omitting frontmatter or using camelCase (`alwaysOn`, `modelDecision`) causes Antigravity to **silently discard the rule**.
  - Limits: **24,000 bytes** per-file limit (after `@[label](path)` expansion); **20,000-token** aggregate rules budget (separate from customization budget).
- **Discrepancies / notes:** **Real bug found in upstream `asd-ste100-plugin`.** Its generated `.agents/rules/asd-ste100.md` starts directly with `# ASD-STE100 mode` with **no YAML frontmatter and no `trigger` field**, so Antigravity silently discards it!

#### SRC-13: Plugins | Google Antigravity Docs
- **Exact URL:** `https://antigravity.google/docs/plugins/`
- **Retrieval timestamp:** `2026-12-26T23:02Z`
- **Firecrawl status:** Not attempted (discovered via `google_search` after Firecrawl returned HTTP 401).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Antigravity plugins use `plugin.json` or `.antigravity-plugin/plugin.json` (plus Agent Plugins 1.0.0/1.1.0 `agent-plugins.org` format).
  - CLI commands: `agy plugin install <url-or-path>`, `agy plugin validate [--strict] [--json]`, `agy plugin list [--json]`, `agy plugin import gemini|claude`.
  - Local plugin paths: `.agents/plugins/` (workspace) and `~/.gemini/config/plugins/` (global).
- **Discrepancies / notes:** `asd-ste100-plugin/README.md` documents `agy plugin install https://github.com/JarrodAI/asd-ste100-plugin` relying solely on legacy `gemini-extension.json` (no `plugin.json` / `.antigravity-plugin/plugin.json`), and marks Antigravity CLI/IDE as *"Not tested."*

---

### 2.5 Claude Code Skills Documentation

#### SRC-14: Extend Claude with skills - Claude Code Docs
- **Exact URL:** `https://code.claude.com/docs/en/skills` (Markdown twin: `https://code.claude.com/docs/en/skills.md`)
- **Retrieval timestamp:** `2026-12-26T23:01Z`–`23:02Z`
- **Firecrawl status:** `FAILED` — `POST /v1/scrape` on `code.claude.com/docs/en/skills` returned HTTP `401` (`Unauthorized: Invalid token`).
- **Fallback method:** `curl` HTTP GET on HTML (`200`, no redirect) + `curl` HTTP GET on `.md` twin (`200`, 1,124 lines / 109,767 bytes saved to scratch and read directly).
- **Key verified facts:**
  - Follows the Agent Skills open standard; custom commands (`.claude/commands/`) have been merged into skills (`.claude/skills/<name>/SKILL.md`).
  - Discovery paths: Enterprise, Personal (`~/.claude/skills/`), Project (`.claude/skills/`, scanning up to repo root), Nested subdirs (lazy-loaded on first read/edit in subdir), `--add-dir`, Plugin (`<plugin>/skills/<name>/`, namespaced `/plugin-name:skill-name`), claude.ai synced skills. Supports symlinked skill directories.
  - Precedence: Enterprise > Personal > Project; reserved names include `synced`, `anthropic-skills`, `ship`, `ship-local`, `steward`.
  - **Strict portability warning:** Outside Claude Code (claude.ai uploads, Skills API, `package_skill.py`), **only the 6 Agent Skills spec fields are allowed** (`name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools`). Adding Claude Code-only fields (e.g., `argument-hint`, `disable-model-invocation`, `when_to_use`, `paths`) triggers a **hard validation error** on those upload/packaging paths.
  - Description & listing budget: combined `description` + `when_to_use` is truncated at **1,536 characters**; listing budget scales at **1% of context window** (configurable via `skillListingBudgetFraction` or `SLASH_COMMAND_TOOL_CHAR_BUDGET`). Angle brackets `<` and `>` render escaped as `&lt;` and `&gt;` in descriptions.
  - Compaction behavior: Claude Code does **not** re-read an invoked skill on later turns; after compaction it may keep only the start of an invoked skill. Keep core instructions near the top of `SKILL.md`.
  - Validation CLI: `claude plugin validate .claude/skills` (requires v2.1.233+).
- **Discrepancies / notes:** `asd-ste100-plugin` mitigates compaction drift via a `SessionStart` hook (`startup`, `resume`, `clear`, `compact`) returning `hookSpecificOutput.additionalContext`, matching Claude Code docs' guidance to reinforce must-hold rules via hooks rather than relying solely on skill memory.

---

### 2.6 Cursor Agent Skills Documentation (Redirected to SpaceXSI / Grok Build Docs)

#### SRC-15: Agent skills | SpaceXSI Docs (via `cursor.com/docs/context/skills`)
- **Requested URL:** `https://cursor.com/docs/context/skills`
- **Resolved URL (after redirect):** `https://docs.grok.com/build/agents-window/skills`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** `FAILED` — `POST /v1/scrape` on `cursor.com/docs/context/skills` returned HTTP `401` (`Unauthorized: Invalid token`).
- **Fallback method:** `curl` HTTP GET (`200` after redirect to `https://docs.grok.com/build/agents-window/skills`) + `google:browse` (full page extracted).
- **Key verified facts:**
  - Page last updated **November 23, 2026**; `cursor.com/docs/context/skills` and `cursor.com/docs/skills` both redirect to SpaceXSI Docs / Grok Build (`docs.grok.com/build/agents-window/skills`), reflecting Grok Build 2.0 unification with Cursor's agent system.
  - Project skill directories:
    - Agents Window: `.agents/skills/` and `.cursor/skills/` (plus compatibility dirs `.claude/skills/`, `.codex/skills/`).
    - Terminal UI: `./.grok/skills/`, plugin skills, and `[skills]` paths.
  - User skill directories:
    - Agents Window: `~/.agents/skills/` and `~/.cursor/skills/` (plus compatibility dirs `~/.claude/skills/`, `~/.codex/skills/`).
    - Terminal UI: `~/.grok/skills/` and `~/.agents/skills/`.
    - **`~/.agents/skills/` is the only user directory read by both surfaces.**
    - **Cloud Agents sync caveat:** Only `~/.cursor/skills/` syncs to Cloud Agents (not `~/.agents/skills/`). For repo automations, commit skills to `.cursor/skills/`.
  - Supports nested skill folders recursively (walks skills root and nested monorepo subdirs).
  - Frontmatter fields: `name` (required), `description` (required), `paths` (optional glob; legacy `globs` accepted), `disable-model-invocation` (optional), `icon`, `color` (for Custom Modes), `metadata`.
  - Invocation: automatic by context, explicit `/skill-name` (one message), or Custom Mode (`Option+Enter` / `Alt+Enter`, whole session).
  - Repository import requires packaging as a plugin with `.cursor-plugin/marketplace.json`.
- **Discrepancies / notes:**
  - Upstream `blader/humanizer` includes `.cursor-plugin/plugin.json` (which omits `skills`) and has **no** `.cursor-plugin/marketplace.json`, while its README recommends `npx skills add blader/humanizer --global --agent cursor` (local install only).
  - Our canonical `.agents/skills/ste-humanizer/` + synced `.cursor/skills/ste-humanizer/` layout covers both Agents Window, Cloud Agents/automations, and Terminal UI compatibility cleanly.

#### SRC-16: `cursor.com/docs/skills` (Redirect Alias)
- **Exact URL:** `https://cursor.com/docs/skills` → `https://docs.grok.com/build/agents-window/skills`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (alias of SRC-15).
- **Fallback method:** `curl` HTTP GET (`200` after redirect).
- **Key verified facts:** Resolves to the exact same canonical page as SRC-15.
- **Discrepancies / notes:** URL migration/rebrand to `docs.grok.com`.

#### SRC-17: `docs.grok.com/build/agents-window/skills` (Canonical Destination)
- **Exact URL:** `https://docs.grok.com/build/agents-window/skills`
- **Retrieval timestamp:** `2026-12-26T23:01Z`
- **Firecrawl status:** Not attempted (destination discovered via redirect).
- **Fallback method:** `curl` HTTP GET (`200`, no redirect) + `google:browse` (same full page as SRC-15).
- **Key verified facts:** Same as SRC-15; canonical URL as of 2026-12-26.
- **Discrepancies / notes:** `cursor.com` docs URLs should be documented alongside the redirected `docs.grok.com` destination so users are not surprised.

---

### 2.7 Supporting Upstream & Spec Verification Checks (HTTP HEAD Only)

| ID | Title | Exact URL | Timestamp (UTC) | Firecrawl Status | Fallback Method | HTTP Status | Notes |
|---|---|---|---|---|---|---|---|
| SRC-18 | Wikipedia:Signs of AI writing | `https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing` | `2026-12-26T23:02Z` | Not attempted | `curl -I -L` | `200` | Confirms upstream `blader/humanizer` primary citation URL is live. |
| SRC-19 | `agentskills/agentskills` (GitHub) | `https://github.com/agentskills/agentskills` | `2026-12-26T23:02Z` | Not attempted | `curl -I -L` | `200` | Official open-standard repository (Apache-2.0). |
| SRC-20 | Agent Skills - Claude Platform Docs | `https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview` | `2026-12-26T23:01Z` | Not attempted | `curl -I -L` | `200` | Platform-wide Claude Agent Skills overview (separate from Claude Code CLI docs). |

---

## 3. Consolidated Discrepancies: Upstream READMEs/Manifests vs. Current Official Platform Docs

| # | Area | Upstream Claim / Artifact | Current Official Doc Reality (2026-12-26) | Impact & Action for STE Humanizer |
|---|---|---|---|---|
| 1 | **Antigravity `.agents/rules/` frontmatter** | `asd-ste100-plugin/.agents/rules/asd-ste100.md` begins with `# ASD-STE100 mode` (no YAML frontmatter, no `trigger`). | `antigravity.google/docs/rules/` warns that omitting frontmatter or using invalid `trigger` causes Antigravity to **silently discard the rule**. | Any generated Antigravity rule file must include valid frontmatter (`trigger: always_on` / `model_decision` / `manual`). Prefer skill discovery under `.agents/skills/ste-humanizer/`. |
| 2 | **Antigravity plugin format** | `asd-ste100-plugin` README instructs `agy plugin install` relying on `gemini-extension.json` only (marked "Not tested"). | `antigravity.google/docs/plugins/` standardizes on `plugin.json` / `.antigravity-plugin/plugin.json` (and Agent Plugins 1.0/1.1); legacy Gemini CLI extensions use `agy plugin import gemini`. | Document native `.agents/skills/ste-humanizer/` as primary Antigravity install path; do not rely solely on `gemini-extension.json`. |
| 3 | **Combined `SKILL.md` size vs. Antigravity 24 KB limit** | Neither upstream repo flags the 24,000-byte preloaded limit (`humanizer/SKILL.md` alone is 21,711 bytes / 409 lines; both combined = 24,533 bytes / 485 lines). | `antigravity.google/docs/skills/` enforces a **24,000-byte preloaded body limit** (truncating from bottom). | Use hub-and-spoke progressive disclosure (`SKILL.md` well under 24 KB and 500 lines; detailed rules in `references/`). |
| 4 | **OpenAI Codex docs URL & CLI `0.176.0+` behavior** | Older docs/links reference `developers.openai.com/codex/skills` or `openai/codex/docs/skills.md`; assumes `description` drives implicit triggering. | Both `developers.openai.com/codex/*` URLs redirect to `learn.chatgpt.com/docs/build-skills`; GitHub `docs/skills.md` is a 3-line stub. **Codex CLI 0.176.0+ omits `description` from the initial skill list by default.** | Choose a self-explanatory skill name (`ste-humanizer`), document explicit `$ste-humanizer` invocation, and note `omit_skill_descriptions = false` for users who want implicit matching. |
| 5 | **Cursor docs rebrand/redirect & marketplace manifest** | `blader/humanizer` ships `.cursor-plugin/plugin.json` (no `skills` field, no `.cursor-plugin/marketplace.json`). | `cursor.com/docs/context/skills` and `cursor.com/docs/skills` redirect to `docs.grok.com/build/agents-window/skills`. Only `~/.cursor/skills/` syncs to Cloud Agents (not `~/.agents/skills/`); repo import needs `.cursor-plugin/marketplace.json`. | Ship synced `.cursor/skills/ste-humanizer/` alongside canonical `.agents/skills/ste-humanizer/` so local Agents Window, Terminal UI, Cloud Agents, and automations all work. |
| 6 | **Claude Code strict upload frontmatter** | Some third-party skills add Claude Code-only keys (`argument-hint`, `disable-model-invocation`, `paths`) directly to portable `SKILL.md`. | `code.claude.com/docs/en/skills` warns that claude.ai uploads, Skills API, and `package_skill.py` reject any key outside the 6 Agent Skills spec fields with a **hard error**. | Restrict canonical `SKILL.md` frontmatter to the 6 spec-standard fields (`name`, `description`, `license`, `compatibility`, `metadata`, optional `allowed-tools`). Keep `description` ≤ 1,024 chars (strictest cross-platform cap). |
| 7 | **ASD-STE100 passive voice & AI disclaimer** | `asd-ste100-plugin` summarizes Rule 3 as *"Use the active voice"* without noting the descriptive-text exception. | `asd-ste100.org/STE_faq.html` explicitly allows passive voice in descriptive text **when the actor is unknown**; `STE_downloads.html` forbids implying endorsement and warns against confusing plausibility with verified compliance. | Include the unknown-actor passive exception in conflict resolution and state clearly that STE Humanizer is independent and not ASD-STE100 certified. |

---

## 4. Cross-Platform Constraints Quick Reference (Verified)

| Constraint | Agent Skills Spec | Antigravity | Claude Code | OpenAI Codex | Cursor / Grok Build |
|---|---|---|---|---|---|
| **Canonical project skill dir** | `<skill-name>/SKILL.md` | `.agents/skills/` (legacy `.agent/skills/`) | `.claude/skills/` | `.agents/skills/` | `.agents/skills/` & `.cursor/skills/` |
| **User global skill dir** | Implementation-defined | `~/.gemini/config/skills/` & `~/.agents/skills/` | `~/.claude/skills/` | `~/.agents/skills/` | `~/.agents/skills/` (shared) & `~/.cursor/skills/` (Cloud sync) |
| **Required frontmatter** | `name`, `description` | `description` (`name` defaults to folder) | None required (`description` recommended) | `name`, `description` | `name`, `description` |
| **Strict portable frontmatter** | 6 fields | Use spec 6 fields (+ optional `disable-slash-command`) | 6 fields for claude.ai/API/packager | Spec fields (+ optional `agents/openai.yaml`) | Spec fields (+ optional `paths`, `disable-model-invocation`, `icon`, `color`) |
| **`name` / `description` cap** | 64 chars / 1,024 chars | 64 / 1,024 recommended | 1,536 chars (`description`+`when_to_use`) | Short name critical (CLI 0.176.0+) | Spec-aligned |
| **Body / budget limit** | < 500 lines, < 5,000 tokens rec. | **24,000 B** preload; 46,080 B / 800 L read; 20k tok shared | 1% ctx window listing; compaction trims tail | 2% ctx window listing (8,000 char fallback) | Progressive disclosure |
| **Explicit invoke syntax** | Client-defined | `/<skill-name>` | `/<skill-name>` (or `/plugin:skill`) | `$<skill-name>` or `/skills` | `/<skill-name>` (or Custom Mode via `Alt+Enter`) |

---

## 5. Secrets & Hygiene Verification

- Checked that `$FIRECRAWL_API_KEY` and any bearer tokens/credentials are **absent** from this file.
- Firecrawl is explicitly documented as a **build-time research tool only**, not a runtime dependency.
- No upstream repository files were modified.
