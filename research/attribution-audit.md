# ASD-STE100 Attribution Audit Report

- **Date:** `2027-01-02` (UTC)
- **Branch:** `chore/audit-asd-ste100-attribution` (branched from `main` at `05706d8`)
- **Finding:** **No attribution error found.** `JarrodAI/asd-ste100-plugin` **is** the actual ASD-STE100 upstream repository used to build STE Humanizer. `danyuchn/asd-ste100-skill` was **not** used.
- **Action taken:** **Preserved all existing `JarrodAI/asd-ste100-plugin` and `blader/humanizer` attributions unchanged.** Replacing `JarrodAI` with `danyuchn` would fabricate false provenance and violate the MIT license of the code actually adapted.

---

## 1. What Attribution Was Checked

The audit tested whether the repository's existing attribution to `JarrodAI/asd-ste100-plugin` (`c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`) should be replaced with `https://github.com/danyuchn/asd-ste100-skill`.

---

## 2. Evidence Confirming the Actual Source

### A. Repository Comparison

| Attribute | `JarrodAI/asd-ste100-plugin` (currently credited) | `danyuchn/asd-ste100-skill` (proposed replacement) |
| --- | --- | --- |
| Owner / Repo | `JarrodAI/asd-ste100-plugin` | `danyuchn/asd-ste100-skill` |
| Created | `2026-10-17T04:30:49Z` | `2026-07-20T15:10:41Z` |
| Default branch | `main` | `master` |
| Latest commit inspected | `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` (`2026-10-17`) | `8e30f772ef` (`2027-01-01`) |
| License | MIT (`Copyright (c) 2026 JarrodAI`) | MIT (`Copyright (c) 2026 Dustin Yuchen Teng`) |
| Fork / parent | `fork: false`, `parent: null` | `fork: false`, `parent: null` |
| Stars (at audit time) | `0` | `7,800` |
| References in `STE-Humanizer` | Cited in `26` files (including `84` hits in `research/source-traceability.md`, `25` in `research/licensing.md`, `22` in `research/asd-ste100-inventory.md`, `9` in `THIRD-PARTY-NOTICES.md`) | **`0` occurrences anywhere in the repository** |

### B. Structural and Rule-Level Evidence

STE Humanizer directly implements constructs unique to `JarrodAI/asd-ste100-plugin` (not present in `danyuchn/asd-ste100-skill`):

- Conversation pause/resume keywords: `asd off`, `asd on`, `stop asd-ste100`, `start asd-ste100`, `normal mode` (from `JarrodAI` commit `b934afd942` / `hooks/state.js`).
- `Question:` prefix rule (scoped to `strict` mode in STE Humanizer).
- Structured observation schema: `Result` / `Severity` / `Cause` / `Action` with `high` / `medium` / `low` severity rules.
- Key-result-first "supervisor" framing and explicit reference to Andrej Karpathy's October 2, 2026 post.
- Pinned npm package reference `@threegroup/asd-ste100-plugin` (`c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`), audited line-by-line across 29 files / 1,635 lines in `research/asd-ste100-inventory.md`.

By contrast, `danyuchn/asd-ste100-skill` uses:

- Two modes (`Strict` and `STE-flavored`), with no `asd off` / `asd on` switch.
- No `Question:` prefix and no `Result` / `Severity` / `Cause` / `Action` schema.
- A 225 KB deterministic Python linter (`scripts/ste-lint.py`) and `references/writing-rules.md` + `examples/before-after.md` (none of which appear in STE Humanizer).
- A note in `README.md` stating it outputs rewritten text with no mode announcement and a `Kept as-is:` note.

### C. Cross-Check of `JarrodAI/asd-ste100-plugin`

Searching `JarrodAI/asd-ste100-plugin`'s `README.md` and `Article.md` returned **zero** mentions of `danyuchn`, `Dustin Yuchen Teng`, or `asd-ste100-skill`.

---

## 3. License Verification Results

| Repository | Current License | Copyright Holder | Notes |
| --- | --- | --- | --- |
| `JarrodAI/asd-ste100-plugin` (`c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`) | **MIT License** | `Copyright (c) 2026 JarrodAI` | Matches `LICENSE` at commit `c8b3f83a35` (`2026-10-17`) and verbatim notice in `THIRD-PARTY-NOTICES.md`. |
| `blader/humanizer` (`772ddef05eaca885ea74a24eb3ff56c96a200a3b`) | **MIT License** | `Copyright (c) 2025 Siqi Chen` | Unchanged; preserved in `README.md` (`2` refs), `THIRD-PARTY-NOTICES.md` (`5` refs), and `UPSTREAM.md` (`2` refs). |
| `danyuchn/asd-ste100-skill` (`8e30f772ef`) | **MIT License** | `Copyright (c) 2026 Dustin Yuchen Teng` | Checked for reference only; not used as a source in STE Humanizer. |

---

## 4. Files Changed

- **Added:** `research/attribution-audit.md` (this report).
- **Modified:** **None.** Existing attributions to `JarrodAI/asd-ste100-plugin` and `blader/humanizer`, `THIRD-PARTY-NOTICES.md`, `LICENSE`, `UPSTREAM.md`, `README.md`, and all skill files remain unchanged.

---

## 5. Validation Results

| Check | Status | Result |
| --- | :---: | --- |
| `bash scripts/validate.sh` | **PASS** | `PASS=16 WARN=0 FAIL=0 SKIP=1` (`78` files scanned; `skills-ref` absent on `PATH`) |
| `python3 scripts/sync-platforms.py --check` | **PASS** | `9` regular files each in `.claude/` and `.cursor/`, SHA-256 verified |
| `python3 tests/check_outputs.py --self-test` | **PASS** | `88/88` assertions passed |

---

## 6. Unresolved Provenance or Licensing Uncertainty

- **If you want to adopt `danyuchn/asd-ste100-skill` going forward:** That would be a **new upstream integration**, not an attribution correction. It would require cloning `danyuchn/asd-ste100-skill` at a pinned commit, auditing its rules/license (`Copyright (c) 2026 Dustin Yuchen Teng`, MIT), adding it to `THIRD-PARTY-NOTICES.md` and `UPSTREAM.md`, and deciding whether to add it alongside or replace `JarrodAI/asd-ste100-plugin` in a dedicated feature branch.
- **No uncertainty remains** about which repository was actually used to build the current `main` branch (`05706d8`).
