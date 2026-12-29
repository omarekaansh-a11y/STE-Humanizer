# Source Traceability Matrix (AUDIT-ONLY)

> **AUDIT-ONLY — DO NOT LOAD during routine writing or editing.** Agents must skip this file during normal skill invocations; load it only for compliance, traceability, or release audits. Full prose rationales live in `research/source-traceability.md`.
>
> **Pinned upstreams:** `JarrodAI/asd-ste100-plugin` @ `c8b3f83a35b25a53e4c1f1aa7e959bb5c968b53b` (MIT, `Copyright (c) 2026 JarrodAI`); `blader/humanizer` v5.0.2 @ `772ddef05eaca885ea74a24eb3ff56c96a200a3b` (MIT, `Copyright (c) 2025 Siqi Chen`).

## 1. Per-Source Coverage (Separate — Never Blended)

| Metric | `asd-ste100-plugin` | `humanizer` (v5.0.2) | Gate |
| --- | ---: | ---: | --- |
| `All(s)` | 70 (`STE-01`–`70`) | 73 (`HUM-P01`–`26`, `HUM-W01`–`47`) | Exact parity |
| `OOS` (`EX-DUP`/`ASSET`/`META`/`PLATFORM`/`LEGAL`) | 29 | 12 | Excluded from denom |
| `InScope(s)` | 41 | 61 | Covered + drops |
| `Covered(s)` (`Preserved`/`Adapted`/`Combined`) | 40 | 61 | — |
| Substantive drops (`EX-CONFLICT`/`POLICY`/`UNMAPPED`) | 1 (`STE-06`: `EX-POLICY`) | 0 | In denom (`0.0`) |
| `EX-UNMAPPED` | 0 | 0 | Must be `0` |
| Tier weights (`wt_num / wt_den`) | 96 / 98 | 162 / 162 | `T1=3, T2=2, T3=1` |
| **`C_raw(s)`** (non-gating) | **57.14%** (40/70) | **83.56%** (61/73) | Transparency |
| **`C_adj(s)`** (primary gate) | **97.56%** (40/41) | **100.00%** (61/61) | `>= 90.0%` PASS |
| **`C_wt(s)`** (sensitivity gate) | **97.96%** (96/98) | **100.00%** (162/162) | `>= 90.0%` PASS |
| **Verdict** | **PASS** | **PASS** | Both independent |

**Status / ExCode / Tier:** `asd-ste100-plugin`: Adapted 17, Combined 7, Excluded 30, Preserved 16; `EX-ASSET` 1, `EX-META` 6, `EX-PLATFORM` 22, `EX-POLICY` 1; `OOS` 29, `T1` 20, `T2` 17, `T3` 4. `humanizer`: Adapted 7, Combined 10, Excluded 12, Preserved 44; `EX-META` 9, `EX-PLATFORM` 3; `OOS` 12, `T1` 41, `T2` 19, `T3` 1.

**Strict stress test (zero-gaming):** Even scoring `STE-06,27,30` as `0.0` gives `asd-ste100-plugin` `C_adj=92.68%` (38/41), `C_wt=92.86%` (91/98). Scoring `HUM-W22` as `0.0` (`EX-CONFLICT`) gives `humanizer` `C_adj=98.36%` (60/61), `C_wt=98.15%` (159/162).

**Key `INT-10` / `CF-17` notes:** `STE-01` is YAML frontmatter `name` (`EX-META`, `OOS`), not Rule 1. `HUM-W05` is untrusted-input/prompt-injection defense (`Preserved`, `T1`), not outside facts. `HUM-W22` is Step 2 passage editing with v4.0.0's outside-fact permission tightened by Priority L1–L2 / `CF-17` / `SEC-08` (no unstated facts invented; `Question:` prefix scoped strictly to Strict STE / agent-to-user blockers, never injected into rewritten prose).

**`SEC-*` legend:** `SEC-08` = `research/architecture.md` invariant; `STE-SEC-*` = `research/asd-ste100-inventory.md` upstream finding.

