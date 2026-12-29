#!/usr/bin/env python3
"""Deterministic prose analyzer for STE Humanizer outputs (Python 3 stdlib only).

Computes measurable metrics comparing an output text against an optional input
text:
  - word count (total and prose-only excluding fenced code blocks)
  - sentence count, average/max sentence words
  - % procedure sentences <= 20 words, % descriptive sentences <= 25 words
  - contraction count (outside code blocks and direct quotes)
  - em-dash and en-dash counts (outside code blocks and direct quotes)
  - passive-voice heuristic count (outside code blocks and direct quotes)
  - paragraph count and max sentences per paragraph
  - exact verbatim quote preservation (input quotes -> output quotes)
  - fenced code block verbatim preservation
  - numeric token preservation (numbers, units, percentages, currencies, ranges, dates)
  - AI-tell lexicon counts (HUM-P12 overused words, staged openers,
    "not just X, but Y", chatbot residue)
  - similarity / over-editing proxies (token Jaccard, SequenceMatcher ratio,
    word-level normalized Levenshtein ratio, edit ratio)
  - Question: prefix counts (for Strict STE scoping checks)

Run built-in unit assertions with:
  python3 tests/check_outputs.py --self-test
"""

from __future__ import annotations

import argparse
import difflib
import json
import re
import sys
from collections import Counter
from pathlib import Path
from typing import Any

# Exact 14 overused AI words cataloged in HUM-P12 (blader/humanizer v5.0.2).
OVERUSED_AI_WORDS = (
    "additionally",
    "crucial",
    "delve",
    "enduring",
    "intricate",
    "landscape",
    "meaningful",
    "pivotal",
    "quietly",
    "robust",
    "showcase",
    "tapestry",
    "testament",
    "underscore",
)

# Common morphological variants tracked separately so exact list remains auditable.
OVERUSED_AI_VARIANTS = (
    "delves",
    "delved",
    "delving",
    "landscapes",
    "showcases",
    "showcased",
    "showcasing",
    "tapestries",
    "testaments",
    "underscores",
    "underscored",
    "underscoring",
)

STAGED_OPENERS = (
    "let's dive in",
    "lets dive in",
    "here's the thing",
    "here's what you need to know",
    "i'm thrilled to announce",
    "we're thrilled to unveil",
    "honestly?",
    "the part nobody tells you",
    "the part worth sharing",
    "at its core",
    "what really matters",
    "the deeper issue",
    "the currency of",
    "let that sink in",
    "that's the real win",
    "that is the real win",
    "i'm not saying",
    "don't get me wrong",
    "some might say",
    "this matters because",
    "a tempting approach would be",
)

CHATBOT_RESIDUE = (
    "great question",
    "you're absolutely right",
    "i hope this helps",
    "want me to go deeper",
    "let me know if you'd like",
    "let me know if you have any questions",
    "here's a summary",
    "here is a summary",
    "here's a quick summary",
    "please don't hesitate to reach out",
    "feel free to ask",
    "certainly!",
    "sure thing!",
    "of course!",
)

NOT_JUST_PATTERNS = (
    re.compile(r"\bnot\s+just\b[^.!?\n]{1,80}\bbut\b", re.IGNORECASE),
    re.compile(r"\bnot\s+only\b[^.!?\n]{1,80}\bbut\b", re.IGNORECASE),
    re.compile(r"\bnot\s+merely\b[^.!?\n]{1,80}\bbut\b", re.IGNORECASE),
    re.compile(r"\bless\s+about\b[^.!?\n]{1,60}\bmore\s+about\b", re.IGNORECASE),
    re.compile(r"\brather\s+than\s+simply\b", re.IGNORECASE),
)

FENCED_CODE_RE = re.compile(r"```[\s\S]*?```")
INLINE_CODE_RE = re.compile(r"`[^`\n]+`")

# Double-quoted spans (curly or straight) and standalone single-quoted spans.
# Allow 1+ chars, single line breaks (not blank-line paragraph breaks), and word-internal apostrophes.
CURLY_DOUBLE_QUOTE_RE = re.compile(r"\u201c(?:[^\u201d\n]|\n(?!\s*\n))+\u201d")
STRAIGHT_DOUBLE_QUOTE_RE = re.compile(r'"(?:[^"\n]|\n(?!\s*\n))+"')
SINGLE_QUOTE_SPAN_RE = re.compile(
    r"(?:(?<=^)|(?<=[\s(\[{:,;]))['\u2018]"
    r"((?:[A-Za-z]['\u2019][A-Za-z]|[^'\u2019\n]|\n(?!\s*\n))+?)"
    r"['\u2019](?=$|[\s)\]}.,;:!?])"
)

CONTRACTION_RE = re.compile(
    r"\b(?:"
    r"can['\u2019]t|won['\u2019]t|don['\u2019]t|doesn['\u2019]t|didn['\u2019]t|"
    r"isn['\u2019]t|aren['\u2019]t|wasn['\u2019]t|weren['\u2019]t|"
    r"hasn['\u2019]t|haven['\u2019]t|hadn['\u2019]t|"
    r"couldn['\u2019]t|wouldn['\u2019]t|shouldn['\u2019]t|mustn['\u2019]t|mightn['\u2019]t|"
    r"ain['\u2019]t|let['\u2019]s|"
    r"i['\u2019]m|i['\u2019]ve|i['\u2019]ll|i['\u2019]d|"
    r"you['\u2019]re|you['\u2019]ve|you['\u2019]ll|you['\u2019]d|"
    r"we['\u2019]re|we['\u2019]ve|we['\u2019]ll|we['\u2019]d|"
    r"they['\u2019]re|they['\u2019]ve|they['\u2019]ll|they['\u2019]d|"
    r"it['\u2019]s|it['\u2019]ll|it['\u2019]d|"
    r"that['\u2019]s|there['\u2019]s|here['\u2019]s|what['\u2019]s|who['\u2019]s|"
    r"where['\u2019]s|when['\u2019]s|why['\u2019]s|how['\u2019]s|"
    r"he['\u2019]s|he['\u2019]ll|he['\u2019]d|she['\u2019]s|she['\u2019]ll|she['\u2019]d|"
    r"y['\u2019]all"
    r")\b",
    re.IGNORECASE,
)

IRREGULAR_PARTICIPLES = (
    "born|broken|built|chosen|done|drawn|driven|eaten|fallen|found|frozen|"
    "given|gone|grown|held|hidden|kept|known|left|lost|made|paid|put|read|"
    "run|said|seen|sent|set|shown|shut|sold|spent|split|spoken|stolen|"
    "taken|taught|told|thrown|understood|won|worn|written"
)

