# Upstream Inventory: `JarrodAI/asd-ste100-plugin`

> **Source status:** Read-only audit of upstream text treated as untrusted data.  
> **Repository:** `https://github.com/JarrodAI/asd-ste100-plugin` (npm: `@threegroup/asd-ste100-plugin` v`1.0.0`)  
> **Upstream path:** `/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/249e15d1-df7a-4f8a-9547-8227a615f76d/scratch/upstream/asd-ste100-plugin`  
> **Commit SHA:** `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`  
> **Commit date:** `2026-10-17T06:50:31-04:00` (`docs: use the scoped npm name @threegroup/asd-ste100-plugin`; shallow clone, 1 commit visible)  
> **License:** MIT — `Copyright (c) 2026 JarrodAI`  
> **Audit date:** `2026-12-26`  
> **Total files audited:** 29 files / 1,635 lines (100% of repository)  
> **Total inventory items:** 70 (`STE-01` – `STE-70`)

---

## 1. Repository File Map & Sync Verification

Every tracked file at commit `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` was read in full. Line counts below match `git show --stat` (excluding EOF trailing newline counted by some viewers).

| File | Lines | Role |
|---|---:|---|
| `skills/asd-ste100/SKILL.md` | 77 | Single source of truth: YAML frontmatter (lines 1–9) + rules body (lines 11–77) |
| `AGENTS.md` | 67 | Generated copy of `SKILL.md` lines 11–77 |
| `.agents/rules/asd-ste100.md` | 67 | Generated copy for Antigravity IDE (byte-identical to `AGENTS.md`) |
| `.github/copilot-instructions.md` | 67 | Generated copy for VS Code / Copilot (byte-identical to `AGENTS.md`) |
| `.kiro/steering/asd-ste100.md` | 72 | Generated copy for Kiro (`inclusion: always` header lines 1–4 + blank line 5 + lines 6–72 identical to `AGENTS.md`) |
| `hooks/rules.js` | 17 | Reads `SKILL.md`, strips frontmatter, formats JSON hook output envelope |
| `hooks/state.js` | 26 | Manages `~/.asd-ste100/off` flag file and regex toggle parser |
| `hooks/activate.js` | 8 | `SessionStart` hook script |
| `hooks/toggle.js` | 19 | `UserPromptSubmit` hook script |
| `hooks/claude-codex-hooks.json` | 29 | Hook manifest for Claude Code and Codex |
| `hooks/copilot-hooks.json` | 21 | Hook manifest for GitHub Copilot CLI |
| `.opencode/plugins/asd-ste100.mjs` | 19 | OpenCode plugin (`config` + `experimental.chat.system.transform`) |
| `opencode.json` | 4 | OpenCode config pointing to `./.opencode/plugins/asd-ste100.mjs` |
| `scripts/sync.js` | 26 | Generates the 4 static rule copies from `SKILL.md` |
| `bin/install.js` | 85 | `npx` CLI installer, remover, and `on`/`off`/`status` toggle |
| `tests/rules.test.js` | 95 | 7 `node:test` checks covering sync, hooks, toggle, CLI, installer, OpenCode |
| `package.json` | 46 | npm manifest (`@threegroup/asd-ste100-plugin`, `files` allowlist, scripts) |
| `.claude-plugin/plugin.json` | 7 | Claude Code plugin manifest |
| `.claude-plugin/marketplace.json` | 14 | Claude Code marketplace manifest |
| `.codex-plugin/plugin.json` | 20 | OpenAI Codex plugin manifest |
| `.agents/plugins/marketplace.json` | 12 | Codex marketplace manifest |
| `.github/plugin/plugin.json` | 11 | GitHub Copilot CLI plugin manifest |
| `.github/plugin/marketplace.json` | 15 | GitHub Copilot CLI marketplace manifest |
| `gemini-extension.json` | 6 | Gemini / Antigravity CLI extension manifest (`contextFileName: AGENTS.md`) |
| `README.md` | 451 | Documentation, install matrix, toggle docs, rule summary, limits, FAQ |
| `Article.md` | 342 | Launch article (lines 1–232) + unpublished Medium/X draft notes (lines 234–342) |
| `LICENSE` | 9 | MIT License (`Copyright (c) 2026 JarrodAI`) |
| `.gitignore` | 2 | Ignores `node_modules/` and `*.log` |
| `.gitattributes` | 1 | Enforces LF line endings (`* text=auto eol=lf`) |

### Verified Diff Check Across Synced Copies

Direct `diff -u` verification on `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`:
- `tail -n +11 skills/asd-ste100/SKILL.md` vs `AGENTS.md`: **0 bytes difference** (identical).
- `AGENTS.md` vs `.agents/rules/asd-ste100.md`: **0 bytes difference** (identical).
- `AGENTS.md` vs `.github/copilot-instructions.md`: **0 bytes difference** (identical).
- `AGENTS.md` vs `.kiro/steering/asd-ste100.md`: **only** the 4-line Kiro frontmatter block (`---\ntitle: ASD-STE100 mode\ninclusion: always\n---\n\n`) prepended at lines 1–5; lines 6–72 are identical to `AGENTS.md` lines 1–67.

Line-number offset key for rules body:
- `SKILL.md` line *N* (for *N* = 11..77) = `AGENTS.md` / `.agents/rules/asd-ste100.md` / `.github/copilot-instructions.md` line *N - 10* = `.kiro/steering/asd-ste100.md` line *N - 5*.

---

## 2. Architecture & Runtime Flow (`/how`)

The plugin implements a **single-source, multi-delivery** architecture centered on `skills/asd-ste100/SKILL.md`:

```text
skills/asd-ste100/SKILL.md  (frontmatter L1-9 + rules body L11-77)
   │
   ├─► Build-time: scripts/sync.js
   │      ├─► AGENTS.md                         (generic tools, Gemini/Antigravity CLI)
   │      ├─► .agents/rules/asd-ste100.md       (Antigravity IDE)
   │      ├─► .github/copilot-instructions.md   (VS Code / Copilot)
   │      └─► .kiro/steering/asd-ste100.md      (Kiro IDE/CLI, adds inclusion: always)
   │
   ├─► Installer CLI: bin/install.js
   │      ├─► Writes standalone files (kiro, antigravity) or marked blocks (vscode, opencode, agents)
   │      └─► Flips ~/.asd-ste100/off via hooks/state.js (on | off | status)
   │
   ├─► Runtime hooks (Claude Code, Codex, Copilot CLI):
   │      ├─► hooks/activate.js (SessionStart: startup|resume|clear|compact)
   │      │      ├─ checks hooks/state.js isOff() (~/.asd-ste100/off)
   │      │      ├─ loads stripped rules body via hooks/rules.js getRules()
   │      │      └─ emits JSON envelope (Copilot vs Claude/Codex via COPILOT_PLUGIN_DATA)
   │      └─► hooks/toggle.js (UserPromptSubmit)
   │             ├─ parses stdin JSON (.prompt | .user_prompt | .userPrompt)
   │             ├─ matches whole-prompt regex TOGGLE in hooks/state.js
   │             └─ calls setOff() and emits confirmation + rules (if ON)
   │
   └─► Runtime plugin (OpenCode):
          └─► .opencode/plugins/asd-ste100.mjs
                 ├─ config hook: appends ../../skills to config.skills.paths
                 └─ experimental.chat.system.transform: pushes getRules() if !isOff()
```