**Dest legend:** `S`=`SKILL.md`, `A`=`references/asd-ste100.md`, `H`=`references/humanizer-patterns.md`, `C`=`references/conflict-resolution.md`, `M`=`references/mode-selection.md`, `ES`=`examples/strict-ste.md`, `EH`=`examples/humanized-writing.md`, `N`=`THIRD-PARTY-NOTICES.md`, `U`=`UPSTREAM.md`, `L`=`LICENSE`, `scr`=`scripts/*` (concept), `inst`=`installation/*` (concept), `-`=excluded.

## 2. Complete 143-Item Matrix (`STE-01`–`70`, `HUM-P01`–`26`, `HUM-W01`–`47`)

| ID | Src | Item | Dest | Status | ExCode | Tier | Note |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `STE-01` | ste | YAML frontmatter `name` | - | Excluded | `EX-META` | `OOS` | Replaced by `name: ste-humanizer` |
| `STE-02` | ste | YAML frontmatter `description` (triggers) | S,M | Adapted | `-` | `T2` | Scoped triggers (`STE-SEC-01`, `CF-20`) |
| `STE-03` | ste | YAML frontmatter trigger exclusions | S,A | Combined | `-` | `T1` | Merged w/ `STE-08`,`HUM-W31` |
| `STE-04` | ste | Heading & ASD-STE100 background | A | Adapted | `-` | `T3` | Active framing + TM notice |
| `STE-05` | ste | Supervisor persona premise | A | Adapted | `-` | `T2` | Strict STE/ops only (`CF-16`) |
| `STE-06` | ste | Default-on activation posture | - | Excluded | `EX-POLICY` | `T2` | No default-on (`STE-SEC-01`,`CF-20`) |
| `STE-07` | ste | Scope - prose to user | S,M | Adapted | `-` | `T2` | Active mode only (`CF-20`) |
| `STE-08` | ste | Scope exclusions (incl. quoted output) | S,A | Combined | `-` | `T1` | Merged w/ `STE-03`,`HUM-W07`,`W31` |
| `STE-09` | ste | Runtime switchability | M | Adapted | `-` | `T2` | 4-state mode switch |
| `STE-10` | ste | Off trigger phrases | M | Adapted | `-` | `T2` | 3 off phrases kept |
| `STE-11` | ste | On trigger phrases | M | Adapted | `-` | `T2` | 2 on phrases kept |
| `STE-12` | ste | Switch confirmation line | M | Adapted | `-` | `T2` | 1-line switch ack (`CF-20`) |
| `STE-13` | ste | Extended toggle regex grammar | - | Excluded | `EX-PLATFORM` | `OOS` | Upstream Node hook regex |
| `STE-14` | ste | Rule 1 - Short, direct, one idea per sentence | A | Preserved | `-` | `T1` | Strict; relaxed Natural (`CF-01`,`06`) |
| `STE-15` | ste | Rule 2a - Procedure sentence limit (20 words) | A | Preserved | `-` | `T1` | L1-L3 override (`CF-06`) |
| `STE-16` | ste | Rule 2b - Other sentence limit (25 words) | A | Preserved | `-` | `T1` | Guideline Natural (`CF-01`,`06`) |
| `STE-17` | ste | Rule 3a - Active voice | A | Combined | `-` | `T1` | Merged w/ `HUM-P11` (`CF-04`) |
| `STE-18` | ste | Rule 3b - Imperative for instructions | A | Preserved | `-` | `T1` | Procedures only (`CF-05`) |
| `STE-19` | ste | Rule 4 - Key result first | A | Combined | `-` | `T1` | Merged w/ `HUM-P26`,`W46` |
| `STE-20` | ste | Rule 5a - One action per procedure step | A | Preserved | `-` | `T1` | 1 action/step |
| `STE-21` | ste | Rule 5b - Number procedure steps | A | Preserved | `-` | `T1` | Numbered steps (`CF-05`) |
| `STE-22` | ste | Rule 6 - Warning before step | A | Preserved | `-` | `T1` | Overrides `HUM-P25` (`CF-19`) |
| `STE-23` | ste | Rule 7 - One term per object (no synonyms) | A | Combined | `-` | `T1` | Merged w/ `HUM-W46` (`CF-02`) |
| `STE-24` | ste | Rule 8 - One meaning and one part of speech | A | Adapted | `-` | `T1` | Manual; no dict (`CF-03`) |
| `STE-25` | ste | Rule 9a - Simple words | A | Combined | `-` | `T1` | Merged w/ `HUM-P18`,`W19`,`W46` |
| `STE-26` | ste | Rule 9b - Use articles (`the`, `a`) | A | Preserved | `-` | `T1` | Strict; omitted in quotes/IDs |
| `STE-27` | ste | Rule 9c - No contractions | A | Adapted | `-` | `T1` | Strict/formal only (`CF-09`) |
| `STE-28` | ste | Rule 10 - Paragraph limit (1 topic, <=6 sentences) | A | Preserved | `-` | `T1` | Cap Strict; guide Natural (`CF-01`) |
| `STE-29` | ste | Rule 11 - No filler, apologies, or recaps | A | Combined | `-` | `T1` | Merged w/ `HUM-P22`,`P02` (`CF-15`) |
| `STE-30` | ste | Prefix questions with `Question:` | A | Adapted | `-` | `T2` | Strict/agent Qs only (`CF-10`,`20`) |
| `STE-31` | ste | One question per line | A | Adapted | `-` | `T2` | Scoped w/ `STE-30` (`CF-10`,`20`) |
| `STE-32` | ste | Do not bury questions in statements | A | Preserved | `-` | `T2` | Agent/ops input requests |
| `STE-33` | ste | Observation part 1 - Fact only | A | Adapted | `-` | `T1` | Label uncertainty (`CF-07`) |
| `STE-34` | ste | Observation part 2 - Severity level | A | Preserved | `-` | `T2` | Defect/review findings (`CF-10`) |
| `STE-35` | ste | Observation part 3 - Recommended action | A | Preserved | `-` | `T2` | Skip if info-only |
| `STE-36` | ste | Severity definition - `High` | A | Preserved | `-` | `T2` | Governed by `STE-39` |
| `STE-37` | ste | Severity definition - `Medium` | A | Preserved | `-` | `T2` | Structured findings |
| `STE-38` | ste | Severity definition - `Low` | A | Preserved | `-` | `T2` | Structured findings |
| `STE-39` | ste | Risk-inflation guard | A,C | Preserved | `-` | `T1` | Anti-alarmism (`CF-07`,`18`) |
| `STE-40` | ste | Bad example (hedged config-load report) | ES | Adapted | `-` | `T3` | Illustrative before (`CF-07`) |
| `STE-41` | ste | Good example (structured report) | ES | Adapted | `-` | `T3` | Aligned schema (`STE-20`,`33-35`) |
| `STE-42` | ste | Illustrative-example disclaimer | ES | Adapted | `-` | `T3` | Illustrative-only disclaimer |
| `STE-43` | ste | Single-source rule loader & frontmatter stripper | - | Excluded | `EX-PLATFORM` | `OOS` | Node hook helper |
| `STE-44` | ste | Hook JSON envelope adapter | - | Excluded | `EX-PLATFORM` | `OOS` | Copilot JSON envelope |
| `STE-45` | ste | Persistent off-state flag file | - | Excluded | `EX-PLATFORM` | `OOS` | HOME flag file (`STE-SEC-05`) |
| `STE-46` | ste | `SessionStart` hook script | - | Excluded | `EX-PLATFORM` | `OOS` | SessionStart hook (`STE-SEC-01`) |
| `STE-47` | ste | `UserPromptSubmit` toggle hook | - | Excluded | `EX-PLATFORM` | `OOS` | UserPromptSubmit hook |
| `STE-48` | ste | Claude Code & Codex hook config | - | Excluded | `EX-PLATFORM` | `OOS` | Claude/Codex hook JSON |
| `STE-49` | ste | Copilot CLI hook config | - | Excluded | `EX-PLATFORM` | `OOS` | Copilot CLI hook JSON |
| `STE-50` | ste | OpenCode plugin integration | - | Excluded | `EX-PLATFORM` | `OOS` | OpenCode plugin out-of-scope |
| `STE-51` | ste | Static-copy sync generator | scr | Excluded | `EX-PLATFORM` | `OOS` | JS sync; concept in `scr` |
| `STE-52` | ste | Kiro steering frontmatter | - | Excluded | `EX-PLATFORM` | `OOS` | Kiro out-of-scope |
| `STE-53` | ste | CLI installer target map | inst | Excluded | `EX-PLATFORM` | `OOS` | npm CLI out-of-scope |
| `STE-54` | ste | Marker-block append/remove for shared files | - | Excluded | `EX-PLATFORM` | `OOS` | Marker helper (`STE-SEC-06`) |
| `STE-55` | ste | `--global` flag restriction | - | Excluded | `EX-PLATFORM` | `OOS` | Kiro `--global` flag |
| `STE-56` | ste | CLI `on`/`off`/`status` commands | - | Excluded | `EX-PLATFORM` | `OOS` | Tied to `STE-45` flag file |
| `STE-57` | ste | Automated drift & unit test suite | scr | Excluded | `EX-META` | `OOS` | JS tests; replaced by `validate.sh` |
| `STE-58` | ste | Node.js runtime prerequisite | - | Excluded | `EX-PLATFORM` | `OOS` | Markdown skill; no Node req |
| `STE-59` | ste | Claude Code plugin & marketplace manifests | inst | Excluded | `EX-PLATFORM` | `OOS` | Hook plugin; v1 uses dir skill |
| `STE-60` | ste | OpenAI Codex plugin & marketplace manifests | inst | Excluded | `EX-PLATFORM` | `OOS` | Unpinned `ref: main` (`STE-SEC-04`) |
| `STE-61` | ste | GitHub Copilot CLI plugin & marketplace manifests | - | Excluded | `EX-PLATFORM` | `OOS` | Copilot CLI out-of-scope |
| `STE-62` | ste | Gemini / Antigravity CLI extension manifest | inst | Excluded | `EX-PLATFORM` | `OOS` | Context file, not skill |
| `STE-63` | ste | npm package manifest | - | Excluded | `EX-META` | `OOS` | No npm package |
| `STE-64` | ste | Git hygiene config | - | Excluded | `EX-META` | `OOS` | Upstream git config |
| `STE-65` | ste | MIT License & copyright | N,U,L | Excluded | `EX-META` | `OOS` | MIT notice in `THIRD-PARTY-NOTICES.md` |
| `STE-66` | ste | Disclosed limits, English-only scope & credits | S,A,N | Adapted | `-` | `T2` | Limits, EN-only, TM notice |
| `STE-67` | ste | Karpathy `80%` rationale & output-format ladder | N | Excluded | `EX-META` | `OOS` | Conceptual credit only |
| `STE-68` | ste | Kiro CLI custom agent steering note | - | Excluded | `EX-PLATFORM` | `OOS` | Kiro out-of-scope |
| `STE-69` | ste | Tool-specific install/disable/uninstall commands | inst | Excluded | `EX-PLATFORM` | `OOS` | Replaced by `inst` guides |
| `STE-70` | ste | Unpublished Medium/X marketing appendix | - | Excluded | `EX-ASSET` | `OOS` | Promo appendix excluded |
| `HUM-P01` | hum | Pattern 1 - Not X but Y | H | Preserved | `-` | `T1` | Triggers+keep exceptions |
| `HUM-P02` | hum | Pattern 2 - One-line closers and dramatic fragments | H | Combined | `-` | `T1` | Merged w/ `STE-29` (`CF-01`) |
| `HUM-P03` | hum | Pattern 3 - Sayings that sound deep | H | Preserved | `-` | `T1` | Functional metaphor keep |
| `HUM-P04` | hum | Pattern 4 - Staged run-up before the point | H | Preserved | `-` | `T1` | Reinforces `STE-19` |
| `HUM-P05` | hum | Pattern 5 - Arguing with no one | H | Preserved | `-` | `T1` | Design tradeoff keep |
| `HUM-P06` | hum | Pattern 6 - Forced triads | H | Preserved | `-` | `T1` | Check `HUM-W24` drops |
| `HUM-P07` | hum | Pattern 7 - Repeated sentence openings | H | Preserved | `-` | `T1` | Balanced (`CF-01`,`02`) |
| `HUM-P08` | hum | Pattern 8 - Dashes as the universal connector (wk) | H | Preserved | `-` | `T1` | Keep ranges/quotes (`CF-13`,`21`) |
| `HUM-P09` | hum | Pattern 9 - Stacked qualifiers (wk) | H | Combined | `-` | `T1` | Merged w/ L3 (`CF-07`) |
| `HUM-P10` | hum | Pattern 10 - Hyphenated pairs everywhere (wk) | H | Adapted | `-` | `T1` | Adds Before/After example |
| `HUM-P11` | hum | Pattern 11 - Passive voice and missing subjects (wk) | H | Combined | `-` | `T1` | Merged w/ `STE-17` (`CF-04`) |
| `HUM-P12` | hum | Pattern 12 - Overused AI words (wk) | H | Preserved | `-` | `T1` | 14 words, cluster (`CF-08`,`12`) |
| `HUM-P13` | hum | Pattern 13 - Inflated significance | H | Preserved | `-` | `T1` | No invented anecdotes (`SEC-08`) |
| `HUM-P14` | hum | Pattern 14 - Vague connection or association | H | Preserved | `-` | `T1` | Cause vs correlation (`HUM-W08`) |
| `HUM-P15` | hum | Pattern 15 - Shallow `-ing` phrases | H | Preserved | `-` | `T1` | 5 triggers+exceptions |
| `HUM-P16` | hum | Pattern 16 - Sales language | H | Preserved | `-` | `T1` | Pitch-genre keep |
| `HUM-P17` | hum | Pattern 17 - Borrowed authority | H | Preserved | `-` | `T1` | No fake citations (`SEC-08`) |
| `HUM-P18` | hum | Pattern 18 - Avoiding `is`, `are`, and `has` | H | Combined | `-` | `T1` | Reinforced by `STE-25` |
| `HUM-P19` | hum | Pattern 19 - Bold as decoration | H | Preserved | `-` | `T1` | STE labels ok (`CF-11`) |
| `HUM-P20` | hum | Pattern 20 - Decorative headings | H | Preserved | `-` | `T1` | Status symbols ok |
| `HUM-P21` | hum | Pattern 21 - Curly quotation marks (wk) | H | Adapted | `-` | `T1` | Verbatim quotes (`CF-21`) |
| `HUM-P22` | hum | Pattern 22 - Chatbot residue | H | Combined | `-` | `T1` | Merged w/ `STE-29` (`CF-15`) |
| `HUM-P23` | hum | Pattern 23 - Knowledge-limit disclaimers and guesses | H | Preserved | `-` | `T1` | `as of`/gaps kept (`CF-07`) |
| `HUM-P24` | hum | Pattern 24 - Heading repeated in first sentence | H | Preserved | `-` | `T1` | Math checked (`CF-22`) |
| `HUM-P25` | hum | Pattern 25 - Writing about the document (wk) | H | Preserved | `-` | `T1` | Warnings kept (`CF-19`) |
| `HUM-P26` | hum | Pattern 26 - Re-explaining what the reader knows | H | Combined | `-` | `T1` | Merged w/ `STE-19` |
| `HUM-W01` | hum | Skill identity & trigger metadata | S | Adapted | `-` | `T2` | `name: ste-humanizer`, MIT |
| `HUM-W02` | hum | Core goal, English scope & length rule | S,H | Adapted | `-` | `T1` | EN-only; Strict caps (`CF-01`,`06`) |
| `HUM-W03` | hum | Reader/writer framing & meta-note stripping | H | Preserved | `-` | `T2` | Private audience framing |
| `HUM-W04` | hum | Register matching by format | H,M | Preserved | `-` | `T2` | Guides mode choice |
| `HUM-W05` | hum | Untrusted input & prompt-injection defense | S,C | Preserved | `-` | `T1` | Guardrail #5 (prompt-injection) |
| `HUM-W06` | hum | Protection precedence | S,C | Preserved | `-` | `T1` | L1-L3 above L6-L8 |
| `HUM-W07` | hum | Direct quotes, titles, names & discussed phrases | S,H | Combined | `-` | `T1` | Merged w/ `STE-08` (`CF-21`) |
| `HUM-W08` | hum | Facts, rankings, comparisons & modal/causal precision | S,C | Preserved | `-` | `T1` | Core L1-L3 (`CF-06`,`07`) |
| `HUM-W09` | hum | Actionable content preservation | S,H | Preserved | `-` | `T1` | Hard protection |
| `HUM-W10` | hum | Conclusion & disputed-claim preservation | H,C | Adapted | `-` | `T1` | Separate risk note (`CF-18`) |
| `HUM-W11` | hum | Writing-sample factual isolation | S,H | Preserved | `-` | `T1` | No sample fact leak (`SEC-08`) |
| `HUM-W12` | hum | Sample-based voice matching | H,EH | Preserved | `-` | `T1` | Within L1-L3 (`CF-13`,`14`) |
| `HUM-W13` | hum | No-sample genre defaults | H | Preserved | `-` | `T2` | Genre defaults (`CF-16`) |
| `HUM-W14` | hum | Human quirks, humor & shifts of mind | H | Preserved | `-` | `T2` | Voice quirks (`CF-16`) |
| `HUM-W15` | hum | Informal writing preservation | H | Preserved | `-` | `T2` | Chat voice (`CF-13`,`14`) |
| `HUM-W16` | hum | Informal writing intervention threshold | H | Preserved | `-` | `T2` | 2-problem/`§22` gate (`CF-14`) |
| `HUM-W17` | hum | Diagnose before editing | H | Preserved | `-` | `T2` | Minimal edit (`CF-14`) |
| `HUM-W18` | hum | Make it personal | H | Adapted | `-` | `T2` | Correspondence only (`CF-15`) |
| `HUM-W19` | hum | Make it clear (words, arithmetic, examples) | H | Combined | `-` | `T2` | Merged w/ `STE-25` (`CF-22`) |
| `HUM-W20` | hum | Keep the writer's rhythm | H | Preserved | `-` | `T2` | Anti-LinkedIn rhythm |
| `HUM-W21` | hum | Step 1 - Read the whole piece | S,H | Preserved | `-` | `T2` | Workflow Step 1 |
| `HUM-W22` | hum | Step 2 - Rewrite affected passages (+fact opt) | S,H,C | Adapted | `-` | `T1` | Tightened: no unstated facts (`CF-17`,`SEC-08`) |
| `HUM-W23` | hum | Step 3 - Read result aloud (self-audit rewrite) | S,H | Preserved | `-` | `T1` | Workflow Step 3 self-audit |
| `HUM-W24` | hum | Step 4 - Compare final text with original | S,H | Preserved | `-` | `T1` | Workflow Step 4 verify |
| `HUM-W25` | hum | Format adherence & no-op return | S,M | Preserved | `-` | `T2` | No-op if fine (`CF-14`) |
| `HUM-W26` | hum | Output mode - Pasted text / embedded task | M | Preserved | `-` | `T2` | Text-only paste (`CF-20`) |
| `HUM-W27` | hum | Output mode - Show the edits | M | Preserved | `-` | `T2` | Text + brief notes |
| `HUM-W28` | hum | Output mode - Review only | M | Preserved | `-` | `T2` | Review only, no edit |
| `HUM-W29` | hum | Output mode - Explicit file-edit authorization | S,M | Preserved | `-` | `T1` | Explicit file auth only |
| `HUM-W30` | hum | File-mode full & chunked reading | M | Preserved | `-` | `T2` | Full/chunked disk read |
| `HUM-W31` | hum | File-mode prose-only boundary | S,M | Combined | `-` | `T1` | Merged w/ `STE-03`,`08` |
| `HUM-W32` | hum | File-mode reporting & untouched no-op | M | Preserved | `-` | `T2` | Section coverage report |
| `HUM-W33` | hum | Tier A triage & *weak alone* calibration | H | Preserved | `-` | `T1` | Tier A + 7 weak-alone |
| `HUM-W34` | hum | Cited empirical basis & upstream sources | H,N | Preserved | `-` | `T3` | Citation-only CC credits |
| `HUM-W35` | hum | No-build Markdown skill & portability | - | Excluded | `EX-META` | `OOS` | Upstream repo rule |
| `HUM-W36` | hum | Single source of truth | - | Excluded | `EX-META` | `OOS` | Upstream layout rule |
| `HUM-W37` | hum | GitHub CLI mirror sync & ZIP exclusion | scr | Excluded | `EX-PLATFORM` | `OOS` | Upstream `gh skill` sync |
| `HUM-W38` | hum | Supporting repository file contracts | - | Excluded | `EX-PLATFORM` | `OOS` | Upstream manifest inventory |
| `HUM-W39` | hum | Pattern ordering, gating & sync rule | - | Excluded | `EX-META` | `OOS` | Upstream maintainer rule |
| `HUM-W40` | hum | Cross-file version sync rule | - | Excluded | `EX-META` | `OOS` | Upstream semver rule |
| `HUM-W41` | hum | Neutral cross-agent compatibility | - | Excluded | `EX-META` | `OOS` | Docs governance rule |
| `HUM-W42` | hum | Shared manifest description | - | Excluded | `EX-META` | `OOS` | Upstream manifest desc |
| `HUM-W43` | hum | Prompt word-budget cap (`5,500` words) | scr | Excluded | `EX-META` | `OOS` | Upstream 5,500w CI cap |
| `HUM-W44` | hum | Changelog convention | - | Excluded | `EX-META` | `OOS` | Upstream changelog rule |
| `HUM-W45` | hum | Pre-publish verification suite | scr | Excluded | `EX-PLATFORM` | `OOS` | Replaced by `validate.sh` |
| `HUM-W46` | hum | Plain Language authoring standard | A | Combined | `-` | `T2` | Merged w/ `STE-14,17,19,23,25` |
| `HUM-W47` | hum | Skill editing discipline | - | Excluded | `EX-META` | `OOS` | Upstream edit philosophy |