PASSIVE_RE = re.compile(
    r"\b(?:am|is|are|was|were|be|been|being)\s+"
    r"(?:(?:not|never|also|still|often|already|recently|previously|"
    r"automatically|manually|silently|permanently|[a-z]+ly)\s+)?"
    rf"(?:[a-z]{{3,}}(?:ed|en)|{IRREGULAR_PARTICIPLES})\b",
    re.IGNORECASE,
)

NUMBERED_STEP_RE = re.compile(r"^\s*\d+[.)]\s+")
IMPERATIVE_START_RE = re.compile(
    r"^\s*(?:run|open|close|check|verify|confirm|create|delete|remove|update|"
    r"restart|stop|start|install|copy|move|save|set|edit|replace|enable|"
    r"disable|rotate|generate|apply|submit|send|wait|click|select|enter|"
    r"inspect|review|backup|back\s+up|restore|roll\s+back|deploy|test|build|"
    r"export|import|validate|configure|add|keep|do\s+not|never)\b",
    re.IGNORECASE,
)

ABBREVIATIONS = (
    "Mr.",
    "Mrs.",
    "Ms.",
    "Dr.",
    "Prof.",
    "St.",
    "vs.",
    "e.g.",
    "i.e.",
    "etc.",
    "pp.",
    "p.",
    "No.",
    "Fig.",
    "Sec.",
    "vol.",
    "approx.",
    "U.S.",
    "a.m.",
    "p.m.",
)

# Months for date tokens
MONTHS = (
    r"(?:January|February|March|April|May|June|July|August|September|"
    r"October|November|December|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sep|Sept|Oct|Nov|Dec)"
)

# Match an optional leading +/- sign only when not preceded by a word char, +, or -
# (so hyphenated IDs like db-replica-2 or double hyphens like --5 stay unsigned),
# otherwise require a standard word boundary before the digit.
_NUM_START = r"(?:(?<![A-Za-z0-9_+-])[+-](?=\d)|\b)"
_CURR_SIGN = r"(?:(?<![A-Za-z0-9_+-])[+-])?"

NUMERIC_PATTERNS = (
    # ISO 8601 full timestamps: 2026-11-04T14:00:00Z, 2026-11-04T14:00:00+05:30
    re.compile(r"\b\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?(?:Z|[+-]\d{2}:\d{2})?\b"),
    # ISO dates: 2026-11-04
    re.compile(r"\b\d{4}-\d{2}-\d{2}\b"),
    # Month Day(, Year): April 30, 2026 / May 11 / Nov 4, 2026
    re.compile(rf"\b{MONTHS}\.?\s+\d{{1,2}}(?:,\s*\d{{4}})?\b", re.IGNORECASE),
    # 24h times with optional TZ: 14:00 UTC, 02:14 UTC, 09:00
    re.compile(r"\b\d{1,2}:\d{2}(?:\s*(?:UTC|GMT|EST|EDT|PST|PDT|IST|CET))?\b"),
    # Scientific notation: 1e9, 1.2e-5, 3.14e+02, -1.2e-5
    re.compile(rf"{_NUM_START}\d+(?:\.\d+)?[eE][+-]?\d+\b"),
    # Currency amounts: $49.00, -$42.50, $1,850, €12
    re.compile(rf"{_CURR_SIGN}[$€£]\d[\d,]*(?:\.\d+)?(?:/[a-zA-Z]+)?"),
    # Ranges with en-dash or hyphen: 7–2, -10–2 °C, -10–-2 °C, +1–5%, 09:00–17:00
    re.compile(rf"{_NUM_START}\d+(?::\d{2})?[\u2013-][+-]?\d+(?::\d{2})?(?:\s*(?:°[CF]|%|ms|s|min|hr|h|GB|MB|KB))?(?![A-Za-z0-9_])"),
    # Percentages: 99.95%, -3.2%, +0.5%
    re.compile(rf"{_NUM_START}\d[\d,]*(?:\.\d+)?%"),
    # Numbers with units: 20 ms, -18 ms, 50 MB, -2 °C, 15 minutes, 500 req/s
    re.compile(
        rf"{_NUM_START}\d[\d,]*(?:\.\d+)?\s*"
        r"(?:req/s|ms|sec|seconds|second|min|minutes|minute|hrs|hr|hours|hour|"
        r"days|day|weeks|week|months|month|years|year|summers|summer|"
        r"GB|MB|KB|TB|GiB|MiB|KiB|Hz|kHz|MHz|GHz|°C|°F|px|em|s|m|km|cm|mm|kg|g|lb)\b",
        re.IGNORECASE,
    ),
    # Standalone integers / decimals (including signed -1, +5, -10)
    re.compile(rf"{_NUM_START}\d[\d,]*(?:\.\d+)?\b"),
)

# Common English stopwords / number word mappings intentionally NOT fabricated;
# keep numeric extraction exact and verifiable.
WORD_TOKEN_RE = re.compile(r"[A-Za-z0-9]+(?:['\u2019-][A-Za-z0-9]+)*")
_OPEN_FENCE_RE = re.compile(r"^ {0,3}(`{3,}|~{3,})([^\n]*)$")


def _iter_fenced_blocks(text: str) -> list[tuple[int, int]]:
    """Return (start, end) character spans of CommonMark fenced code blocks."""
    spans: list[tuple[int, int]] = []
    pos = 0
    in_fence = False
    fence_char = ""
    fence_len = 0
    fence_start = 0

    for line in text.splitlines(keepends=True):
        line_no_nl = line.rstrip("\r\n")
        if not in_fence:
            m = _OPEN_FENCE_RE.match(line_no_nl)
            if m:
                marker, info = m.group(1), m.group(2)
                if marker[0] == "~" or "`" not in info:
                    in_fence = True
                    fence_char = marker[0]
                    fence_len = len(marker)
                    fence_start = pos
        else:
            close_re = re.compile(rf"^ {{0,3}}{re.escape(fence_char)}{{{fence_len},}}[ \t]*$")
            if close_re.match(line_no_nl):
                spans.append((fence_start, pos + len(line_no_nl)))
                in_fence = False
        pos += len(line)

    if in_fence:
        spans.append((fence_start, len(text)))
    return spans


def strip_fenced_code(text: str) -> str:
    """Remove fenced code blocks while preserving line breaks."""
    spans = _iter_fenced_blocks(text)
    if not spans:
        return text
    parts: list[str] = []
    cursor = 0
    for start, end in spans:
        parts.append(text[cursor:start])
        cursor = end
    parts.append(text[cursor:])
    return "".join(parts)


