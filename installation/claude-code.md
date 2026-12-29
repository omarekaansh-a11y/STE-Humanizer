# Claude Code Installation Guide

> **Status:** `Specification verified` (not runtime-tested in CI)
> **Last verified against docs:** `2026-12-26` (UTC)
> **Research basis:** [claude-code-compatibility.md](../research/claude-code-compatibility.md), [compatibility.md](../research/compatibility.md)

Use this guide to install, run, update, remove, and troubleshoot `ste-humanizer` in Claude Code.

---

## 1. Prerequisites

Make sure you have:

- **Claude Code** CLI (v2.1.233+ recommended for `claude plugin validate`; v2.1.277+ for linked worktree discovery and native `AGENTS.md` fallback), VS Code extension, or Desktop app.
- A local clone or copy of the `STE-Humanizer` repository.
- Optional: Bash (macOS, Linux, or WSL) for [scripts/install.sh](../scripts/install.sh), or PowerShell 5.1+ / 7+ (Windows) for [scripts/install.ps1](../scripts/install.ps1).
- Optional: Python 3 if you regenerate platform mirrors inside this repository with [scripts/sync-platforms.py](../scripts/sync-platforms.py).

Always install **real files and directories**, not symlinks. Some GitHub-based installers and archive tools mishandle symlinks, and regular files keep the install deterministic and self-contained.

---

## 2. Installation

Claude Code **ignores `.agents/`**. Official Claude Code docs state that Claude Code does not read `AGENTS.local.md`, `AGENTS.override.md`, or anything under a `.agents/` directory. Therefore, you must install the skill under `.claude/skills/ste-humanizer/` (project scope) or `~/.claude/skills/ste-humanizer/` (user scope).

Always copy the **full** `ste-humanizer/` directory (`SKILL.md`, `references/`, and `examples/`), not only `SKILL.md`. This keeps every relative link working for progressive disclosure.

### Discovery Paths at a Glance

| Scope | Path | Where Claude Code Loads It |
| --- | --- | --- |
| **Project (team)** | `<repo>/.claude/skills/ste-humanizer/` | Sessions started in `<repo>` or any subdirectory up to the repo root, linked git worktrees without their own `.claude/skills/` (v2.1.277+), and cloud sessions when committed to git |
| **User (personal)** | `~/.claude/skills/ste-humanizer/` | All local projects on that machine. **Not** read by Cowork or cloud sessions |
| **Additional dir** | `<dir>/.claude/skills/ste-humanizer/` | When passed via `--add-dir` or `/add-dir` (prefixed `/<dir>:<name>` on name clash in v2.1.309+) |
| **claude.ai / Cowork / Desktop** | Uploaded ZIP of `ste-humanizer/` | Upload in **claude.ai -> Settings / Customize -> Skills** (terminal sync in v2.1.273+ puts synced copies in `~/.claude/skills/synced/`) |

> **Warning:** Do **not** place a file named `manifest.json` directly inside `~/.claude/skills/`. Do **not** name a skill folder `synced`, `anthropic-skills`, or `anthropic-skills:*`.

### Option A: Zero-Step Repository Clone

If you work directly inside the `STE-Humanizer` repository, no install step is required. The repository commits a byte-identical copy at `.claude/skills/ste-humanizer/` (generated from canonical `.agents/skills/ste-humanizer/`).

1. Clone or open `STE-Humanizer` in Claude Code.
2. Start a session at the repository root (or any subdirectory).
3. Run `/skills` inside the session to confirm `ste-humanizer` appears.

### Option B: Manual Copy into Another Project (Project Scope)

Copy the full canonical directory from `.agents/skills/ste-humanizer/` into the target repository's `.claude/skills/` directory.

Linux / macOS / WSL:

```bash
mkdir -p /path/to/your-repo/.claude/skills
cp -R /path/to/STE-Humanizer/.agents/skills/ste-humanizer \
  /path/to/your-repo/.claude/skills/ste-humanizer
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path "C:\path\to\your-repo\.claude\skills" | Out-Null
Copy-Item -Recurse -Force "C:\path\to\STE-Humanizer\.agents\skills\ste-humanizer" `
  "C:\path\to\your-repo\.claude\skills\ste-humanizer"
```

Commit `.claude/skills/ste-humanizer/` to git to share the skill with your team and cloud sessions.

### Option C: Manual Copy for All Local Projects (User Scope)

Install to `~/.claude/skills/ste-humanizer/` to use the skill across all local repositories on your machine.

Linux / macOS / WSL:

```bash
mkdir -p ~/.claude/skills
cp -R /path/to/STE-Humanizer/.agents/skills/ste-humanizer \
  ~/.claude/skills/ste-humanizer
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse -Force "C:\path\to\STE-Humanizer\.agents\skills\ste-humanizer" `
  "$HOME\.claude\skills\ste-humanizer"
```

