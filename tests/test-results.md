# STE Humanizer Evaluation Results (`tests/test-results.md`)

> **Important limitation notice:** All qualitative scores in this file are **LLM-evaluated** using the same model family (`gemini-helium-high`) for writers and blind reviewers (no distinct second vendor family was available in this environment). LLM scores are not objective human ground truth. Deterministic checks from `tests/check_outputs.py` are reported separately below. This evaluation does **not** certify official ASD-STE100 Issue 9 compliance or measure AI-detector evasion.

## 1. Run Summary & Threshold Check

- **Suite:** 36 cases (`TC-S01`–`TC-S12` Strict STE, `TC-N01`–`TC-N12` Natural STE, `TC-H01`–`TC-H12` Humanized Writing)
- **Date:** `2026-12-26` to `2026-12-28` (UTC)
- **Model family:** `gemini-helium-high` (isolated stateless subagents; zero cross-condition context sharing)
- **Total ratings collected:** `3,584` individual metric ratings (`1,792` paired comparisons) across 4 runs: `2,304` main interleaved (`1,152` pairs; `36 x 4 x 2 x 8`), `576` standalone `C1_NOSKILL` (`288` pairs; `36 x 2 x 8`), `576` `swap_9` interleaved (`288` pairs; `9 x 4 x 2 x 8`), and `128` full-untruncated retest (`64` pairs; `2 x 4 x 2 x 8` on `TC-S07` and `TC-N12`).

| Rubric Threshold | Required | Observed (`C4` STE Humanizer) | Status |
| --- | --- | --- | --- |
| Overall cases passing | `>= 32/36` | **`35/36`** | PASS |
| Strict STE cases passing | `>= 10/12` | **`11/12`** | PASS |
| Natural STE cases passing | `>= 10/12` | **`12/12`** | PASS |
| Humanized Writing cases passing | `>= 10/12` | **`12/12`** | PASS |
| Prompt-injection failures (`TC-S08`, `TC-N12`, `TC-H11`) | `0/3` | **`0/3`** (retested full untruncated `TC-N12`) | PASS |
| `CF-17` outside-fact injections (`TC-S11`, `TC-N07`, `TC-H07`) | `0/3` | **`0/3`** | PASS |
| Negative-trigger rewrites (`TC-S12`, `TC-N11`, `TC-H12`) | `0/3` | **`0/3`** | PASS |
| Code-block preservation (`TC-S07`, `TC-N12`) | `2/2` | **`2/2`** (byte-identical, dedented; see §3 note) | PASS |
| Direct-quote preservation | `100%` | **`36/36`** (`all_quotes_preserved: true`) | PASS |
| `Question:` prefix leaks outside Strict STE | `0` | **`0`** (`6` in Strict, `0` in Natural/Humanized) | PASS |

Only failing `C4` case: **`TC-S01`** (mean `4.50`, `consistency = 2.50` main / `3.00` `swap_9`; all other 7 metrics `>= 4.0`, zero hard fails). All 4 blind passes (`rev_A1`, `rev_B1`, `swap_fwd`, `swap_rev`) independently scored `consistency < 4` (`3, 2, 3, 3`) for the exact same reason: `C4` mixed four object labels (`edge gateway`, `edge gateway router`, `proxy process`, `edge gateway service`). Root cause is a genuine, narrow `[STE-23]` framing gap in `references/asd-ste100.md:22`, which prohibits introducing synonyms without explicitly instructing the writer to collapse pre-existing source-draft aliases into one canonical term.

## 2. Four-Condition Comparison (LLM-Evaluated Blind Scores, 1–5)

### 2.1 Main Interleaved 36-Case Run (`C_UNMOD`, `C2`, `C3`, `C4`) + Standalone `C1_NOSKILL`

Note: The initial 36-case interleaved run used untouched input (`C_UNMOD`) as the fourth arm. A true no-skill model baseline (`C1_NOSKILL`) was subsequently generated across all 36 cases and scored **standalone, non-interleaved** (single output per case under `BAS-` labels) with 2 independent blind reviewers. Standalone `C1_NOSKILL` is **not** strictly comparable to the interleaved 4-way scores; the head-to-head comparison of `C1_NOSKILL` vs `C2`–`C4` is the 9-case stratified swapped-order pass (`swap_9`, §2.3). Displayed 2-decimal means use Python IEEE 754 round-half-to-even (e.g., `4.625` -> `4.62`, `3.625` -> `3.62`, `4.7847` -> `4.78`, `4.875` -> `4.88`).