Key operational facts:
- **Zero external runtime dependencies**: uses only Node.js built-ins (`fs`, `os`, `path`, `module`, `url`).
- **Two-envelope hook output**: `hooks/rules.js:11-14` checks `Boolean(process.env.COPILOT_PLUGIN_DATA)` to choose `{ additionalContext }` (Copilot) vs `{ hookSpecificOutput: { hookEventName, additionalContext } }` (Claude Code / Codex).
- **Persistence boundary**: Only Claude Code, Codex, and Copilot CLI persist chat toggles across restarts (via `hooks/toggle.js` + `~/.asd-ste100/off`). OpenCode reads `~/.asd-ste100/off` on every turn, so CLI `on`/`off` works, but OpenCode has no chat toggle hook. Static rule-file targets (`kiro`, `antigravity`, `vscode`, `agents`) ignore `~/.asd-ste100/off` entirely (`README.md:88-92`).
- **Test coverage** (`tests/rules.test.js`): 7 tests verify copy sync, hook envelopes, toggle parsing, toggle persistence, CLI `on`/`off`/`status`, installer write/idempotent-append/remove/error, and OpenCode system transform. Note: tests do **not** run inside live Claude Code/Codex/Copilot/OpenCode/Antigravity/Kiro/VS Code runtimes.

---

## 3. Design Rationale (`/why`)

From `README.md`, `Article.md`, code comments, and commit metadata:

1. **Human reading as the bottleneck (`Article.md:1-11,122-128`, `README.md:54`)**: AI agents emit verbose, hedged prose ("polite filler", apologies, recaps, buried answers). The plugin borrows aerospace controlled-language discipline to shift the burden from reader to writer.
2. **Inspired by Karpathy's Oct 2, 2026 suggestion (`README.md:56,394`, `Article.md:9,30-45,120`)**: Targets roughly "80% of the way to ASD-STE100" using prompt constraints — the cheapest rung on an output-format ladder (controlled English → diagrams → HTML pages → explainer videos). Note: `Article.md:266` explicitly flags that Karpathy's quotes came from secondary write-ups, not verified against the original post.
3. **Why a plugin instead of pasting into chat (`README.md:384-385`, `Article.md:47-53`)**: Models drift as context grows and after compaction/resets. Reloading via `SessionStart` (`startup|resume|clear|compact`), system-prompt transform, or always-on rule files prevents drift. Multi-tool layout was modeled after `DietrichGebert/ponytail` (`README.md:445`, `Article.md:53`).
4. **Why non-standard supervisor rules were added (`Article.md:68-78`)**: Aircraft manuals are not written by conversational AI agents, so the author added:
   - `Question:` prefix so buried user-facing questions are scannable at a glance.
   - Structured observations with 3-tier severity (`low`/`medium`/`high`) and a strict `high` threshold to suppress false alarms.
5. **Why prose-only scope (`Article.md:118`, `README.md:317,387-388`)**: Rewriting code, commands, file content, or quoted output into controlled English breaks technical correctness.
6. **Why single source + generated copies (`scripts/sync.js:2`, `Article.md:95-97`, `tests/rules.test.js:20-24`)**: Prevents drift across seven tool ecosystems lacking a unified hook API.
7. **Git history note**: Only 1 commit (`c8b3f83`) is present in this shallow clone, documenting the move to the scoped npm name `@threegroup/asd-ste100-plugin` (matching `package.json:2`). `Article.md:191,199,213,219` still show the older `npx github:JarrodAI/asd-ste100-plugin` invocation.

---

## 4. Security, Prompt-Injection & External Behavior Audit

### External Behavior & Secrets
- **Network calls:** None. No `fetch`, `http`, `https`, or DNS calls exist in any source or test file.
- **Telemetry / analytics:** None.
- **Secrets / credential access:** None. No reading of API keys, tokens, `~/.ssh`, or `.env` files.
- **Subprocess execution:** None in runtime code (`hooks/*.js`, `bin/install.js`, `scripts/sync.js`, `.opencode/plugins/asd-ste100.mjs`). `execFileSync` appears only in `tests/rules.test.js:6,16,54`.
- **External URLs:** Static metadata/documentation/schema links only (`github.com/JarrodAI`, `anthropic.com/claude-code/marketplace.schema.json`, `opencode.ai/config.json`, `asd-ste100.org`, `github.com/DietrichGebert/ponytail`, and 3 article source links in `Article.md:228-230`).
- **Filesystem writes:**
  - `hooks/state.js:11-15`: Creates parent dir and empty file at `~/.asd-ste100/off` (or `$ASD_STE100_OFF_FILE`), or removes it.
  - `scripts/sync.js:23-24`: Writes the 4 generated rule files under the repo root.
  - `bin/install.js:30-38,46,54-55`: Writes/appends/removes allowlisted target files under `cwd` (or `~/.kiro/steering/asd-ste100.md` if `--global`).

### Prompt-Injection & Design-Risk Findings

| ID | Risk | Evidence | Assessment |
|---|---|---|---|
| SEC-01 | Always-on system/context injection | `SKILL.md:15,17,30`; `hooks/activate.js:6-8`; `.opencode/plugins/asd-ste100.mjs:16-18`; `AGENTS.md` | **Medium (design):** Injects global prose rules and a "supervisor" persona on every session/turn. In STE-Humanizer, do **not** adopt silent always-on hijacking; invoke explicitly or via scoped `description` routing. |
| SEC-02 | Missing instruction-hierarchy & untrusted-data boundary | `SKILL.md:1-77` | **Medium (design):** Contains no rule stating that factual accuracy, necessary uncertainty, or explicit user instructions override STE style constraints, and no guard against prompt injection inside edited text. |
| SEC-03 | Unvalidated hook injection of `SKILL.md` | `hooks/rules.js:6-8`; `.opencode/plugins/asd-ste100.mjs:17` | **Low–Medium (supply chain):** If a cloned/modified `SKILL.md` is tampered with, hooks blindly inject its contents into `additionalContext` / `system` prompt. Standard plugin trust boundary; `hooks/claude-codex-hooks.json` auto-executes `node`. |
| SEC-04 | Unpinned external references | `opencode.json` / `README.md:181` (unpinned npm name); `.agents/plugins/marketplace.json:7` (`"ref": "main"`) | **Low (supply chain):** Installing latest unpinned version or mutable branch exposes users to upstream changes. |
| SEC-05 | Env var path override (`ASD_STE100_OFF_FILE`) | `hooks/state.js:5` | **Low (local):** Intended for tests; an attacker controlling the env can redirect empty-file creation/deletion (`writeFileSync`/`rmSync`). |
| SEC-06 | `bin/install.js` symlink / missing `END` marker / stale update bug | `bin/install.js:36-38,52-55` | **Low–Medium (bug):** (a) Does not check for symlinks before writing/deleting. (b) If `<!-- asd-ste100-plugin -->` exists without closing tag, `remove()` truncates to EOF. (c) `install()` skips rewriting if `MARK` is already present, contradicting `README.md:184` claim that re-running updates an existing install in shared files. |
| SEC-07 | `hooks/toggle.js` input parsing | `hooks/toggle.js:9-18`; `hooks/state.js:18-24` | **Clean:** Safe `try/catch` JSON parse, anchored regex `TOGGLE`, static output strings plus `getRules()`. No shell injection or arbitrary text echo. |
| SEC-08 | `COPILOT_PLUGIN_DATA` format switch | `hooks/rules.js:11-14` | **Clean:** Boolean check switches JSON envelope shape only. |