User-scope installs do **not** load in Cowork or cloud sessions. Use a committed project `.claude/skills/ste-humanizer/` directory or upload a ZIP of `ste-humanizer/` in claude.ai instead.

### Option D: Automated Install Scripts

Use the repository scripts to copy regular files only (no symlinks) and verify SHA-256 digests against `.agents/skills/ste-humanizer/`. Preview any command first with `--dry-run` (or `-DryRun` in PowerShell).

Linux / macOS / WSL ([scripts/install.sh](../scripts/install.sh)):

```bash
# Project scope (preview, then install into another repository)
bash scripts/install.sh --platform claude --scope project --target /path/to/your-repo --dry-run
bash scripts/install.sh --platform claude --scope project --target /path/to/your-repo

# User scope (~/.claude/skills/ste-humanizer/)
bash scripts/install.sh --platform claude --scope user --dry-run
bash scripts/install.sh --platform claude --scope user
```

Windows PowerShell ([scripts/install.ps1](../scripts/install.ps1)):

```powershell
# Project scope
.\scripts\install.ps1 -Platform claude -Scope project -Target "C:\path\to\your-repo" -DryRun
.\scripts\install.ps1 -Platform claude -Scope project -Target "C:\path\to\your-repo"

# User scope ($HOME\.claude\skills\ste-humanizer\)
.\scripts\install.ps1 -Platform claude -Scope user -DryRun
.\scripts\install.ps1 -Platform claude -Scope user
```

> **Evidence note:** `scripts/install.sh` was executed on the Linux build VM (`Installation verified`). `scripts/install.ps1` is statically audited only because `pwsh` was not installed on the build VM.

Pass `--yes` (or `-Yes` in PowerShell) to skip interactive prompts in automation.

### Option E: Cowork, Cloud Sessions, and claude.ai

- **Cloud coding sessions:** Commit `.claude/skills/ste-humanizer/` inside the connected repository.
- **claude.ai and Cowork Desktop:** Create a ZIP archive containing the `ste-humanizer/` folder (with its `SKILL.md`, `references/`, and `examples/` subdirectories), then upload it via **claude.ai -> Settings / Customize -> Skills**.

The skill's 4-field frontmatter (`name`, `description`, `license`, `metadata`) passes claude.ai uploads and the Skills API without modification.

### Verify the Installation

Run one or more of these checks after installing:

1. Validate frontmatter structure with Claude Code (v2.1.233+):
   ```bash
   claude plugin validate .claude/skills
   # Or for user scope:
   claude plugin validate ~/.claude/skills
   ```
2. Inside a Claude Code session, run `/skills` and confirm `ste-humanizer` appears once.
3. Ask: `What skills are available?`

### Repository `CLAUDE.md` Integration

Claude Code uses `claude-md-or-agents-md` mode by default (v2.1.277+). If a repository contains a `CLAUDE.md` file, Claude Code loads `CLAUDE.md` **only** and skips `AGENTS.md` unless `CLAUDE.md` imports it with `@AGENTS.md` (or the user sets `instructionFiles: "claude-md-and-agents-md"`).

Prose links such as `See [AGENTS.md](./AGENTS.md)` are **not** loaded automatically. This repository's root [CLAUDE.md](../CLAUDE.md) uses a standalone `@AGENTS.md` import line so conventions load automatically across Claude Code versions.

---

## 3. Activation

`ste-humanizer` supports explicit slash invocation, mode overrides via plain prose, automatic selection from `description`, and custom subagent preloading.

### Explicit Slash Command (`/ste-humanizer`)

Type `/ste-humanizer` at the **start** of your message to invoke the skill directly:

```text
/ste-humanizer Rewrite this runbook step so a new engineer can run it safely.
```

- **Start of message:** Runs the skill directly. In the terminal, you can stack up to 6 skills at the start of one prompt (the first skill plus up to 5 more).
- **Mid-message:** Writing `/ste-humanizer` later in a message (as a separate word without attached punctuation) only grants Claude permission to invoke the skill; it does not force direct execution.

### Mode Override (`ARGUMENTS:` Auto-Append)

`ste-humanizer` intentionally omits `$ARGUMENTS` placeholders and `arguments:` frontmatter so the canonical `SKILL.md` stays portable across all tools. Per Claude Code docs, when a skill body contains no `$ARGUMENTS` placeholder, Claude Code automatically appends `ARGUMENTS: <your input>` to the rendered skill content.

