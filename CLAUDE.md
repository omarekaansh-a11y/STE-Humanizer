# CLAUDE.md — STE Humanizer

@AGENTS.md

## Skill Integration
- Canonical skill source: `.agents/skills/ste-humanizer/SKILL.md`.
- Generated Claude Code copy: `.claude/skills/ste-humanizer/SKILL.md` (byte-identical mirror; Claude Code ignores `.agents/`).
- Invocation: `/ste-humanizer` at the start of a message, or automatic selection from `description`. Plain-prose mode overrides work because Claude Code auto-appends `ARGUMENTS: <input>`.
- Do not edit `.claude/skills/ste-humanizer/` directly. After editing `.agents/skills/ste-humanizer/`, run `python3 scripts/sync-platforms.py` and `bash scripts/validate.sh`.
- See [installation/claude-code.md](./installation/claude-code.md) for setup, validation, and troubleshooting.

## Modes
- `strict` (Strict STE): procedures, warnings, error messages, agent-to-agent instructions, technical reports.
- `natural` (Natural STE, default): conversations, explanations, planning, status updates.
- `humanized` (Humanized Writing): essays, emails, articles, READMEs, prose, social posts, creative writing.
