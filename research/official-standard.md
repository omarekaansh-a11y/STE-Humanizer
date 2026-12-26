# Official ASD-STE100 Standard vs. `JarrodAI/asd-ste100-plugin`

**Research date:** 2026-12-26  
**Target project:** `STE-Humanizer`  
**Upstream reference audited (read-only):** `JarrodAI/asd-ste100-plugin` at commit `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`  
**Retrieval method note:** Direct Firecrawl API calls returned `Unauthorized: Invalid token` in this environment, so external sources were retrieved via web search and full-page browsing (`google_search` / `google:browse`) on 2026-12-26. All primary factual claims were verified against official `asd-ste100.org` pages and the June 2026 STEMG AI White Paper. Claims relying solely on secondary sources or partial PDF snippets are explicitly marked.

---

## 1. Executive Summary

- **Current official edition:** **Issue 9**, released **January 15, 2025**. Its official title and subtitle are *ASD-STE100 Simplified Technical English — Standard for Technical Documentation*. Starting with Issue 9, ASD reclassified the document from an international *specification* to an international *standard*.
- **Owner and maintenance body:** Fully owned by **ASD** (*Aerospace, Security and Defence Industries Association of Europe*, Brussels, Belgium). Maintained by **STEMG** (*ASD Simplified Technical English Maintenance Group*), a working group reporting to the ASD Services Commission (SVC), assisted by national and multi-country STE Support Teams (STEST).
- **Release cadence:** Typically every three years. The next edition (**Issue 10**) is scheduled for **January 2028**.
- **Scope:** **53 writing rules in 9 sections** (Part 1) plus a **controlled dictionary** (Part 2) containing roughly **900 approved general words** (generally one meaning and one part of speech each) and roughly **1,200 unapproved words** with alternatives, supplemented by organization-managed **technical nouns** and **technical verbs**.
- **Relation to `JarrodAI/asd-ste100-plugin`:** The plugin implements a **compact 11-rule prose-style prompt** plus supervisor-focused output formatting (`Question:` prefix, 3-part observations with `low/medium/high` severity, mode toggle). It **does not** implement most of the 53 official rules, has **no controlled dictionary**, omits multi-word noun caps, phrasal-verb bans, verb-tense/`-ing` restrictions, punctuation/word-counting rules, and formal `WARNING`/`CAUTION`/`NOTE` structure. It is an informal prompting aid—not an STE checker or compliant implementation.
- **Legal and certification boundary:** ASD owns the copyright and EU Registered Trade Mark **No. 017966390** (*ASD-STE100 Simplified Technical English*). ASD and STEMG explicitly do **not** endorse, certify, or validate any software or AI-based tool. `STE-Humanizer` must **not** reproduce copyrighted standard text or dictionary tables, and must **not** claim affiliation, endorsement, full compliance, or certification.

---

## 2. Official Standard Profile (Verified Facts)

