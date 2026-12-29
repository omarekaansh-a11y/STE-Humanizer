# Humanized Writing Examples

Worked examples for [humanizer-patterns.md](../references/humanizer-patterns.md). Each case preserves factual accuracy (`L1`), intended meaning (`L2`), and necessary uncertainty (`L3`), including the `SEC-08` / `CF-17` ban on inventing unstated facts.

---

## 1. Voice-sample matching (style only, zero fact leakage)

### 1a. Warm, direct personal note `[HUM-W12]`

**Sample**
> Thanks for making the drive out. I know traffic on Friday is brutal.

**Draft**
> Your presence at my first exhibition meant a great deal to me, particularly given your aversion to galleries.

**Rewrite**
> Thanks for coming to my first show. It meant a lot, especially since you aren't a fan of galleries.

*Why:* Adopts the sample's short, direct openings and plain vocabulary (`coming`, `show`) while preserving the draft's sentiment (`meant a great deal` → `meant a lot`, `aversion` → `aren't a fan`). Nothing about driving or Friday traffic leaks from the sample.

### 1b. Lowercase clipped voice `[HUM-W11]` `[HUM-W12]`

**Sample**
> last year i quit the choir. hated the robes.

**Draft**
> I returned the library book on Wednesday. I was a day late.

**Rewrite**
> returned the library book on wednesday. a day late.

*Why:* Matches lowercase punctuation and clipped fragments—overriding standard capitalization—while keeping every draft fact (`library book`, `Wednesday`, `one day late`). Choir, robes, and feelings stay strictly inside the sample.

---

## 2. Flat-to-natural edit `[HUM-W17]`–`[HUM-W20]`

**Before**
> We're thrilled to unveil a seamless new way to manage your subscription. With just a few clicks, you can now pause your membership for up to three months.

**After**
> You can now pause your membership for up to three months.

*Diagnosis:* The announcement hype (`thrilled to unveil`, `seamless new way`) and vague filler (`with just a few clicks`) buried the only real update. Removing them fixes the flatness directly—no invented fragments, exclamation marks, or punchlines added.

### 2b. Adding helpful arithmetic without inventing facts `[HUM-W19]`

**Before**
> You need a permit to enter. Apply at least 48 hours before your planned arrival at noon on Friday.

**After**
> You need a permit to enter. Apply by noon on Wednesday (48 hours before your Friday noon arrival).

*Why:* Computes the actionable deadline directly from the draft's own numbers and keeps the original 48-hour rule verifiable.

---

## 3. Informal writing left alone (no-over-edit cases) `[HUM-W15]` `[HUM-W16]`

### 3a. Terse chat message — return unchanged

**Input**
> ugh. tried restarting it twice. still dead. lmk if yours works

**Output**
> ugh. tried restarting it twice. still dead. lmk if yours works

*Why:* Lowercase, fragments, `"tried"`, and `"lmk"` are authentic informal chat prose. Fewer than two unrelated AI-writing problems exist and no chatbot residue (`§22`) appears, so leave it untouched.

### 3b. Angry review — keep full force

**Input**
> Worst. Service. Ever. Food sat under the lamp for twenty minutes and came out cold. Disgusting.

**Output**
> Worst. Service. Ever. Food sat under the lamp for twenty minutes and came out cold. Disgusting.

*Why:* Emphatic stops and blunt words (`Worst. Service. Ever.`, `Disgusting.`) carry the writer's real anger. Do not soften them into polite corporate prose.

### 3c. Informal message with chatbot residue (`§22` exception)

**Input**
> Great question! ugh. tried restarting it twice. still dead. lmk if yours works. Let me know if you'd like a deeper dive!

**Output**
> ugh. tried restarting it twice. still dead. lmk if yours works.

*Why:* `§22` overrides the informal-writing leave-alone threshold, so strip **only** the assistant wrapper (`Great question!` and `Let me know if you'd like a deeper dive!`) while keeping the writer's voice and `"lmk"` intact.

---

## 4. Deliberate triad and deliberate repetition kept `[HUM-P06]` `[HUM-P07]`

### 4a. Genuine triad vs. padded triad

**Keep (three distinct facts, original order preserved)**
> The release fixes login timeouts, drops the legacy v1 webhook, and moves billing exports to UTC.

