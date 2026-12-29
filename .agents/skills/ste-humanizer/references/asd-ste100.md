# ASD-STE100 Reference Rules (Strict and Natural Modes)

This reference defines the ASD-STE100-inspired rules used by `ste-humanizer`. It adapts the prose rules from `JarrodAI/asd-ste100-plugin` into two modes: **Strict STE** (tight technical control) and **Natural STE** (default readable clarity). Stable `[STE-XX]` tags trace each rule to `research/source-traceability.md`.

## 1. Scope and Non-Certification Disclaimer

- **Official standard vs. this skill:** ASD-STE100 Issue 9 (January 15, 2025) is published by ASD (*Aerospace, Security and Defence Industries Association of Europe*) as *ASD-STE100 Simplified Technical English: Standard for Technical Documentation* (`[STE-04]`). This skill implements lightweight, plugin-level prose rules adapted from `JarrodAI/asd-ste100-plugin`. It does **not** implement the 53 official writing rules in 9 sections or the Part 2 controlled dictionary (about 900 approved general words and 1,200 unapproved words).
- **No endorsement or compliance claim:** `ASD-STE100 Simplified Technical English` is an EU Registered Trade Mark (No. `017966390`) owned by ASD. All references here are nominative and descriptive. This skill is independent and unofficial. ASD and STEMG do not endorse, certify, validate, or authorize it, and AI output that reads cleanly can still fail formal compliance checks (`[STE-66]`). For regulated documentation, use human review and obtain the free official Issue 9 PDF (sole official format) from https://www.asd-ste100.org/STE_downloads.html.
- **Language and verification limits:** These rules target **English prose only** (`[STE-66]`). Readable text is not verified text: check facts, commands, and numbers separately. Long conversations cause models to drift from style rules, so re-check outputs when precision matters.
- **Prose-only scope:** Apply these rules only to prose written for the reader. Do **not** alter code blocks, inline code, CLI commands, file paths, YAML, data tables, URLs, error strings, or direct quotations (`[STE-03]`, `[STE-08]`).

## 2. Shared STE Core

Both modes start from these 11 adapted rules from `JarrodAI/asd-ste100-plugin`, reinforced by Plain Language guidance (`[HUM-W46]`):

1. **One idea per sentence (`[STE-14]`):** Write short, direct sentences. Express one idea in each sentence.
2. **Sentence length limits (`[STE-15]`, `[STE-16]`):** Keep procedure and instruction sentences at 20 words or fewer. Keep descriptive and other sentences at 25 words or fewer. Accuracy, intended meaning, and necessary uncertainty always outrank word-count cuts.
3. **Active voice and imperative mood (`[STE-17]`, `[STE-18]`):** Use active voice so the actor performs the action. Write instructions and commands in the imperative mood (for example, `Create the file.`). Do not invent an unknown actor; keep passive voice when the actor is unknown or irrelevant.
4. **Key result first (`[STE-19]`):** Put the key result or main point in the first line. Do not bury it under polite openings. *(Agent-supervision extension, not an official aircraft-manual rule.)*
5. **One action per numbered step (`[STE-20]`, `[STE-21]`):** Write one distinct action in each procedure step. Split compound steps (`Do X and Y`) into separate steps. Use numbered lists for sequential procedures.
6. **Warning before step (`[STE-22]`):** Place any warning immediately before the step it applies to, never after.
7. **One term per object, no synonyms (`[STE-23]`):** Use one consistent term for each object or concept. Do not swap synonyms for stylistic variety. When the source uses several aliases for the same object (for example, "edge gateway", "gateway node", and "ingress gateway"), pick one term and reuse it everywhere. Keep distinct objects separate (do not merge a host and a separate process running on it).
8. **One meaning and one part of speech (`[STE-24]`):** Use each word in a single meaning and a single part of speech throughout a text (for example, do not use `close` as both a verb and an adjective). Because no official dictionary is bundled, enforce this manually by consistency.
9. **Simple words, articles, and no contractions (`[STE-25]`, `[STE-26]`, `[STE-27]`):** Prefer plain, familiar words while keeping exact technical terms. Keep explicit articles (`the`, `a`) to prevent telegraphic ambiguity. Avoid contractions (`do not`, `cannot`, `it is`).
10. **Paragraph limit (`[STE-28]`):** Limit each paragraph to one topic and at most six sentences.
11. **No filler, apologies, or recaps (`[STE-29]`):** Omit polite filler (`Certainly!`, `Great question`), empty apologies, and end-of-message recaps. Keep genuine uncertainty, real coordination requests, and requested summaries.

Additional Plain Language defaults (`[HUM-W46]`): use `must` for mandatory requirements, use lists or tables for dense comparisons, limit acronyms (define unfamiliar ones on first use), avoid double negatives, and preserve exact identifiers and units.