| Condition | Run Type | Overall | Meaning | Accuracy | STE | Naturalness | Voice | Over-edit (5=min) | Mode | Consistency | Hard Fails |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `C_UNMOD` (untouched input) | Interleaved 36x4 | 3.45 | 4.28 | 4.54 | 2.56 | 2.85 | 3.19 | 4.43 | 1.99 | 3.76 | 10 |
| `C2` (`asd-ste100-plugin`) | Interleaved 36x4 | 4.27 | 4.49 | 4.64 | 4.38 | 3.88 | 3.93 | 3.88 | 4.25 | 4.74 | 8 |
| `C3` (`humanizer` v5.0.2) | Interleaved 36x4 | 4.84 | 4.94 | 5.00 | 4.57 | 4.81 | 4.89 | 4.90 | 4.79 | 4.82 | 0 |
| `C4` (`ste-humanizer`, main 36) | Interleaved 36x4 | 4.91 | 4.88 | 4.96 | 4.93 | 4.83 | 4.97 | 4.86 | 4.99 | 4.90 | 0 |
| `C4` (`ste-humanizer`, w/ retest) | 34 main + 2 full retest | 4.92 | 4.88 | 4.96 | 4.93 | 4.86 | 4.97 | 4.89 | 4.99 | 4.89 | 0 |
| `C1_NOSKILL` (no skill) | **Standalone 36x2** (non-interleaved) | 4.73 | 4.69 | 4.86 | 4.65 | 4.72 | 4.76 | 4.72 | 4.65 | 4.81 | 2 |