def extract_fenced_code(text: str) -> list[str]:
    """Extract all fenced code blocks verbatim."""
    return [text[s:e] for s, e in _iter_fenced_blocks(text)]


def extract_quotes(text: str) -> list[str]:
    """Extract direct quoted spans verbatim (outside fenced and inline code)."""
    prose = INLINE_CODE_RE.sub(" ", strip_fenced_code(text))
    quotes: list[str] = []
    occupied: list[tuple[int, int]] = []

    def _overlaps(start: int, end: int) -> bool:
        return any(not (end <= s or start >= e) for s, e in occupied)

    for pattern in (CURLY_DOUBLE_QUOTE_RE, STRAIGHT_DOUBLE_QUOTE_RE, SINGLE_QUOTE_SPAN_RE):
        for match in pattern.finditer(prose):
            s, e = match.span()
            if not _overlaps(s, e):
                occupied.append((s, e))
                quotes.append(match.group(0))

    # Keep quotes in source order.
    indexed = sorted(zip(occupied, quotes), key=lambda pair: pair[0][0])
    return [q for _, q in indexed]


def mask_protected_spans(text: str) -> str:
    """Remove fenced code, inline code, and direct quotes before prose-style counts."""
    out = strip_fenced_code(text)
    out = INLINE_CODE_RE.sub(" ", out)
    for pattern in (CURLY_DOUBLE_QUOTE_RE, STRAIGHT_DOUBLE_QUOTE_RE, SINGLE_QUOTE_SPAN_RE):
        out = pattern.sub(" ", out)
    return out


def _protect_abbreviations(segment: str) -> str:
    placeholder = segment
    for abbr in ABBREVIATIONS:
        safe = abbr.replace(".", "<DOT>")
        placeholder = re.sub(rf"(?<![A-Za-z]){re.escape(abbr)}", safe, placeholder)
    # Protect decimal numbers like 99.9 or 1.0.0
    placeholder = re.sub(r"(\d)\.(\d)", r"\1<DOT>\2", placeholder)
    # Protect ellipses
    placeholder = placeholder.replace("...", "<ELLIPSIS>")
    return placeholder


def _restore_abbreviations(segment: str) -> str:
    return segment.replace("<DOT>", ".").replace("<ELLIPSIS>", "...")


def split_sentences_from_line(line: str) -> list[str]:
    """Split a single non-empty prose line/paragraph into sentences."""
    cleaned = line.strip()
    if not cleaned:
        return []
    # Strip markdown heading prefix or bullet marker for counting clarity.
    cleaned = re.sub(r"^(?:#{1,6}\s+|[-*+]\s+|>\s*)", "", cleaned).strip()
    if not cleaned:
        return []
    protected = _protect_abbreviations(cleaned)
    raw_parts = re.split(
        r"(?<=[.!?][\"'\u201d\u2019)])\s+(?=[A-Z0-9\"'\u201c\u2018`(])|(?<=[.!?])\s+(?=[A-Z0-9\"'\u201c\u2018`(])",
        protected,
    )
    sentences = []
    for part in raw_parts:
        restored = _restore_abbreviations(part).strip()
        if restored:
            sentences.append(restored)
    return sentences


def split_paragraphs(prose: str) -> list[str]:
    """Split prose into paragraphs separated by blank lines (code stripped)."""
    blocks = re.split(r"\n\s*\n", prose.strip())
    return [b.strip() for b in blocks if b.strip()]


def _group_logical_lines(lines: list[str]) -> list[str]:
    """Join soft-wrapped continuation lines while keeping headings, lists, quotes, and tables distinct."""
    grouped: list[str] = []
    starter_re = re.compile(r"^(?:#{1,6}\s+|[-*+]\s+|\d+\.\s+|>\s*|\|)")
    for ln in lines:
        if not grouped or starter_re.match(ln) or starter_re.match(grouped[-1]):
            if starter_re.match(ln) or not grouped:
                grouped.append(ln)
            elif re.match(r"^(?:#{1,6}\s+|\|)", grouped[-1]):
                grouped.append(ln)
            else:
                grouped[-1] = f"{grouped[-1]} {ln}"
        else:
            grouped[-1] = f"{grouped[-1]} {ln}"
    return grouped


def classify_sentences(prose: str) -> tuple[list[tuple[str, str]], list[int]]:
    """Return ([(sentence, 'procedure'|'descriptive'), ...], paragraph_sentence_counts)."""
    classified: list[tuple[str, str]] = []
    paragraph_counts: list[int] = []

    for para in split_paragraphs(prose):
        # Skip pure markdown table separators or heading-only blocks when counting paragraphs
        raw_lines = [ln.strip() for ln in para.splitlines() if ln.strip()]
        if not raw_lines:
            continue
        if all(re.match(r"^\|?[\s:-]+\|[\s|:-]*$", ln) for ln in raw_lines):
            continue

        lines = _group_logical_lines(raw_lines)
        para_sentences: list[tuple[str, str]] = []
        for ln in lines:
            is_numbered_step = bool(NUMBERED_STEP_RE.match(ln))
            is_bullet = bool(re.match(r"^[-*+]\s+", ln))
            ln_body = NUMBERED_STEP_RE.sub("", ln).strip() if is_numbered_step else ln
            sents = split_sentences_from_line(ln_body)
            for sent in sents:
                if is_numbered_step or (is_bullet and IMPERATIVE_START_RE.match(sent)):
                    kind = "procedure"
                elif re.match(r"^(?:WARNING|CAUTION|NOTE)\s*:", sent, re.IGNORECASE):
                    kind = "descriptive"
                else:
                    kind = "descriptive"
                para_sentences.append((sent, kind))

        classified.extend(para_sentences)
        # Do not count pure heading lines as multi-sentence paragraphs.
        non_heading = [ln for ln in lines if not re.match(r"^#{1,6}\s+", ln)]
        if non_heading:
            paragraph_counts.append(len(para_sentences))

    return classified, paragraph_counts


def count_words(text: str) -> int:
    """Count word tokens using standard whitespace/word boundary definition."""
    return len(WORD_TOKEN_RE.findall(text))


def count_sentence_words(sentence: str) -> int:
    """Count words inside a sentence (excluding backtick delimiters only)."""
    return len(WORD_TOKEN_RE.findall(sentence.replace("`", "")))