Put the mode name in plain prose right after `/ste-humanizer`:

```text
/ste-humanizer strict Rewrite this warning and restart procedure.
/ste-humanizer natural Explain why the build cache missed.
/ste-humanizer humanized Tighten this README intro without losing my voice.
```

Supported conversation controls:

- Mode overrides: `strict`, `natural` (default), `humanized`.
- Pause and resume phrases: `asd off`, `ste off`, `normal mode`, `asd on`, `ste on`.
- Mode state stays in conversation context only. The skill never creates or modifies `~/.asd-ste100/off` or any local file.

### Automatic Selection from `description`

Claude Code loads every active skill's `name` and `description` (plus `when_to_use`, if present) into the system skill listing. `ste-humanizer` leaves `disable-model-invocation` omitted, so Claude Code can trigger it automatically on drafting, editing, simplifying, or humanizing prompts.

- Combined `description` + `when_to_use` is capped at **1,536 characters** (`skillListingMaxDescChars`). The `ste-humanizer` `description` is **510 characters** and front-loads positive and negative triggers.
- The total skill listing budget scales at **1% of the model's context window** (`skillListingBudgetFraction` or `SLASH_COMMAND_TOOL_CHAR_BUDGET`).

### Custom Subagent Preloading (`skills:`)

Because `disable-model-invocation` is omitted (defaults to `false`) and `context: fork` is omitted, `ste-humanizer` works cleanly with custom subagents in `.claude/agents/<name>.md`:

```yaml
---
name: docs-editor
description: Reviews and edits technical documentation for clarity.
skills:
  - ste-humanizer
---
```

- Claude Code preloads the full `SKILL.md` content at subagent startup (up to 32 distinct skills per subagent).
- Subagents can also invoke unlisted skills through the `Skill` tool.
- Do **not** add `context: fork` to `ste-humanizer/SKILL.md`. A forked subagent loses conversation history and breaks inline, context-aware editing.

### Temporarily Disable Without Deleting

Use the `/skills` menu inside a session:

1. Run `/skills`.
2. Select `ste-humanizer`.
3. Press `Space` to cycle visibility: `on`, `name-only`, `user-invocable-only`, or `off`.

Claude Code saves the override in `.claude/settings.local.json` under `skillOverrides`, without modifying `SKILL.md`.

---

## 4. Updating

Never edit `.claude/skills/ste-humanizer/` directly inside the `STE-Humanizer` repository. Always update canonical `.agents/skills/ste-humanizer/` and regenerate platform copies.

### Inside the `STE-Humanizer` Source Repository

1. Pull the latest changes (`git pull`), or edit `.agents/skills/ste-humanizer/`.
2. Regenerate byte-identical mirrors:
   ```bash
   python3 scripts/sync-platforms.py
   ```
3. Validate parity, frontmatter, budgets, and links:
   ```bash
   bash scripts/validate.sh
   ```

### In a Consumer Project or User Scope

Use the install script with `--update` (backs up the previous differing copy to `${TMPDIR:-/tmp}/ste-humanizer-backup.XXXXXXXX/` before replacing and verifies SHA-256 hashes):

Linux / macOS / WSL:

```bash
# Project scope
bash scripts/install.sh --platform claude --scope project --target /path/to/your-repo --update

# User scope
bash scripts/install.sh --platform claude --scope user --update
```

Windows PowerShell:

```powershell
# Project scope
.\scripts\install.ps1 -Platform claude -Scope project -Target "C:\path\to\your-repo" -Update

# User scope
.\scripts\install.ps1 -Platform claude -Scope user -Update
```

To update manually, delete the old `ste-humanizer/` directory and copy the new `.agents/skills/ste-humanizer/` directory into place.

### Reload and Re-Verify

Claude Code watches `~/.claude/skills/`, project `.claude/skills/`, and `--add-dir` `.claude/skills/` for live `SKILL.md` edits (except in bare mode). If changes do not appear immediately:

1. Run `/reload-skills` in your active session.
2. Run `claude plugin validate .claude/skills` (or `~/.claude/skills`).

---

## 5. Uninstallation

Remove only the `ste-humanizer/` folder. Never delete sibling skills inside `.claude/skills/`.

### Automated Uninstall

Linux / macOS / WSL:

```bash
# Project scope
bash scripts/install.sh --platform claude --scope project --target /path/to/your-repo --uninstall

# User scope
bash scripts/install.sh --platform claude --scope user --uninstall
```

Windows PowerShell:

