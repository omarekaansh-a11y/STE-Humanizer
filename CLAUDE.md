# CLAUDE.md — STE Humanizer

See [AGENTS.md](./AGENTS.md) for repository conventions.

## Skill Integration
- Canonical skill source: `.agents/skills/ste-humanizer/SKILL.md`
- Generated Claude Code copy: `.claude/skills/ste-humanizer/SKILL.md`
- Invocation: `/ste-humanizer` or automatic selection on writing/editing tasks.
- After editing `.agents/skills/ste-humanizer/`, regenerate platform copies with `python3 scripts/sync-platforms.py` and verify with `bash scripts/validate.sh`.

## Modes
- `strict` (Strict STE): procedures, warnings, error messages, agent-to-agent instructions, technical reports.
- `natural` (Natural STE, default): conversations, explanations, planning, status updates.
- `humanized` (Humanized Writing): essays, emails, articles, READMEs, prose, social posts, creative writing.