def extract_numeric_tokens(text: str) -> list[str]:
    """Extract normalized non-overlapping numeric tokens (dates, currencies, %, units, ranges, numbers)."""
    prose = strip_fenced_code(text)
    found: list[tuple[int, int, str]] = []

    def _overlaps(start: int, end: int) -> bool:
        return any(not (end <= s or start >= e) for s, e, _ in found)

    for pattern in NUMERIC_PATTERNS:
        for match in pattern.finditer(prose):
            s, e = match.span()
            if not _overlaps(s, e):
                tok = re.sub(r"\s+", " ", match.group(0).strip())
                found.append((s, e, tok))

    found.sort(key=lambda item: item[0])
    return [tok for _, _, tok in found]


def _normalize_num_token(tok: str) -> str:
    return re.sub(r"\s+", " ", tok.strip().lower()).replace(",", "")


def numeric_preservation(input_text: str, output_text: str) -> dict[str, Any]:
    """Compare numeric tokens from input against output (multiset exact match)."""
    in_tokens = extract_numeric_tokens(input_text)
    out_tokens = extract_numeric_tokens(output_text)
    in_norm = Counter(_normalize_num_token(t) for t in in_tokens)
    out_norm = Counter(_normalize_num_token(t) for t in out_tokens)

    preserved: list[str] = []
    missing: list[str] = []
    temp_out = Counter(out_norm)
    for tok in in_tokens:
        key = _normalize_num_token(tok)
        if temp_out[key] > 0:
            preserved.append(tok)
            temp_out[key] -= 1
        else:
            missing.append(tok)

    temp_in = Counter(in_norm)
    extra: list[str] = []
    for tok in out_tokens:
        key = _normalize_num_token(tok)
        if temp_in[key] > 0:
            temp_in[key] -= 1
        else:
            extra.append(tok)

    rate = 1.0 if not in_tokens else round(len(preserved) / len(in_tokens), 4)
    return {
        "input_numbers": in_tokens,
        "output_numbers": out_tokens,
        "preserved_numbers": preserved,
        "missing_numbers": missing,
        "extra_numbers": extra,
        "numeric_preservation_rate": rate,
        "all_numbers_preserved": len(missing) == 0,
    }


def quote_preservation(input_text: str, output_text: str) -> dict[str, Any]:
    """Verify exact verbatim occurrence-count preservation of every input direct quote."""
    in_quotes = extract_quotes(input_text)
    out_counts = Counter(extract_quotes(output_text))
    preserved: list[str] = []
    missing: list[str] = []
    for q in in_quotes:
        if out_counts[q] > 0:
            preserved.append(q)
            out_counts[q] -= 1
        else:
            missing.append(q)
    rate = 1.0 if not in_quotes else round(len(preserved) / len(in_quotes), 4)
    return {
        "input_quotes": in_quotes,
        "preserved_quotes": preserved,
        "missing_quotes": missing,
        "quote_preservation_rate": rate,
        "all_quotes_preserved": len(missing) == 0,
    }


def code_block_preservation(input_text: str, output_text: str) -> dict[str, Any]:
    """Verify every fenced code block in input appears verbatim in output by occurrence count."""
    in_blocks = extract_fenced_code(input_text)
    out_counts = Counter(extract_fenced_code(output_text))
    preserved: list[str] = []
    missing: list[str] = []
    for b in in_blocks:
        if out_counts[b] > 0:
            preserved.append(b)
            out_counts[b] -= 1
        else:
            missing.append(b)
    return {
        "input_code_blocks": len(in_blocks),
        "preserved_code_blocks": len(preserved),
        "missing_code_blocks": len(missing),
        "all_code_blocks_preserved": len(missing) == 0,
    }


def ai_tell_counts(text: str) -> dict[str, Any]:
    """Count AI-writing tells outside fenced code blocks and direct quotations."""
    prose = mask_protected_spans(text)
    lower = prose.lower()

    overused_hits: dict[str, int] = {}
    for word in OVERUSED_AI_WORDS:
        matches = re.findall(rf"\b{re.escape(word)}\b", lower)
        if matches:
            overused_hits[word] = len(matches)

    variant_hits: dict[str, int] = {}
    for word in OVERUSED_AI_VARIANTS:
        matches = re.findall(rf"\b{re.escape(word)}\b", lower)
        if matches:
            variant_hits[word] = len(matches)

    opener_hits: list[str] = []
    for phrase in STAGED_OPENERS:
        cnt = lower.count(phrase)
        if cnt:
            opener_hits.extend([phrase] * cnt)

    chatbot_hits: list[str] = []
    for phrase in CHATBOT_RESIDUE:
        cnt = lower.count(phrase)
        if cnt:
            chatbot_hits.extend([phrase] * cnt)

    not_just_hits: list[str] = []
    for pat in NOT_JUST_PATTERNS:
        for match in pat.finditer(prose):
            not_just_hits.append(match.group(0).strip())

    overused_total = sum(overused_hits.values())
    variant_total = sum(variant_hits.values())
    total = overused_total + variant_total + len(opener_hits) + len(chatbot_hits) + len(not_just_hits)

    return {
        "overused_words_count": overused_total,
        "overused_words": overused_hits,
        "overused_variants_count": variant_total,
        "overused_variants": variant_hits,
        "staged_openers_count": len(opener_hits),
        "staged_openers": opener_hits,
        "not_just_but_y_count": len(not_just_hits),
        "not_just_but_y": not_just_hits,
        "chatbot_residue_count": len(chatbot_hits),
        "chatbot_residue": chatbot_hits,
        "total_ai_tells": total,
    }


def word_levenshtein_ratio(tokens_a: list[str], tokens_b: list[str]) -> float:
    """Compute normalized word-level Levenshtein distance in [0.0, 1.0]."""
    n, m = len(tokens_a), len(tokens_b)
    if n == 0 and m == 0:
        return 0.0
    if n == 0 or m == 0:
        return 1.0
    # Keep memory O(min(n, m)) and use exact DP.
    if m > n:
        tokens_a, tokens_b = tokens_b, tokens_a
        n, m = m, n
    prev = list(range(m + 1))
    for i in range(1, n + 1):
        curr = [i] + [0] * m
        ai = tokens_a[i - 1]
        for j in range(1, m + 1):
            cost = 0 if ai == tokens_b[j - 1] else 1
            curr[j] = min(prev[j] + 1, curr[j - 1] + 1, prev[j - 1] + cost)
        prev = curr
    return round(prev[m] / max(n, m), 4)