```powershell
# Project scope
.\scripts\install.ps1 -Platform claude -Scope project -Target "C:\path\to\your-repo" -Uninstall

# User scope
.\scripts\install.ps1 -Platform claude -Scope user -Uninstall
```

Add `--dry-run` (or `-DryRun`) to preview, or `--yes` (or `-Yes`) to skip the confirmation prompt.

### Manual Uninstall

Linux / macOS / WSL:

```bash
# Project scope (consumer repo only)
rm -rf /path/to/your-repo/.claude/skills/ste-humanizer

# User scope
rm -rf ~/.claude/skills/ste-humanizer
```

Windows PowerShell:

```powershell
# Project scope (consumer repo only)
Remove-Item -LiteralPath "C:\path\to\your-repo\.claude\skills\ste-humanizer" -Recurse -Force

# User scope
Remove-Item -LiteralPath "$HOME\.claude\skills\ste-humanizer" -Recurse -Force
```

If you used a custom `skillOverrides` entry, remove `ste-humanizer` from `.claude/settings.local.json`.

> **Pre-v2.1.280 `~/.claude/skills/manifest.json` hazard:** Do **not** place a file named `manifest.json` directly inside `~/.claude/skills/`. Claude Code versions earlier than v2.1.280 treated that file as a cleanup manifest and moved listed skill folders into `~/.claude/skills/.trash/`. If a skill disappears on an older version, check `~/.claude/skills/.trash/`.

> **Source repository note:** Do not delete `.claude/skills/ste-humanizer/` inside the `STE-Humanizer` repository itself, or `bash scripts/validate.sh` will fail the platform-sync parity check.

---

## 6. Troubleshooting

### Why does `.claude/skills/ste-humanizer/SKILL.md` omit `argument-hint` and Claude-only keys?

Keep `.claude/skills/ste-humanizer/` **byte-identical** to `.agents/skills/ste-humanizer/` with the 4-field portable frontmatter (`name`, `description`, `license`, `metadata`):

- **Hard error outside Claude Code CLI:** Uploading a skill to claude.ai, calling the Skills API, or running `package_skill.py` (`anthropics/skills`) allows only the 6 Agent Skills spec fields (`name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools`). Any Claude-only key such as `argument-hint`, `when_to_use`, `disable-model-invocation`, `user-invocable`, or `context` causes a **hard error**: `Unexpected key(s) in SKILL.md frontmatter: ...`.
- **Zero-drift parity:** Byte-identical copies let `python3 scripts/sync-platforms.py --check` and `bash scripts/validate.sh` verify SHA-256 equality without fragile YAML transforms.
- **No behavioral loss:** Auto-appended `ARGUMENTS: <input>` handles mode overrides cleanly, and `.claude/settings.local.json` (`skillOverrides`) handles per-user visibility tweaks.

### Skill rules fade after long conversations (5,000-token / 25,000-token compaction)

Claude Code loads rendered `SKILL.md` into the conversation **once** and does not re-read it on later turns. On auto-compaction, Claude Code re-attaches only the **first 5,000 tokens** of each invoked skill, sharing a **25,000-token combined budget** across invoked skills (most-recently-invoked first).

- `ste-humanizer/SKILL.md` keeps the trust boundary, 8-level priority hierarchy, mode routing table, and core guardrails near the top of the file.
- Its size is `8,883` bytes / `90` lines (well under the 500-line guideline and ~`1,580`–`2,221` estimated tokens for `1,188` words), so it fits inside the 5,000-token re-attachment limit.
- If other large skills crowd out the 25,000-token combined budget after compaction, re-invoke `/ste-humanizer` or disable unused skills in `/skills`.

### Skill does not appear in `/skills` or fails to auto-trigger

1. **Wrong folder (`.agents/` ignored):** Confirm the folder is `.claude/skills/ste-humanizer/` or `~/.claude/skills/ste-humanizer/`, not `.agents/skills/ste-humanizer/`.
2. **Missing `SKILL.md` or nested folder:** Confirm `SKILL.md` sits directly at `.claude/skills/ste-humanizer/SKILL.md` (exact uppercase `SKILL.md`).
3. **Malformed YAML frontmatter:** Opening `---` must be on line 1. Malformed YAML causes Claude Code to load the skill with empty metadata: `/ste-humanizer` still works, but auto-selection via `description` fails silently. Run `claude plugin validate .claude/skills` (v2.1.233+) or start Claude Code with `--debug`.
4. **Listing budget overflow:** Combined `description` + `when_to_use` is capped at 1,536 chars, and the total catalog budget is 1% of the context window. When the catalog overflows, least-used skill descriptions drop first. Use `/skill-doctor` (v2.1.252+) or `/doctor prompt-audit` (v2.1.283+) to audit skill usage and prompt cost.
5. **Settings override:** Check `.claude/settings.local.json` for `skillOverrides` set to `"off"`, `"name-only"`, or `"user-invocable-only"`.
6. **Sandbox nested skills:** When sandbox mode is enabled, nested subdirectory `.claude/skills/` folders do not auto-load on file touch. Start the session at the repository root where `.claude/skills/ste-humanizer/` lives.
7. **Stale session cache:** Run `/reload-skills`.

