# Cursor Installation Guide

> **Status:** `Specification verified` (not runtime-tested in CI)
> **Last verified against docs:** `2026-12-26` (UTC)
> **Research basis:** [cursor-compatibility.md](../research/cursor-compatibility.md), [compatibility.md](../research/compatibility.md)

Use this guide to install, run, update, and remove `ste-humanizer` in Cursor.

> **Documentation rebrand note:** As of `2026-12-26`, official `https://cursor.com/docs/*` pages return HTTP 200 content branded under SpaceXSI Docs / Grok Build (mirrored at `https://docs.grok.com/build/*`). The docs split guidance between two surfaces: **Agents Window** (IDE / desktop) and **Terminal UI** (`grok`). This guide notes each surface where paths or behavior differ.

---

## 1. Prerequisites

Make sure you have:

- **Cursor** (**Agents Window** IDE/desktop), legacy CLI (`cursor-agent`), or **Terminal UI** (`grok`) with Agent Skills support.
  - On older Cursor versions (see `#151764` v2.5.26 and `#161142` v3.3.27), use `.cursor/skills/ste-humanizer/` instead of `.agents/skills/ste-humanizer/`.
- A local clone or copy of the `STE-Humanizer` repository.
- Optional: Bash (macOS, Linux, or WSL) to run `scripts/install.sh`, or PowerShell 5.1+ / 7+ (Windows) to run `scripts/install.ps1`.
- Optional: Node.js / `npx` if you prefer the community `npx skills` CLI.