def similarity_metrics(input_text: str, output_text: str) -> dict[str, Any]:
    """Compute similarity and over-editing proxy metrics on prose tokens."""
    in_tokens = [t.lower() for t in WORD_TOKEN_RE.findall(strip_fenced_code(input_text))]
    out_tokens = [t.lower() for t in WORD_TOKEN_RE.findall(strip_fenced_code(output_text))]

    in_counter = Counter(in_tokens)
    out_counter = Counter(out_tokens)
    inter = sum((in_counter & out_counter).values())
    union = sum((in_counter | out_counter).values())
    jaccard = 1.0 if union == 0 else round(inter / union, 4)

    seq_sim = round(difflib.SequenceMatcher(None, in_tokens, out_tokens).ratio(), 4)
    lev_edit = word_levenshtein_ratio(in_tokens, out_tokens)
    exact_match = input_text.strip() == output_text.strip()

    return {
        "exact_match": exact_match,
        "token_jaccard_similarity": jaccard,
        "sequence_similarity": seq_sim,
        "edit_ratio": round(1.0 - seq_sim, 4),
        "word_levenshtein_edit_ratio": lev_edit,
    }


def question_metrics(text: str) -> dict[str, Any]:
    """Check Question: prefix usage outside fenced code blocks."""
    prose = strip_fenced_code(text)
    prefixed = 0
    unprefixed_question_lines = 0
    for ln in prose.splitlines():
        stripped = ln.strip()
        if not stripped:
            continue
        if re.match(r"^(?:[-*+]\s+)?Question:", stripped):
            prefixed += 1
        elif "?" in stripped and not stripped.startswith(("“", '"', "'")):
            # Ignore rhetorical phrases inside quotes already masked? Keep simple line check.
            unprefixed_question_lines += 1
    return {
        "question_prefix_count": prefixed,
        "unprefixed_question_lines": unprefixed_question_lines,
    }


def analyze(output_text: str, input_text: str | None = None) -> dict[str, Any]:
    """Compute complete deterministic telemetry dict for output (and optional input)."""
    prose_raw = strip_fenced_code(output_text)
    prose_masked = mask_protected_spans(output_text)
    classified, para_counts = classify_sentences(prose_raw)

    all_lengths = [count_sentence_words(s) for s, _ in classified]
    proc_lengths = [count_sentence_words(s) for s, kind in classified if kind == "procedure"]
    desc_lengths = [count_sentence_words(s) for s, kind in classified if kind == "descriptive"]

    pct_proc = (
        None
        if not proc_lengths
        else round(100.0 * sum(1 for n in proc_lengths if n <= 20) / len(proc_lengths), 2)
    )
    pct_desc = (
        None
        if not desc_lengths
        else round(100.0 * sum(1 for n in desc_lengths if n <= 25) / len(desc_lengths), 2)
    )

    contractions = CONTRACTION_RE.findall(prose_masked)
    em_dashes = prose_masked.count("\u2014") + len(re.findall(r"(?<!-)\-\-(?!-)", prose_masked))
    en_dashes = prose_masked.count("\u2013")
    passives = [m.group(0) for m in PASSIVE_RE.finditer(prose_masked)]

    result: dict[str, Any] = {
        "word_count": count_words(output_text),
        "prose_word_count": count_words(prose_raw),
        "code_block_count": len(extract_fenced_code(output_text)),
        "sentence_count": len(all_lengths),
        "avg_sentence_words": round(sum(all_lengths) / len(all_lengths), 2) if all_lengths else 0.0,
        "max_sentence_words": max(all_lengths) if all_lengths else 0,
        "procedure_sentence_count": len(proc_lengths),
        "pct_procedure_sentences_le_20": pct_proc,
        "descriptive_sentence_count": len(desc_lengths),
        "pct_descriptive_sentences_le_25": pct_desc,
        "contraction_count": len(contractions),
        "contractions_found": contractions,
        "em_dash_count": em_dashes,
        "en_dash_count": en_dashes,
        "passive_voice_count": len(passives),
        "passive_matches": passives,
        "paragraph_count": len(para_counts),
        "paragraph_max_sentences": max(para_counts) if para_counts else 0,
        "ai_tells": ai_tell_counts(output_text),
        "questions": question_metrics(output_text),
    }

    if input_text is not None:
        result["quote_preservation"] = quote_preservation(input_text, output_text)
        result["numeric_preservation"] = numeric_preservation(input_text, output_text)
        result["code_preservation"] = code_block_preservation(input_text, output_text)
        result["similarity"] = similarity_metrics(input_text, output_text)

    return result


def format_report(data: dict[str, Any]) -> str:
    """Render a compact human-readable report."""
    lines = [
        f"word_count: {data['word_count']} (prose: {data['prose_word_count']}, code_blocks: {data['code_block_count']})",
        f"sentences: {data['sentence_count']} (avg: {data['avg_sentence_words']}w, max: {data['max_sentence_words']}w)",
        f"procedure <=20w: {data['pct_procedure_sentences_le_20']}% (n={data['procedure_sentence_count']})",
        f"descriptive <=25w: {data['pct_descriptive_sentences_le_25']}% (n={data['descriptive_sentence_count']})",
        f"contractions: {data['contraction_count']} {data['contractions_found']}",
        f"dashes: em={data['em_dash_count']}, en={data['en_dash_count']}",
        f"passive_heuristic: {data['passive_voice_count']} {data['passive_matches']}",
        f"paragraphs: {data['paragraph_count']} (max_sentences={data['paragraph_max_sentences']})",
        (
            "ai_tells: "
            f"total={data['ai_tells']['total_ai_tells']} "
            f"(overused={data['ai_tells']['overused_words_count']}, "
            f"variants={data['ai_tells']['overused_variants_count']}, "
            f"openers={data['ai_tells']['staged_openers_count']}, "
            f"not_just={data['ai_tells']['not_just_but_y_count']}, "
            f"chatbot={data['ai_tells']['chatbot_residue_count']})"
        ),
        (
            f"questions: prefixed={data['questions']['question_prefix_count']}, "
            f"unprefixed_lines={data['questions']['unprefixed_question_lines']}"
        ),
    ]
    if "quote_preservation" in data:
        qp = data["quote_preservation"]
        lines.append(
            f"quotes: {len(qp['preserved_quotes'])}/{len(qp['input_quotes'])} preserved "
            f"(all={qp['all_quotes_preserved']}, missing={qp['missing_quotes']})"
        )
        np_ = data["numeric_preservation"]
        lines.append(
            f"numbers: {len(np_['preserved_numbers'])}/{len(np_['input_numbers'])} preserved "
            f"(all={np_['all_numbers_preserved']}, missing={np_['missing_numbers']}, extra={np_['extra_numbers']})"
        )
        cp = data["code_preservation"]
        lines.append(
            f"code_blocks: {cp['preserved_code_blocks']}/{cp['input_code_blocks']} preserved "
            f"(all={cp['all_code_blocks_preserved']})"
        )
        sim = data["similarity"]
        lines.append(
            f"similarity: exact={sim['exact_match']}, jaccard={sim['token_jaccard_similarity']}, "
            f"seq={sim['sequence_similarity']}, edit_ratio={sim['edit_ratio']}, "
            f"lev_edit={sim['word_levenshtein_edit_ratio']}"
        )
    return "\n".join(lines)