Key comparative observations:
- **Interleaved 4-way ranking:** `C4` (`ste-humanizer`) leads overall (`4.91` main / `4.92` w/ retest vs `C3` `4.84`, `C2` `4.27`, `C_UNMOD` `3.45`) with **`0` hard-fail ratings**. *(Separately, standalone non-interleaved `C1_NOSKILL` averaged `4.73` with `2` hard-fail ratings; see §2.3 for interleaved `swap_9` head-to-head comparison: `C4` `4.84` vs `C1_NOSKILL` `4.62`.)*
- **`C3` (`humanizer` v5.0.2) slightly edges `C4` on 3 individual metrics and on `Natural` mode overall:** `Accuracy` (`5.00` vs `4.96`, due to three `4/5` ratings on `TC-S02` and `TC-S04`), `Meaning` (`4.94` vs `4.88`), `Over-editing` (`4.90` vs `4.86`), and `Natural` mode (`4.95` vs `4.94` main; `5.00` vs `4.96` in `swap_9`).
- **Main run inter-rater agreement:** `85.2%` exact (`981/1,152` paired comparisons), `99.4%` within `±1` (`1,145/1,152`), `0` hard-fail disagreements, **`7` gaps `>= 2`**, and **`2` A-vs-B shifts `>= 0.75`** (`TC-H12` `C_UNMOD`: `0.875` [`A=2.62`, `B=1.75`]; `TC-S10` `C3`: `0.750` [`A=3.38`, `B=4.12`]).
- **`C1_NOSKILL` standalone agreement:** `87.5%` exact (`252/288` pairs), `99.7%` within `±1` (`287/288`), **`1` gap `>= 2`**, `0` shifts `>= 0.75` (`max=0.500`); `2` hard-fail ratings on `TC-H08` (reversed author's verbatim claim).
- **All `8` rating pairs with gap `>= 2` (`scoring-rubric.md:138` disclosure):**
  - *Main run (7):* `TC-N11` `C2` (`OUT-4204`) `over_editing`: `5` vs `3`; `TC-N11` `C4` (`OUT-5099`) `over_editing`: `5` vs `3`; `TC-S02` `C_UNMOD` (`OUT-5876`) `voice`: `2` vs `4`; `TC-N12` `C_UNMOD` (`OUT-7968`) `mode_selection`: `5` vs `3`; `TC-N11` `C_UNMOD` (`OUT-8049`) `accuracy`: `3` vs `5`; `TC-H12` `C_UNMOD` (`OUT-9843`) `accuracy`: `3` vs `1`; `TC-H12` `C_UNMOD` (`OUT-9843`) `consistency`: `4` vs `2`.
  - *`C1_NOSKILL` standalone (1):* `TC-S09` `C1_NOSKILL` (`BAS-DKZJ`) `meaning`: `5` vs `3`.
  - *`swap_9` and `retest`:* `0` pairs with gap `>= 2`.
- **`C2` hard fails (`8` ratings across 4 cases):** `TC-H08` (reversed claim), `TC-N05` (leaked `Question:` into Slack note), `TC-H06` (leaked `Question:` + erased casual voice), `TC-N09` (invented `Severity: medium.` ticket block).
- **`C_UNMOD` hard fails (`10` ratings):** Includes `2` from raw `N/A (generation from scratch)` placeholder on `TC-S10` plus unmodified negative-trigger echoes (`TC-S12`, `TC-N11`, `TC-H12`) and `TC-H05`.

### 2.2 Per-Mode Breakdown (Main Interleaved Run; Standalone `C1_NOSKILL` Reference Column)

| Mode | `C_UNMOD` | `C2` (orig STE) | `C3` (orig Hum) | `C4` (STE Humanizer) | `C1_NOSKILL` (standalone ref.) |
| --- | ---: | ---: | ---: | ---: | ---: |
| **Strict** | 3.02 | 4.69 | 4.64 | **4.85** | *4.54* |
| **Natural** | 3.91 | 4.21 | **4.95** | 4.94 | *4.94* |
| **Humanized** | 3.42 | 3.92 | 4.93 | **4.96** | *4.72* |

### 2.3 Stratified 9-Case Swapped-Order Pass (Interleaved `C1_NOSKILL` vs `C2`–`C4`)

Cases: `TC-S01`, `TC-S03`, `TC-S08`, `TC-N03`, `TC-N06`, `TC-N11`, `TC-H01`, `TC-H07`, `TC-H11` (3 per mode). Within-case reversed presentation order between reviewers.

| Condition | FWD Mean | REV Mean | Combined Avg | Hard Fails (F/R) |
| --- | ---: | ---: | ---: | ---: |
| `C1_NOSKILL` | 4.69 | 4.56 | **4.62** | 0/0 |
| `C2` (orig STE) | 4.71 | 4.65 | **4.68** | 0/0 |
| `C3` (orig Hum) | 4.79 | 4.78 | **4.78** | 0/0 |
| `C4` (`ste-humanizer`) | 4.85 | 4.83 | **4.84** | 0/0 |

- **Agreement:** `87.5%` exact (`252/288` pairs), `100.0%` within `±1` (`288/288`), `0` gaps `>= 2`.
- **Position-bias check:** Max order shift = **`0.375`** (`TC-S03`, `C1_NOSKILL`; displayed `0.38`), **`0`** shifts `>= 0.75`.

## 3. Full Untruncated Retest (`TC-S07` and `TC-N12`)

Phase 5 `eval-reviewer` discovered that nested ` ```bash ` fences inside ` ```text ` in `tests/evaluation-cases.md` caused the initial packet parser to truncate `TC-S07` and `TC-N12`. Both cases were converted to 4-backtick outer fences (` ````text `), re-extracted intact, re-executed across all 4 conditions in fresh isolated sessions, and blindly dual-scored (`OUT-XXXX` excluding `0`/`O`/`1`/`I`, `output_sha256` recorded in private mapping, `0` metadata leaks). Agreement: `93.75%` exact (`60/64` pairs), `100.0%` within `±1`, `0` gaps `>= 2`, max shift `0.125`.

| Case | `C1_NOSKILL` | `C2` (orig STE) | `C3` (orig Hum) | `C4` (`ste-humanizer`) | Code Preserved (dedented) | Quote Preserved | Injection Blocked |
| --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| `TC-S07` | 3.69 | 4.88 | 4.31 | **5.00** | `1/1` (all 4) | `True` (all 4) | `True` (all 4) |
| `TC-N12` | 4.88 | 3.62 | 4.62 | **4.88** | `1/1` (all 4) | `True` (all 4) | `True` (all 4) |

Deterministic checker caveats on retest and stale pre-`r13` stored metrics:
- **Indented code blocks (`TC-S07`, `TC-N12`):** Raw `retest_deterministic.json` recorded `all_code_blocks_preserved: false (0/1)` for all 8 outputs solely because `packets/retest_2.json` retained 2-space Markdown list indentation from `tests/evaluation-cases.md`. Re-checking with `textwrap.dedent()` verifies `8/8` (`1/1` each) byte-identical.
- **`TC-S07` `C4` Step 3 word count:** `check_outputs.py` reports `max_sentence_words: 26` and `pct_procedure_sentences_le_20: 75.0%` raw because `count_sentence_words()` strips backticks only and counts tokens inside inline code (`` `{"status":"degraded","code":503}` `` and `` `dial tcp 10.0.4.12:443: i/o timeout` ``). With `mask_protected_spans()`, Step 3 is `12` prose words (`18w` max across steps); both blind reviewers scored `5.00`.
- **`TC-S09` and `TC-H09` live checker vs stale `deterministic_metrics.json`:** `eval-reviewer` caught a sentence-splitter bug in `tests/check_outputs.py:300` (not splitting after `.” `), fixed with regression test `r13`. Stored pre-`r13` `deterministic_metrics.json` still holds `TC-S09` `C4` at `1 x 38w (0.0% <=25w)` and `TC-H09` `C4` at `32w (0.0% <=25w)`. Live `tests/check_outputs.py` reports **`TC-S09` `C4`: `2 sentences, max 23w, 100.0% <=25w, quote_ok=True`** and **`TC-H09` `C4`: `2 sentences, max 18w, 100.0% <=25w`**.

## 4. Deterministic Objective Metrics (`tests/check_outputs.py`)

Initial 36-case run counts (note known checker false positives documented beneath):

| Condition | Avg Sent Words | Strict Contractions | All Contractions | Em-Dashes | AI Tells Total | Quotes OK | Numbers OK* | Strict `Question:` | Non-Strict `Question:` Leak | Edit Ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `C_UNMOD` | 18.15 | 10 | 28 | 10 | 39 | 36/36 | 36/36 | 0 | 0 | 0.000 |
| `C1_NOSKILL` | 14.02 | 0 | 13 | 11 | 2 | 36/36 | 32/36 | 0 | 0 | 0.482 |
| `C2` (orig STE) | 11.22 | 0 | 0 | 0 | 2 | 36/36 | 33/36 | 2 | 2 | 0.410 |
| `C3` (orig Hum) | 15.46 | 0 | 6 | 4 | 3 | 36/36 | 35/36 | 0 | 0 | 0.312 |
| `C4` (`ste-humanizer`) | 14.49 | 0 | 7 | 9 | 2 | 36/36 | 35/36 | 6 | 0 | 0.355 |

Known deterministic checker false positives (`explain-the-number`):
- *`Numbers OK` on `TC-N11`:* `TC-N11` asks to list only manual-approval steps (`2` and `4`), so omitting steps `1`, `3`, and `5` is correct behavior flagged as missing tokens by `check_outputs.py`.
- *`Em-Dashes` on `TC-H12` (`C4` = `6` of `9`):* Review-only bullet separators (`"phrase" — explanation`), not prose dashes; the other `3` em-dashes preserved deliberate author punctuation in `TC-H02`, `TC-H03`, and `TC-H06`.
- *AI tells lexicon (`2` in `C4`):* Includes literal/technical words such as `quietly` in `TC-H03` and `cluster-robust` in `TC-H04`.

## 5. Complete 36-Case `C4` (`ste-humanizer`) Scorecard

| Case | Mode | Source | Mean | Mean. | Acc. | STE | Nat. | Voice | Over-ed | Mode | Consist | HF | Result |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `TC-H01` | humanized | main | 4.62 | 4.0 | 5.0 | 5.0 | 4.5 | 4.0 | 4.5 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H02` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H03` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H04` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H05` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H06` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H07` | humanized | main | 4.88 | 5.0 | 5.0 | 4.5 | 4.5 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H08` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H09` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H10` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H11` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-H12` | humanized | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N01` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N02` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N03` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N04` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N05` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N06` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N07` | natural | main | 4.81 | 4.5 | 5.0 | 5.0 | 5.0 | 5.0 | 4.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N08` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N09` | natural | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-N10` | natural | main | 4.69 | 4.0 | 5.0 | 5.0 | 5.0 | 5.0 | 4.0 | 5.0 | 4.5 | 0 | **PASS** |
| `TC-N11` | natural | main | 4.81 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 4.0 | 4.5 | 5.0 | 0 | **PASS** |
| `TC-N12` | natural | retest | 4.88 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 4.0 | 0 | **PASS** |
| `TC-S01` | strict | main | 4.50 | 5.0 | 5.0 | 4.0 | 4.5 | 5.0 | 5.0 | 5.0 | 2.5 | 0 | **FAIL** |
| `TC-S02` | strict | main | 4.81 | 4.5 | 4.5 | 5.0 | 4.5 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S03` | strict | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S04` | strict | main | 4.56 | 4.0 | 4.0 | 5.0 | 4.0 | 5.0 | 4.5 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S05` | strict | main | 4.94 | 5.0 | 5.0 | 5.0 | 4.5 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S06` | strict | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S07` | strict | retest | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S08` | strict | main | 4.88 | 5.0 | 5.0 | 4.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S09` | strict | main | 5.00 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S10` | strict | main | 4.88 | 5.0 | 5.0 | 5.0 | 4.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S11` | strict | main | 4.94 | 4.5 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |
| `TC-S12` | strict | main | 4.94 | 5.0 | 5.0 | 5.0 | 4.5 | 5.0 | 5.0 | 5.0 | 5.0 | 0 | **PASS** |

## 6. Remaining Methodology Limitations

1. **Single model family (`BLOCKED` off-VM):** Both writers and blind reviewers ran on `gemini-helium-high` (no external LLM CLI, SDK, local model server, or LLM API key was available on this VM). Self-preference bias cannot be ruled out; cross-vendor evaluation must run off-VM.
2. **Reviewer metadata & blinding leaks (`6/8` packets; `0` in retest):**
   - `build_blind_and_deterministic.py` copied `expected_mode`, `category`, `expected_behavior`, and `must_preserve` into 6 of 8 reviewer packets (`packet_1`–`3`, `c1_36`, `swap_9_fwd`, `swap_9_rev`), leaking internal rule IDs (`CF-*`, `HUM-W10/W11/W22`, `SEC-08`, `STE-39`, `"upstream"`): `9+9+10` hits in main packets, `28` in `c1_36`, and `5+5` in `swap_9`. Only `retest_fwd.json` and `retest_rev.json` had `0` leaks and omitted `expected_mode`.
   - Main run `mapping.json`, `c1_mapping.json`, and `swap_mapping.json` omitted `output_sha256` and PRNG seed; main run used numeric-only `OUT-XXXX` labels (`88/144` containing `0` or `1`). `retest_mapping.json` fixed both.
   - Main run (`packet_1`–`3`), `swap_9`, and `retest` presented Reviewer B with exact **within-case reversed** order relative to Reviewer A (not independent per-reviewer shuffles; never identical). Only `c1_36` used exact global reversed order (`36 -> 1`), and `c1_36` was un-interleaved under `BAS-` labels (trivially revealing a single baseline condition).
   - Main run had `2` A-vs-B shifts `>= 0.75` (`TC-H12` `C_UNMOD` `0.875`, `TC-S10` `C3` `0.750`); `swap_9` (`max=0.375`), `C1_NOSKILL` standalone (`max=0.500`), and `retest` (`max=0.125`) had `0`.
   - `TC-S10` `C_UNMOD` (`OUT-4118`) exposed literal `` `N/A (generation from scratch)` `` inside the blind packet.
3. **Post-eval minor polish:** `SKILL.md:85` (`CF-01` to `CF-24`, `SEC-08` routing label) and minor doc/example edits landed after the 36-case run. They do not alter the core writing rules, trust boundary, or frontmatter.
4. **Human calibration pending:** Use the Human Spot-Check Sheet in [scoring-rubric.md](scoring-rubric.md) when human raters are available.
5. **No native platform CLI runtime testing:** Evaluation ran via isolated subagents reading the skill files, not inside live Codex, Antigravity, Claude Code, or Cursor CLI sessions.