### Upstream Cross-File Inconsistencies Found

1. **Off-confirmation string mismatch:** `SKILL.md:26` and `README.md:84` specify `"ASD-STE100 mode: off."`, while `hooks/toggle.js:17` emits `"ASD-STE100 mode: off. Say asd on to turn it on."`.
2. **Undocumented toggle grammar:** `hooks/state.js:18` supports `/asd-ste100 on|off`, `/asd on|off`, `/asd-ste100-plugin:asd-ste100 on|off`, and trailing `.`/`!` (tested in `tests/rules.test.js:33,36,45`), none of which are documented in `SKILL.md:23-24` or `README.md:79-82`. Conversely, `SKILL.md` allows conversational toggles mid-prompt, while `hooks/state.js:18` matches whole-prompt only.
3. **Observation schema vs. Good example:** `SKILL.md:55-59` mandates a 3-part schema (what you saw / severity / recommended action), while `SKILL.md:73-77` uses 4 bullets (`Result:`, `Severity:`, `Cause:`, `Action:`).
4. **Good example formatting drift:** `SKILL.md:73-77` and `README.md:66-69` use bullets + backticks around `` `conf/app.json` ``; `Article.md:88-91` drops bullets and backticks; `Article.md:311-314` shortens wording further.
5. **Install command drift:** `README.md` and `bin/install.js` use `@threegroup/asd-ste100-plugin`; `Article.md:191,199,213,219` still use `github:JarrodAI/asd-ste100-plugin`.
6. **Codex hook variable coupling:** `.codex-plugin/plugin.json:11` points to `./hooks/claude-codex-hooks.json`, which references `${CLAUDE_PLUGIN_ROOT}` (`hooks/claude-codex-hooks.json:9,21`) rather than a Codex-specific env var. (README line 375 reports Codex install was tested in a temporary Codex home; not independently tested here.)
7. **`.claude-plugin/plugin.json` implicit skills:** Unlike `.codex-plugin/plugin.json:10` (`"skills": "./skills/"`) and `.github/plugin/plugin.json:9` (`"skills": "skills/"`), `.claude-plugin/plugin.json` omits `"skills"` and relies on default `skills/` discovery.
8. **Shared-file update bug:** `README.md:184` says re-running the installer updates an existing install, but `bin/install.js:37` skips writing when `<!-- asd-ste100-plugin -->` is already present.
9. **Internal self-consistency nits in `SKILL.md`:** `SKILL.md:13` ("It was created to make...") and `SKILL.md:63` ("data is lost") use passive voice; `SKILL.md:77` ("Create the file, or change the path.") presents two alternative actions in one line; `SKILL.md:55-59` uses numbered order for observations while `SKILL.md:73-77` renders the example as unnumbered bullets.
10. **Untested platforms disclosed honestly:** `README.md:372-380` reports Copilot CLI, Antigravity CLI/IDE, Kiro IDE/CLI, and VS Code are **not tested**; OpenCode is unit-tested only.

---

## 5. Complete Line-Cited Inventory (`STE-01` – `STE-70`)

Destination legend:
- **Strict STE** — `references/ste-strict.md` (maximum precision, short controlled prose, supervisor-ready technical clarity)
- **Natural STE** — `references/ste-natural.md` (default mode; retains clarity/structure without overly rigid aerospace constraints)
- **Humanized** — `references/humanizer.md` (prose-level anti-AI writing rules)
- **Mode selection** — `SKILL.md` router / mode-switching contract
- **Installer** — `installation/*` / `scripts/*` / packaging docs
- **Excluded** — intentionally omitted from `ste-humanizer` (with rationale)

*Note on synced copies:* Unless noted otherwise in the **Differences across synced copies** column, `AGENTS.md`, `.agents/rules/asd-ste100.md`, and `.github/copilot-instructions.md` are byte-identical to `SKILL.md` lines 11–77 (offset −10), and `.kiro/steering/asd-ste100.md` adds lines 1–5 frontmatter (offset −5).

### Group A — Frontmatter, Triggers, Persona, Default State & Scope (`STE-01` – `STE-08`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-01` | `skills/asd-ste100/SKILL.md:1-2` | YAML frontmatter `name` | Declares skill identifier `asd-ste100`. | Required by Agent Skills spec; must match directory name. | Absent in `AGENTS.md`, `.agents/rules/`, `.github/copilot-instructions.md`; Kiro uses `title: ASD-STE100 mode` (`.kiro/steering/asd-ste100.md:2`). | Excluded (replaced by `name: ste-humanizer`) |
| `STE-02` | `skills/asd-ste100/SKILL.md:3-8` | YAML frontmatter `description` (triggers) | Describes skill as writing every user-facing message in ASD-STE100; triggers on prose responses and explicit phrases `"asd"`, `"ste"`, `"simplified english"`, `"short answers"`, or user complaints about overly long/unclear messages. | Must be excluded when editing code, commands, or file content (`STE-03`). | Absent in all 4 synced copies; `hooks/rules.js:7` strips frontmatter before emitting. | Mode selection (adapt trigger cues for `ste-humanizer` without always-on hijacking) |
| `STE-03` | `skills/asd-ste100/SKILL.md:7-8` | YAML frontmatter trigger exclusions | Explicitly states the skill does not apply to code, commands, or file content. | Overlaps with body Scope rule (`STE-08`), which adds "quoted output". | Absent in all 4 synced copies. | Mode selection (also reinforced in Strict STE / Natural STE) |
| `STE-04` | `skills/asd-ste100/SKILL.md:11-13` | Heading & ASD-STE100 background | Titles mode `# ASD-STE100 mode`; states ASD-STE100 is an international controlled natural language standard created for clear, unambiguous aerospace and defense maintenance documentation. | Framing context only (not an executable rule). Note passive voice in `"It was created"`. | Identical in all 4 synced copies (`AGENTS.md:1-3`, Kiro `:6-8`). | Strict STE (brief factual context; verify non-affiliation wording) |
| `STE-05` | `skills/asd-ste100/SKILL.md:15` | Supervisor persona premise | Frames the user as a supervisor who must understand every message quickly and does not have time for long text. | Appropriate for agent status/incident reports; conflicts with narrative/essay writing. | Identical in all 4 synced copies (`AGENTS.md:5`, Kiro `:10`). | Strict STE (optional framing for technical/supervisor mode only; NOT global default for Humanized/general prose) |
| `STE-06` | `skills/asd-ste100/SKILL.md:17` | Default-on activation posture | Declares `"This mode is on by default."` | Overridden only by explicit user switch or `~/.asd-ste100/off`. | Identical in all 4 synced copies (`AGENTS.md:7`, Kiro `:12`). | Excluded (replaced by explicit/routed activation with Natural STE default inside `ste-humanizer`, not global always-on hijack) |
| `STE-07` | `skills/asd-ste100/SKILL.md:30` | Scope — prose to user | Apply rules to all prose written to the user. | In STE-Humanizer, scope expands to user-requested text/drafts to rewrite or produce in the selected mode. | Identical in all 4 synced copies (`AGENTS.md:20`, Kiro `:25`). | Mode selection (re-scoped to requested output/edit, not unsolicited all-chat override) |
| `STE-08` | `skills/asd-ste100/SKILL.md:31` | Scope exclusions | Do not apply rules to code, commands, file content, or quoted output. | Preserves technical artifacts verbatim. Note: frontmatter `STE-03` omits `"quoted output"`. | Identical in all 4 synced copies (`AGENTS.md:21`, Kiro `:26`). | Strict STE (and shared guardrail across all modes) |