**Cut (overlapping filler added for rhythm)**
> Before: The workshop offers connection, collaboration, and community. Each person brings a draft and swaps notes with a partner.
> After: Bring a draft to the workshop. You'll swap notes with a partner.

### 4b. Intentional anaphora vs. mechanical openings

**Keep (deliberate rhythmic cadence)**
> She came. She saw. She conquered.

**Merge (mechanical repetition of subject)**
> Before: We checked the logs. We checked the config. We restarted the worker.
> After: We checked the logs and config, then restarted the worker.

---

## 5. Technical README humanization (code, paths & links preserved)

**Before**
````markdown
---
title: cache-cli
---

## 🚀 Overview & Key Features

Overview matters. `cache-cli` serves as a robust, groundbreaking tool designed to elevate your caching landscape — making stale builds a thing of the past.

- **Clear:** Clear removes entries under `--prefix`.
- **Inspect:** Inspect prints TTLs from `~/.cache/app/meta.json`.

Additionally, the `--dry-run` flag showcases exact deletions, empowering teams to ship with confidence. See the [config guide](./docs/config.md) for details.

```bash
cache-cli clear --prefix assets/ --dry-run
```
````

**After**
````markdown
---
title: cache-cli
---

## Overview

`cache-cli` clears and inspects entries in your build cache.

You can remove entries under `--prefix` or print TTLs from `~/.cache/app/meta.json`. Use `--dry-run` to preview deletions before running them. See the [config guide](./docs/config.md) for details.

```bash
cache-cli clear --prefix assets/ --dry-run
```
````

*What changed:* Removed the decorative emoji heading (`§20`), heading-echo opener (`§24`), ornate copulative (`serves as`, `§18`), AI buzzword/sales cluster (`robust`, `groundbreaking`, `landscape`, `additionally`, `showcases`, `§12`/`§16`), redundant bold-label bullets (`§19`), and trailing dash puffery (`§8`/`§16`). Preserved YAML frontmatter, code block, CLI flags, file path, and relative link target verbatim.

*(Note: in `Natural STE`, the two commands could stay as a short bullet list if readers scan them separately.)*

---

## 6. Email and personal notes `[HUM-W18]` `[HUM-P11]` `[HUM-P22]` `[HUM-P26]`

### 6a. Direct apology and thank-you

**Before**
> I hope this helps! An error was made on our end and you were charged twice. Your patience is greatly appreciated. A refund was issued today, and it may take three business days to appear.

**After**
> Sorry, we charged you twice, and thanks for your patience. We issued a refund today; it may take three business days to appear.

*Why:* Drops chatbot residue (`I hope this helps!`), names the actor in active voice (`we charged`, `we issued`), keeps the genuine apology, thank-you, and uncertainty (`may take three business days`), and avoids fabricated excuses or unstated details.

### 6b. Thread reply — lead with the answer

**Before**
> As you know, we agreed that we need 99% of requests under 400 ms before shipping. The load test finished. Across 41,228 requests, 99.4% completed under 400 ms. So yes, we can ship today. Let me know by noon if you can cover the rollout window; otherwise I'll ask Sam.

**After**
> Yes, we can ship today. Across 41,228 requests, 99.4% finished under 400 ms (target: 99%). Let me know by noon if you can cover the rollout window; otherwise I'll ask Sam.

*Why:* Puts the decision first (`§26`), keeps exact evidence (`41,228`, `99.4%`, `400 ms`, `99%`), and preserves the real coordinating request (`Let me know by noon...`, `§22` exception).

---

## 7. `CF-17` / `SEC-08`: No invented facts

**Draft (vague, lacks concrete data)**
> Additionally, the widespread adoption of our sync engine is an enduring testament to how much reliability matters for distributed teams.

**Rejected (upstream `humanizer` L73 habit — invents unstated external facts!)**
> Our sync engine cuts conflict rates by 42% and keeps 99.99% uptime across three regions for distributed teams.

*Why rejected:* None of `42%`, `99.99% uptime`, or `three regions` appear in the draft or supplied sources. Sounding concrete never justifies fabrication.

**Accepted (`STE Humanizer` — simplify honestly, or ask)**
> Reliability matters for distributed teams using our sync engine.
>
> *Optional interactive follow-up:* Ask which adoption figure or reliability metric the writer wants to include (in `Strict STE`, prefix the question with `Question:`).