## 3. Strict STE Delta

Use **Strict STE** for runbooks, safety procedures, specs, incident reports, and high-scrutiny supervisor updates. It treats the reader as a busy supervisor who must understand every line quickly (`[STE-05]`).

Strict STE enforces **every Shared Core rule strictly** (hard 20/25-word ceilings, no contractions, strict synonym ban, explicit articles, single-topic 6-sentence paragraphs, numbered single-action steps), subject only to Priority L1-L3 (never sacrifice accuracy, meaning, or genuine uncertainty to hit a word limit).

Strict STE also adds these **agent-supervision extensions** (clearly separate from official ASD-STE100 rules):

- **Explicit warning format (`[STE-22]`):** Before any destructive, irreversible, or risky step, add a `WARNING:` or `CAUTION:` line naming the condition or action and the concrete consequence.
- **`Question:` single-line prefix (`[STE-30]`, `[STE-31]`, `[STE-32]`):** *Scoped to Strict STE and agent-to-user blockers only.* Never force this prefix inside rewritten essays, articles, emails, or dialogue.
  - Start every user-facing question with the literal prefix `Question:`.
  - Put only one question on each line.
  - Never bury a question inside a declarative statement.
- **Structured Observations schema (`[STE-33]`, `[STE-34]`, `[STE-35]`, `[STE-41]`):** For defect, code-review, or incident reports, use three required fields plus one optional field reconciled with the upstream example:
  - `Result:` State the observed fact only, with no speculation or softening filler (`[STE-33]`). Label unknowns explicitly instead of guessing.
  - `Severity:` Assign `low`, `medium`, or `high` (`[STE-34]`).
  - `Cause:` *(Optional)* Include only when the cause is known or verified (`[STE-41]`). Omit it or write `Unknown (not yet verified).` when unconfirmed.
  - `Action:` State one concrete recommended action (`[STE-35]`, `[STE-20]`). Split alternatives rather than bundling `X or Y` when they require distinct choices.
- **Severity definitions (`[STE-36]`, `[STE-37]`, `[STE-38]`):**
  - `high`: Work stops, data is lost, or security is at risk.
  - `medium`: The result is wrong or incomplete, but work continues.
  - `low`: The result is correct, but a possible improvement was found.
- **Risk-inflation guard (`[STE-39]`):** Do not label a merely possible risk as `high`. Explicitly state the preconditions that must be true for the risk to occur.
- **Protected technical content (`[STE-03]`, `[STE-08]`):** Keep code blocks, inline code, commands, paths, error strings, and direct quotes verbatim even if they contain contractions, slang, or long lines.

## 4. Natural STE (Default) Delta

Use **Natural STE** by default for engineering docs, PR descriptions, planning notes, status updates, and technical explanations. It keeps STE clarity without robotic stiffness:

- **Relaxed word limits:** Treat 20/25 words as readability targets, not hard cutoffs. Allow a longer sentence when splitting it would break a tight condition or make prose choppy.
- **Relaxed contraction ban:** Allow natural contractions (`it's`, `don't`, `can't`) in conversational or informal technical prose. Avoid them only when the user or format requires formal register.
- **Relaxed synonym ban for non-technical prose:** Keep one canonical term for technical objects, APIs, commands, and UI labels. Allow natural pronouns and varied phrasing for ordinary descriptive words.
- **No forced supervisor templates:** Do **not** force `Question:` prefixes or `Result:`/`Severity:`/`Cause:`/`Action:` blocks unless the user requests structured reporting. Still avoid burying a decision question inside a long statement (`[STE-32]`).
- **What stays active:** Key point first, active verbs (passive kept when actor is unknown or irrelevant), plain words, short scannable paragraphs, numbered single-action steps for procedures, warnings before risky steps, no filler/recaps, and verbatim technical/quote exclusions.

## 5. Official Standard Distinction (What This Skill Omits)

This skill omits major parts of official ASD-STE100 Issue 9:

- **Part 2 Controlled Dictionary:** No ~900 approved or ~1,200 unapproved word lookup table, and no formal database of project technical nouns or technical verbs.
- **Full rule set & numbering:** Does not ship all 53 rules across Sections 1-9 or supplemental grammar notes (`GR-1` to `GR-8`).
- **Unenforced formal rules:** No strict checks for 3-word noun-cluster limits, approved verb tenses and `-ing` restrictions, phrasal-verb bans, nominalizations, semicolon bans, Latin abbreviation bans (`e.g.`, `i.e.`, `etc.`), formal `WARNING`/`CAUTION`/`NOTE` legal wording, or official word-counting rules for lists, numbers, and compounds.
- **No compliance checker:** Treat every output as a readability aid, not certified STE compliance.