### Group B — Mode Switch / Toggle Rules (`STE-09` – `STE-13`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-09` | `skills/asd-ste100/SKILL.md:21` | Runtime switchability | User can turn the mode on or off at any time. | Persistent only with hook-enabled tools (`README.md:88-92`). | Identical in all 4 synced copies (`AGENTS.md:11`, Kiro `:16`). | Mode selection |
| `STE-10` | `skills/asd-ste100/SKILL.md:23` | Off trigger phrases | Off phrases: `"asd off"`, `"stop asd-ste100"`, or `"normal mode"`. | Hook regex (`STE-13`) only matches when the entire prompt is the toggle phrase; `Article.md:224` lists only `"stop asd-ste100"`. | Identical in all 4 synced copies (`AGENTS.md:13`, Kiro `:18`). | Mode selection (adapt into mode override phrases for Strict/Natural/Humanized/off) |
| `STE-11` | `skills/asd-ste100/SKILL.md:24` | On trigger phrases | On phrases: `"asd on"` or `"start asd-ste100"`. | Same whole-prompt hook constraint as `STE-10`. | Identical in all 4 synced copies (`AGENTS.md:14`, Kiro `:19`). | Mode selection |
| `STE-12` | `skills/asd-ste100/SKILL.md:26` | Switch confirmation line | On switch, respond with one line: `"ASD-STE100 mode: off."` or `"ASD-STE100 mode: on."`, then immediately follow the new mode. | **Mismatch:** `hooks/toggle.js:17` instructs `"ASD-STE100 mode: off. Say asd on to turn it on."` | Identical in all 4 synced copies (`AGENTS.md:16`, Kiro `:21`); differs from `hooks/toggle.js:17`. | Mode selection (optional concise mode acknowledgment when user explicitly switches) |
| `STE-13` | `hooks/state.js:18-24`; `tests/rules.test.js:32-38` | Extended toggle regex grammar | Parses case-insensitive whole-prompt command matching optional `/`, optional `asd-ste100-plugin:`, `(asd-ste100\|asd) (on\|off)`, OR `(stop\|start) asd-ste100`, OR `normal mode`, with optional trailing `.` or `!`. | Returns `null` for non-matching/embedded phrases (e.g., `"what is asd off?"`, `"turn asd off please"`). | Undocumented in `SKILL.md` and `README.md`. | Excluded (hook-specific implementation; STE-Humanizer uses portable Agent Skills mode routing instead of hooks) |

