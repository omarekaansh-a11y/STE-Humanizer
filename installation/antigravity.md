# Google Antigravity Installation Guide

> **Status:** `Specification verified` (not runtime-tested in CI)
> **Last verified against docs:** `2026-12-26` (UTC)
> **Research basis:** [antigravity-compatibility.md](../research/antigravity-compatibility.md), [compatibility.md](../research/compatibility.md)

Use this guide to install, run, update, and remove `ste-humanizer` in Google Antigravity (App, CLI `agy`, IDE and IDE extensions, Mobile/Web, and Remote Agents).

---

## 1. Prerequisites

Make sure you have:

- **Google Antigravity** (App, IDE, IDE extension, Mobile/Web, or CLI `agy`) with Agent Skills support.
- A local clone or downloaded copy of the `STE-Humanizer` repository.
- Optional: **Bash** (Linux, macOS, or WSL) to run [install.sh](../scripts/install.sh), or **PowerShell 5.1+ / 7+** (Windows) to run [install.ps1](../scripts/install.ps1).
- Optional: **Node.js / `npx`** if you prefer `npx skills add`.
- For **Remote Agents**: an attached GitHub repository or access to **Plugins > Skills** in the Antigravity UI.

Always install **real files and directories**, not symlinks. Copy the complete `ste-humanizer/` directory (`SKILL.md`, `references/`, and `examples/`) so every relative link resolves.

---

## 2. Installation

### Discovery Paths at a Glance