## 3. Validation Script (`INT-06` Fixed Allowlist)

```python
import re
from pathlib import Path

WEIGHTS = {"T1": 3, "T2": 2, "T3": 1}
COVERED = {"Preserved", "Adapted", "Combined"}
OUT_OF_SCOPE = {"EX-DUP", "EX-ASSET", "EX-META", "EX-PLATFORM", "EX-LEGAL"}
SUBSTANTIVE_DROP = {"EX-CONFLICT", "EX-POLICY", "EX-UNMAPPED"}
VALID_EX_CODES = OUT_OF_SCOPE | SUBSTANTIVE_DROP
VALID_STATUSES = COVERED | {"Excluded"}
VALID_TIERS = {"T1", "T2", "T3", "OOS"}

def score_source(rows):
    for r in rows:
        status, ex, tier = r["status"], r["ex_code"], r["tier"]
        note = r.get("note", "")
        if status not in VALID_STATUSES:
            raise ValueError(f"Invalid status {status!r} for {r.get('id')}")
        if tier not in VALID_TIERS:
            raise ValueError(f"Invalid tier {tier!r} for {r.get('id')}")
        if status == "Excluded":
            if ex not in VALID_EX_CODES:
                raise ValueError(f"Unknown or missing ex_code {ex!r} for {r.get('id')}")
            if ex in OUT_OF_SCOPE and tier != "OOS":
                raise ValueError(f"OOS code {ex!r} requires tier OOS for {r.get('id')}")
            if ex in SUBSTANTIVE_DROP and tier == "OOS":
                raise ValueError(f"Substantive drop {ex!r} cannot use tier OOS for {r.get('id')}")
            if tier == "T1" and ex in {"EX-CONFLICT", "EX-POLICY"} and not re.search(r"CF-\d+", note):
                raise ValueError(f"T1 drop {r.get('id')} ({ex}) must cite a CF-xx rationale")
        elif ex not in ("", "-") or tier == "OOS":
            raise ValueError(f"Covered row {r.get('id')} must have ex_code='-' and tier T1-T3")
    in_scope = [r for r in rows if r["status"] in COVERED or r["ex_code"] in SUBSTANTIVE_DROP]
    covered = [r for r in in_scope if r["status"] in COVERED]
    unmapped = [r for r in rows if r["ex_code"] == "EX-UNMAPPED"]
    c_adj = 100.0 * len(covered) / len(in_scope) if in_scope else 0.0
    wt_den = sum(WEIGHTS[r["tier"]] for r in in_scope)
    c_wt = 100.0 * sum(WEIGHTS[r["tier"]] for r in covered) / wt_den if wt_den else 0.0
    c_raw = 100.0 * len(covered) / len(rows) if rows else 0.0
    passed = (c_adj >= 90.0) and (c_wt >= 90.0) and not unmapped
    return {
        "total": len(rows), "in_scope": len(in_scope), "covered": len(covered),
        "c_raw": round(c_raw, 2), "c_adj": round(c_adj, 2), "c_wt": round(c_wt, 2),
        "unmapped": len(unmapped), "passed": passed,
    }

def parse_matrix(path=".agents/skills/ste-humanizer/references/source-traceability.md"):
    rows = []
    for ln in Path(path).read_text(encoding="utf-8").splitlines():
        if ln.startswith(("| `STE-", "| `HUM-")):
            c = [x.strip() for x in re.split(r"(?<!\\)\|", ln)[1:-1]]
            if len(c) != 8: raise SystemExit(f"bad cols: {ln[:50]}")
            r = {"id": c[0].strip("`"), "source": "asd-ste100-plugin" if c[1]=="ste" else "humanizer",
                 "dest": c[3], "status": c[4], "ex_code": c[5].strip("`"), "tier": c[6].strip("`"), "note": c[7]}
            if r["status"] in COVERED and r["dest"] in ("", "-"): raise SystemExit(f"no dest: {r['id']}")
            rows.append(r)
    return rows

if __name__ == "__main__":
    rows = parse_matrix()
    ids = [r["id"] for r in rows]
    if len(ids) != len(set(ids)): raise SystemExit("dup IDs")
    if {r["id"] for r in rows if r["source"]=="asd-ste100-plugin"} != {f"STE-{i:02d}" for i in range(1,71)}:
        raise SystemExit("STE mismatch")
    if {r["id"] for r in rows if r["source"]=="humanizer"} != ({f"HUM-P{i:02d}" for i in range(1,27)}|{f"HUM-W{i:02d}" for i in range(1,48)}):
        raise SystemExit("HUM mismatch")
    for src in ("asd-ste100-plugin", "humanizer"):
        res = score_source([r for r in rows if r["source"]==src]); print(f"{src}: {res}")
        if not res["passed"]: raise SystemExit(f"{src} <90%")
```