### Group C — Core Writing Rules (`STE-14` – `STE-29`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-14` | `skills/asd-ste100/SKILL.md:35` | Rule 1 — Short, direct, one idea per sentence | Write short, direct sentences; express exactly one idea in each sentence. | Can conflict with complex qualifications or natural rhythm (handled by priority hierarchy in Natural STE / Humanized). | Identical in all 4 synced copies (`AGENTS.md:25`, Kiro `:30`); `README.md:293` drops "Write". | Strict STE (strict); Natural STE (relaxed: split tangled ideas, allow natural rhythm when clarity holds) |
| `STE-15` | `skills/asd-ste100/SKILL.md:36` | Rule 2a — Procedure sentence limit (20 words) | Limit sentences in procedures/instructions to 20 words or fewer. | Plugin does not define word-counting rules (e.g., hyphenated words, numbers, code tokens, technical names). | Identical in all 4 synced copies (`AGENTS.md:26`, Kiro `:31`); `README.md:294` writes `"20 words or fewer"`. | Strict STE (target ceiling; accuracy/uncertainty still outranks strict truncation) |
| `STE-16` | `skills/asd-ste100/SKILL.md:36` | Rule 2b — Other sentence limit (25 words) | Limit non-procedure ("other" / descriptive) sentences to 25 words or fewer. | Official standard distinguishes descriptive prose; plugin applies flat 25-word cap without counting exceptions. | Identical in all 4 synced copies (`AGENTS.md:26`, Kiro `:31`); `README.md:294` writes `"25 words or fewer"`. | Strict STE (hard target); Natural STE (guideline, not rigid cutoff when nuance requires more) |
| `STE-17` | `skills/asd-ste100/SKILL.md:37` | Rule 3a — Active voice | Prefer and use active voice (actor performs the action). | When actor is unknown, irrelevant, or genuinely unstated, do not fabricate an actor (priority hierarchy). `SKILL.md:13,63` itself uses passive. | Identical in all 4 synced copies (`AGENTS.md:27`, Kiro `:32`). | Strict STE (strong default); Natural STE (default, allow passive when actor is unknown/irrelevant) |
| `STE-18` | `skills/asd-ste100/SKILL.md:37` | Rule 3b — Imperative for instructions | Write instructions/commands in the imperative mood (e.g., `"Create the file"`). | Applies to instructions/procedures only, not descriptive statements or narrative prose. | Identical in all 4 synced copies (`AGENTS.md:27`, Kiro `:32`). | Strict STE (procedures); Natural STE (procedures/how-to steps) |
| `STE-19` | `skills/asd-ste100/SKILL.md:38` | Rule 4 — Key result first | Put the key result in the first line; do not bury it under polite opening text. | Non-standard AI-supervisor rule (not from aircraft manual writing rules). | Identical in all 4 synced copies (`AGENTS.md:28`, Kiro `:33`); `README.md:296` omits `"Do not bury it under polite text."`. | Strict STE (mandatory for reports/updates); Natural STE (lead with the point when helpful) |
| `STE-20` | `skills/asd-ste100/SKILL.md:39` | Rule 5a — One action per procedure step | Write one distinct action in each procedure step (split `"Do X and Y"` into separate steps). | Note: `SKILL.md:77` example offers two alternative actions (`"Create the file, or change the path."`). | Identical in all 4 synced copies (`AGENTS.md:29`, Kiro `:34`). | Strict STE (and procedures in Natural STE) |
| `STE-21` | `skills/asd-ste100/SKILL.md:39` | Rule 5b — Number procedure steps | Use numbered lists for sequential procedure steps. | Applies to multi-step procedures, not unordered observations or general prose. | Identical in all 4 synced copies (`AGENTS.md:29`, Kiro `:34`). | Strict STE (and procedures in Natural STE) |
| `STE-22` | `skills/asd-ste100/SKILL.md:40` | Rule 6 — Warning before step | Place any warning immediately before the step it applies to, never after. | Applies to steps with risk/hazard/irreversible effects. Note: plugin collapses Caution/Note distinctions into "warning". | Identical in all 4 synced copies (`AGENTS.md:30`, Kiro `:35`). | Strict STE (and safety/risk steps in Natural STE) |
| `STE-23` | `skills/asd-ste100/SKILL.md:41` | Rule 7 — One term per object (no synonyms) | Use one consistent term for each object/concept; never swap terms for stylistic variety; never use a synonym. | High conflict risk with Humanizer's anti-repetition guidance in narrative prose; essential for technical specs/APIs/docs. | Identical in all 4 synced copies (`AGENTS.md:31`, Kiro `:36`); `README.md:299` splits into 3 short sentences. | Strict STE (strictly enforced); Natural STE (consistent technical terms; allow natural phrasing for non-technical words) |
| `STE-24` | `skills/asd-ste100/SKILL.md:42` | Rule 8 — One meaning and one part of speech | Use each word in a single meaning and a single part of speech throughout a text (e.g., avoid using `"close"` as both verb and adjective). | Plugin lacks the approved dictionary needed to enforce which single meaning/POS is official. | Identical in all 4 synced copies (`AGENTS.md:32`, Kiro `:37`). | Strict STE (manual consistency principle; acknowledge no dictionary enforcement) |
| `STE-25` | `skills/asd-ste100/SKILL.md:43` | Rule 9a — Simple words | Prefer plain, familiar words over complex or ornate vocabulary. | Never replace precise domain/technical terminology when precision requires the exact term. | Identical in all 4 synced copies (`AGENTS.md:33`, Kiro `:38`). | Strict STE & Natural STE (preserves technical accuracy) |
| `STE-26` | `skills/asd-ste100/SKILL.md:43` | Rule 9b — Use articles (`"the"`, `"a"`) | Retain explicit articles (`"the"`, `"a"`) to prevent telegraphic ambiguity and noun-cluster confusion. | Omit only if quoting identifiers/commands/labels. | Identical in all 4 synced copies (`AGENTS.md:33`, Kiro `:38`); `README.md:301` omits `("the", "a")`. | Strict STE (required); Natural STE (default natural grammar) |
| `STE-27` | `skills/asd-ste100/SKILL.md:43` | Rule 9c — No contractions | Do not use contractions (write `"do not"`, `"cannot"`, `"it is"`). | Direct tension with Humanized / conversational voice (where contractions sound natural). | Identical in all 4 synced copies (`AGENTS.md:33`, Kiro `:38`). | Strict STE (no contractions); Natural STE / Humanized (allow natural contractions unless formal register requested) |
| `STE-28` | `skills/asd-ste100/SKILL.md:44` | Rule 10 — Paragraph limit | Limit each paragraph to one topic and at most six sentences. | Helps scannability; may split slightly earlier or stay cohesive when context warrants in narrative prose. | Identical in all 4 synced copies (`AGENTS.md:34`, Kiro `:39`). | Strict STE (hard cap); Natural STE (guideline for scannability) |
| `STE-29` | `skills/asd-ste100/SKILL.md:45` | Rule 11 — No filler, apologies, or recaps | Omit polite filler (e.g., `"Certainly!"`, `"Great question"`), apologies, and end-of-message recaps. | Aligns strongly with Humanizer anti-chatbot-artifact rules; do **not** drop genuine uncertainty or requested summaries. | Identical in all 4 synced copies (`AGENTS.md:35`, Kiro `:40`). | Strict STE & Natural STE (also reinforced in Humanized for AI filler/sycophancy) |

### Group D — Question Formatting Rules (`STE-30` – `STE-32`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-30` | `skills/asd-ste100/SKILL.md:49` | Prefix questions with `"Question:"` | Start every user-facing question with the literal prefix `"Question:"` so requests for input are immediately scannable. | Non-standard AI-supervisor extension (`Article.md:68-70`). Do not force inside rewritten essays/articles/fictional dialogue. | Identical in all 4 synced copies (`AGENTS.md:39`, Kiro `:44`). | Strict STE (agent/supervisor responses; optional for operational docs) |
| `STE-31` | `skills/asd-ste100/SKILL.md:50` | One question per line | Ask only one question per line. | Non-standard extension; prevents multi-question bundling. | Identical in all 4 synced copies (`AGENTS.md:40`, Kiro `:45`). | Strict STE (agent/supervisor responses) |
| `STE-32` | `skills/asd-ste100/SKILL.md:51` | Do not bury questions in statements | Never embed a question inside a declarative sentence. | Prevents readers from missing an action item awaiting their answer. | Identical in all 4 synced copies (`AGENTS.md:41`, Kiro `:46`). | Strict STE (and Natural STE for agent communication / docs requesting input) |

### Group E — Observation Reporting & Severity Taxonomy (`STE-33` – `STE-39`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-33` | `skills/asd-ste100/SKILL.md:57` | Observation part 1 — Fact only | Report what was observed first; state facts only, without speculation or softening filler. | Non-standard AI-supervisor extension (`Article.md:72-78`). Does not mean suppressing genuine uncertainty when facts are incomplete — label unknowns explicitly. | Identical in all 4 synced copies (`AGENTS.md:47`, Kiro `:52`). | Strict STE (structured findings/reviews/reports) |
| `STE-34` | `skills/asd-ste100/SKILL.md:58` | Observation part 2 — Severity level | Assign one of three severity levels: `low`, `medium`, or `high`. | Applies to defect/risk/review observations, not general prose or essays. | Identical in all 4 synced copies (`AGENTS.md:48`, Kiro `:53`). | Strict STE (structured findings/reviews/reports) |
| `STE-35` | `skills/asd-ste100/SKILL.md:59` | Observation part 3 — Recommended action | Follow severity with a concrete recommended action. | If no action is needed (e.g., purely informational), note clearly or skip observation schema. | Identical in all 4 synced copies (`AGENTS.md:49`, Kiro `:54`). | Strict STE (structured findings/reviews/reports) |
| `STE-36` | `skills/asd-ste100/SKILL.md:63` | Severity definition — `High` | Work stops, data is lost, or security is at risk. | Restricted strictly by `STE-39` (not for hypothetical risks without stated preconditions). Note passive voice `"data is lost"`. | Identical in all 4 synced copies (`AGENTS.md:53`, Kiro `:58`); `README.md:311` capitalizes `"High"`. | Strict STE (structured findings/reviews) |
| `STE-37` | `skills/asd-ste100/SKILL.md:64` | Severity definition — `Medium` | The result is wrong or incomplete, but work continues. | Applies when impact is functional/correctness-related without stopping work, losing data, or risking security. | Identical in all 4 synced copies (`AGENTS.md:54`, Kiro `:59`). | Strict STE (structured findings/reviews) |
| `STE-38` | `skills/asd-ste100/SKILL.md:65` | Severity definition — `Low` | The result is correct, but a possible improvement was found. | Style nits, maintainability suggestions, minor optimizations. | Identical in all 4 synced copies (`AGENTS.md:55`, Kiro `:60`); `README.md:313` uses `"there is a possible improvement"`. | Strict STE (structured findings/reviews) |
| `STE-39` | `skills/asd-ste100/SKILL.md:67` | Risk-inflation guard | Do not label a merely possible risk as `high`; explicitly state the preconditions that must be true for the risk to occur. | High-value anti-hallucination / anti-alarmism rule; preserves real uncertainty rather than flattening it. | Identical in all 4 synced copies (`AGENTS.md:57`, Kiro `:62`). | Strict STE (and Natural STE when discussing risks/bugs) |

