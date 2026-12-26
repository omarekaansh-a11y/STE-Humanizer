# Upstream Sources

STE Humanizer combines substantive guidance from two MIT-licensed upstream projects. Both upstream repositories are read-only references and are never modified by this project.

| Source | Repository URL | Commit Hash | Version / Release | Commit Date | License |
| --- | --- | --- | --- | --- | --- |
| ASD-STE100 Plugin | https://github.com/JarrodAI/asd-ste100-plugin | `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` | `1.0.0` (`@threegroup/asd-ste100-plugin`) | 2026-10-17 | MIT |
| Humanizer | https://github.com/blader/humanizer | `772ddef05eaca885ea74a24eb3ff56c96a200a3b` | `v5.0.2` (PR #394) | 2026-12-20 | MIT |

Retrieved on: `2026-12-26` (UTC).

## Attribution & Standard Distinction
- `JarrodAI/asd-ste100-plugin` provides plugin-level ASD-STE100 instructions. It is not the complete official ASD-STE100 Issue 9 specification and carries no formal certification.
- `blader/humanizer` provides the 26-pattern AI-writing review framework and editing workflow.
- Full traceability lives in `research/source-traceability.md`.

## Upstream Update Process
1. Fetch the latest upstream commit hash for each repository into an isolated directory outside this repo.
2. Diff changes against the commit hashes recorded above.
3. Classify every change as added, modified, or removed guidance.
4. Update `research/asd-ste100-inventory.md` or `research/humanizer-inventory.md` and `research/source-traceability.md`.
5. Check conflicts against `research/conflict-matrix.md` and `.agents/skills/ste-humanizer/references/conflict-resolution.md`.
6. Update the canonical skill under `.agents/skills/ste-humanizer/` only.
7. Run `python3 scripts/sync-platforms.py` and `bash scripts/validate.sh`.
8. Run the evaluation and regression checks in `tests/`.
9. Record the new commit hash, date, and changes here and in `CHANGELOG.md`.