### Name collision or unexpected version runs

Claude Code resolves matching skill names with this precedence order:

`Enterprise (managed settings) > personal (~/.claude/skills/) > project (.claude/skills/)`

If you installed an older copy in `~/.claude/skills/ste-humanizer/`, it overrides a newer project `.claude/skills/ste-humanizer/`. Update or uninstall the personal copy.

### `AGENTS.md` instructions are ignored in Claude Code

If a repository has both `CLAUDE.md` and `AGENTS.md`, default `claude-md-or-agents-md` mode reads `CLAUDE.md` **only**. Add a standalone `@AGENTS.md` import line to `CLAUDE.md` instead of a Markdown link like `[AGENTS.md](./AGENTS.md)`.

### Symlink issues

Although Claude Code CLI can follow and deduplicate symlinked skill folders, GitHub CLI and some third-party installers copy symlink target paths as plain text. Always copy regular files (use `scripts/install.sh` or `scripts/install.ps1`).

### Security notes (`allowed-tools` and shell injection)

- `ste-humanizer` intentionally omits `allowed-tools`. In Claude Code, project skills' `allowed-tools` apply even in `-p` mode inside untrusted directories; omitting it maintains least privilege.
- `ste-humanizer` uses zero shell command injection (`` !`<command>` ``) and zero hooks, so it works even with `disableSkillShellExecution: true` and inside Cowork desktop.

---

## 7. Known Limitations

- **Evidence status — `Specification verified` (not runtime-tested in CI):** The `claude` CLI is **not installed** on the build VM (`command -v claude` returned no binary). All Claude Code behaviors in this guide are verified against official documentation retrieved on `2026-12-26`, not executed at runtime in CI.
- **No native `.agents/` discovery:** Claude Code ignores `.agents/skills/`, so the byte-identical `.claude/skills/ste-humanizer/` mirror is required.
- **Personal skills excluded from cloud/Cowork:** `~/.claude/skills/ste-humanizer/` loads only in local sessions. Commit `.claude/skills/ste-humanizer/` for cloud sessions or upload a ZIP to claude.ai for Cowork.
- **Description truncation and listing budget:** `description` + `when_to_use` is capped at 1,536 chars; the total listing budget is 1% of the context window. Least-used skills lose descriptions first on overflow.
- **Compaction and turn lifecycle:** `SKILL.md` loads once per session (not re-read on later turns). Auto-compaction re-attaches only the first 5,000 tokens per skill inside a 25,000-token combined budget.
- **Pre-v2.1.280 `manifest.json` hazard:** Do not place `manifest.json` directly inside `~/.claude/skills/` on older Claude Code versions.
- **Sandbox nested-skill limit:** Sandbox mode blocks auto-loading of nested subdirectory `.claude/skills/` on file touch.
- **No official ASD-STE100 certification or AI-detector claims:** `ste-humanizer` applies principles adapted from `JarrodAI/asd-ste100-plugin` and `blader/humanizer`. It does not ship the official ASD-STE100 Issue 9 controlled dictionary, claim formal compliance/certification, or claim AI-detector evasion.
- **No Claude Code plugin marketplace in v1.0.0:** This release ships a committed `.claude/skills/ste-humanizer/` directory, not a `.claude-plugin/` marketplace manifest.

### Host-Side Smoke Test Checklist (to Upgrade from `Specification verified` / `Installation verified` to `Runtime activation verified` & `Functional behavior verified`)

Run these checks on a machine with Claude Code installed:

1. Run `claude plugin validate .claude/skills` and confirm zero errors.
2. Start a session in `STE-Humanizer`, run `/skills`, and confirm `ste-humanizer` appears once.
3. Run `/ste-humanizer strict Rewrite this warning.` and confirm `ARGUMENTS:` mode override behavior.
4. Test automatic selection with a natural-language rewrite prompt that omits `/ste-humanizer`.
5. Confirm `@AGENTS.md` content is loaded in the session context alongside `CLAUDE.md`.
6. Test custom subagent preloading with `skills: [ste-humanizer]` in `.claude/agents/<name>.md`.