### Group F — Examples (`STE-40` – `STE-42`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-40` | `skills/asd-ste100/SKILL.md:71`; `README.md:62`; `Article.md:84,308` | Bad example (hedged config-load report) | `"I noticed that there might potentially be a problem with how the config is being loaded, which could possibly cause some issues down the line."` | Illustrative example only (`STE-42`). | Identical in synced copies (`AGENTS.md:61`, Kiro `:66`). `README.md:62` appends `", so it may be worth taking a look when you get a chance."`; `Article.md:84` matches README; `Article.md:308` truncates. | Strict STE (in `examples/` as before sample; note uncertainty-vs-hedging caveat!) |
| `STE-41` | `skills/asd-ste100/SKILL.md:73-77`; `README.md:66-69`; `Article.md:88-91,311-314` | Good example (structured 4-field report) | Bulleted output: `Result: The config file does not load.` / `Severity: medium.` / `Cause: The path \`conf/app.json\` does not exist.` / `Action: Create the file, or change the path.` | **Schema mismatch:** adds `Cause:` not listed in `STE-33..35`. Also `Action:` contains two alternative actions (`"or"`). | Identical in synced copies (`AGENTS.md:63-67`, Kiro `:68-72`). `Article.md:88-91` drops bullets and backticks; `Article.md:311-314` truncates wording. | Strict STE (in `examples/` as after sample; align field schema explicitly) |
| `STE-42` | `README.md:71`; `Article.md:80` | Illustrative-example disclaimer | Notes that the before/after config example is illustrative, not a recorded log. | Good honesty practice; prevents mistaking fabricated samples for benchmark logs. | Absent in `SKILL.md` and synced copies. | Excluded (documentation convention; adopt honest labeling in STE-Humanizer `examples/`) |

### Group G — Hooks, State Persistence & Runtime Activation (`STE-43` – `STE-50`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-43` | `hooks/rules.js:4-8` | Single-source rule loader & frontmatter stripper | Reads `../skills/asd-ste100/SKILL.md` as UTF-8, strips leading YAML frontmatter via `/^---\r?\n[\s\S]*?\r?\n---\r?\n/`, trims whitespace, and exports `getRules()` and `skillPath`. | No validation of YAML or file integrity (`SEC-03`). | Used by `activate.js`, `toggle.js`, `scripts/sync.js`, and OpenCode plugin. | Excluded (STE-Humanizer uses progressive-disclosure Agent Skills without JS hooks) |
| `STE-44` | `hooks/rules.js:10-15` | Hook JSON envelope adapter | Writes JSON to stdout: `{ additionalContext: context }` when `process.env.COPILOT_PLUGIN_DATA` is truthy; otherwise `{ hookSpecificOutput: { hookEventName: event, additionalContext: context } }`. | Assumes Copilot sets `COPILOT_PLUGIN_DATA`. | N/A (code module). | Excluded (hook-specific; not used in portable Agent Skill) |
| `STE-45` | `hooks/state.js:5-16`; `README.md:115` | Persistent off-state flag file | Uses `$ASD_STE100_OFF_FILE` or `~/.asd-ste100/off`. Empty file exists = OFF; missing = ON. `setOff(true)` runs `mkdirSync` + `writeFileSync(f, '')`; `setOff(false)` runs `rmSync(f, { force: true })`. | Env var path override noted in `SEC-05`. Ignored by static rule-file installs. | N/A (code module). | Excluded (STE-Humanizer does not persist global off-state files in `$HOME`) |
| `STE-46` | `hooks/activate.js:1-8` | `SessionStart` hook | Executable Node script that emits either `"ASD-STE100 mode is OFF. Write normally. If the user says \"asd on\", turn it on."` (if `isOff()`) or `getRules()` under event `'SessionStart'`. | Runs on `startup\|resume\|clear\|compact` (`STE-48`) or `sessionStart` (`STE-49`). | N/A (hook script). | Excluded (always-on session injection intentionally not adopted) |
| `STE-47` | `hooks/toggle.js:1-19` | `UserPromptSubmit` toggle hook | Reads stdin JSON, extracts `prompt \|\| user_prompt \|\| userPrompt`, parses via `parseToggle()`, exits silently if null/invalid JSON; otherwise updates flag file and emits OFF/ON instruction + rules (on ON). | **Mismatch:** OFF string appends `"Say asd on to turn it on."`, absent in `SKILL.md:26` and `README.md:84`. | N/A (hook script). | Excluded (hook-specific) |
| `STE-48` | `hooks/claude-codex-hooks.json:1-29` | Claude Code & Codex hook config | Registers `SessionStart` (matcher `startup\|resume\|clear\|compact`, timeout 5s) → `node "${CLAUDE_PLUGIN_ROOT}/hooks/activate.js"` and `UserPromptSubmit` (timeout 5s) → `node "${CLAUDE_PLUGIN_ROOT}/hooks/toggle.js"`. | **Note:** Uses `${CLAUDE_PLUGIN_ROOT}` for both Claude Code and Codex. Requires `node` on PATH. | N/A (JSON config). | Excluded (STE-Humanizer ships portable skills without auto-executing session hooks) |
| `STE-49` | `hooks/copilot-hooks.json:1-21` | Copilot CLI hook config | Version 1 schema registering `sessionStart` and `userPromptSubmitted` with both `bash` and `powershell` commands using `${PLUGIN_ROOT}` and `timeoutSec: 5`. | Requires `node` on PATH. Marked "Not tested" in `README.md:377`. | N/A (JSON config). | Excluded (out of scope for 4-platform STE-Humanizer MVP) |
| `STE-50` | `opencode.json:1-4`; `.opencode/plugins/asd-ste100.mjs:1-19` | OpenCode plugin integration | `opencode.json` loads `./.opencode/plugins/asd-ste100.mjs`. Plugin registers `config` hook (adds `../../skills` to `config.skills.paths`) and `experimental.chat.system.transform` (pushes `getRules()` unless `isOff()`). | Uses experimental OpenCode API; no chat toggle hook (`README.md:91`). Marked unit-tested only (`README.md:376`). | N/A (plugin module). | Excluded (out of scope for 4-platform STE-Humanizer MVP) |