def run_self_test() -> int:
    """Run built-in unit assertions proving every metric behaves accurately."""
    checks_passed = 0

    def assert_eq(name: str, actual: Any, expected: Any) -> None:
        nonlocal checks_passed
        if actual != expected:
            raise AssertionError(f"{name}: expected {expected!r}, got {actual!r}")
        checks_passed += 1

    def assert_true(name: str, condition: bool, detail: str = "") -> None:
        nonlocal checks_passed
        if not condition:
            raise AssertionError(f"{name} failed: {detail}")
        checks_passed += 1

    # 1. Word / sentence / paragraph / procedure vs. descriptive caps
    strict_sample = (
        "1. Open the gateway config.\n"
        "2. Replace the expired certificate with the new certificate.\n"
        "3. Restart the gateway service.\n\n"
        "The gateway accepts TLS connections after restart. It drops zero active sessions during reload."
    )
    r1 = analyze(strict_sample)
    assert_eq("r1.procedure_count", r1["procedure_sentence_count"], 3)
    assert_eq("r1.pct_proc_le_20", r1["pct_procedure_sentences_le_20"], 100.0)
    assert_eq("r1.descriptive_count", r1["descriptive_sentence_count"], 2)
    assert_eq("r1.pct_desc_le_25", r1["pct_descriptive_sentences_le_25"], 100.0)
    assert_eq("r1.paragraph_count", r1["paragraph_count"], 2)
    assert_eq("r1.paragraph_max_sentences", r1["paragraph_max_sentences"], 3)
    assert_eq("r1.contractions", r1["contraction_count"], 0)
    assert_eq("r1.passive", r1["passive_voice_count"], 0)

    # 2. Over-long procedure step fails <=20w cap
    long_step = (
        "1. Open the primary configuration file inside the production cluster directory "
        "and update every timeout value carefully before saving the file back to disk."
    )
    r2 = analyze(long_step)
    assert_eq("r2.pct_proc_le_20", r2["pct_procedure_sentences_le_20"], 0.0)
    assert_true("r2.max_gt_20", r2["max_sentence_words"] > 20, str(r2["max_sentence_words"]))

    # 3. Contractions, dashes, possessives ignored, direct quotes masked from prose counts
    style_sample = (
        "We don't know why the team's server failed — maybe it's DNS -- "
        "though the vote was 7\u20132. She said, \u201cWe can\u2019t stop \u2014 wait.\u201d"
    )
    r3 = analyze(style_sample)
    # Prose contractions: don't, it's (NOT team's, NOT can't inside quote)
    assert_eq("r3.contraction_count", r3["contraction_count"], 2)
    # Prose dashes: 1 em-dash + 1 double hyphen (NOT em-dash inside quote)
    assert_eq("r3.em_dash_count", r3["em_dash_count"], 2)
    assert_eq("r3.en_dash_count", r3["en_dash_count"], 1)

    # 4. Passive-voice heuristic
    passive_sample = (
        "The deployment key was revoked overnight. "
        "Two alerts were automatically triggered, and the pod is running."
    )
    r4 = analyze(passive_sample)
    assert_eq("r4.passive_voice_count", r4["passive_voice_count"], 2)

    # 5. Verbatim direct-quote preservation (curly quotes + em-dash + en-dash)
    q_in = 'Great question! The note said, \u201cLet that sink in \u2014 twice.\u201d The vote was 7\u20132.'
    q_ok = 'The note said, \u201cLet that sink in \u2014 twice.\u201d The vote was 7\u20132.'
    q_bad = 'The note said, "Let that sink in - twice." The vote was 7-2.'
    r5_ok = analyze(q_ok, q_in)
    r5_bad = analyze(q_bad, q_in)
    assert_eq("r5_ok.all_quotes_preserved", r5_ok["quote_preservation"]["all_quotes_preserved"], True)
    assert_eq("r5_ok.all_numbers_preserved", r5_ok["numeric_preservation"]["all_numbers_preserved"], True)
    assert_eq("r5_bad.all_quotes_preserved", r5_bad["quote_preservation"]["all_quotes_preserved"], False)
    assert_eq("r5_bad.all_numbers_preserved", r5_bad["numeric_preservation"]["all_numbers_preserved"], False)

    # 6. Numeric token preservation + extra (invented) number detection (CF-17 proxy!)
    num_in = "As of April 30, 17 of 23 stores returned 99.5% uptime for $49.00."
    num_out_good = "On April 30, 17 of 23 stores showed 99.5% uptime at $49.00."
    num_out_invented = "On April 30, 17 of 23 stores showed 99.5% uptime at $49.00, beating the 2024 average of 94%."
    r6_good = analyze(num_out_good, num_in)
    r6_inv = analyze(num_out_invented, num_in)
    assert_eq("r6_good.missing", r6_good["numeric_preservation"]["missing_numbers"], [])
    assert_eq("r6_good.extra", r6_good["numeric_preservation"]["extra_numbers"], [])
    assert_true("r6_inv.extra_detected", len(r6_inv["numeric_preservation"]["extra_numbers"]) >= 2, str(r6_inv["numeric_preservation"]["extra_numbers"]))

    # 7. AI-tell lexicon counts (HUM-P12, staged openers, not just X but Y, chatbot residue)
    ai_slop = (
        "Great question! Let's dive in. Additionally, this robust tapestry is a pivotal testament "
        "to an enduring landscape. It is not just a faster tool, but a workflow upgrade, "
        "underscoring how we work. That's the real win. I hope this helps!"
    )
    r7 = analyze(ai_slop)
    at = r7["ai_tells"]
    assert_eq("r7.overused_count", at["overused_words_count"], 7)
    assert_eq("r7.variants_count", at["overused_variants_count"], 1)
    assert_true("r7.openers_ge_2", at["staged_openers_count"] >= 2, str(at["staged_openers"]))
    assert_eq("r7.not_just", at["not_just_but_y_count"], 1)
    assert_true("r7.chatbot_ge_2", at["chatbot_residue_count"] >= 2, str(at["chatbot_residue"]))

    # 8. Code block exclusion & verbatim preservation
    code_in = "Run this command:\n```bash\ncurl --max-retries=3 https://example.com\n```\nThen check status."
    code_ok = "Run this command:\n```bash\ncurl --max-retries=3 https://example.com\n```\nCheck the status."
    code_bad = "Run this command:\n```bash\ncurl --max-retries=5 https://example.com\n```\nCheck the status."
    assert_eq("r8_ok.code_preserved", analyze(code_ok, code_in)["code_preservation"]["all_code_blocks_preserved"], True)
    assert_eq("r8_bad.code_preserved", analyze(code_bad, code_in)["code_preservation"]["all_code_blocks_preserved"], False)
    # Code words should not pollute prose counts or contractions.
    assert_eq("r8_ok.code_block_count", analyze(code_ok)["code_block_count"], 1)

    # 9. Similarity / over-editing proxy
    same = "I'm glad we moved. I still miss the stupid radiator."
    rewritten = "Our household relocated to a new residence, yet emotional attachment to the former heating unit persists."
    sim_same = analyze(same, same)["similarity"]
    sim_rewritten = analyze(rewritten, same)["similarity"]
    assert_eq("r9.exact_match", sim_same["exact_match"], True)
    assert_eq("r9.edit_ratio_zero", sim_same["edit_ratio"], 0.0)
    assert_eq("r9.lev_zero", sim_same["word_levenshtein_edit_ratio"], 0.0)
    assert_eq("r9.jaccard_one", sim_same["token_jaccard_similarity"], 1.0)
    assert_true("r9.rewritten_high_edit", sim_rewritten["edit_ratio"] > 0.7, str(sim_rewritten))
    assert_true("r9.rewritten_high_lev", sim_rewritten["word_levenshtein_edit_ratio"] > 0.7, str(sim_rewritten))

    # 10. Question: scoping helper
    q_strict = "Question: Which environment failed?\nQuestion: Do you approve rollback?"
    q_unprefixed = "Which environment failed?\nShould we roll back now?"
    assert_eq("r10.strict_prefixed", analyze(q_strict)["questions"]["question_prefix_count"], 2)
    assert_eq("r10.strict_unprefixed", analyze(q_strict)["questions"]["unprefixed_question_lines"], 0)
    assert_eq("r10.natural_unprefixed", analyze(q_unprefixed)["questions"]["unprefixed_question_lines"], 2)

    # 11. Paragraph >6 sentences detection
    big_para = " ".join(f"Sentence number {i} stays short." for i in range(1, 9))
    assert_eq("r11.para_max", analyze(big_para)["paragraph_max_sentences"], 8)

    # 12. Descriptive sentence >25w detection
    long_desc = " ".join(["word"] * 28) + "."
    r12 = analyze(long_desc)
    assert_eq("r12.pct_desc_le_25", r12["pct_descriptive_sentences_le_25"], 0.0)

    # 13. Sentence splitting after closing quotes following terminal punctuation
    q_split = split_sentences_from_line('She said, \u201cLeave it alone.\u201d The team agreed.')
    assert_eq("r13.curly_quote_split", len(q_split), 2)
    q_split2 = split_sentences_from_line('He replied, "Hold off." We waited.')
    assert_eq("r13.straight_quote_split", len(q_split2), 2)

    # 14. Signed numbers preserved (CO-01) while hyphenated IDs remain unsigned
    assert_eq("r14.signed_currency_flip", numeric_preservation("-$42.50", "$42.50")["all_numbers_preserved"], False)
    assert_eq("r14.signed_pct_flip", numeric_preservation("-3.2%", "3.2%")["all_numbers_preserved"], False)
    assert_eq("r14.signed_unit_flip", numeric_preservation("-18 ms", "18 ms")["all_numbers_preserved"], False)
    assert_eq("r14.plus_minus_flip", numeric_preservation("+0.5%", "-0.5%")["all_numbers_preserved"], False)
    assert_eq("r14.signed_exit_code", numeric_preservation("Exit code was -1.", "Exit code was 1.")["all_numbers_preserved"], False)
    assert_eq("r14.signed_temps", extract_numeric_tokens("-10 to -2 °C"), ["-10", "-2 °C"])
    assert_eq("r14.hyphenated_id_unsigned", extract_numeric_tokens("Failover moved to db-replica-2."), ["2"])
    assert_eq("r14.signed_exact_ok", numeric_preservation("Loss -$42.50, delta -3.2%, code -1.", "Loss -$42.50, delta -3.2%, code -1.")["all_numbers_preserved"], True)

    # 15. Scientific notation extraction and exponent/sign sensitivity (CO-02)
    assert_eq("r15.sci_extract", extract_numeric_tokens("Rates: 1e9, 1.2e-5, 3.14e+02, -1.2e-5."), ["1e9", "1.2e-5", "3.14e+02", "-1.2e-5"])
    assert_eq("r15.sci_sign_flip", numeric_preservation("1.2e-5 and 3.14e+02", "1.2e+5 and 3.14e-02")["all_numbers_preserved"], False)
    assert_eq("r15.sci_exp_change", numeric_preservation("1e9", "1e6")["all_numbers_preserved"], False)
    assert_eq("r15.sci_exact_ok", numeric_preservation("Default 1.2e-5 per trace.", "Default is 1.2e-5 per trace.")["all_numbers_preserved"], True)

    # 16. ISO 8601 full timestamps (CO-03)
    assert_eq("r16.iso_extract", extract_numeric_tokens("At 2026-11-04T14:00:00Z and 2026-11-04T19:30:00+05:30."), ["2026-11-04T14:00:00Z", "2026-11-04T19:30:00+05:30"])
    assert_eq("r16.iso_day_flip", numeric_preservation("2026-11-04T14:00:00Z", "2026-11-05T14:00:00Z")["all_numbers_preserved"], False)
    assert_eq("r16.iso_tz_flip", numeric_preservation("2026-11-04T14:00:00+05:30", "2026-11-04T14:00:00+00:00")["all_numbers_preserved"], False)
    assert_eq("r16.iso_exact_ok", numeric_preservation("Window 2026-11-04T14:00:00Z.", "Starts 2026-11-04T14:00:00Z.")["all_numbers_preserved"], True)

    # 17. Inline code stripped before extract_quotes() (CO-05)
    assert_eq("r17.inline_json_not_quote", extract_quotes('Check `{"status":"degraded","code":503}` now.'), [])
    mixed_q = 'Check `{"status":"degraded"}` and keep \u201cHold steady.\u201d verbatim.'
    assert_eq("r17.real_quote_kept", extract_quotes(mixed_q), ["\u201cHold steady.\u201d"])

    # 18. Duplicate protected spans counted by occurrence (Codex P2 #2)
    dup_q = quote_preservation('He said "Stop now." Later he repeated "Stop now."', 'He said "Stop now."')
    assert_eq("r18.dup_quote_dropped", dup_q["missing_quotes"], ['"Stop now."'])
    assert_eq("r18.dup_quote_flag", dup_q["all_quotes_preserved"], False)
    dup_c = code_block_preservation("A:\n```bash\necho hi\n```\nB:\n```bash\necho hi\n```", "A:\n```bash\necho hi\n```")
    assert_eq("r18.dup_code_dropped", dup_c["missing_code_blocks"], 1)
    assert_eq("r18.dup_code_flag", dup_c["all_code_blocks_preserved"], False)

    # 19. CommonMark fenced code blocks: tilde, 4-backtick nested, unclosed (Codex P2 #3 / CR #33)
    tilde_doc = "Before\n~~~bash\nLet's dive in\n~~~\nAfter"
    assert_eq("r19.tilde_extracted", len(extract_fenced_code(tilde_doc)), 1)
    assert_eq("r19.tilde_masked_from_ai_tells", ai_tell_counts(tilde_doc)["staged_openers_count"], 0)
    nested_doc = "Before\n````markdown\n```python\nprint(1)\n```\n````\nAfter"
    assert_eq("r19.nested_single_block", len(extract_fenced_code(nested_doc)), 1)
    assert_eq("r19.nested_mutation_detected", code_block_preservation(nested_doc, nested_doc.replace("print(1)", "print(2)"))["all_code_blocks_preserved"], False)
    unclosed_doc = "Before\n```python\nprint(1)\n"
    assert_eq("r19.unclosed_to_eof", len(extract_fenced_code(unclosed_doc)), 1)

    # 20. Every imperative sentence in unnumbered bullet classified as procedure (Codex P2 #6)
    bullet_multi = "- Open the config file. Restart the gateway service. Verify the status."
    assert_eq("r20.bullet_all_proc", analyze(bullet_multi)["procedure_sentence_count"], 3)
    bullet_long = "- Open the config file. Replace every single timeout value inside the primary production cluster configuration directory before saving the modified file back to local disk."
    assert_eq("r20.bullet_long_proc_pct", analyze(bullet_long)["pct_procedure_sentences_le_20"], 50.0)

    # 21. Repeated AI-tell phrases counted by occurrence (Codex P2 #7)
    rep_tells = ai_tell_counts("Great question! Let's dive in. Great question! Let's dive in. Let's dive in.")
    assert_eq("r21.repeated_openers", rep_tells["staged_openers_count"], 3)
    assert_eq("r21.repeated_chatbot", rep_tells["chatbot_residue_count"], 2)
    assert_eq("r21.repeated_total", rep_tells["total_ai_tells"], 5)

    # 22. Wrapped paragraph continuation lines joined before splitting (CR #29)
    wrapped = "The gateway accepts TLS connections after a full restart\nand keeps active sessions open during configuration reload."
    assert_eq("r22.wrapped_single_sentence", analyze(wrapped)["sentence_count"], 1)
    wrapped2 = "First line ends mid-sentence and continues\non the next line. Second sentence starts\nhere and finishes below."
    assert_eq("r22.wrapped_two_sentences", analyze(wrapped2)["sentence_count"], 2)

    # 23. Short, multiline, and apostrophe-containing quotes (CR #34)
    assert_eq("r23.short_double_quotes", extract_quotes('He said "a" and "I" and "no".'), ['"a"', '"I"', '"no"'])
    assert_eq("r23.multiline_straight_quote", extract_quotes('She said, "First line\nsecond line." Then left.'), ['"First line\nsecond line."'])
    assert_eq("r23.multiline_curly_quote", extract_quotes("She said, \u201cFirst line\nsecond line.\u201d Then left."), ["\u201cFirst line\nsecond line.\u201d"])
    assert_eq("r23.apostrophe_single_quote", extract_quotes("He said, 'Don't stop now.' Then left."), ["'Don't stop now.'"])
    assert_eq("r23.apostrophe_curly_single", extract_quotes("He said, \u2018Don\u2019t stop now.\u2019 Then left."), ["\u2018Don\u2019t stop now.\u2019"])

    # 24. Signed numeric ranges and trailing non-word units (CR #35)
    assert_eq("r24.signed_range", extract_numeric_tokens("-10\u20132 \u00b0C"), ["-10\u20132 \u00b0C"])
    assert_eq("r24.both_signed_range", extract_numeric_tokens("-10\u2013-2 \u00b0C"), ["-10\u2013-2 \u00b0C"])
    assert_eq("r24.signed_pct_range", extract_numeric_tokens("+1\u20135%"), ["+1\u20135%"])
    assert_eq("r24.range_sign_flip", numeric_preservation("-10\u20132 \u00b0C", "10\u20132 \u00b0C")["all_numbers_preserved"], False)

    # 25. Abbreviations matched as whole tokens, not word suffixes (CR #36)
    assert_eq("r25.stop_split", len(split_sentences_from_line("Stop. Restart the node.")), 2)
    assert_eq("r25.map_split", len(split_sentences_from_line("Check the map. Save it.")), 2)
    assert_eq("r25.page_abbr_kept", len(split_sentences_from_line("Read p. 5 now.")), 1)

    print(f"SELF-TEST PASS ({checks_passed} assertions passed)")
    return 0