Always install **real files and directories**, not symlinks. Symlinks break when Cloud Agent sync moves files out of `~/.cursor/skills/` (see [Troubleshooting](#6-troubleshooting)).

---

## 2. Installation

Always copy the **full** `ste-humanizer/` directory (`SKILL.md`, `references/`, and `examples/`), not only `SKILL.md`. This keeps relative links self-contained for progressive disclosure.

### Discovery Paths at a Glance

| Scope | Agents Window / IDE & `cursor-agent` | Terminal UI (`grok`) | Hosted Cloud Agent | Self-Hosted Worker |
| --- | --- | --- | --- | --- |
| **Project (native)** | `.cursor/skills/` | `./.grok/skills/`, plugin skills, `[skills] paths` | Committed repo `.cursor/skills/` and `.agents/skills/` | Committed repo `.cursor/skills/` and `.agents/skills/` |
| **Project (portable / compat)** | `.agents/skills/`, `.claude/skills/`, `.codex/skills/` | Not documented at project scope | Same as repo checkout | Same as repo checkout |
| **User (native)** | `~/.cursor/skills/` | `~/.grok/skills/` | Only if **Sync Skills for Cloud Agents** is enabled | Worker's `~/.cursor/skills/` (listed in `/`) |
| **User (portable / compat)** | `~/.agents/skills/`, `~/.claude/skills/`, `~/.codex/skills/` | `~/.agents/skills/` | No (not synced) | Readable by agent, but **not** listed in `/` |

### Option A: Zero-Step Repository Clone

If you work directly inside the `STE-Humanizer` repository, no install step is required. The repository already includes `.cursor/skills/ste-humanizer/SKILL.md` (alongside `.agents/skills/ste-humanizer/` and `.claude/skills/ste-humanizer/`).

All three copies are byte-identical. Cursor can show duplicate entries when opening this source repo directly; see [Duplicate skill discovery](#duplicate-skill-discovery-150137-169575).

### Option B: Consumer Repository (Single-Copy Recommendation)

> **Warning — install ONE copy only.** Cursor Agents Window scans `.cursor/skills/`, `.agents/skills/`, `.claude/skills/`, and `.codex/skills/` at the same time. Do **not** copy `.agents/skills/`, `.cursor/skills/`, and `.claude/skills/` all into one consumer repository unless you accept the duplicate-discovery risk (`#150137`, `#169575`).

Pick **one** project path based on your workflow:

1. **`.cursor/skills/ste-humanizer/`** — choose this path when you need:
   - **Automations** (Automations do not load synced personal skills; they require repo-committed `.cursor/skills/`).
   - **Self-hosted worker `/` menu** visibility.
   - Compatibility with older Cursor releases where `.agents/skills/` had discovery gaps.

   ```bash
   mkdir -p /path/to/your-repo/.cursor/skills
   cp -R /path/to/STE-Humanizer/.cursor/skills/ste-humanizer \
     /path/to/your-repo/.cursor/skills/ste-humanizer
   ```

2. **`.agents/skills/ste-humanizer/`** — choose this path when you want one portable copy shared across modern Cursor Agents Window, Hosted Cloud Agents, OpenAI Codex, and Google Antigravity:

   ```bash
   mkdir -p /path/to/your-repo/.agents/skills
   cp -R /path/to/STE-Humanizer/.agents/skills/ste-humanizer \
     /path/to/your-repo/.agents/skills/ste-humanizer
   ```

**Nested monorepo tip:** Cursor discovers any `.cursor/skills/` or `.agents/skills/` inside a subdirectory and scopes it to files inside that subdirectory.

### Option C: User Scope (`~/.cursor/skills/`)

Install at user scope to make `ste-humanizer` available in all local projects:

```bash
mkdir -p ~/.cursor/skills
cp -R /path/to/STE-Humanizer/.cursor/skills/ste-humanizer \
  ~/.cursor/skills/ste-humanizer
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.cursor\skills" | Out-Null
Copy-Item -Recurse -Force "C:\path\to\STE-Humanizer\.cursor\skills\ste-humanizer" `
  "$HOME\.cursor\skills\ste-humanizer"
```

**Cloud Agents sync requirement:** Only `~/.cursor/skills/` syncs when you turn on **Sync Skills for Cloud Agents** (`Settings → Agents → Context and Tools`). Project skills and `~/.agents/skills/` stay local.

**Automations note:** Even with **Sync Skills for Cloud Agents** turned on (and set to *Run as Me*), Automations do **not** load synced personal skills. Commit `.cursor/skills/ste-humanizer/` to the repository for Automations.

### Option D: Terminal UI (`grok`) Surface Note

Terminal UI uses different directories than Agents Window:

- **Project scope:** Terminal UI docs list `./.grok/skills/`, plugins, and `[skills] paths` — **not** `.cursor/skills/` or `.agents/skills/`. Copy the skill to `./.grok/skills/ste-humanizer/` (or add its path to `[skills] paths`):

  ```bash
  mkdir -p /path/to/your-repo/.grok/skills
  cp -R /path/to/STE-Humanizer/.cursor/skills/ste-humanizer \
    /path/to/your-repo/.grok/skills/ste-humanizer
  ```

- **User scope:** Terminal UI reads `~/.grok/skills/` and `~/.agents/skills/` — **not** `~/.cursor/skills/`. `~/.agents/skills/` is the only user-scope directory that **both** Agents Window and Terminal UI read.

  ```bash
  mkdir -p ~/.agents/skills
  cp -R /path/to/STE-Humanizer/.agents/skills/ste-humanizer \
    ~/.agents/skills/ste-humanizer
  ```

  Remember: `~/.agents/skills/` does **not** sync to Cloud Agents.

### Option E: Automated Install Scripts

Use the repository scripts to copy real files and verify SHA-256 digests against `.agents/skills/ste-humanizer/`. Preview any command first with `--dry-run` (or `-DryRun` in PowerShell).

**Bash (macOS / Linux / WSL):**

```bash
# Project scope (installs single copy to <target>/.cursor/skills/ste-humanizer/)
./scripts/install.sh --platform cursor --scope project --target /path/to/your-repo --dry-run
./scripts/install.sh --platform cursor --scope project --target /path/to/your-repo

# User scope (installs to ~/.cursor/skills/ste-humanizer/)
./scripts/install.sh --platform cursor --scope user --dry-run
./scripts/install.sh --platform cursor --scope user
```

**PowerShell 5.1+ / 7+ (Windows):**

```powershell
# Project scope
.\scripts\install.ps1 -Platform cursor -Scope project -Target "C:\path\to\your-repo" -DryRun
.\scripts\install.ps1 -Platform cursor -Scope project -Target "C:\path\to\your-repo"

# User scope
.\scripts\install.ps1 -Platform cursor -Scope user -DryRun
.\scripts\install.ps1 -Platform cursor -Scope user
```

> **Evidence note:** `scripts/install.sh` was executed on the Linux build VM (`Installation verified`). `scripts/install.ps1` is statically audited only because `pwsh` was not installed on the build VM.

Add `--yes` (Bash) or `-Yes` (PowerShell) for non-interactive replacement when a previous copy already exists.

### Option F: Community `npx skills` CLI (Optional)

You can also install with `vercel-labs/skills` once the repository is published to GitHub (replace `<owner>` with the GitHub owner):

```bash
# User scope
npx skills add <owner>/STE-Humanizer --global --agent cursor

# Project scope
npx skills add <owner>/STE-Humanizer --agent cursor
```

Verify exact flags with your installed `npx skills` version. This CLI was not runtime-tested against `STE-Humanizer` on the build VM.

### Note on Cursor Plugin Marketplace

Upstream `blader/humanizer` places `SKILL.md` at the repository root and omits `"skills"` from `.cursor-plugin/plugin.json`. `STE-Humanizer` keeps its canonical skill at `.agents/skills/ste-humanizer/SKILL.md` and does not currently ship `.cursor-plugin/plugin.json` or `.cursor-plugin/marketplace.json`. Direct GitHub import via **Customize → From GitHub Repository** requires `.cursor-plugin/marketplace.json` and an explicit `"skills"` path (for example, `"skills": "./.agents/skills/"`).

### Verify Installation

Open **Customize → Skills** in the Cursor sidebar. Confirm that `ste-humanizer` appears alongside rules in the *Agent Decides* section.

*(In Cloud Agents, a `SKILL.md` with unreadable content, invalid YAML frontmatter, or a missing `description` produces a run warning naming the skill and disables auto-selection.)*

---

## 3. Activation

Cursor supports three ways to activate `ste-humanizer`.

### 3.1 One-Shot Slash Command (`/ste-humanizer`)

Type `/ste-humanizer` in Agent chat and select it from the `/` menu. This attaches the skill to **one message** and fades as the conversation continues.

### 3.2 Mode Override in Plain Prose

Cursor does not document `$ARGUMENTS` substitution. Put the desired mode in natural language after `/ste-humanizer`:

```text
/ste-humanizer strict Rewrite this safety procedure for maintenance technicians:
<your text>

/ste-humanizer natural Simplify this release note without changing any facts:
<your text>

/ste-humanizer humanized Edit this essay draft so it reads naturally:
<your text>
```

You can also request a mode in ordinary prose (for example, *"Use ste-humanizer in humanized mode on the paragraph below."*).

### 3.3 Sticky Custom Mode (`Option+Enter` / `Alt+Enter`)

To keep `ste-humanizer` active on **every turn** until you exit:

1. Type `/` in Agent chat and highlight `ste-humanizer`.
2. Press **`Option+Enter`** / **`Alt+Enter`** (macOS) or **`Alt+Enter`** (Windows), or click **Use as Mode**.
3. Continue your editing session. The skill stays active across turns.

Custom Mode works in both **Agents Window** and **Terminal UI**.

### 3.4 Automatic Selection

On startup, Cursor loads each discovered skill's `name` and `description` into agent context. The canonical `SKILL.md` omits `disable-model-invocation` and `paths`, so Cursor selects `ste-humanizer` automatically when your request matches its `description` (for example, drafting, simplifying, rewriting, or humanizing prose).

Built-in skills such as `/create-skill`, `/create-rule`, `/migrate-to-skills`, `/review`, and `/loop` share the same `/` menu.

---

## 4. Updating

Pull the latest changes in your `STE-Humanizer` checkout first, then apply one update method:

- **Zero-step repo clone:** Run `git pull`. Do not edit `.cursor/skills/ste-humanizer/` directly inside the source repo; edit `.agents/skills/ste-humanizer/`, run `scripts/sync-platforms.py`, then run `scripts/validate.sh`.
- **Automated scripts:**
  ```bash
  ./scripts/install.sh --platform cursor --scope project --target /path/to/your-repo --update
  ./scripts/install.sh --platform cursor --scope user --update
  ```
  PowerShell:
  ```powershell
  .\scripts\install.ps1 -Platform cursor -Scope project -Target "C:\path\to\your-repo" -Update
  .\scripts\install.ps1 -Platform cursor -Scope user -Update
  ```
- **Manual copy:** Delete the old `ste-humanizer/` folder and copy the updated `.cursor/skills/ste-humanizer/` folder (or `.agents/skills/ste-humanizer/` if you chose the portable path) in full. If **Sync Skills for Cloud Agents** is enabled, back up any local edits in `~/.cursor/skills/ste-humanizer/` before updating (`#174945`).
- **`npx skills` CLI:**
  ```bash
  npx skills update ste-humanizer
  ```
  Add `-g` for user scope or `-p` for project scope as supported by your installed version.

---

## 5. Uninstallation

- **Automated scripts:**
  ```bash
  ./scripts/install.sh --platform cursor --scope project --target /path/to/your-repo --uninstall
  ./scripts/install.sh --platform cursor --scope user --uninstall
  ```
  PowerShell:
  ```powershell
  .\scripts\install.ps1 -Platform cursor -Scope project -Target "C:\path\to\your-repo" -Uninstall
  .\scripts\install.ps1 -Platform cursor -Scope user -Uninstall
  ```
- **Manual removal (recommended safe method):** Delete only the `ste-humanizer/` folder you installed:
  ```bash
  # Project scope (remove whichever single path you used)
  rm -rf /path/to/your-repo/.cursor/skills/ste-humanizer
  # or: rm -rf /path/to/your-repo/.agents/skills/ste-humanizer
  # or: rm -rf /path/to/your-repo/.grok/skills/ste-humanizer

  # User scope
  rm -rf ~/.cursor/skills/ste-humanizer
  # or: rm -rf ~/.agents/skills/ste-humanizer
  # or: rm -rf ~/.grok/skills/ste-humanizer
  ```
  Windows PowerShell:
  ```powershell
  Remove-Item -Recurse -Force "$HOME\.cursor\skills\ste-humanizer"
  ```
- **`npx skills` CLI warning (`vercel-labs/skills` `#287`, `#1771`):** Known community issues report that `npx skills remove ste-humanizer --agent cursor` can delete shared source files under `~/.agents/skills/`, and `remove --all` can delete `<cwd>/skills/` inside skill repositories. Prefer manual folder deletion when unsure.
- **Cloud Agents cleanup:** If **Sync Skills for Cloud Agents** is enabled, verify that the synced copy is also removed after deleting `~/.cursor/skills/ste-humanizer/`. Back up any local changes before toggling sync off (`#174945`).

---

## 6. Troubleshooting

### Duplicate Skill Discovery (`#150137`, `#169575`)

**Symptom:** Two or three `ste-humanizer` entries appear in **Customize → Skills** or the `/` menu, or duplicate metadata loads into context.

**Cause:** Cursor Agents Window scans `.agents/skills/`, `.cursor/skills/`, `.claude/skills/`, and `.codex/skills/` simultaneously. Deduplication behavior varies across Cursor versions:
- Jan 2026 staff-confirmed bug (`#150137`, v2.4.21): Cursor scanned multiple directories without deduplicating by `name`.
- Aug 2026 staff reply (`#169575`): Separate installs in Claude plugins and `~/.cursor/skills/` showed duplicate entries.
- Oct 2026 staff note (`#174945`): Staff stated same-name skills across `~/.cursor/skills` and `~/.claude/skills` are treated as one skill during sync.

**Fix:**
1. In consumer repositories, install **one copy only** (`.cursor/skills/ste-humanizer/` or `.agents/skills/ste-humanizer/`).
2. To stop Cursor from loading third-party folders such as `.claude/skills/` and `.codex/skills/`, turn off:
   `Settings → Rules, Skills and Subagents → Include Third-Party Plugins, Skills, and Other Configs`.
3. Inside the `STE-Humanizer` source repository itself, `.agents/skills/` and `.cursor/skills/` are both native Cursor paths. All three committed copies are byte-identical, so even if duplicates display, there is zero behavioral drift or version conflict.

### Cloud Agent Sync Breaks Symlinks (`#174945`)

**Symptom:** After enabling **Sync Skills for Cloud Agents**, symlinks pointing from `~/.claude/skills/` (or elsewhere) to `~/.cursor/skills/` break, or toggling sync off stalls / overwrites local edits.

**Cause:** Reported Oct 2026 bug (`#174945`): enabling sync moves local `~/.cursor/skills/` contents out of place.

**Fix:**
1. Always store **regular copied files** in `~/.cursor/skills/ste-humanizer/`.
2. Do **not** symlink `~/.claude/skills/` to `~/.cursor/skills/` if you use Cloud Agent sync.
3. Back up local edits before toggling **Sync Skills for Cloud Agents** on or off.

### Multi-Root Workspace Name Collision (`#162287`)

**Symptom:** `ste-humanizer` disappears from the `/` autocomplete menu when two repos are open together in a multi-root workspace.

**Cause:** Confirmed bug (`#162287`, v3.5.38, Jun 2026): two repositories defining `.cursor/skills/<same-name>/SKILL.md` in one multi-root workspace cause `/` autocomplete to drop the skill instead of disambiguating it.

**Fix:** Install `ste-humanizer` once at user scope (`~/.cursor/skills/ste-humanizer/` or `~/.agents/skills/ste-humanizer/`) and remove duplicate repo-level copies, or use distinct folder names per repository.

### Silent Description Truncation (`#163761`)

**Symptom:** Auto-selection stops triggering when you have many skills installed, with no error or warning.

**Cause:** Staff-confirmed intended behavior (`#163761`, Jun 2026): Cursor silently caps total skill catalog text injected into initial context, with no published limit.

**Fix:**
1. Invoke `/ste-humanizer` explicitly or use sticky Custom Mode (`Option+Enter` / `Alt+Enter`).
2. Remove or disable unused skills to free catalog space.
3. Note: `ste-humanizer` front-loads its core purpose and trigger phrases in the first 1–2 sentences of `description` to survive truncation.

### Cloud Agent `/` Menu Missing on Follow-Up Turns (`#164400`)

**Symptom:** User-level skills under `~/.cursor/skills/` on Cloud Agent VMs stop appearing in `/` autocomplete on follow-up turns.

**Cause:** Reported Jun 2026 bug (`#164400`).

**Fix:** Invoke the skill in plain prose (for example, *"use ste-humanizer in strict mode"*), or commit `.cursor/skills/ste-humanizer/` directly to the repository.

### `.agents/skills/` Not Found on Older Cursor Versions (`#151764`, `#161142`)

**Symptom:** Cursor does not list `.agents/skills/ste-humanizer/` in **Customize → Skills** or `<available_skills>`.

**Cause:** Historical discovery gaps reported in v2.5.26 (`#151764`, Feb 2026) and v3.3.27 (`#161142`, May 2026). Current official docs (updated Nov 23, 2026) support `.agents/skills/` in Agents Window.

**Fix:** Update Cursor, or install to `.cursor/skills/ste-humanizer/`.

### Cursor Rules (`.cursor/rules/*.mdc`) vs Skills — Do NOT Add `alwaysApply: true`

Do **not** convert `ste-humanizer` into a `.cursor/rules/*.mdc` rule with `alwaysApply: true`.

- **Why:** An `alwaysApply: true` rule loads into **every** chat session, wastes context on coding tasks, and overrides normal code explanations.
- **Key differences:**
  - Skills load progressively (`references/` and `examples/` on demand) and support `/ste-humanizer`, auto-selection, and sticky Custom Mode.
  - Agents Window **ignores** plain `.md` files inside `.cursor/rules/` (it reads `.mdc` only). Terminal UI reads both `.md` and `.mdc` (except `.mdc` in subfolders).
  - `@file.md` mentions inside `.mdc` rules are **not** inlined into prompts; the agent must read them separately with tools.
- **Optional docs-only pattern:** If you want automatic STE guidance strictly on Markdown docs, add a lightweight *Apply to Specific Files* rule (`.cursor/rules/ste-docs.mdc`) with `alwaysApply: false` and `globs: docs/**/*.md` that tells the agent to apply `ste-humanizer`. Do not commit an `alwaysApply: true` rule by default.
- Cursor's built-in `/migrate-to-skills` (since 2.4) converts dynamic rules and slash commands to `.cursor/skills/`, but does not migrate `alwaysApply: true` or `globs`-scoped rules.

---

## 7. Known Limitations

- **Verification status is `Specification verified` (runtime `Untested`).** Neither `cursor`, `cursor-agent`, nor `grok` was installed on the build VM (`command -v cursor cursor-agent grok` returned no matches). Runtime loading, `/` menu display, Custom Mode, Cloud Agent sync, and auto-selection were **not** executed in CI.
- **Documentation rebrand / redirect (`docs.grok.com`).** As of `2026-12-26`, official `https://cursor.com/docs/*` URLs serve HTTP 200 content branded under SpaceXSI Docs / Grok Build (mirrored at `https://docs.grok.com/build/*`), splitting docs between **Agents Window** and **Terminal UI** (`grok`). Menu names and paths may change if documentation consolidates further.
- **Cloud Agent sync and Automations limits.** `~/.agents/skills/` does not sync to Cloud Agents. Automations do not load synced personal skills and require repo-committed `.cursor/skills/`.
- **Surface path asymmetry.** Terminal UI (`grok`) reads `./.grok/skills/` at project scope and `~/.grok/skills/` + `~/.agents/skills/` at user scope, while Agents Window reads `.cursor/skills/` + `.agents/skills/` + compat folders and `~/.cursor/skills/` for Cloud Agent sync. Rule loading also differs between surfaces.
- **No `$ARGUMENTS` substitution.** Mode overrides (`strict`, `natural`, `humanized`) must be written as natural-language prose after `/ste-humanizer`.
- **No official ASD-STE100 certification or AI-detector claims:** `ste-humanizer` applies principles adapted from `JarrodAI/asd-ste100-plugin` and `blader/humanizer`. It does not ship the official ASD-STE100 Issue 9 controlled dictionary, claim formal compliance/certification, or claim AI-detector evasion.
- **No Cursor plugin manifest shipped.** Direct GitHub import via **Customize** requires `.cursor-plugin/marketplace.json` and an explicit `"skills"` entry in `.cursor-plugin/plugin.json`.
- **Minimal portable frontmatter.** Canonical `SKILL.md` keeps only `{name, description, license, metadata}` for cross-platform compatibility and omits Cursor-only keys (`icon`, `color`, `paths`, `disable-model-invocation`, `user-invocable`, `argument-hint`, `when-to-use`). Terminal UI accepts and ignores `license` and `compatibility`; Agents Window docs do not list `license`.
- **External bug citations.** Forum reports (`#150137`, `#151764`, `#161142`, `#162287`, `#163761`, `#164400`, `#169575`, `#174945`) and `vercel-labs/skills` issues (`#287`, `#1771`) are cited as community or staff-confirmed reports retrieved on `2026-12-26`, not reproduced on the build VM.

### Host-Side Verification Checklist (to Upgrade to `Runtime activation verified` & `Functional behavior verified`)

Run these checks on a machine with Cursor installed:

1. Open a **single-copy** consumer repo and confirm `ste-humanizer` appears **once** in **Customize → Skills**.
2. Run `/ste-humanizer strict <sample>` and confirm one-shot invocation and mode selection.
3. Select `ste-humanizer` in `/` and press `Option+Enter` / `Alt+Enter` to verify sticky **Custom Mode** stays active across turns.
4. Start a fresh chat and ask to simplify a draft without `/` to verify natural-language auto-selection.
5. Open the `STE-Humanizer` source repo directly and check duplicate-entry behavior with and without `Include Third-Party Plugins, Skills, and Other Configs` toggled off.