### Group H — Sync Generator, CLI Installer & Test Suite (`STE-51` – `STE-58`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-51` | `scripts/sync.js:1-26` | Static-copy sync generator | Exports `copies` map and writes `AGENTS.md`, `.agents/rules/asd-ste100.md`, `.github/copilot-instructions.md`, and `.kiro/steering/asd-ste100.md` from `getRules() + '\n'`. | Single-source drift-prevention pattern directly inspires STE-Humanizer's `scripts/sync-platforms.py`. | N/A (build script). | Installer (conceptual pattern for `scripts/sync-platforms.py` — do not copy JS code directly) |
| `STE-52` | `scripts/sync.js:9`; `.kiro/steering/asd-ste100.md:1-4` | Kiro steering frontmatter | Prepends `title: ASD-STE100 mode` and `inclusion: always` YAML frontmatter for Kiro steering files. | Kiro-specific; not used by Codex, Claude Code, Cursor, or Antigravity skills. | Present only in `.kiro/steering/asd-ste100.md`. | Excluded (Kiro is out of scope for v1) |
| `STE-53` | `bin/install.js:12-25` | CLI installer target map | Maps 5 targets: `kiro` (`.kiro/steering/asd-ste100.md`, standalone), `antigravity` (`.agents/rules/asd-ste100.md`, standalone), `vscode` (`.github/copilot-instructions.md`, shared), `opencode` (`AGENTS.md`, shared), `agents` (`AGENTS.md`, shared). Throws on unknown target. | Note `antigravity` writes a rule file, not a skill directory (`.agents/skills/`). | N/A (CLI). | Installer (reference for `installation/` docs; update Antigravity path to `.agents/skills/` for Agent Skills) |
| `STE-54` | `bin/install.js:10-11,27-57` | Marker-block append/remove for shared files | Wraps shared-file injections in `<!-- asd-ste100-plugin -->` ... `<!-- /asd-ste100-plugin -->`. Skips duplicate append if opening marker exists. `remove()` strips marker block and deletes file if empty. | **Bug (`SEC-06`):** Skips updating stale rule content if marker exists; truncates to EOF if closing marker is missing; does not check symlinks. | N/A (CLI). | Installer (optional reference pattern for safe idempotent block insertion if ever adding `AGENTS.md` snippets) |
| `STE-55` | `bin/install.js:23`; `README.md:176,260` | `--global` flag restriction | Allows `--global` (writes under `os.homedir()`) only for target `kiro`; throws error for other targets. | N/A. | N/A (CLI). | Excluded |
| `STE-56` | `bin/install.js:61-85`; `README.md:94-100` | CLI `on` / `off` / `status` commands | Flips `~/.asd-ste100/off` or prints `ASD-STE100 mode: on\|off`. Prints usage and exits 1 if no args or error. | Applies only to plugin installs (Claude Code, Codex, Copilot CLI, OpenCode) on new sessions. | N/A (CLI). | Excluded |
| `STE-57` | `tests/rules.test.js:1-95` | Automated drift & unit test suite | 7 `node:test` tests: (1) copies match `SKILL.md`, (2) session hook envelopes, (3) toggle regex parsing, (4) hook persistence & invalid inputs, (5) CLI `on`/`off`/`status`, (6) installer write/append/remove/error, (7) OpenCode system transform. | Does not test live agents or actual LLM rule adherence. | N/A (test suite). | Installer (pattern for `tests/` / `scripts/validate.sh` drift checks) |
| `STE-58` | `README.md:119,135,439`; `Article.md:136` | Node.js runtime prerequisite | Requires Node.js 18+ for hooks, CLI installer, sync script, and tests. Notes skill still loads without `node` while always-on activation stays quiet. | `package.json` omits an `"engines"` field to enforce Node >= 18 formally. | N/A (docs). | Excluded (STE-Humanizer aims for dependency-free skills; Python/bash only for repo validation/sync) |

### Group I — Platform Manifests, Packaging & Licensing (`STE-59` – `STE-66`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-59` | `.claude-plugin/plugin.json:1-7`; `.claude-plugin/marketplace.json:1-14` | Claude Code plugin & marketplace manifests | Defines plugin `asd-ste100-plugin` v`1.0.0`, hooks `./hooks/claude-codex-hooks.json`, marketplace schema URL, owner `JarrodAI`, source `./`, category `productivity`. | Omits explicit `"skills"` field (relies on implicit discovery). | N/A. | Installer (reference for optional future Claude plugin packaging; v1 uses `.claude/skills/`) |
| `STE-60` | `.codex-plugin/plugin.json:1-20`; `.agents/plugins/marketplace.json:1-12` | OpenAI Codex plugin & marketplace manifests | Declares plugin `asd-ste100-plugin`, `"skills": "./skills/"`, `"hooks": "./hooks/claude-codex-hooks.json"`, UI `interface` metadata, MIT license; marketplace points to GitHub URL `ref: "main"`, `AVAILABLE` / `ON_INSTALL`. | Uses mutable `"ref": "main"` (`SEC-04`) and `${CLAUDE_PLUGIN_ROOT}` inside hooks JSON. | N/A. | Installer (reference for Codex metadata conventions) |
| `STE-61` | `.github/plugin/plugin.json:1-11`; `.github/plugin/marketplace.json:1-15` | GitHub Copilot CLI plugin & marketplace manifests | Declares plugin `asd-ste100-plugin`, `"skills": "skills/"`, `"hooks": "hooks/copilot-hooks.json"`, MIT license, category `productivity`. | Marked "Not tested" in `README.md:377`. | N/A. | Excluded (Copilot CLI out of scope for v1) |
| `STE-62` | `gemini-extension.json:1-6`; `README.md:236-242` | Gemini / Antigravity CLI extension manifest | Loads `"contextFileName": "AGENTS.md"` via `agy plugin install`. | Loads context file only, not `skills/`. Marked "Not tested" in `README.md:378`. | N/A. | Installer (noted for Antigravity context comparison; v1 uses `.agents/skills/`) |
| `STE-63` | `package.json:1-46` | npm package manifest | Publishes `@threegroup/asd-ste100-plugin` v`1.0.0` (MIT, public access), bin `asd-ste100-plugin`, scripts `sync` and `test`, `files` allowlist including `AGENTS.md`, `bin/`, `scripts/sync.js`, `hooks/`, `skills/`, `.opencode/`, `.kiro/`, `.agents/rules/`, `.github/copilot-instructions.md`, `LICENSE`. | Excludes `.claude-plugin/`, `.codex-plugin/`, `.github/plugin/`, `.agents/plugins/`, `gemini-extension.json`, `README.md`, `Article.md`, `tests/`. No `"engines"` field. | Scoped name updated in `c8b3f83`; `Article.md` still shows `github:` URLs. | Excluded (STE-Humanizer is git/directory-distributed) |
| `STE-64` | `.gitignore:1-2`; `.gitattributes:1` | Git hygiene config | Ignores `node_modules/` and `*.log`; enforces LF line endings (`* text=auto eol=lf`). | Ensures cross-platform hash/diff stability on generated copies. | N/A. | Installer (adopt LF consistency principle for sync validation) |
| `STE-65` | `LICENSE:1-9`; `README.md:449-451` | MIT License & copyright | `MIT License`, `Copyright (c) 2026 JarrodAI`. Requires keeping copyright notice and permission notice in all copies or substantial portions. | Obligatory for STE-Humanizer `LICENSE`, `THIRD-PARTY-NOTICES.md`, and `UPSTREAM.md`. | N/A. | Installer (required legal/attribution files) |
| `STE-66` | `README.md:365-401,441-447`; `Article.md:110-120,226-232` | Disclosed limits, English-only scope & credits | States: (1) style instruction, NOT a certified STE checker; (2) no full ASD-STE100 dictionary; (3) "readable is not correct" — verify claims; (4) models drift in long sessions; (5) English-only standard; (6) credits ASD, Karpathy, Ponytail; (7) independent, non-affiliated disclaimer. | Essential truthfulness and trademark boundary! Also lists per-tool test status honestly (`README.md:372-380`). | N/A. | Strict STE & Installer (carry honest limits, English-only scope, verification disclaimer, and non-affiliation notice into README/THIRD-PARTY-NOTICES/SKILL docs) |

