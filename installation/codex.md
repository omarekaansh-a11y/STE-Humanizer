# OpenAI Codex Installation Guide

**Compatibility status:** `Specification verified (not runtime-tested in this repo's CI)`

This guide shows how to install, use, update, and remove the `ste-humanizer` skill in OpenAI Codex. It is based on official OpenAI documentation retrieved on 2026-12-26 ([Build skills](https://learn.chatgpt.com/docs/build-skills), redirected from `https://developers.openai.com/codex/skills`).

The `codex` CLI was not installed on the build VM (`codex` not found on 2026-12-26). Runtime behavior has not been executed in this repository yet. See [Known Limitations](#7-known-limitations) for the host-side verification checklist.

---

## 1. Prerequisites

- OpenAI Codex CLI, Codex IDE extension, or ChatGPT desktop app.
- Access to a local clone or copy of this repository.
- **No runtime plugins, hooks, or Node.js required.** `ste-humanizer` is a standalone Markdown skill.
- **Real directories only.** Do not symlink `.agents/skills` or files inside it.

Optional tools for the automated installer:
- **Linux/macOS:** Bash plus `sha256sum`, `shasum`, or `openssl` (for SHA-256 verification).
- **Windows:** PowerShell 5.1+ or PowerShell 7+.

### Canonical Paths

Codex discovers standalone skills from these locations (`Specification verified`):

| Scope | Path | Use |
| --- | --- | --- |
| Project (`REPO`) | `.agents/skills/ste-humanizer/` | Recommended for repositories. Works from `$CWD`, parent folders up to the repo root, and `$REPO_ROOT`. |
| User (`USER`) | `~/.agents/skills/ste-humanizer/` | Canonical personal location across all repositories. |
| Admin (`ADMIN`) | `/etc/codex/skills/ste-humanizer/` | Shared machine or container location. |

> **Do not create `.codex/skills/ste-humanizer/` in a project.** Codex reads `.agents/skills/` only at project scope.
>
> **Do not install to both `~/.agents/skills/` and `~/.codex/skills/`.** Codex scans both paths at user scope without deduplicating by skill name ([openai/codex#44172](https://github.com/openai/codex/issues/44172)).

---

## 2. Installation Steps

Choose one method below. Use project scope for shared repositories or user scope for personal use across all repositories.

### Method A: Zero-Step Clone and Use (This Repository)

This repository already contains the canonical skill at `.agents/skills/ste-humanizer/SKILL.md` using real files and directories.

1. Open the cloned `STE-Humanizer` repository in Codex CLI or the Codex IDE extension.
2. Start a new Codex session (or restart if Codex was already running).
3. Run `/skills` to confirm `ste-humanizer` appears once.

No copy step is required.

### Method B: Automated Installer Scripts

Run the installer from the root of your `STE-Humanizer` clone. Both scripts copy real files only (zero symlinks), never touch unrelated skills, and verify SHA-256 hashes after copying.

**Linux / macOS (`scripts/install.sh`):**

```bash
# Preview a project-scope install (writes nothing)
./scripts/install.sh --platform codex --scope project --target /path/to/your-project --dry-run

# Install into another project (.agents/skills/ste-humanizer/)
./scripts/install.sh --platform codex --scope project --target /path/to/your-project

# Install for your user across all repos (~/.agents/skills/ste-humanizer/)
./scripts/install.sh --platform codex --scope user
```

**Windows PowerShell (`scripts/install.ps1`):**

```powershell
# Preview a project-scope install (writes nothing)
./scripts/install.ps1 -Platform codex -Scope project -Target C:\path\to\your-project -DryRun

# Install into another project (.agents\skills\ste-humanizer\)
./scripts/install.ps1 -Platform codex -Scope project -Target C:\path\to\your-project

# Install for your user across all repos (~/.agents/skills/ste-humanizer/)
./scripts/install.ps1 -Platform codex -Scope user
```

> **Evidence note:** `scripts/install.sh` was executed on the Linux build VM (`Installation verified`). `scripts/install.ps1` is statically audited only because `pwsh` was not installed on the build VM.

Add `--yes` (Bash) or `-Yes` (PowerShell) in non-interactive automation to skip confirmation prompts.

> Note: When `--target` points to the `STE-Humanizer` repository itself, the script skips copying because `.agents/skills/ste-humanizer/` is already the canonical source.

### Method C: Manual Copy

Copy the entire canonical skill folder as real files (never symlinks) so relative links to `references/` and `examples/` work.

**Project scope (recommended for team repos):**

```bash
mkdir -p /path/to/your-project/.agents/skills
cp -R .agents/skills/ste-humanizer /path/to/your-project/.agents/skills/ste-humanizer
```

**User scope (personal, all repos):**

```bash
mkdir -p ~/.agents/skills
cp -R .agents/skills/ste-humanizer ~/.agents/skills/ste-humanizer
```

Confirm that the entry file exists at the exact path and casing:
- Project: `.agents/skills/ste-humanizer/SKILL.md`
- User: `~/.agents/skills/ste-humanizer/SKILL.md`

### Note on `$skill-installer`

Codex ships a bundled `$skill-installer` skill. By default, `$skill-installer` (and `$skill-creator`) writes to `$CODEX_HOME/skills` (`~/.codex/skills/`), not `~/.agents/skills/`.

If you install with `$skill-installer`, pass `--dest ~/.agents/skills` or keep only one copy across `~/.agents/skills/` and `~/.codex/skills/`.

### Note on Plugins and `AGENTS.md`

- **Standalone skill vs. plugin:** `ste-humanizer` works as a standalone skill with no hooks and no Node.js. Optional plugin packaging uses `.agents/plugins/marketplace.json` plus root `plugin.json` (or legacy `.codex-plugin/plugin.json`). See [Plugins](https://learn.chatgpt.com/docs/plugins) and [Developer commands](https://learn.chatgpt.com/docs/developer-commands.md). Note that plugins are **not** available in the Codex IDE extension.
- **`AGENTS.md` guidance:** Keep `AGENTS.md` short and focused on repository rules. Codex loads `AGENTS.md` into every run up to `project_doc_max_bytes` (default 32 KiB; see [Custom instructions with AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md)). Do **not** paste the full `ste-humanizer` ruleset into `AGENTS.md`. If you want reminders, add one short line telling contributors when to invoke `$ste-humanizer`.

---

## 3. Activation

Restart Codex after installing or changing configuration if the skill does not appear immediately.

### Explicit Invocation (Recommended)

In Codex CLI and the Codex IDE extension:
- Type `$ste-humanizer` in your prompt.
- Or run `/skills` to open the skill picker and select `ste-humanizer`.

In ChatGPT web or desktop (when used via plugin or desktop Skills):
- Type `@` to select the skill.

### Mode Selection

Add the mode name as plain prose after `$ste-humanizer`. Codex does not use `$ARGUMENTS` substitution.

```text
$ste-humanizer strict Rewrite these deployment steps with warnings before destructive actions.
```

```text
$ste-humanizer natural Simplify this status update for engineers.
```

```text
$ste-humanizer humanized Edit this README introduction so it sounds natural without changing any facts.
```

You can also use these in-conversation phrases:
- `strict`, `natural` (default), or `humanized` to switch modes.
- `asd off`, `ste off`, or `normal mode` to pause style rules.
- `asd on` or `ste on` to resume.

Mode state stays in the current conversation context only. The skill never reads, writes, or deletes local state files such as `~/.asd-ste100/off`.

### Automatic Selection and Codex CLI `0.176.0+` Caveat

Implicit (automatic) invocation is enabled by default in Codex.

**Important change in Codex CLI `0.176.0+`:**
- Through CLI `0.175.0`, the initial model-visible skill catalog included `name`, location, and `description`.
- **Starting in `0.176.0`, Codex CLI omits `description` from the initial model-visible list by default.** It shows only `name` and location to save tokens and reduce false activations ([Build skills](https://learn.chatgpt.com/docs/build-skills), [openai/codex#67374](https://github.com/openai/codex/issues/67374)).
- Without `description`, automatic selection relies primarily on the skill name (`ste-humanizer`).

To restore description-based automatic selection on Codex CLI `0.176.0+`, add this block to `~/.codex/config.toml`:

```toml
# ~/.codex/config.toml
[features]
omit_skill_descriptions = false
```

*(Note: `omit_skill_descriptions` was documented in `build-skills.md` and `#67374` on 2026-12-26, but did not yet appear in [Configuration Reference](https://learn.chatgpt.com/docs/config-file/config-reference.md).)*

Even with this setting enabled, use `$ste-humanizer` explicitly when you want guaranteed activation on general writing tasks.

---

## 4. Updating

Pull the latest changes in your `STE-Humanizer` repository first (`git pull`).

- **Zero-step clone:** `git pull` updates `.agents/skills/ste-humanizer/` directly.
- **Automated script (Bash):**
  ```bash
  ./scripts/install.sh --platform codex --scope project --target /path/to/your-project --update
  # or user scope:
  ./scripts/install.sh --platform codex --scope user --update
  ```
  The script saves a backup of any differing copy and verifies SHA-256 hashes of the new files.
- **Automated script (PowerShell):**
  ```powershell
  ./scripts/install.ps1 -Platform codex -Scope project -Target C:\path\to\your-project -Update
  # or user scope:
  ./scripts/install.ps1 -Platform codex -Scope user -Update
  ```
- **Manual copy:** Remove the old `ste-humanizer/` directory first, then copy the new `.agents/skills/ste-humanizer/` directory in its place. This avoids leaving stale reference files behind.
- **`$skill-installer`:** Delete the existing installed folder before reinstalling. `$skill-installer` aborts if the destination already exists.

Restart Codex after updating if it does not reload automatically.

---

## 5. Uninstallation

### Remove Files

**Automated script (Bash):**

```bash
# Project scope (other repo)
./scripts/install.sh --platform codex --scope project --target /path/to/your-project --uninstall

# User scope
./scripts/install.sh --platform codex --scope user --uninstall
```

**Automated script (PowerShell):**

```powershell
# Project scope (other repo)
./scripts/install.ps1 -Platform codex -Scope project -Target C:\path\to\your-project -Uninstall

# User scope
./scripts/install.ps1 -Platform codex -Scope user -Uninstall
```

The installer refuses to remove the canonical source directory inside `STE-Humanizer` and refuses to remove symlink targets.

**Manual removal:**

```bash
# Project scope
rm -rf /path/to/your-project/.agents/skills/ste-humanizer

# User scope
rm -rf ~/.agents/skills/ste-humanizer
```

Check that no duplicate copy remains at `~/.codex/skills/ste-humanizer`. Remove it if present.

### Disable Without Deleting

To keep the files on disk but disable `ste-humanizer`, add a `[[skills.config]]` block to `~/.codex/config.toml` using **either** `path` or `name` (not both in the same entry; last matching entry wins):

```toml
# ~/.codex/config.toml
[[skills.config]]
path = "/absolute/path/to/.agents/skills/ste-humanizer/SKILL.md"
enabled = false
```

Restart Codex to apply the change.

---

## 6. Troubleshooting

| Symptom | Likely Cause | Fix |
| --- | --- | --- |
| `ste-humanizer` appears twice in `/skills` | Installed in both `~/.codex/skills/` and `~/.agents/skills/` (no deduplication by `name`; [openai/codex#44172](https://github.com/openai/codex/issues/44172)). | Delete `~/.codex/skills/ste-humanizer/`. Keep only `~/.agents/skills/ste-humanizer/` at user scope. |
| Skill does not appear in `/skills` | Installed to project `.codex/skills/`, symlinked `.agents/skills/` root ([openai/codex#11314](https://github.com/openai/codex/issues/11314)), wrong filename case ([openai/codex#20637](https://github.com/openai/codex/issues/20637)), or Codex needs restart. | Use real directories under `.agents/skills/ste-humanizer/` or `~/.agents/skills/ste-humanizer/`. Verify exact filename `SKILL.md` (not `SKILL.MD`). Restart Codex. |
| Skill missing when using `--add-dir` | `--add-dir` does not discover skills ([openai/codex#21524](https://github.com/openai/codex/issues/21524)). | Launch Codex inside the project containing `.agents/skills/ste-humanizer/`, or install at `~/.agents/skills/ste-humanizer/`. |
| Extra unexpected skill entries appear | Nested `SKILL.md` inside a symlinked package ([openai/codex#22275](https://github.com/openai/codex/issues/22275)). | Use real copies and keep exactly one `SKILL.md` at `.agents/skills/ste-humanizer/SKILL.md`. |
| Automatic selection misses general writing prompts | Codex CLI `0.176.0+` omits `description` by default ([openai/codex#67374](https://github.com/openai/codex/issues/67374)). | Invoke `$ste-humanizer` explicitly, or set `[features]` `omit_skill_descriptions = false` in `~/.codex/config.toml`. |
| Skill descriptions are shortened or a skill is omitted with a warning | Skill catalog exceeds 2% of context window (or 8,000 chars). | Remove unused skills, or set `skills.max_context_tokens` (positive integer up to `10000`) in `~/.codex/config.toml`. |
| Codex desktop app does not index `~/.agents/skills/` | Community-reported desktop indexing drift ([openai/codex#28505](https://github.com/openai/codex/issues/28505)). | Restart the desktop app, or use project-scope `.agents/skills/ste-humanizer/`. |
| Codex Cloud does not list repo skills | Community-reported gap for repo `.agents/skills/` ([openai/codex#52266](https://github.com/openai/codex/issues/52266)). | Check your Codex Cloud version or consider plugin packaging if cloud tasks require it. |
| `quick_validate.py` fails on custom edits | Codex's `quick_validate.py` rejects `compatibility:` and top-level `version:`. (It permits `allowed-tools:`, which `ste-humanizer` omits for cross-tool portability and least privilege.) | Keep only the 4-key frontmatter allowlist: `name`, `description`, `license`, and `metadata` (with quoted string values). |

---

## 7. Known Limitations

### Evidence Status

- **Status:** `Specification verified (not runtime-tested in this repo's CI)`.
- **Build VM check (2026-12-26):** `codex` was not installed on the build VM.
- Discovery paths, frontmatter constraints, invocation syntax, and CLI `0.176.0+` behavior are verified against official OpenAI documentation and `openai/codex` `main` source files. GitHub issue behaviors are community-reported and were not reproduced at runtime here.

### Host-Side Smoke Tests (to Upgrade from `Specification verified` / `Installation verified` to `Runtime activation verified` & `Functional behavior verified`)

Run these checks on a machine with `codex` installed:

1. Run `/skills` and confirm `ste-humanizer` appears exactly once.
2. Run `$ste-humanizer strict ...` and `$ste-humanizer humanized ...` and confirm expected mode behavior.
3. Test automatic selection on a general writing prompt both with default CLI `0.176.0+` settings and with `omit_skill_descriptions = false`.
4. Run Codex's `quick_validate.py` against `.agents/skills/ste-humanizer/` and confirm it passes.

### Optional UI Metadata (`agents/openai.yaml`)

`ste-humanizer` works without `agents/openai.yaml`. If you want custom display metadata in OpenAI UI pickers, you can add `.agents/skills/ste-humanizer/agents/openai.yaml` (read by the harness/UI, not injected as model instructions).

Formatting rules from `openai/codex` `openai_yaml.md`:
- Quote **all** string values; keep keys unquoted.
- Keep `interface.short_description` between 25 and 64 characters.
- Mention `$ste-humanizer` in `interface.default_prompt`.
- Omit `policy.allow_implicit_invocation` so implicit invocation stays at its default (`true`).

Example:

```yaml
interface:
  display_name: "STE Humanizer"
  short_description: "Write clear technical prose or natural human-sounding text"
  default_prompt: "Use $ste-humanizer to rewrite this text in clear, natural prose without changing its facts."
```

*(58 characters in `short_description`. If you add this file to the canonical source directory in this repo, run `scripts/sync-platforms.py` so mirror copies stay byte-identical.)*

### Other Platform Limits

- **Codex CLI `0.176.0+`:** Automatic selection does not see `description` unless `omit_skill_descriptions = false` is set in `~/.codex/config.toml`.
- **IDE extension plugins:** Standalone `.agents/skills/` works in the IDE extension, but Codex plugins do not.
- **Cloud hooks:** Plugin hooks do not run in cloud-coordinated ChatGPT tasks (not needed by standalone `ste-humanizer`).
- **Catalog budget:** Initial skill listings share a 2% context-window budget (or 8,000 chars if unknown). This cap does not limit the `SKILL.md` body after selection.
- **Standard scope:** `ste-humanizer` implements plugin-level rules inspired by ASD-STE100 Issue 9 principles. It does not ship the official dictionary or certify compliance. It is not designed to bypass AI detectors.
