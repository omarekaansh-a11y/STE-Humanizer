# Licensing, Attribution, Trademark, and Source-Preservation Audit

**Date:** `2026-12-26` (UTC)
**Scope:** Upstream license compliance, third-party source obligations, ASD-STE100 trademark/copyright boundaries, `LICENSE` / `THIRD-PARTY-NOTICES.md` / `UPSTREAM.md` requirements, per-source `>=90%` substantive coverage formula, and repository hygiene check.
**Notice:** This is an engineering compliance audit, not formal legal advice.

---

## 1. Upstream Repository License Audit

Both upstream repositories were inspected read-only at pinned commits.

### 1.1 `JarrodAI/asd-ste100-plugin`

- **Repository:** `https://github.com/JarrodAI/asd-ste100-plugin`
- **Pinned commit:** `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`
- **Commit date:** `2026-10-17 06:50:31 -0400`
- **Commit author:** `JarrodAI <jarrodai@users.noreply.github.com>`
- **Package / version:** `@threegroup/asd-ste100-plugin` `1.0.0`
- **Exact copyright line (`LICENSE`, line 3):**
  > `Copyright (c) 2026 JarrodAI`
- **License identifier:** `MIT` (SPDX: `MIT`)

#### Exact `LICENSE` Text (`asd-ste100-plugin/LICENSE`, lines 1–9)