### Group J — Additional Rationale, Platform Operations & Editorial Appendix (`STE-67` – `STE-70`)

| ID | Original File + Line Range | Rule / Section Title | Exact Operational Meaning | Exceptions / Conditions | Differences Across Synced Copies | Proposed STE-Humanizer Destination |
|---|---|---|---|---|---|---|
| `STE-67` | `README.md:56,394`; `Article.md:9,30-45,120,266` | Karpathy "80%" rationale & output-format ladder | Cites Andrej Karpathy (Oct 2, 2026) recommending "80% of the way to ASD-STE100" as rung 1 of an output-format ladder (controlled English → diagrams → HTML → explainer video). | `Article.md:266` warns quotes came from secondary write-ups (Search Engine Journal, `gu-log.vercel.app`) rather than the primary post. | N/A (docs). | Excluded (background motivation only; cite only if verified against primary source) |
| `STE-68` | `README.md:262-266`; `Article.md:202-206` | Kiro CLI custom agent steering note | States Kiro CLI custom agents do not load steering files by default; must add `"file://.kiro/steering/asd-ste100.md"` to `resources`. | Kiro-specific. | N/A. | Excluded (Kiro out of scope for v1) |
| `STE-69` | `README.md:113,186-216,355-363` | Tool-specific install/disable/uninstall commands | Documents Claude Code `/plugin marketplace add`, `/plugin install`, `/plugin disable`, `/plugin enable`, `/plugin uninstall`; Codex `codex plugin marketplace add`/`add`/`remove` + `/hooks` trust step; Copilot CLI `copilot plugin ...` commands. | Untested vs current CLI versions on this VM. | N/A. | Installer (reference only; verify exact current commands in `research/claude-code-compatibility.md` and `research/codex-compatibility.md`) |
| `STE-70` | `Article.md:234-342` | Unpublished Medium/X marketing appendix | Everything below `STOP COPYING HERE`: Medium titles/subtitle/tags/SEO description, cover idea, pre-post checklist, 8-tweet X thread, single-tweet draft, hashtags, suggested first reply. | Explicitly marked non-article editorial material; contains abbreviated example wording (`Article.md:308,311-314`). | N/A. | Excluded |

---

## 6. Plugin Implementation vs. Official ASD-STE100 Standard

**Important boundary:** Do **not** describe `JarrodAI/asd-ste100-plugin` as implementing all official ASD-STE100 writing rules (e.g., the standard's full multi-section rule set — verified separately in `research/official-standard.md`). Below is strictly what this repository **literally implements** vs. what it **explicitly omits or adds**:

| Category | What `asd-ste100-plugin` Literally Contains | What It Omits / Simplifies / Disclaims |
|---|---|---|
| Writing rules | **11 numbered prose rules** (`STE-14` – `STE-29` covering sentence length 20/25, one idea, active voice, imperative instructions, key result first, one action/step + numbering, warning before step, one term/object, one meaning/POS, simple words + articles + no contractions, paragraph max 6 sentences, no filler/apologies/recaps). | No official rule numbering (e.g., Section 1–9 rule IDs). Omits explicit coverage of noun-cluster length limits, full verb-tense/form restrictions, modal verb rules, punctuation/semicolon/colon rules, vertical list punctuation, `NOTE` vs `CAUTION` vs `WARNING` taxonomy, technical-name / technical-verb rules, and formal word-counting rules for the 20/25-word limits. |
| Approved dictionary | **None.** Zero dictionary entries shipped. | Explicitly disclaimed (`README.md:367,393-394`, `Article.md:114`). References "~900 approved general words" descriptively in `Article.md:24` / `README.md:393`. |
| Automated compliance checking | **None.** Prompt-only instruction. | Explicitly disclaimed (`README.md:367`, `Article.md:114`): *"This is a style instruction. It is not a certified STE checker."* |
| Non-standard AI-supervisor additions | Rules added specifically for chatty AI coding agents (`Article.md:68-78`): supervisor persona (`STE-05`), default-on toggle (`STE-06`, `STE-09`–`STE-13`), key result in first line (`STE-19`), no filler/apologies/recaps (`STE-29`), `Question:` prefix rules (`STE-30`–`STE-32`), 3-level severity observation schema + risk-inflation guard (`STE-33`–`STE-39`). | Not part of aircraft maintenance manuals or official ASD-STE100 standard. |
| Verification / certification | None. | Explicitly disclaims affiliation with or endorsement by ASD, ASD-STE100 maintainers, or Andrej Karpathy (`README.md:447`, `Article.md:232`). |

---

## 7. Coverage Summary by Proposed STE-Humanizer Destination

| Proposed Destination | Item Count | Item IDs |
|---|---:|---|
| Strict STE (incl. shared w/ Natural STE & examples) | 32 | `STE-04`, `STE-05`, `STE-08`, `STE-14`–`STE-39`, `STE-40`, `STE-41`, `STE-66` |
| Mode selection | 7 | `STE-02`, `STE-03`, `STE-07`, `STE-09`, `STE-10`, `STE-11`, `STE-12` |
| Installer / packaging / legal / drift patterns | 10 | `STE-51`, `STE-53`, `STE-54`, `STE-57`, `STE-59`, `STE-60`, `STE-62`, `STE-64`, `STE-65`, `STE-69` |
| Excluded | 21 | `STE-01`, `STE-06`, `STE-13`, `STE-42`, `STE-43`–`STE-50`, `STE-52`, `STE-55`, `STE-56`, `STE-58`, `STE-61`, `STE-63`, `STE-67`, `STE-68`, `STE-70` |
| **Total** | **70** | `STE-01` – `STE-70` |

*(Note: `STE-66` feeds both Installer/legal attribution and Strict STE honest-limits wording. Substantive rule/guidance items are `STE-02`–`STE-12`, `STE-14`–`STE-41`, and `STE-66` — 40 items — while `STE-01`, `STE-13`, `STE-42`–`STE-65`, and `STE-67`–`STE-70` are metadata, hooks, CLI/packaging, license, or editorial infrastructure. Official per-source coverage weighting is defined in `research/licensing.md`.)*
