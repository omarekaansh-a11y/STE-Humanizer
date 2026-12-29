# Upstream Sources

STE Humanizer combines substantive guidance from two MIT-licensed upstream projects. Both upstream repositories are read-only references and are never modified by this project.

| Source | Repository URL | Copyright Holder | Commit Hash | Version / Release | Commit Date | License |
| --- | --- | --- | --- | --- | --- | --- |
| ASD-STE100 Plugin | https://github.com/JarrodAI/asd-ste100-plugin | `Copyright (c) 2026 JarrodAI` | `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` | `1.0.0` (`@threegroup/asd-ste100-plugin`) | 2026-10-17 | MIT |
| Humanizer | https://github.com/blader/humanizer | `Copyright (c) 2025 Siqi Chen` *(GitHub handle: `blader`)* | `772ddef05eaca885ea74a24eb3ff56c96a200a3b` | `v5.0.2` (PR #394) | 2026-12-20 | MIT |

Retrieved on: `2026-12-26` (UTC).

## Legal Notices & Traceability

- Project license: [LICENSE](LICENSE) (MIT License, `Copyright (c) 2026 STE Humanizer contributors`).
- Verbatim upstream MIT notices, trademark disclaimers, citation-only references, and excluded assets (`cfo-ai.svg`, `undo-send.svg`, `logo.png`): [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
- Master source traceability matrix (full detail): [research/source-traceability.md](research/source-traceability.md).
- Audit-only compact traceability reference (with `score_source()` allowlist validation): [.agents/skills/ste-humanizer/references/source-traceability.md](.agents/skills/ste-humanizer/references/source-traceability.md).

## Attribution & Standard Distinction

- `JarrodAI/asd-ste100-plugin` provides plugin-level instructions inspired by ASD-STE100. It is not the complete official ASD-STE100 Issue 9 specification and carries no formal certification.
- `blader/humanizer` provides the 26-pattern AI-writing review framework and editing workflow.
- `ASD-STE100` and `Simplified Technical English` are registered trademarks of ASD (AeroSpace, Security and Defence Industries Association of Europe; EU Trade Mark No. `017966390`). This project is independent and is not affiliated with, endorsed by, certified by, or developed in cooperation with ASD, STEMG, or Andrej Karpathy. STE Humanizer does not bundle the official Issue 9 PDF or its controlled dictionary.

## Upstream Update Process

1. Fetch the latest upstream commit hash for each repository into an isolated directory outside this repo.
2. Diff changes against the commit hashes recorded above.
3. Classify every change as added, modified, or removed guidance.
4. Re-check each upstream repository's `LICENSE`, exact copyright line(s), trademark notices, third-party citations, and any newly added sponsor/binary assets; update [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) and copyright-holder entries in this file if anything changed.
5. Update [research/asd-ste100-inventory.md](research/asd-ste100-inventory.md) or [research/humanizer-inventory.md](research/humanizer-inventory.md), [research/source-traceability.md](research/source-traceability.md), and [.agents/skills/ste-humanizer/references/source-traceability.md](.agents/skills/ste-humanizer/references/source-traceability.md).
6. Check conflicts against [research/conflict-matrix.md](research/conflict-matrix.md) and [.agents/skills/ste-humanizer/references/conflict-resolution.md](.agents/skills/ste-humanizer/references/conflict-resolution.md).
7. Update the canonical skill under `.agents/skills/ste-humanizer/` only.
8. Run `python3 scripts/sync-platforms.py` and `bash scripts/validate.sh`.
9. Run the evaluation and regression checks in `tests/`, and verify that `LICENSE` and `THIRD-PARTY-NOTICES.md` remain intact in the repo root and in any standalone skill archive or plugin bundle.
10. Record the new commit hash, date, and changes here and in `CHANGELOG.md`.