```text
MIT License

Copyright (c) 2026 JarrodAI

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

#### License & Attribution Declarations Across Files

| File | Declaration / Field | Exact Value / Note |
|---|---|---|
| `LICENSE` (L1–L9) | Full MIT license text | `Copyright (c) 2026 JarrodAI` |
| `package.json` (L11–L15) | `"license"`, `"author"` | `"MIT"`, `{"name": "JarrodAI", "url": "https://github.com/JarrodAI"}` |
| `package.json` (L37) | `"files"` | Includes `"LICENSE"` |
| `README.md` (L441–L451) | Credits & License | Credits ASD-STE100 (`asd-ste100.org`), Andrej Karpathy, and Ponytail (`github.com/DietrichGebert/ponytail`); disclaims affiliation/endorsement; declares `MIT. See [LICENSE](LICENSE).` |
| `Article.md` (L228–L232, L329–L332) | Sources & License | Links Search Engine Journal, `gu-log`, Wikipedia `Simplified_Technical_English`; states `Open source, MIT` and `(Not affiliated with ASD or Karpathy.)` |
| `.codex-plugin/plugin.json` | `"license"` | `"MIT"` |
| `.github/plugin/plugin.json` | `"license"` | `"MIT"` |
| `.claude-plugin/plugin.json` | `"license"` | **Omitted** (minor upstream inconsistency; `LICENSE` governs) |
| `.claude-plugin/marketplace.json` | `"license"` | **Omitted** (minor upstream inconsistency; `LICENSE` governs) |
| `.github/plugin/marketplace.json` | `"license"` | **Omitted** |
| `.agents/plugins/marketplace.json` | `"license"` | **Omitted** |
| `gemini-extension.json` | `"license"` | **Omitted** |
| `skills/asd-ste100/SKILL.md` | YAML `license` | **Omitted** |
| `hooks/*.js`, `scripts/sync.js`, `bin/install.js`, `.opencode/plugins/asd-ste100.mjs`, `tests/rules.test.js` | Per-file license headers | None present |

No separate `NOTICE` or `THIRD-PARTY-NOTICES` file exists in `JarrodAI/asd-ste100-plugin`.

---

### 1.2 `blader/humanizer`

- **Repository:** `https://github.com/blader/humanizer`
- **Pinned commit:** `772ddef05eaca885ea74a24eb3ff56c96a200a3b`
- **Commit date:** `2026-12-20 08:47:45 +0900`
- **Commit author:** `Siqi Chen <1672+blader@users.noreply.github.com>`
- **Package / version:** `humanizer` `v5.0.2` (PR #394)
- **Exact copyright line (`LICENSE`, line 3):**
  > `Copyright (c) 2025 Siqi Chen`
- **License identifier:** `MIT` (SPDX: `MIT`)

> **Important attribution distinction:** The GitHub owner handle and manifest `"author.name"` is `blader`, while the **legal copyright holder** in `LICENSE` is `Siqi Chen` (`2025`). Preserve `Copyright (c) 2025 Siqi Chen` verbatim in `THIRD-PARTY-NOTICES.md` and note `blader/humanizer` (`https://github.com/blader/humanizer`) as the repository source.

#### Exact `LICENSE` Text (`humanizer/LICENSE`, lines 1–21)

```text
MIT License

Copyright (c) 2025 Siqi Chen

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

#### License & Attribution Declarations Across Files

| File | Declaration / Field | Exact Value / Note |
|---|---|---|
| `LICENSE` (L1–L21) | Full MIT license text | `Copyright (c) 2025 Siqi Chen` |
| `package.json` (L5–L6) | `"license"`, `"repository"` | `"MIT"`, `"github:blader/humanizer"` (omits `"version"` intentionally for `pi` git installs, per `AGENTS.md` L20) |
| `SKILL.md` (L8–L10) | YAML `license`, `metadata.version` | `license: MIT`, `version: "5.0.2"` |
| `skills/humanizer/SKILL.md` | Mirror of root `SKILL.md` | Verified byte-identical (`diff -u` returned no diff) |
| `SKILL.md` (L406–L408) | `## Sources` | Wikipedia `Signs of AI writing`, `El Attar et al.` (`arXiv:2606.04177`), `Rallapalli et al.` (`ACL Anthology 2026.findings-emnlp.1375`) |
| `README.md` (L46, L247–L251, L257–L259) | Sources & License | Credits Wikipedia `Signs of AI writing` / `WikiProject AI Cleanup`, `El Attar et al.`, `Rallapalli et al.`; declares `[MIT](LICENSE)` |
| `README.md` (L5, L7–L9) | Third-party assets/sponsor | Commercial sponsor banner `assets/cfo-ai.svg` (`cfo.ai`), badges, `assets/undo-send.svg` |
| `.claude-plugin/plugin.json` | `"license"`, `"author"` | `"MIT"`, `{"name": "blader", "url": "https://github.com/blader"}` |
| `.claude-plugin/marketplace.json` | `"license"`, `"owner"` | `"MIT"`, `{"name": "blader", "url": "https://github.com/blader"}` |
| `.codex-plugin/plugin.json` | `"license"`, `"author"` | `"MIT"`, `{"name": "blader", "url": "https://github.com/blader"}` |
| `.cursor-plugin/plugin.json` | `"license"`, `"author"` | `"MIT"`, `{"name": "blader"}` |
| `scripts/validate-package.py` | Per-file license header | None present |

No separate `NOTICE` or `THIRD-PARTY-NOTICES` file exists in `blader/humanizer`.

---

## 2. Requirements for STE Humanizer Legal & Attribution Files

MIT permits use, modification, merging, publishing, distribution, sublicensing, and sale, **subject to one mandatory condition**:

> *"The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software."*

Because STE Humanizer combines substantial portions of both upstream repositories, the repository **MUST** contain the following three root-level files before release (`v1.0.0`):

### 2.1 `LICENSE` (Currently **MISSING** — Action Required)

- Release STE Humanizer's own original work and compilation under the **MIT License** (`SPDX: MIT`), matching both upstream licenses and `SKILL.md` frontmatter (`license: MIT`).
- Include:
  - `MIT License` header
  - `Copyright (c) 2026 omarekaansh-a11y` (or the repository owner's chosen legal copyright holder name)
  - Standard MIT permission notice and warranty/liability disclaimer.
- Clarify (via `THIRD-PARTY-NOTICES.md`, not by altering the MIT text) that third-party copyrights remain with their respective holders and that ASD trademarks/standard text are not licensed under MIT.

### 2.2 `THIRD-PARTY-NOTICES.md` (Currently **MISSING** — Action Required)

Must contain all of the following verbatim/explicit elements:

1. **Full verbatim copyright notice, MIT permission notice, and disclaimer** for `JarrodAI/asd-ste100-plugin`:
   - Repository URL: `https://github.com/JarrodAI/asd-ste100-plugin`
   - Pinned commit: `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` (`1.0.0`)
   - Copyright line: `Copyright (c) 2026 JarrodAI`
   - Full MIT permission & disclaimer block from `asd-ste100-plugin/LICENSE`
2. **Full verbatim copyright notice, MIT permission notice, and disclaimer** for `blader/humanizer`:
   - Repository URL: `https://github.com/blader/humanizer`
   - Pinned commit: `772ddef05eaca885ea74a24eb3ff56c96a200a3b` (`v5.0.2`)
   - Copyright line: `Copyright (c) 2025 Siqi Chen` (noting GitHub handle `blader`)
   - Full MIT permission & disclaimer block from `humanizer/LICENSE`
3. **ASD-STE100 trademark & non-affiliation notice** (see Section 3.3 below).
4. **Informational citations / non-bundled references section**:
   - Wikipedia `Wikipedia:Signs of AI writing` (WikiProject AI Cleanup) — `CC BY-SA 4.0` (reference/attribution note; see Section 4.1).
   - `El Attar et al. (2026)`, *A Systematic Analysis of Linguistic Features in AI-Generated English Text Detection Across Domains and Models*, `arXiv:2606.04177` (`CC BY-SA 4.0`, citation only).
   - `Rallapalli et al. (2026)`, *Interpretable Stylistic Variation in Human and LLM Writing Across Genres, Models, and Decoding Strategies*, `ACL Anthology 2026.findings-emnlp.1375` (`CC BY 4.0`, citation only).
   - Andrej Karpathy (October 2, 2026 public suggestion to prompt LLMs in ASD-STE100 style) — credited conceptually, no endorsement implied.
5. **Note on `assets/` & sponsor exclusion:** Explicitly note that `blader/humanizer`'s `cfo.ai` sponsor banner (`assets/cfo-ai.svg`), `assets/undo-send.svg`, and `.codex-plugin/logo.png` are **not** redistributed by STE Humanizer.

### 2.3 `UPSTREAM.md` (Exists — Update Checklist)

Current `UPSTREAM.md` already records accurate repository URLs, pinned commit hashes, versions, commit dates (`2026-10-17` and `2026-12-20`), retrieval date (`2026-12-26`), `MIT` license identifiers, distinction from the official ASD-STE100 Issue 9 standard, and a 9-step update process. Before release, add:

1. Direct links to `LICENSE` and `THIRD-PARTY-NOTICES.md`.
2. Explicit copyright-holder names (`Copyright (c) 2026 JarrodAI` and `Copyright (c) 2025 Siqi Chen`).
3. A step in the Upstream Update Process to re-check upstream `LICENSE`, copyright lines, and third-party source citations whenever updating pinned commits.
4. A short verification note confirming that MIT notices remain intact in `THIRD-PARTY-NOTICES.md` and in any standalone redistributed skill archive (ZIP / plugin bundle).

> **Standalone distribution obligation:** If STE Humanizer is installed or exported as a standalone skill folder or ZIP archive containing substantial portions of upstream instructions, include `LICENSE` and `THIRD-PARTY-NOTICES.md` inside the distributed artifact (or ensure `SKILL.md` references them and the packaged archive bundles them).

---

## 3. ASD-STE100 Trademark & Standard Copyright Boundaries

### 3.1 Verified Official Notices (`asd-ste100.org`, Retrieved `2026-12-26`)

| Source URL | Key Verified Statement |
|---|---|
| `https://www.asd-ste100.org/` | *"Simplified Technical English, ASD-STE100, is a Copyright and a Trademark of ASD, Brussels, Belgium. All rights reserved. European Union Trade Mark No. 017966390."* Issue 9 released January 15, 2025. Owned by ASD (AeroSpace, Security and Defence Industries Association of Europe). |
| `https://www.asd-ste100.org/STE_downloads.html` | *"The STEMG and ASD do not issue individual permissions or authorizations."* *"We do not endorse, certify, validate, or recommend any third-party tool, product or service based on or using the standard, including AI-based ones. No such tool may be presented as approved by, affiliated with, or developed in cooperation with the STEMG or ASD."* *"ASD-STE100 Simplified Technical English is a registered trademark of ASD. No right to use the trademark, the logo or the names of the STEMG, its Support Teams, and ASD is granted, and they may not be used in any way that suggests endorsement, certification, or affiliation."* *"Neither the STEMG nor ASD, nor their members, contributors or representatives, is responsible or liable for any use of the standard by third parties, for the accuracy or reliability of any tool or output derived from it (including AI-generated content), or for any resulting direct or indirect damage."* *"All rights are reserved."* |
| `https://www.asd-ste100.org/STE_faq.html` | Two parts: writing rules (Part 1) and controlled dictionary (~900 approved general words, Part 2). Starting Issue 9 (2025), ASD-STE100 is an international standard; name matches registered trademark: `ASD-STE100 Simplified Technical English`. Next Issue 10 scheduled January 2028. *"Anyone can use the principles of STE in general documents."* *"ASD and the STEMG DO NOT endorse or certify any company, organization, or individual that sells tools claimed to be 'fully compliant' with ASD-STE100."* |
| `https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf` (search snippet, not downloaded) | `© ASD, 2025 – All rights reserved.` Prior EU/Community Trade Mark No. `004901195` (2006) and current EU Trade Mark No. `017966390` (2018). |

**Critical scope boundary:** `JarrodAI/asd-ste100-plugin`'s MIT license covers **only JarrodAI's plugin text, hooks, scripts, and documentation**. It does **not** grant any license to the official copyrighted ASD-STE100 Issue 9 specification PDF or to ASD's registered trademarks.

### 3.2 Allowed vs Prohibited Usage Matrix

| Activity | Status | Rule / Rationale |
|---|---|---|
| Summarizing general technical-writing principles (short sentences, active voice, imperative procedures, one term per object, warnings first) in original prose | **Allowed** | General concepts and writing principles are not copyright-monopolized; ASD FAQ explicitly notes anyone can use STE principles in general documents. |
| Referencing `"ASD-STE100"` nominatively to describe the style standard the skill draws principles from | **Allowed (Nominative only)** | Must be purely descriptive and accompanied by a non-affiliation disclaimer. Never use as a brand/certification badge. |
| Incorporating/adapting `JarrodAI/asd-ste100-plugin`'s MIT-licensed rules (with MIT attribution) | **Allowed** | Covered by JarrodAI's MIT license; preserve copyright & permission notice. |
| Copying official ASD-STE100 Issue 9 PDF text, rule wording verbatim, or official rule examples | **Must NOT do** | Copyrighted (`© ASD, 2025 – All rights reserved`). Do not bundle or quote wholesale. |
| Reproducing or bundling the ~900-word ASD-STE100 Part 2 controlled dictionary table | **Must NOT do** | Proprietary controlled dictionary inside the copyrighted Issue 9 PDF. Direct users to request the free official copy from `asd-ste100.org`. |
| Using the ASD logo, STEMG logo, or ASD-STE100 trademarked logo | **Must NOT do** | Explicitly prohibited by ASD/STEMG download notice. |
| Claiming `"official"`, `"certified"`, `"ASD-approved"`, `"STEMG-endorsed"`, `"100% compliant"`, or `"full ASD-STE100 Issue 9 checker"` | **Must NOT do** | Explicitly prohibited by ASD/STEMG; also factually false for an LLM prompt-based skill. |
| Naming the product `"ASD-STE100 Official Plugin"` or similar confusingly branded title | **Must NOT do** | Use **`STE Humanizer`** / **`ste-humanizer`**; explain ASD-STE100 principles only in descriptive copy with disclaimer. |

### 3.3 Mandatory Disclaimer Text

Include the following notice (adapted to project tone) in `README.md`, `THIRD-PARTY-NOTICES.md`, and `UPSTREAM.md`:

> `ASD-STE100` and `Simplified Technical English` are registered trademarks of ASD (AeroSpace, Security and Defence Industries Association of Europe; EU Trade Mark No. 017966390). This project is independent and is not affiliated with, endorsed by, certified by, or developed in cooperation with ASD, STEMG, or Andrej Karpathy. STE Humanizer does not reproduce or distribute the official ASD-STE100 Issue 9 specification or its approved dictionary, and it does not certify compliance with the official standard.

---

## 4. Third-Party Sources Referenced Inside Upstream Repositories

### 4.1 Sources Referenced Inside `blader/humanizer`

| Source | Where Referenced | License (Verified `2026-12-26`) | Risk / CC-BY-SA Implication | Required Handling in STE Humanizer |
|---|---|---|---|---|
| **Wikipedia: `Wikipedia:Signs of AI writing`** (maintained by WikiProject AI Cleanup; `https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing`) | `SKILL.md` L408; `README.md` L46, L249; `CHANGELOG.md` L42, L59, L155 | **CC BY-SA 4.0** (+ GFDL), per `https://en.wikipedia.org/wiki/Wikipedia:Copyrights` | **ShareAlike (`SA`) risk if copied verbatim.** Ideas, writing-tell taxonomies, and analytical concepts are *not* copyrightable, whereas Wikipedia's exact prose expressions, tables, and example passages *are*. If verbatim Wikipedia text were pasted into an MIT-only repo, CC BY-SA 4.0 would require ShareAlike licensing for adapted portions, credit to authors/page, license link, and modification notice. | Note `blader/humanizer` itself releases under MIT and states patterns *"draw on"* Wikipedia (and v4.0.0 removed Wikipedia from the `SKILL.md` frontmatter description while keeping credit in `Sources`). **Policy for STE Humanizer:** (1) Do **not** fetch or copy verbatim prose, tables, or examples from Wikipedia. (2) Rely on `blader/humanizer`'s MIT-licensed expression or write original phrasing/examples. (3) Credit Wikipedia's `Signs of AI writing` / WikiProject AI Cleanup in `THIRD-PARTY-NOTICES.md` and `Sources` as an upstream conceptual inspiration with a link to `CC BY-SA 4.0`. |
| **`El Attar et al. (2026)`** — *A Systematic Analysis of Linguistic Features in AI-Generated English Text Detection Across Domains and Models* (`https://arxiv.org/abs/2606.04177`, v2 `2026-10-31`, related DOI `10.18653/2026.findings-aacl.10`) | `SKILL.md` L408; `README.md` L250; `CHANGELOG.md` L32 | **CC BY-SA 4.0** (`http://creativecommons.org/licenses/by-sa/4.0/`, verified directly from arXiv HTML page `2026-12-26`) | **ShareAlike (`SA`) risk if copying prose/figures/tables.** Citation and high-level factual reference are completely safe under MIT. | **Citation only.** Do not copy verbatim text, tables, or figures from the paper into MIT-licensed files. |
| **`Rallapalli et al. (2026)`** — *Interpretable Stylistic Variation in Human and LLM Writing Across Genres, Models, and Decoding Strategies* (`https://aclanthology.org/2026.findings-emnlp.1375/`, EMNLP 2026 Findings, pp. 29243–29261, DOI `10.18653/2026.findings-emnlp.1375`) | `SKILL.md` L408; `README.md` L251 | **CC BY 4.0** (ACL Anthology policy for materials published in/after 2016: `Creative Commons Attribution 4.0 International License`) | Permissive attribution license (no ShareAlike), still requires credit + license link + change note if reproducing expressive content. | **Citation only.** Keep bibliographic reference + URL in `Sources` / `THIRD-PARTY-NOTICES.md`. |
| **`cfo.ai` sponsor banner** (`assets/cfo-ai.svg`) | `README.md` L5 | Commercial third-party brand/logo (not open-source content) | Trademark / sponsorship misrepresentation risk. | **Exclude completely.** Never copy sponsor links, UTM parameters, or SVG banners. |
| **`assets/undo-send.svg` & `.codex-plugin/logo.png`** | `README.md` L9; `.codex-plugin/plugin.json` | Upstream repo artwork (MIT only if authored by Siqi Chen; brand identity risk) | Visual identity confusion; unnecessary binary assets. | **Exclude.** Use original examples/branding in STE Humanizer. |
| **Community blind comparison (`blader/humanizer/issues/229`)** | `README.md` L243 | GitHub issue link (evidence claim for upstream Humanizer) | Do not present upstream's 16/16 single-model-family result as STE Humanizer evidence. | Reference only as upstream historical context if mentioned, with caveats. |

### 4.2 Sources Referenced Inside `JarrodAI/asd-ste100-plugin`

| Source | Where Referenced | License / Status | Required Handling |
|---|---|---|---|
| **Official ASD-STE100 (`asd-ste100.org`)** | `README.md` L443; `Article.md` L17 | Copyrighted (`All rights reserved`) & EU Trade Mark `017966390` | See Section 3. Nominative reference + disclaimer only. |
| **Andrej Karpathy (Oct 2, 2026 post)** | `README.md` L56, L394, L444; `Article.md` L9, L30–L44, L266 | Public social post quoted via secondary write-ups (`Article.md` L266 explicitly warns quotes were not checked against the original post) | Short conceptual attribution only; disclaim affiliation/endorsement; do not treat secondary quotes as verified primary facts. |
| **`DietrichGebert/ponytail`** (`https://github.com/DietrichGebert/ponytail`) | `README.md` L445; `Article.md` L53 | External repo credited for multi-tool plugin layout inspiration | No Ponytail code is bundled in STE Humanizer. No MIT notice required unless Ponytail files are copied directly. |
| **Search Engine Journal & `gu-log`** | `Article.md` L228–L229 | Third-party copyrighted articles | **Do not copy article text.** `Article.md` itself is marketing copy and out of scope. |
| **Wikipedia: `Simplified Technical English`** (`https://en.wikipedia.org/wiki/Simplified_Technical_English`) | `Article.md` L230 | **CC BY-SA 4.0** | Link-only reference; do not copy verbatim prose. |

### 4.3 Residual CC-BY-SA Practical Check

- **Risk level:** **Low**, provided STE Humanizer does **not** directly ingest Wikipedia page text or `arXiv:2606.04177` prose/figures, and instead synthesizes from the two MIT-licensed upstream repos plus original writing/examples.
- **Note on upstream provenance:** `blader/humanizer` is already published under MIT by Siqi Chen and explicitly documents Wikipedia `Signs of AI writing` as a source of patterns. This audit cannot provide a legal opinion on whether any specific sentence inside `blader/humanizer` was closely paraphrased from Wikipedia; engineering mitigation is to (a) avoid adding new Wikipedia text verbatim, (b) keep the attribution link to `Wikipedia:Signs of AI writing` (CC BY-SA 4.0) in `Sources` and `THIRD-PARTY-NOTICES.md`, and (c) author original examples wherever practical.

---

## 5. Defensible Per-Source `>=90%` Source-Preservation Methodology

To prevent masking missing rules from the smaller source behind a larger source's item count, **coverage MUST be calculated and reported separately for each upstream source**. Never average the two percentages together.

### 5.1 Item Classification Definitions

Every atomic item assigned a stable ID in `research/asd-ste100-inventory.md` (`STE-xx`) and `research/humanizer-inventory.md` (`HUM-Pxx`, `HUM-Wxx`, etc.) receives **exactly one** classification in `research/source-traceability.md`:

| Classification | Credit (`c_i`) | Operational Criteria |
|---|---|---|
| **`Preserved`** | `1.0` | Exact operational meaning, triggers, and exceptions retained in `.agents/skills/ste-humanizer/` (verbatim or faithful minimal edit). |
| **`Adapted`** | `1.0` | Same operational goal and all essential conditions retained, reworded or reorganized for progressive disclosure, clarity, or unified mode structure. |
| **`Combined`** | `1.0` | Merged with an overlapping item from either source, with explicit target ID(s)/file+line citation proving **no unique sub-requirement or exception was lost**. If part of an item is dropped, split into atomic sub-IDs (e.g., `ITEM-a` = `Adapted`, `ITEM-b` = `Excluded`) — **no silent partial credit**. |
| **`Excluded`** | `0.0` | Not implemented in the unified skill. **Must** carry a mandatory justification code and rationale. Split into two sub-types (see 5.2) so exclusions cannot game the denominator. |

### 5.2 Exclusion Sub-Types (Anti-Gaming Rule)

| Sub-type | Code | Counts in `InScope` Denominator? | Allowed Use |
|---|---|---|---|
| **Validly Out-of-Scope** | `EX-DUP` | **No** (excluded from denominator) | Byte-identical/synced duplicate copy of an already-inventoried canonical item (e.g., `humanizer/skills/humanizer/SKILL.md`, `asd-ste100-plugin/AGENTS.md` generated copies). |
| **Validly Out-of-Scope** | `EX-ASSET` | **No** | Sponsor banners (`cfo.ai`), badges, logos, SVG animations, Medium promo sections. |
| **Validly Out-of-Scope** | `EX-META` | **No** | Repo housekeeping (`LICENSE`, `CHANGELOG.md` historical notes, issue templates, git config, CI workflow YAML). |
| **Validly Out-of-Scope** | `EX-PLATFORM` | **No** | Runtime plumbing tied strictly to upstream's plugin host (e.g., OpenCode `.mjs` hook, Kiro steering frontmatter, npm `bin/install.js` CLI, Copilot marketplace JSON) where the *semantic rule* itself is already inventoried separately. |
| **Validly Out-of-Scope** | `EX-LEGAL` | **No** | Prohibited third-party material (e.g., copyrighted external article quotes, trademark-implying phrasing, sponsor assets). |
| **Substantive Drop** | `EX-CONFLICT` | **Yes (`0.0` credit)** | Substantive rule intentionally dropped or overridden by a higher-priority rule (e.g., Priority 1 Factual Accuracy overriding Humanizer v4.0.0's allowance to add unverified external facts). Keeping it in the denominator makes the tradeoff transparent! |
| **Substantive Drop** | `EX-POLICY` | **Yes (`0.0` credit)** | Any other deliberate omission of a substantive upstream behavior, rule, mode, or exception. |
| **Substantive Drop** | `EX-UNMAPPED` | **Yes (`0.0` credit)** | Unjustified / missing item (automatically fails gate if any `T1` item is `EX-UNMAPPED`). |

> **Golden Rule:** Never reclassify a hard, verbose, or conflicting writing rule as `EX-META` or `EX-PLATFORM` to push coverage over 90%. If a substantive rule is intentionally omitted or overridden, use `EX-CONFLICT` or `EX-POLICY` so it honestly stays in the `InScope` denominator at `0.0` credit.

### 5.3 Item Weighting Tiers

Report **both** unweighted (default, hardest to game) and tier-weighted scores for each source:

- **Primary metric — Unweighted (`w_i = 1` for every item in `InScope(s)`):** transparent, simple, immune to weight inflation.
- **Secondary sensitivity check — Tier-Weighted:**
  - `T1` (**Core rules, patterns, safety/accuracy guardrails**): `w_i = 3`
  - `T2` (**Workflow steps, mode/toggle semantics, exceptions, output contracts**): `w_i = 2`
  - `T3` (**Illustrative examples, secondary notes, formatting tips**): `w_i = 1`

### 5.4 Exact Formulas (Per Source `s`)

Let `s ∈ { asd-ste100-plugin, humanizer }`, `All(s)` be every inventoried item for source `s`, and:

```text
InScope(s) = { i ∈ All(s) | status(i) ∈ {Preserved, Adapted, Combined}
                            OR ex_code(i) ∈ {EX-CONFLICT, EX-POLICY, EX-UNMAPPED} }

Covered(s) = { i ∈ InScope(s) | status(i) ∈ {Preserved, Adapted, Combined} }
```

1. **Adjusted Unweighted Substantive Coverage (Primary Gate):**
   $$C_{\text{adj}}(s) = \frac{|\text{Covered}(s)|}{|\text{InScope}(s)|} \times 100\%$$

2. **Adjusted Tier-Weighted Coverage (Sensitivity Gate):**
   $$C_{\text{wt}}(s) = \frac{\sum_{i \in \text{Covered}(s)} w_i}{\sum_{i \in \text{InScope}(s)} w_i} \times 100\%$$

3. **Raw Inventory Coverage (Transparency Metric, non-gating):**
   $$C_{\text{raw}}(s) = \frac{|\text{Covered}(s)|}{|\text{All}(s)|} \times 100\%$$

### 5.5 Release Gate Criterion

The preservation gate **PASSES** if and only if **ALL** of the following hold independently:

1. `C_adj(asd-ste100-plugin) >= 90.0%` **AND** `C_wt(asd-ste100-plugin) >= 90.0%`
2. `C_adj(humanizer) >= 90.0%` **AND** `C_wt(humanizer) >= 90.0%`
3. Every `Excluded` item has a valid reason code (`EX-*`) and written justification in `research/source-traceability.md`.
4. `0` items are marked `EX-UNMAPPED`.
5. Every `T1` item marked `EX-CONFLICT` or `EX-POLICY` has an explicit conflict-matrix reference (`CF-xx`) and rationale explaining which Priority Level (1–8) decided it.
6. Per-source results are reported **separately** (never combined into a single blended percentage).

### 5.6 Required Schema for `research/source-traceability.md` & Reproducible Check

Each row in the traceability table should follow:

```markdown
| Source | ID | Tier | Classification | ExCode | Target File & Section | Rationale / Notes |
|---|---|---|---|---|---|---|
| asd-ste100-plugin | STE-01 | T1 | Preserved | - | `references/ste-rules.md#r1` | Exact rule kept |
| humanizer | HUM-P01 | T1 | Adapted | - | `references/humanizer-patterns.md#p01` | Kept triggers, keep-case, example |
| humanizer | HUM-W05 | T2 | Excluded | EX-CONFLICT | `references/conflict-resolution.md#cf-xx` | Priority 1 blocks inventing unverified facts |
```

*(Rows above are illustrative schema examples only — final counts must come from `research/asd-ste100-inventory.md` and `research/humanizer-inventory.md` once completed.)*

Reproducible Python check (can be integrated into `scripts/validate.sh` or run during release audit):

```python
WEIGHTS = {"T1": 3, "T2": 2, "T3": 1}
COVERED = {"Preserved", "Adapted", "Combined"}
OUT_OF_SCOPE = {"EX-DUP", "EX-ASSET", "EX-META", "EX-PLATFORM", "EX-LEGAL"}
SUBSTANTIVE_DROP = {"EX-CONFLICT", "EX-POLICY", "EX-UNMAPPED"}

def score_source(rows):
    in_scope = [
        r for r in rows
        if r["status"] in COVERED or r["ex_code"] in SUBSTANTIVE_DROP
    ]
    covered = [r for r in in_scope if r["status"] in COVERED]
    unjustified = [r for r in rows if r["status"] == "Excluded" and not r["ex_code"]]
    unmapped = [r for r in rows if r["ex_code"] == "EX-UNMAPPED"]
    c_adj = 100.0 * len(covered) / len(in_scope) if in_scope else 0.0
    wt_num = sum(WEIGHTS[r["tier"]] for r in covered)
    wt_den = sum(WEIGHTS[r["tier"]] for r in in_scope)
    c_wt = 100.0 * wt_num / wt_den if wt_den else 0.0
    c_raw = 100.0 * len(covered) / len(rows) if rows else 0.0
    passed = (c_adj >= 90.0) and (c_wt >= 90.0) and not unjustified and not unmapped
    return {
        "total": len(rows),
        "in_scope": len(in_scope),
        "covered": len(covered),
        "c_adj": round(c_adj, 2),
        "c_wt": round(c_wt, 2),
        "c_raw": round(c_raw, 2),
        "passed": passed,
    }
```

**Worked illustrative calculation (fake sample numbers to verify arithmetic only — NOT actual repo scores):**
- Suppose a source has `All = 45` items: `5` are `EX-PLATFORM`/`EX-DUP`/`EX-ASSET` (removed from denominator), leaving `InScope = 40`.
- Of those `40`, `37` are `Preserved`/`Adapted`/`Combined` and `3` are `EX-CONFLICT` (`0.0` credit, kept in denominator).
- `C_adj = 37 / 40 = 92.5%` (PASS >= 90%). `C_raw = 37 / 45 = 82.2%` (reported transparently alongside).
- If `asd-ste100-plugin` scored `85.0%` (`17/20`) and `humanizer` scored `96.0%` (`48/50`), a blended average would hide the gap at `(17+48)/(20+50) = 92.9%`. Under this per-source gate, **`asd-ste100-plugin` FAILS (`85.0% < 90.0%`)**, blocking release until fixed.

---

## 6. Repository & Commit Hygiene Check

Checks executed on `2026-12-26` (UTC):

| Check | Command / Scope | Result | Status |
|---|---|---|---|
| Upstream `asd-ste100-plugin` unmodified | `git -C .../asd-ste100-plugin status --porcelain` | `0` dirty lines; HEAD = `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` | **PASS** |
| Upstream `humanizer` unmodified | `git -C .../humanizer status --porcelain` | `0` dirty lines; HEAD = `772ddef05eaca885ea74a24eb3ff56c96a200a3b` | **PASS** |
| `humanizer` mirror check | `diff -u SKILL.md skills/humanizer/SKILL.md` | Byte-identical | **PASS** |
| Secret scan on `STE-Humanizer` | `rg -n -i "(api[_-]?key|secret|password|token|bearer|ghp_|github_pat_|sk-|fc-|aws_access|private key)" /home/antigravity/STE-Humanizer --glob '!.git'` | Only policy line `AGENTS.md:15` (`Never commit secrets, tokens, or telemetry.`); `0` real secrets | **PASS** |
| Secret scan on both upstream repos | `rg -n -i "(api[_-]?key|secret|password|ghp_|github_pat_|sk-[a-z0-9]|aws_access|private key)" ...` | `0` hits | **PASS** |
| Telemetry / network call scan on upstream code | `rg -n -i "(fetch\(|http:|https://|telemetry|analytics|posthog|sentry|google-analytics)"` across `hooks/`, `bin/`, `scripts/`, `.opencode/` | `0` hits | **PASS** |
| Unattributed verbatim copying in `STE-Humanizer` | Inspected `git ls-files` (`.gitignore`, `AGENTS.md`, `CLAUDE.md`, `README.md`, `UPSTREAM.md`) | Only scaffolding exists; `0` unattributed verbatim upstream copies at this phase | **PASS** |
| Required root legal files present | Directory check on `/home/antigravity/STE-Humanizer/` | `LICENSE` **missing**; `THIRD-PARTY-NOTICES.md` **missing**; `UPSTREAM.md` present (needs links & copyright-holder names) | **ISSUES (Required before v1.0.0)** |
| `.gitignore` safety check | Reviewed `/home/antigravity/STE-Humanizer/.gitignore` | Ignores `.env`, `.env.*`, `*.local`, `.eval-tmp/`, `decisions.tsv` | **PASS** |

---

## 7. Action Items Before v1.0.0 Release

1. **Create `/home/antigravity/STE-Humanizer/LICENSE`** with project MIT license text.
2. **Create `/home/antigravity/STE-Humanizer/THIRD-PARTY-NOTICES.md`** reproducing **full** copyright lines and **full** MIT permission/disclaimer text for both `Copyright (c) 2026 JarrodAI` and `Copyright (c) 2025 Siqi Chen`, plus the ASD-STE100 trademark/non-affiliation disclaimer and informational source citations (`Wikipedia:Signs of AI writing`, `arXiv:2606.04177`, `ACL Anthology 2026.findings-emnlp.1375`, Andrej Karpathy).
3. **Update `/home/antigravity/STE-Humanizer/UPSTREAM.md`** to link `LICENSE` and `THIRD-PARTY-NOTICES.md`, list exact copyright-holder names, and include license-check steps in the Upstream Update Process.
4. **Add the ASD-STE100 non-affiliation/non-certification disclaimer** to `README.md` and keep `SKILL.md` / reference files free of official ASD-STE100 dictionary dumps, copyrighted Issue 9 text, Wikipedia verbatim prose, `arXiv:2606.04177` excerpts, or `cfo.ai` sponsor assets.
5. **Enforce the per-source `>=90%` gate** (Section 5) in `research/source-traceability.md` and `scripts/validate.sh` once both inventory files and the unified skill are authored.
6. **Keep `LICENSE` and `THIRD-PARTY-NOTICES.md` included** in any distributable plugin/skill ZIP package.