| Attribute | Verified Value | Evidence Status & Source |
|---|---|---|
| **Official Title** | ASD-STE100 Simplified Technical English | Verified — [asd-ste100.org home](https://www.asd-ste100.org/) (retrieved 2026-12-26) |
| **Subtitle** | Standard for Technical Documentation *(changed from "specification" in Issue 9)* | Verified — [asd-ste100.org home](https://www.asd-ste100.org/), [about_STE.html](https://www.asd-ste100.org/about_STE.html) (retrieved 2026-12-26) |
| **Current Edition** | **Issue 9** | Verified — [asd-ste100.org home](https://www.asd-ste100.org/), [STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html) (retrieved 2026-12-26) |
| **Release Date** | **January 15, 2025** | Verified — [asd-ste100.org home](https://www.asd-ste100.org/), [about_STE.html](https://www.asd-ste100.org/about_STE.html) (retrieved 2026-12-26) |
| **Next Scheduled Edition** | Issue 10, scheduled for **January 2028** *(~3-year cycle)* | Verified — [STE_faq.html](https://www.asd-ste100.org/STE_faq.html) (retrieved 2026-12-26) |
| **Previous Edition** | Issue 8 (April 30, 2021) | Verified via search snippet of [ASD-STE100 Issue 8 PDF](https://docdrop.org/download_annotation_doc/ASD-STE100---ISSUE-8-62j4n.pdf) and legacy [about.html](https://www.asd-ste100.org/about.html) (retrieved 2026-12-26) |
| **Publishing Body / Owner** | **ASD** — Aerospace, Security and Defence Industries Association of Europe, Rue du Trône 100, 1050 Brussels, Belgium *(formed in 2004 merger including AECMA)* | Verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html), [STE_faq.html](https://www.asd-ste100.org/STE_faq.html), [WhitePaper-ASD-STE100_and_AI.pdf](https://www.asd-ste100.org/assets/files/WhitePaper-ASD-STE100_and_AI.pdf) (retrieved 2026-12-26) |
| **Maintenance Body** | **STEMG** (ASD Simplified Technical English Maintenance Group), reporting to ASD Services Commission (SVC); supported by national/multi-country Support Teams (STEST) | Verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html) (retrieved 2026-12-26) |
| **Origin & First Release** | Project initiated **1979** (AEA request to AECMA); SEWG established **June 30, 1983**; first released **1986** as AECMA Document `PSC-85-16598` *(17 total releases over time)* | Verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html), [STE_faq.html](https://www.asd-ste100.org/STE_faq.html) (retrieved 2026-12-26). *Note: A secondary article ([tcworld.info](https://www.tcworld.info/e-magazine/technical-writing/asd-ste100-issue-9-setting-a-standard-for-technical-documentation)) states "Issue 1, 1980", which conflicts with the official 1986 release date.* |
| **Writing Rules Count** | **53 writing rules in 9 sections** (Part 1) | Verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html) (retrieved 2026-12-26) |
| **Issue 9 Rule Updates** | No new rules added; "more than half" refined on `asd-ste100.org` (**31 of 53** refined per secondary source) | Count of "more than half" verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html); exact count **31** secondary — [tcworld.info](https://www.tcworld.info/e-magazine/technical-writing/asd-ste100-issue-9-setting-a-standard-for-technical-documentation) (retrieved 2026-12-26) |
| **Controlled Dictionary (Part 2)** | **~900 approved general words** (generally 1 meaning, 1 part of speech) + **~1,200 unapproved words** with alternatives; **555 entries** updated in Issue 9 | Verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html), [STE_faq.html](https://www.asd-ste100.org/STE_faq.html) (retrieved 2026-12-26) |
| **Spelling & Reference Dictionary** | American English spelling and meanings based on Merriam-Webster's dictionary | Verified — [STE_faq.html](https://www.asd-ste100.org/STE_faq.html) (retrieved 2026-12-26) |
| **Free Distribution Milestone** | Free of charge since Issue 6 (2013); only official format is PDF | Free PDF verified — [STE_faq.html](https://www.asd-ste100.org/STE_faq.html), [STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html); "since Issue 6 (2013)" **secondary** — [Wikipedia](https://en.wikipedia.org/wiki/Simplified_Technical_English) (retrieved 2026-12-26) |
| **Related Standards Referenced** | ATA iSpec 2200 (formerly ATA 100), ATA 104, S1000D (recommendation), EDSTAR, EASA/FAA/CAAC airworthiness directives, ISO 24620-4:2023; Issue 9 terminology aligned with **ISO 1087-1:2019** | Verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html) (retrieved 2026-12-26) |
| **Zenodo / FAIR Record** | Issue 9 deposited on Zenodo with a persistent DOI under **CC BY-NC-ND 4.0** (preserving ASD ownership & Special Usage Rights) | Existence and license verified — [about_STE.html](https://www.asd-ste100.org/about_STE.html). **Exact Zenodo DOI string:** *Unverified* (not present in retrieved HTML/search results; linked behind button on `about_STE.html`). |
| **AI White Paper** | *ASD-STE100 Simplified Technical English and Artificial Intelligence (AI)* by STEMG and STEMG AITT (**June 2026**) | Verified — [WhitePaper-ASD-STE100_and_AI.pdf](https://www.asd-ste100.org/assets/files/WhitePaper-ASD-STE100_and_AI.pdf) (retrieved 2026-12-26) |

### Note on Legacy Pages on `asd-ste100.org`

During retrieval, several older unlinked pages were still indexed on `asd-ste100.org` (for example, `about.html`, `faq.html`, `request.html`, `software.html`, `training.html`, `membership.html`) that reference **Issue 8 (April 2021)**, the old "specification" title, or the older **2006 EU Trade Mark No. 004901195**. The current canonical Issue 9 pages are `/`, `about_STE.html`, `STE_faq.html`, `STE_downloads.html`, `STEsoftware.html`, `STE_training.html`, and `STEtrainers.html`.

### Key Issue 9 Updates (January 15, 2025)

1. **Specification → International Standard:** Subtitle changed to *Standard for Technical Documentation*, aligning the title with registered EU trademark wording ([about_STE.html](https://www.asd-ste100.org/about_STE.html), [tcworld.info](https://www.tcworld.info/e-magazine/technical-writing/asd-ste100-issue-9-setting-a-standard-for-technical-documentation), retrieved 2026-12-26).
2. **Meta-terminology modernized (ISO 1087-1:2019 alignment):** Replaced legacy **"technical name"** with **"technical noun"** (noun term) and refined **"technical verb"** (verb term), expanding subject-field categories (e.g., *Law and regulations*, *Animals, plants, and other life forms* reported in [tcworld.info](https://www.tcworld.info/e-magazine/technical-writing/asd-ste100-issue-9-setting-a-standard-for-technical-documentation), retrieved 2026-12-26).
3. **Rule refinements & dictionary edits:** Refined more than half of the 53 writing rules (31 per secondary source `tcworld.info`) and updated 555 dictionary entries ([about_STE.html](https://www.asd-ste100.org/about_STE.html), retrieved 2026-12-26).
4. **FAIR citation support:** Published Issue 9 metadata/record via Zenodo under CC BY-NC-ND 4.0 while preserving ASD IP and Special Usage Rights ([about_STE.html](https://www.asd-ste100.org/about_STE.html), retrieved 2026-12-26).
5. **AI stance (June 2026 White Paper):** Extended ASD's non-endorsement policy to AI tools; emphasized that AI outputs can look plausible without complying, that AI should assist rather than replace human authors, and that disclaimers, human oversight, confidentiality safeguards, and primary reference to the standard are required ([WhitePaper-ASD-STE100_and_AI.pdf](https://www.asd-ste100.org/assets/files/WhitePaper-ASD-STE100_and_AI.pdf), [STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html), retrieved 2026-12-26).

---

## 3. Conceptual Summary of Official Standard Structure

> **Copyright hygiene note:** The summary below is an independent conceptual overview written in our own words. It does **not** reproduce official ASD-STE100 rule wording, explanatory text, official example pairs, or controlled dictionary tables. Section names and total counts (`53 rules in 9 sections`) are confirmed on [about_STE.html](https://www.asd-ste100.org/about_STE.html) and official FAQ pages; the per-section rule numbering breakdown (`1.1–1.14`, etc.) is cross-checked against a secondary Issue 9 checker reference ([TechScribe `rules-ste9.html`](https://www.simplified-english.co.uk/rules-ste9.html), updated 2026-12-06, retrieved 2026-12-26) and search snippets of the official Issue 9 PDF highlights.

### Part 1 — Writing Rules (53 rules across 9 sections)

| Section | Conceptual Topic | Rule Count *(secondary-verified)* | Core Concepts (Paraphrased) |
|---|---|---:|---|
| **Section 1** | Words & Terminology | 14 (`1.1`–`1.14`) | Use only approved dictionary words (each in its listed part of speech, approved meaning, and approved form), or permitted **technical nouns** and **technical verbs**. Keep unapproved words strictly inside technical nouns/verbs; do not turn technical nouns into verbs or vice versa. Prefer short, industry-approved technical nouns; avoid slang/jargon and synonyms for the same object. Default to American English spelling unless directed otherwise. |
| **Section 2** | Multi-word Nouns | 2 (`2.1`–`2.2`) | Limit noun clusters to at most **three words** when building general multi-word nouns. For longer official technical nouns, introduce the full term and disambiguate it cleanly (e.g., shorter label or hyphenation). |
| **Section 3** | Verbs & Voice | 7 (`3.1`–`3.7`) | Use only approved verb forms and a restricted tense set (infinitive, imperative, simple present, simple past, simple future, past participle as adjective). Avoid complex auxiliary chains. Restrict `-ing` verb forms to technical nouns (or their modifiers). Use **active voice** (passive permitted in descriptive text only when the agent is unknown). Express actions with verbs rather than nominalized nouns. |
| **Section 4** | Sentences & Clarity | 5 (`4.1`–`4.5`) | Keep sentences short and clear. Do **not** drop words or use contractions to save space. Break complex relationships into vertical lists. Use explicit connecting words/phrases between related sentences. Keep articles (`a`, `the`) and demonstratives before nouns where appropriate. |
| **Section 5** | Procedural Writing | 5 (`5.1`–`5.5`) | Cap procedural instruction sentences at **20 words**. Put one instruction per sentence (except simultaneous actions). Write commands in the **imperative** form. Separate introductory descriptive conditions from the command with a comma. Use `NOTE` blocks only for information, never for instructions. |
| **Section 6** | Descriptive Writing | 6 (`6.1`–`6.6`) | Present information gradually in logical sequence (one topic per paragraph, clear paragraph cohesion). Cap descriptive sentences at **25 words** (also reported for notes) and paragraphs at **six sentences**. *Note: Exact per-rule boundaries for `6.1`–`6.6` were verified only in snippet/secondary form (`simplified-english.co.uk` groups Section 6 as unvalidated); exact wording against the Issue 9 PDF is **Unverified**.* |
| **Section 7** | Safety Instructions | 3 (`7.1`–`7.3`) | Identify risk severity with designated keywords (such as `WARNING` or `CAUTION`, or project-defined equivalents). Open with a direct, unambiguous command or condition. Follow with an explicit explanation of the hazard or possible consequence. *(Per [STE_faq.html](https://www.asd-ste100.org/STE_faq.html), legal departments sometimes govern final safety wording.)* |
| **Section 8** | Punctuation & Word Counts | 7 (`8.1`–`8.7`) | Allow standard English punctuation except **semicolons** (`;`). Use hyphens to tie closely related words. Parentheses are permitted. Define formal **word-counting rules** (how colons in vertical lists reset count, parenthetical text, numbers/units/identifiers, and hyphenated compounds count toward the 20/25-word caps). |
| **Section 9** | General Writing Practices | 4 (`9.1`–`9.4`) | Restructure sentences when literal word-swapping fails. Apply approved words accurately. Avoid **phrasal verbs** (two-word idiomatic verb constructions). Maintain consistent terminology and style throughout a document. |

**Total:** `14 + 2 + 7 + 5 + 5 + 6 + 3 + 7 + 4 = 53` rules.

### Supplemental General Writing Notes (`GR-1`–`GR-8`, secondary-verified)

According to [TechScribe `rules-ste9.html`](https://www.simplified-english.co.uk/rules-ste9.html) (retrieved 2026-12-26) and Issue 8 PDF change highlights, the standard also includes supplemental grammar guidance outside the 53 numbered rules covering: keeping the conjunction `that` (e.g., after *make sure*), proper use of `with`, pronoun clarity (especially `this`), avoiding cross-language false friends, avoiding Latin abbreviations (e.g., `e.g.`, `c.f.`, `v.v.`), inclusive language, and possessive forms. *Direct verification of exact `GR` numbering inside Issue 9 PDF:* **Unverified** (not reproduced on `asd-ste100.org` HTML pages).

### Part 2 — Controlled Dictionary

- **Scope:** Core general vocabulary of **~900 approved words** plus **~1,200 unapproved words** mapped to approved alternatives ([about_STE.html](https://www.asd-ste100.org/about_STE.html), retrieved 2026-12-26).
- **One word, one meaning, one part of speech:** Most approved words carry exactly one approved meaning and one part of speech (e.g., `fall` means drop by gravity, not decrease; `about` means *concerned with*, not *approximately*; `check` is approved as a noun only, not a verb; `start` is chosen over *begin/commence/initiate/originate*) ([STE_faq.html](https://www.asd-ste100.org/STE_faq.html), retrieved 2026-12-26).
- **Domain terminology extension:** Technical nouns and technical verbs are **not** listed in Part 2; writers must maintain a separate company/industry/project terminology database governed by Section 1 rules. Unapproved words are allowed *only* when they form part of a technical noun or technical verb ([STE_faq.html](https://www.asd-ste100.org/STE_faq.html), retrieved 2026-12-26).
- **Target domain note:** Official FAQ explicitly notes STE was built for procedural and descriptive **technical documentation** and is *not* intended for general-purpose correspondence or oral speech, though general principles (short sentences, one topic per sentence, active voice) transfer usefully ([STE_faq.html](https://www.asd-ste100.org/STE_faq.html), retrieved 2026-12-26).

---

## 4. Gap Analysis: Official ASD-STE100 vs. `JarrodAI/asd-ste100-plugin`

In `JarrodAI/asd-ste100-plugin` (commit `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`), the sole source of rules is `skills/asd-ste100/SKILL.md` (78 lines total; `AGENTS.md` is synced directly from its body). It defines **11 numbered rules**, a `Switch` section, a `Scope` section, a `Questions` section, and an `Observations` section.

### 4.1 Feature-by-Feature Comparison

| Official Standard Area (Issue 9) | What `JarrodAI/asd-ste100-plugin` Implements | Classification | Exact Gap / Divergence |
|---|---|---|---|
| **Part 1, Sec 1 (Rules 1.1–1.14): Approved words, POS, meaning, TNs/TVs, spelling** | Rule 7 (one term per object, no synonyms), Rule 8 (one meaning and one POS), Rule 9 ("Use simple words"). | **Simplified / Partial** | No dictionary check; no definition of approved technical nouns/verbs (`1.5`–`1.13`); no restriction on using unapproved words outside TNs/TVs (`1.6`); no prohibition on slang/jargon explicitly named (`1.10`); no American English / Merriam-Webster spelling rule (`1.14`). |
| **Part 2: Controlled Dictionary (~900 approved / ~1,200 unapproved)** | None. (README line 367 & 394 explicitly acknowledge this.) | **Omitted** | Relies entirely on the LLM's latent sense of "simple words" — no lookup, no disambiguation table, no unapproved-word replacement list. |
| **Part 1, Sec 2 (Rules 2.1–2.2): Multi-word nouns (≤ 3 nouns)** | None. | **Omitted** | Zero constraint on noun stacking/clusters or disambiguating >3-word technical nouns. |
| **Part 1, Sec 3 (Rules 3.1–3.7): Verb forms, tenses, `-ing`, voice, nominalizations** | Rule 3: "Use the active voice. Use the imperative for instructions." | **Simplified / Partial** | Omits approved verb tense list (`3.2`), auxiliary-chain ban (`3.4`), `-ing` ban outside technical nouns (`3.5`), past-participle adjective rule (`3.3`), nominalization ban (`3.7`), and the **descriptive passive-voice exception** when the agent is unknown (`3.6`). |
| **Part 1, Sec 4 (Rules 4.1–4.5): Short/clear sentences, contractions, omissions, lists, connectors, articles** | Rule 1 ("short, direct sentences. One idea in each sentence."), Rule 9 ("Use articles (`the`, `a`). Do not use contractions."). | **Simplified / Partial** | Omits explicit ban on dropping words like `that` (`4.2`), vertical list guidance for complex content (`4.3`), explicit connecting words (`4.4`), and demonstrative adjectives (`4.5`). |
| **Part 1, Sec 5 (Rules 5.1–5.5): Procedural writing (20w cap, 1 action, imperative, conditions, notes)** | Rule 2 (20 words for procedure sentences), Rule 3 (imperative for instructions), Rule 5 (one action per step; number steps). | **Partial** | Omits simultaneous-action exception (`5.2`), separating leading descriptive condition with a comma (`5.4`), and rule that `NOTE`s must not contain instructions (`5.5`). Does not clearly define how to classify procedural vs descriptive prose in mixed replies. |
| **Part 1, Sec 6 (Rules 6.1–6.6): Descriptive writing (25w cap, gradual flow, 1 topic, 6 sentences/para)** | Rule 2 (25 words for "other sentences"), Rule 10 ("one topic and six sentences" per paragraph). | **Partial / Diverged** | Does not explicitly forbid imperatives inside descriptive text or require logical/gradual information structure (`6.1`–`6.2`). Applies the 25-word cap to all "other sentences" (including conversational answers, questions, observations). |
| **Part 1, Sec 7 (Rules 7.1–7.3): Safety instructions (`WARNING`/`CAUTION`, command/condition, risk)** | Rule 6: "Put a warning before the step that it applies to." | **Simplified / Diverged** | Omits distinction between risk levels (`WARNING` vs `CAUTION` vs `NOTE`), required command/condition opener (`7.2`), and required hazard/consequence explanation (`7.3`). Instead introduces a separate supervisor **Severity: low/medium/high** format for observations. |
| **Part 1, Sec 8 (Rules 8.1–8.7): Punctuation & formal word counting** | None. | **Omitted** | Does **not** ban semicolons (`8.1`), mention hyphenation (`8.2`), or define word-counting rules (`8.4`–`8.7` — e.g., how colons in lists, parentheticals, numbers, units, code identifiers, or hyphenated words count). |
| **Part 1, Sec 9 (Rules 9.1–9.4): Rewrite strategy, phrasal verbs, consistency** | Rule 7 touches consistency of object terms only. | **Omitted / Partial** | Completely omits the **phrasal-verb ban** (`9.3`, e.g., *set up*, *carry out*) and the restructuring instruction when word substitution fails (`9.1`). |
| **Supplemental `GR-1`–`GR-8`: `that`, pronouns/`this`, false friends, Latin abbrevs** | None. | **Omitted** | No ban on `e.g.`, `i.e.`, `etc.`; no explicit pronoun-antecedent / `this` disambiguation guidance; no false-friends guidance. |
| **Scope Boundary: Non-prose technical elements** | `Scope`: rules apply to prose written to the user only; exclude code, commands, file content, and quoted output. | **Adapted (Agent Context)** | Good engineering adaptation analogous to excluding XML/part numbers/code literals from checking. |
| **Plugin-Only Additions *(Not in ASD-STE100)*** | Supervisor persona; Rule 4 (key result on first line); Rule 11 (no polite filler, apologies, or recaps); `Question:` prefix rule; `Observations` 3-part format + `low/medium/high` severity; `asd on`/`asd off` switch. | **Non-Standard Extension** | Valuable UX rules for supervising AI coding agents, but **not** part of ASD-STE100. `STE-Humanizer` should clearly separate these from official-standard-inspired rules. |

### 4.2 Minor Factual Discrepancies Observed in `JarrodAI/asd-ste100-plugin` Docs

- `README.md` (line 50) and `Article.md` (line 17) name ASD as *"AeroSpace and Defence Industries Association of Europe"*, omitting **"Security"** (current official name: *Aerospace, Security and Defence Industries Association of Europe*).
- `Article.md` (line 24) mentions *"roughly 900 approved general words"* without noting the companion list of ~1,200 unapproved words or the Issue 9 rename from "technical name" to "technical noun".
- `README.md` (lines 56, 394) and `Article.md` (lines 9, 30–34, 120) frame the plugin around Andrej Karpathy's October 2, 2026 post recommending *"80% of the way to ASD-STE100"* — note `Article.md` line 266 itself flags that those quotes came from secondary write-ups rather than the original post (**Unverified** against the primary post in this research).
- `README.md` (line 367) correctly states the plugin is *not* a certified STE checker, lacks the full dictionary, and is independent of ASD. `STE-Humanizer` should preserve and sharpen this disclaimer.

---

## 5. Copyright, Trademark, Distribution, and Certification Boundaries

### 5.1 Copyright & Licensing

- **Ownership:** Copyright of ASD-STE100 is fully owned by **ASD**, Brussels, Belgium. All rights reserved ([asd-ste100.org home](https://www.asd-ste100.org/), [about_STE.html](https://www.asd-ste100.org/about_STE.html), retrieved 2026-12-26).
- **Zenodo / CC BY-NC-ND 4.0:** The Zenodo FAIR record for Issue 9 uses **Creative Commons Attribution–NonCommercial–NoDerivatives 4.0 (CC BY-NC-ND 4.0)**. This does **not** transfer ownership or override ASD's copyright statement and Special Usage Rights ([about_STE.html](https://www.asd-ste100.org/about_STE.html), retrieved 2026-12-26). **Crucial implication:** *NoDerivatives + NonCommercial* means third-party open-source repos should **not** copy, fork, bundle, or transform the official PDF text or dictionary tables wholesale.
- **Special Usage Rights:** Issue 9 PDF grants irrevocable permission to use/reproduce/publish free of charge to eight specific institutional categories: ASD national associations & member companies, AIA/AIAC members, ICCAIA members, customers of those categories, Ministries of Defense of ASD/AIA/AIAC countries, Airlines for America (A4A), Airworthiness Authorities, and universities/research institutes for educational purposes (search snippet of [ASD-STE100_ISSUE9.pdf](https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf), retrieved 2026-12-26). General commercial software or public open-source AI skills do **not** automatically fall into these categories.
- **No individual permissions:** STEMG's official notice explicitly states that ASD and STEMG *"do not issue individual permissions or authorizations"* and that silence or lack of reply is never a license or waiver ([STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html), retrieved 2026-12-26).

### 5.2 Trademarks (`ASD-STE100`, `Simplified Technical English`, `STE`)

- **Registered EU Trade Mark:** **`ASD-STE100 Simplified Technical English`** is protected as European Union Trade Mark **No. 017966390** (granted 2018; preceded by No. 004901195 granted 2006) owned by ASD ([asd-ste100.org home](https://www.asd-ste100.org/), [STE_faq.html](https://www.asd-ste100.org/STE_faq.html), retrieved 2026-12-26).
- **Status of bare `"STE"` acronym:** Official pages refer to `"STE for short"` as an abbreviation for the trademarked name, and explicitly prohibit unauthorized use of *"the trademark, the logo or the names of the STEMG, its Support Teams, and ASD"* in any way suggesting endorsement, certification, or affiliation ([STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html), retrieved 2026-12-26). Whether standalone `"STE"` has its own separate EUIPO trademark registration was **not verified** in retrieved records (*Unverified*).
- **Branding guardrail for `STE-Humanizer`:**
  - Refer to `"ASD-STE100"` / `"ASD-STE100 Simplified Technical English"` strictly in a **nominative/descriptive** sense (e.g., *"inspired by publicly documented principles of ASD-STE100 Issue 9"*).
  - Never use ASD/STEMG logos, trademark symbols falsely attached to our project, or naming that suggests official status (e.g., do not write *"ASD-STE100 Certified"* or *"Official STE Skill"*).

### 5.3 Official Distribution Rules

- Anyone may request a **free official PDF copy** of Issue 9 directly from [STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html) (PDF is the only official distribution format per [STE_faq.html](https://www.asd-ste100.org/STE_faq.html), retrieved 2026-12-26).
- `STE-Humanizer` should **link readers to `https://www.asd-ste100.org/STE_downloads.html`** to obtain the authoritative Issue 9 PDF rather than bundling or paraphrasing copyrighted dictionary entries.

### 5.4 Certification & Non-Endorsement Boundaries

- **Software & AI tools:** ASD and STEMG explicitly *"do not endorse, certify, validate, or recommend any third-party tool, product or service based on or using the standard, including AI-based ones"* ([STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html), [STEsoftware.html](https://www.asd-ste100.org/STEsoftware.html), [WhitePaper-ASD-STE100_and_AI.pdf](https://www.asd-ste100.org/assets/files/WhitePaper-ASD-STE100_and_AI.pdf), retrieved 2026-12-26).
- **No tool guarantees compliance:** Both the official tools page and June 2026 AI White Paper emphasize that *"Plausibility must not be confused with verified compliance"* and that AI tools cannot replace trained human writers and review ([STE_downloads.html](https://www.asd-ste100.org/STE_downloads.html), [STEsoftware.html](https://www.asd-ste100.org/STEsoftware.html), retrieved 2026-12-26).
- **Human training certification only:** Accredited training exists solely for **people**—delivered by STEMG members/partners (basic writer/reviewer courses) and **UNINETTUNO University** (basic courses plus the exclusive authority to certify other trainers on behalf of ASD). Recommended writer English proficiency is **CEFR C1** ([STE_training.html](https://www.asd-ste100.org/STE_training.html), [STE_faq.html](https://www.asd-ste100.org/STE_faq.html), retrieved 2026-12-26).

---

## 6. Design Implications for `STE-Humanizer`

1. **Be transparent in `README.md`, `SKILL.md`, and `Strict STE` mode:** State clearly that `STE-Humanizer` is an independent, unofficial writing aid inspired by publicly documented principles of ASD-STE100 Issue 9 (January 2025). It is not affiliated with, endorsed by, or certified by ASD or STEMG, does not ship the official dictionary, and cannot certify compliance.
2. **Respect STEMG's June 2026 AI guidance:** Require disclaimers where appropriate (especially when users ask for high-stakes or regulated compliance text), remind users that fluent AI text can still violate formal rules ("plausibility ≠ compliance"), and recommend human review plus the official PDF for regulated documentation.
3. **Close real structural gaps from `JarrodAI/asd-ste100-plugin` (without copying copyrighted text):** In `Strict STE` mode, explicitly teach the *concepts* the upstream plugin omitted:
   - Procedural (≤ 20 words, imperative, condition-comma-command, notes = info only) vs. Descriptive (≤ 25 words, no imperative, passive allowed only when agent is unknown).
   - Multi-word noun discipline (keep noun clusters ≤ 3 words where possible).
   - Verb discipline (simple tenses, avoid complex auxiliaries, restrict `-ing` forms outside technical nouns, avoid phrasal verbs, prefer verbs over nominalizations).
   - Punctuation & clarity (avoid semicolons, avoid contractions, keep `that` and articles, avoid Latin abbreviations like `e.g.`/`i.e.`/`etc.`, clarify pronoun antecedents).
   - Structured safety notices (signal risk level such as `WARNING`/`CAUTION`, start with action or condition, explain hazard/consequence).
   - Terminology discipline (note Issue 9 uses **technical noun** and **technical verb**; remind users to supply project glossaries).
4. **Separate non-STE supervisor UX rules from STE principles:** Keep `Question:` labeling, key-result-first ordering, no polite filler, and `low/medium/high` observation severity clearly documented as **agent-supervision extensions**, not official ASD-STE100 rules.
5. **Link, never bundle, official artifacts:** Point users to `https://www.asd-ste100.org/STE_downloads.html` for the official free PDF and controlled dictionary.

---

## 7. Sources & Verification Log

All sources retrieved on **2026-12-26**.

### Primary Official Sources (ASD / STEMG)
- [ASD-STE100 Home Page](https://www.asd-ste100.org/) — edition (Issue 9, Jan 15, 2025), subtitle, EU Trade Mark No. 017966390, ownership.
- [About STE (`about_STE.html`)](https://www.asd-ste100.org/about_STE.html) — 53 rules in 9 sections, ~900 approved / ~1,200 unapproved words, 555 updated entries, ISO 1087-1:2019 alignment, Zenodo FAIR / CC BY-NC-ND 4.0, STEMG structure, external standard mandates.
- [STE FAQ (`STE_faq.html`)](https://www.asd-ste100.org/STE_faq.html) — Issue 10 target (Jan 2028), 1979/1983 history, Merriam-Webster/American English base, `-ing`/passive/safety FAQ, dictionary examples, PDF-only free distribution, CEFR C1 recommendation, UNINETTUNO trainer accreditation, tool non-endorsement.
- [STE Downloads (`STE_downloads.html`)](https://www.asd-ste100.org/STE_downloads.html) — official *Notice regarding the use of ASD-STE100* (no individual permissions, non-endorsement, trademark notice, sole risk) and AI White Paper summary.
- [Tools for STE (`STEsoftware.html`)](https://www.asd-ste100.org/STEsoftware.html) — tool categories, AI risks (accuracy, privacy), non-endorsement, human responsibility.
- [STE Training (`STE_training.html`)](https://www.asd-ste100.org/STE_training.html) — accredited trainer categories (STEMG members/partners, UNINETTUNO, UNINETTUNO-certified trainers vs. uncontrolled free market), CEFR C1 guidance.
- [White Paper: ASD-STE100 Simplified Technical English and Artificial Intelligence (AI)](https://www.asd-ste100.org/assets/files/WhitePaper-ASD-STE100_and_AI.pdf) (June 2026) — full 3-page PDF read via `google:browse`: non-endorsement extended to AI tools, regulatory context (EU AI Act, UNESCO, ISO, OECD), disclaimers, human oversight, confidentiality.
- [ASD-STE100 Issue 9 PDF (search snippets only)](https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf) — title page, EU trademark refs `004901195` (2006) & `017966390` (2018), 8-category Special Usage Rights snippet, "technical noun" replacement highlight. *(Full PDF not downloaded or reproduced.)*

### Secondary Sources (Cross-Check Only — Clearly Flagged Above)
- [tcworld magazine — "ASD-STE100 Issue 9: Setting a standard for technical documentation"](https://www.tcworld.info/e-magazine/technical-writing/asd-ste100-issue-9-setting-a-standard-for-technical-documentation) (Feb 2025) — 31 of 53 rules refined, 160 open items analyzed, new subject-field examples. *(Discrepancy noted: states "Issue 1, 1980" vs. official 1986 release.)*
- [TechScribe — Term checker rules for ASD-STE100 issue 9](https://www.simplified-english.co.uk/rules-ste9.html) (updated 2026-12-06) — per-section rule numbering breakdown (`1.1`–`9.4`) and `GR-1`–`GR-8` labels.
- [Wikipedia — Simplified Technical English](https://en.wikipedia.org/wiki/Simplified_Technical_English) — free distribution since Issue 6 (2013).
- [ASD-STE100 Issue 8 PDF (search snippets only)](https://docdrop.org/download_annotation_doc/ASD-STE100---ISSUE-8-62j4n.pdf) — Issue 8 date (April 30, 2021) and prior Special Usage Rights wording.

### Upstream Repository Inspected (Local Read-Only)
- `JarrodAI/asd-ste100-plugin` (commit `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b`): `skills/asd-ste100/SKILL.md`, `AGENTS.md` (verified identical body), `README.md`, `Article.md`, `LICENSE`.

### Explicitly Unverified Items
1. **Exact Zenodo DOI string** for Issue 9 (confirmed hosted on Zenodo under CC BY-NC-ND 4.0 via `about_STE.html`, but DOI URL not resolved in retrieved HTML/search results).
2. **EUIPO standalone trademark status of bare `"STE"`** (EU Trade Mark `017966390` explicitly covers `ASD-STE100 Simplified Technical English`; separate registration for `"STE"` alone was not checked against EUIPO directly).
3. **Exact per-rule numbering/wording of Section 6 (`6.1`–`6.6`) and `GR-1`–`GR-8` inside the official Issue 9 PDF** (section structure and counts cross-checked via secondary sources and search snippets only).
4. **Primary text of Andrej Karpathy's October 2, 2026 post** cited in `JarrodAI/asd-ste100-plugin` (`Article.md` itself notes quotes came from secondary write-ups).