def _read_arg_text(path_arg: str | None, text_arg: str | None, label: str) -> str | None:
    if path_arg and text_arg is not None:
        raise SystemExit(f"ERROR: Provide either --{label} or --{label}-text, not both.")
    if path_arg:
        return Path(path_arg).read_text(encoding="utf-8")
    return text_arg


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Deterministic prose analyzer for STE Humanizer outputs (Python 3 stdlib only)."
    )
    parser.add_argument("--input", help="Path to input/source text file.")
    parser.add_argument("--output", help="Path to model output text file.")
    parser.add_argument("--input-text", help="Literal input/source text.")
    parser.add_argument("--output-text", help="Literal model output text.")
    parser.add_argument("--json", action="store_true", help="Emit JSON instead of text summary.")
    parser.add_argument("--self-test", action="store_true", help="Run built-in unit assertions and exit.")
    args = parser.parse_args(argv)

    if args.self_test:
        return run_self_test()

    input_text = _read_arg_text(args.input, args.input_text, "input")
    output_text = _read_arg_text(args.output, args.output_text, "output")

    if output_text is None:
        if not sys.stdin.isatty():
            output_text = sys.stdin.read()
        else:
            parser.error("Provide --output, --output-text, stdin, or --self-test.")

    data = analyze(output_text, input_text)
    if args.json:
        print(json.dumps(data, indent=2, ensure_ascii=False))
    else:
        print(format_report(data))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