| Scope | Path | App | CLI (`agy`) | IDE / Extensions | Remote Agents | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| **Workspace (canonical)** | `<workspace>/.agents/skills/ste-humanizer/` | Yes | Yes | Yes | Yes (if committed in attached GitHub repo) | Recommended default. Antigravity walks upward to `.git` / `.jj` root. |
| **Global (primary)** | `~/.gemini/config/skills/ste-humanizer/` | Yes | Yes | Yes | No | Primary shared global path (`%USERPROFILE%\.gemini\config\skills\ste-humanizer\` on Windows). Wins over `~/.agents/skills/`. |
| **Global (cross-tool)** | `~/.agents/skills/ste-humanizer/` | Yes | Yes | Not listed in IDE table | No | Cross-tool Agent Skills global path. Lower priority than `~/.gemini/config/skills/`. |
| **Global (CLI-only)** | `~/.gemini/skills/ste-humanizer/` or `~/.gemini/antigravity-cli/skills/ste-humanizer/` | **No** | Yes | No | No | Not read by App or IDE. Avoid unless you only use `agy` CLI. |
| **Global (legacy IDE)** | `~/.gemini/antigravity/skills/ste-humanizer/` | No | No | Yes (legacy) | No | Legacy standalone IDE path only. |
| **Plugin bundle** | `~/.gemini/config/plugins/<plugin>/skills/` or `.agents/plugins/` | Yes | Yes | Yes | Marketplace plugins only | Managed via Plugins UI or `agy plugin`. |
| **Remote personal upload** | Account-level (**Plugins > Skills > + (Add Skill)**) | N/A | N/A | N/A | Yes | Limit: **2 MiB and 100 files** per skill folder. |

> **Precedence (highest to lowest):** (1) CLI-only `~/.gemini/antigravity-cli/skills/` and `~/.gemini/skills/` (CLI only); (2) repo `personal_customization_dir` in `.gemini/config.json`; (3) workspace `.agents/skills/` (and `.agents/skills.json`); (4) `~/.gemini/config/skills/` (and `~/.gemini/config/skills.json`); (5) `~/.agents/skills/`; (6) built-in skills.

### Option A: Zero-Step Workspace Setup (Repository Clone)

If you work directly inside the `STE-Humanizer` repository, no install step is required. Antigravity reads `.agents/skills/ste-humanizer/SKILL.md` natively across App, CLI, IDE, IDE extensions, Mobile/Web, and Remote Agents.

For your own repository, copy the canonical folder into `<workspace>/.agents/skills/`:

```bash
mkdir -p /path/to/your-repo/.agents/skills
cp -R /path/to/STE-Humanizer/.agents/skills/ste-humanizer \
  /path/to/your-repo/.agents/skills/ste-humanizer
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path "C:\path\to\your-repo\.agents\skills" | Out-Null
Copy-Item -Recurse -Force "C:\path\to\STE-Humanizer\.agents\skills\ste-humanizer" `
  "C:\path\to\your-repo\.agents\skills\ste-humanizer"
```

Legacy aliases (`.agent/skills/`, `_agents/skills/`, `_agent/skills/`) still work for backward compatibility, but prefer `.agents/skills/`.

### Option B: Global Installation (Workstation Scope)

Choose **one** global path:

1. **Recommended for Antigravity App + CLI + IDE:** `~/.gemini/config/skills/ste-humanizer/`

   ```bash
   mkdir -p ~/.gemini/config/skills
   cp -R /path/to/STE-Humanizer/.agents/skills/ste-humanizer \
     ~/.gemini/config/skills/ste-humanizer
   ```

   Windows PowerShell:

   ```powershell
   New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.gemini\config\skills" | Out-Null
   Copy-Item -Recurse -Force "C:\path\to\STE-Humanizer\.agents\skills\ste-humanizer" `
     "$env:USERPROFILE\.gemini\config\skills\ste-humanizer"
   ```

2. **Cross-tool alternative (shared with OpenAI Codex and Cursor Terminal UI):** `~/.agents/skills/ste-humanizer/`

   ```bash
   mkdir -p ~/.agents/skills
   cp -R /path/to/STE-Humanizer/.agents/skills/ste-humanizer \
     ~/.agents/skills/ste-humanizer
   ```

   Note that `~/.agents/skills/` is documented for App and CLI (not listed in the IDE table) and has lower priority than `~/.gemini/config/skills/`.

### Option C: Remote Agents Setup

Local workstation global skills (`~/.gemini/config/skills/`, `~/.agents/skills/`, `~/.gemini/skills/`) do **not** sync to cloud Remote Agents sessions. Use one of these two methods:

1. **Commit to an attached GitHub repository:** Commit `.agents/skills/ste-humanizer/` in the repository attached to your Remote Agents project.
2. **Upload as a personal skill:** Open **Plugins > Skills > + (Add Skill)** in Antigravity and upload the `.agents/skills/ste-humanizer/` folder.
   - Official upload limits: **2 MiB** total size and **100 files** maximum per skill folder.
   - This repository's canonical bundle currently has **9 files** (~120 KB), well below both limits.

### Option D: Automated Install Scripts

Use [scripts/install.sh](../scripts/install.sh) (Linux, macOS, WSL) or [scripts/install.ps1](../scripts/install.ps1) (Windows PowerShell 5.1+ / 7+). Both scripts copy regular files only (no symlinks), back up differing existing installs outside `skills/`, never modify unrelated skills, and verify SHA-256 digests after copying.

**Preview first with `--dry-run` / `-DryRun`:**

```bash
# Workspace install into another repository
bash scripts/install.sh --platform antigravity --scope project --target /path/to/your-repo --dry-run
bash scripts/install.sh --platform antigravity --scope project --target /path/to/your-repo

# Global install to ~/.gemini/config/skills/ste-humanizer/ (App + CLI + IDE)
bash scripts/install.sh --platform antigravity --scope user --dry-run
bash scripts/install.sh --platform antigravity --scope user
```

Windows PowerShell:

```powershell
# Workspace install into another repository
.\scripts\install.ps1 -Platform antigravity -Scope project -Target C:\path\to\your-repo -DryRun
.\scripts\install.ps1 -Platform antigravity -Scope project -Target C:\path\to\your-repo

# Global install to %USERPROFILE%\.gemini\config\skills\ste-humanizer\ (App + CLI + IDE)
.\scripts\install.ps1 -Platform antigravity -Scope user -DryRun
.\scripts\install.ps1 -Platform antigravity -Scope user
```

Verified script behavior and options (`install.sh` executed on the Linux build VM; `install.ps1` statically audited only because `pwsh` is absent on the build VM):

- `--platform codex --scope user` installs to `~/.agents/skills/ste-humanizer/` if you want the cross-tool global path shared with Codex.
- `--platform antigravity --scope project` inside the `STE-Humanizer` repo itself detects the canonical directory and skips overwriting it.
- `--yes` / `-Yes` skips interactive confirmation prompts for non-interactive automation.

### Option E: Registry, `npx skills`, or Plugin Bundle (Optional)

- **Manifest registration:** To load a skill stored outside standard one-level folders, register it in `.agents/skills.json` (workspace) or `~/.gemini/config/skills.json` (global) using `entries` (with required `path`; supports absolute paths and leading `~/`, no wildcards), `inherits`, and `exclude`.
- **`npx skills`:** Official Antigravity SDK docs show `npx skills add <repo> --skill <name> --global` (for example, `npx skills add <owner>/STE-Humanizer --skill ste-humanizer --global`). See [Uninstallation](#5-uninstallation) before using `npx skills remove`.
- **Plugin bundle:** If you package `ste-humanizer` as an Antigravity plugin, documented CLI commands include `agy plugin install <github-url-or-local-path>` and `agy plugin validate [--strict] [--json] ./my-plugin` *(documented; not executed on the build VM)*.

### Verify Discovery

- **Antigravity App:** Open *Settings > Projects > [project] > Customizations* to confirm `ste-humanizer` appears and check token usage. For global skills, check *Plugins > Installed > Skills & Rules* and hover the `Global` badge for the source path.
- **Antigravity CLI (`agy`):** Run `/skills` to list loaded skills, paths, and descriptions. Run `/agy-customizations` for built-in customization help.
- **Antigravity IDE:** Open the Agent side panel `...` menu > *Customizations*.

---

## 3. Activation

### Explicit Slash Command (`/ste-humanizer`)

Any discovered skill without `disable-slash-command: true` appears automatically as `/ste-humanizer` in App, CLI, IDE extensions, Mobile, and Web. `ste-humanizer` omits both `disable-slash-command` and `disable-model-invocation`.

1. Type `/ste-humanizer` to invoke [SKILL.md](../.agents/skills/ste-humanizer/SKILL.md).
2. In the Antigravity App, the invoked skill renders as a clickable skill pill. Hover to preview `name` and `description`, or click to open `SKILL.md`.
3. If both `.agents/skills/ste-humanizer/` and a legacy `.agents/workflows/ste-humanizer.md` exist, the skill wins.

### Mode Override Syntax (Plain Prose)

`ste-humanizer` does not require `$ARGUMENTS` template substitution. Antigravity passes everything starting at the first non-command word directly as your prompt. Pass a mode keyword in plain prose after `/ste-humanizer` (or anywhere in your message):

```text
/ste-humanizer strict Rewrite this deployment warning and rollback steps.
/ste-humanizer natural Explain how our retry policy handles 429 responses.
/ste-humanizer humanized Edit this release note so it reads like a human wrote it.
```

Legacy pause and resume phrases work in conversation context only (no `~/.asd-ste100/off` file is read or written):

- Pause style rules: `asd off`, `ste off`, `stop asd-ste100`, `normal mode`, `mode: off`
- Resume: `ste on` / `reset mode` (`natural`), or `asd on` / `start asd-ste100` (`strict`)

For a sticky session switch (for example, `switch to strict mode`), the agent responds with one confirmation line: `STE Humanizer mode: strict|natural|humanized|off.` See [mode-selection.md](../.agents/skills/ste-humanizer/references/mode-selection.md) for the full routing rules.

### Automatic Activation

On each turn, Antigravity exposes every active skill's `name`, path, and `description`. When your prompt asks to draft, edit, simplify, or humanize English prose, Antigravity reads `SKILL.md` on demand and follows its progressive-disclosure links (`references/` and `examples/`).

Automatic activation does not rewrite code blocks, inline code, commands, file paths, structured data, quoted output, or direct quotations, and it does not rewrite text when you did not ask to edit it.

### Chaining with Other Slash Commands

Antigravity supports chaining multiple leading slash commands separated by spaces or newlines. Everything starting at the first non-command word becomes the prompt:

```text
/ste-humanizer /other-skill strict Rewrite this migration guide.
```

Skills cannot override built-in system commands or `/plugin`. `ste-humanizer` does not collide with any documented built-in command.

---

## 4. Updating

Antigravity rereads workspace and global skills before each turn in the App. In the **CLI (`agy`)**, run `/skills reload` or start a new conversation after updating files on disk.

### Workspace Install

- **Inside `STE-Humanizer`:** Run `git pull`. If you edited `.agents/skills/ste-humanizer/` directly, run `python3 scripts/sync-platforms.py` and `bash scripts/validate.sh` to keep generated repo mirrors byte-identical (see [AGENTS.md](../AGENTS.md)).
- **In another repository:** Re-run the installer with `--update` / `-Update` (backs up the previous copy first) or replace `.agents/skills/ste-humanizer/` manually:

```bash
bash scripts/install.sh --platform antigravity --scope project --target /path/to/your-repo --update
```

```powershell
.\scripts\install.ps1 -Platform antigravity -Scope project -Target C:\path\to\your-repo -Update
```

### Global Install

```bash
bash scripts/install.sh --platform antigravity --scope user --update
```

```powershell
.\scripts\install.ps1 -Platform antigravity -Scope user -Update
```

For manual updates, delete the old `ste-humanizer/` folder first, then copy the new folder into `~/.gemini/config/skills/ste-humanizer/` (or `~/.agents/skills/ste-humanizer/`). Do not merge old and new files, because stale reference files could remain.

### Remote Agents

- **Repo-committed skill:** Pull or merge the updated commit in the attached GitHub repository.
- **Uploaded personal skill:** Re-upload the updated `.agents/skills/ste-humanizer/` folder via **Plugins > Skills**. Newly updated plugins apply in new conversations.

---

## 5. Uninstallation

### Workspace Install

- **Automated:** `bash scripts/install.sh --platform antigravity --scope project --target /path/to/your-repo --uninstall` (or PowerShell `-Uninstall`). The script refuses to delete the canonical `.agents/skills/ste-humanizer/` inside the `STE-Humanizer` source repo itself.
- **Manual:** Remove only the skill folder:

  ```bash
  rm -rf /path/to/your-repo/.agents/skills/ste-humanizer
  ```

- **Disable without deleting:** Add `"ste-humanizer"` to the `exclude` array in `.agents/skills.json`.

### Global Install

- **Automated:**

  ```bash
  bash scripts/install.sh --platform antigravity --scope user --uninstall
  ```

  ```powershell
  .\scripts\install.ps1 -Platform antigravity -Scope user -Uninstall
  ```

- **Manual (preferred over `npx skills remove`):**

  ```bash
  rm -rf ~/.gemini/config/skills/ste-humanizer
  # If you installed the cross-tool copy instead:
  rm -rf ~/.agents/skills/ste-humanizer
  ```

  Windows PowerShell:

  ```powershell
  Remove-Item -Recurse -Force "$env:USERPROFILE\.gemini\config\skills\ste-humanizer"
  ```

  > **Caution:** Upstream `npx skills remove` issues (`vercel-labs/skills` `#287`, `#1771`) report accidental deletion of shared skill directories. Use manual removal above when possible.

- **Disable without deleting:** Add `"ste-humanizer"` to `exclude` in `~/.gemini/config/skills.json`. Note that CLI-only `~/.gemini/skills/` ignores manifest `exclude` lists.

### Plugin Bundle and Remote Agents

- **Plugin bundle:** Run `agy plugin uninstall <plugin_name>` or open **Plugins > Installed > `⋮` > Uninstall** *(documented; not executed on the build VM)*.
- **Remote Agents:** Remove `.agents/skills/ste-humanizer/` from the attached GitHub repository, or delete the uploaded personal skill in **Plugins > Skills**.

After uninstalling, run `/skills reload` (CLI) or start a new conversation.

---

## 6. Troubleshooting

### Modular Rules in `.agents/rules/*.md` Are Silently Ignored

Every modular rule file under `.agents/rules/*.md` or `~/.gemini/config/rules/*.md` **must** start with YAML frontmatter containing a valid snake_case `trigger:` field:

- Valid values: `always_on`, `model_decision`, `glob`, or `manual`.
- Files missing frontmatter or using camelCase (such as `alwaysOn`) are **silently discarded** with no error.
- `trigger: manual` (`@`-mention) works in App and IDE, but is **not supported in Antigravity CLI**.
- Standalone `AGENTS.md` / `GEMINI.md` files do not require frontmatter and default to `always_on`.

Note: Do not duplicate `ste-humanizer` writing rules into `AGENTS.md` or `.agents/rules/*.md`. Keep the skill in `.agents/skills/ste-humanizer/` to preserve progressive disclosure and budget headroom.

### Truncation or Eviction (`24,000 B` Limit and `20,000`-Token Budgets)

| Limit | Threshold | Symptom / Behavior | Fix |
| --- | --- | --- | --- |
| **Preloaded skill body limit** | `24,000` bytes (after YAML frontmatter) | Body is truncated from the bottom. `agy plugin validate` warns above `24,000` bytes. | Keep every skill file under `24,000` bytes (every file in `ste-humanizer` is already below this cap). |
| **Per-read file ceiling** | `800` lines or `46,080` bytes (`45 KiB`) | On-demand reads return only the first chunk; trailing content can be missed. | Keep reference and example files under `800` lines and `46,080` bytes. |
| **Aggregate customization budget** | `20,000` tokens (shared across active skills' `name`/path/`description`, subagents, workflows, MCP tools) | Largest items are evicted first to name-only entries (no `description`), breaking auto-activation. | Disable unused skills/MCP servers or inspect usage in *Settings > Projects > [project] > Customizations*. |
| **Per-rule-file limit** | `24,000` bytes (after `@[label](path)` expansion) | Rule file is truncated beyond `24,000` bytes. | Keep root `AGENTS.md` short (do not inline skill reference files with `@[label](path)`). |
| **Aggregate rules budget** | `20,000` tokens (separate from customization budget) | Largest rule files are demoted to `- <path>: <description>` pointers. | Keep always-on rules brief. |

### Skill Visible in CLI but Not in App or IDE (Global Path Differences)

Check where you installed the skill:

- `~/.gemini/skills/` and `~/.gemini/antigravity-cli/skills/` are read by **CLI (`agy`) only**, not by the Antigravity App or IDE.
- `~/.gemini/antigravity/skills/` is a **legacy IDE-only** path.
- Move the folder to `~/.gemini/config/skills/ste-humanizer/` for **App + CLI + IDE** parity (or `~/.agents/skills/ste-humanizer/` for cross-tool App + CLI sharing).

### Skill Does Not Appear in `/` Menu or Auto-Activation Fails

1. **Check nesting depth:** Antigravity scans **one level deep** inside `skills/` (only exception: SemVer `skills/<package>/<version>/SKILL.md`). Confirm the file is at `.agents/skills/ste-humanizer/SKILL.md`, not `.agents/skills/writing/ste-humanizer/SKILL.md`.
2. **Check workspace root:** Opening a repository root does **not** scan subfolder paths like `packages/app/.agents/skills/` or `packages/app/AGENTS.md`. Open the subfolder directly or place the skill at the repo root `.agents/skills/`.
3. **Check frontmatter flags:** Verify `SKILL.md` does **not** set `disable-slash-command: true`. (Note: Antigravity docs document `disable-slash-command`, while 56 of 58 preinstalled skills observed on the build VM carry `disable-model-invocation: true`. `ste-humanizer` omits both.)
4. **Reload CLI:** Run `/skills reload` or start a new session in `agy`.
5. **Check customization budget:** Open *Settings > Projects > [project] > Customizations* to ensure the `description` was not evicted under the `20,000`-token budget.
6. **Check Remote Agents:** Confirm `.agents/skills/ste-humanizer/` is committed and pushed to the attached repo, or uploaded under **Plugins > Skills** (`<= 2 MiB` and `<= 100` files).

### Restricted Mode / Workspace Trust

In the Antigravity App, rules and agent skills (pure Markdown) **do** load without trusting the folder. Executable customizations (MCP servers, JSON hooks, workspace custom agents, Python workflows, executable plugin components) remain blocked until trusted. Because `ste-humanizer` contains Markdown files only, it works in Restricted Mode.

---

## 7. Known Limitations

### Evidence Status (Build VM vs. Official Documentation)

- **Overall status:** `Specification verified (not runtime-tested in CI)`.
- **Build VM limitations observed on `2026-12-26`:**
  - `agy`, `antigravity`, and `gemini` CLI binaries are **not** installed on the build VM, so `/skills`, `/skills reload`, and `agy plugin validate` could not be executed.
  - Historically on `2026-12-26`, this environment's `list_skills` tool timed out with `context deadline exceeded`. On `2026-12-29`, Stage 8 verification (`A1`) confirmed `list_skills` succeeded and returned the live skill catalog without `ste-humanizer` because this repository is outside the active mounted workspace.
  - `~/.gemini/config/`, `~/.gemini/antigravity/`, and `~/.agents/` do not exist on the build VM. The build VM stores 58 preinstalled skills under `~/.gemini/skills/` with `~/.gemini/.skills-sync-manifest.json` in the parent directory (56 of 58 include `disable-model-invocation: true`; 1 of 58 exceeds `24,000` bytes and `500` lines).
- **Documented behavior (`Specification verified`):** All discovery paths, precedence rules, budgets, slash-command chaining, Remote Agents limits, and `agy` commands in this guide come from official Antigravity documentation retrieved on `2026-12-26` (see [antigravity-compatibility.md](../research/antigravity-compatibility.md)).

### Platform and Scope Limitations

- **Flat one-level scan:** Nested directories below `skills/<name>/SKILL.md` (except SemVer version folders) are skipped unless listed in `skills.json`.
- **No subfolder discovery:** Opening a monorepo root does not load `.agents/skills/` inside child packages.
- **Remote Agents isolation:** Local global skills do not transfer to cloud Remote Agents sessions; commit `.agents/skills/` to the attached GitHub repo or upload via **Plugins > Skills**.
- **CLI `manual` rule gap:** `trigger: manual` rules are not supported in Antigravity CLI.
- **Built-in command precedence:** Skills cannot override built-in commands or `/plugin`.
- **No official ASD-STE100 certification:** `ste-humanizer` applies principles adapted from `JarrodAI/asd-ste100-plugin` and `blader/humanizer`. It does not ship the official ASD-STE100 Issue 9 controlled dictionary, claim formal compliance/certification, or claim AI-detector evasion.

### Host-Side Verification Checklist (to Upgrade from `Specification verified` / `Installation verified` to `Runtime activation verified` & `Functional behavior verified`)

Run these checks on a workstation with Google Antigravity installed:

1. Confirm `ste-humanizer` appears once in *Settings > Projects > [project] > Customizations* (App) or `/skills` (CLI).
2. Run `/ste-humanizer` and confirm the App shows a clickable skill pill that opens `SKILL.md`.
3. Test prose mode overrides: `/ste-humanizer strict ...`, `/ste-humanizer natural ...`, and `/ste-humanizer humanized ...`.
4. Send a plain-language rewrite request (without `/ste-humanizer`) and confirm automatic activation from `description`.
5. Test Remote Agents discovery from an attached GitHub repo or a **Plugins > Skills** upload.
6. If wrapping as a plugin, run `agy plugin validate --strict ./my-plugin` and confirm zero errors or `24,000`-byte warnings.
