#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

usage() {
  cat <<'EOF'
Usage: scripts/validate.sh [--help]

Run all repository and Agent Skills specification validation checks for ste-humanizer.
Uses only Bash and Python 3 standard library (zero external dependencies).
Prints per-check PASS/WARN/FAIL/SKIP status and exits 1 if any check fails.
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

if [[ $# -gt 0 ]]; then
  echo "ERROR: Unknown argument: $1" >&2
  usage >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: python3 is required." >&2
  exit 2
fi

export PYTHONDONTWRITEBYTECODE=1

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0
SKIP_COUNT=0

record_pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf 'PASS  %s\n' "$1"
}

record_warn() {
  WARN_COUNT=$((WARN_COUNT + 1))
  printf 'WARN  %s\n' "$1"
}

record_fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf 'FAIL  %s\n' "$1" >&2
}

record_skip() {
  SKIP_COUNT=$((SKIP_COUNT + 1))
  printf 'SKIP  %s\n' "$1"
}

echo "=== STE Humanizer Validation ==="
echo "Repo root: ${REPO_ROOT}"
echo

# 1. Platform sync check
if [[ -f "${REPO_ROOT}/scripts/sync-platforms.py" ]]; then
  if sync_out="$(python3 -B "${REPO_ROOT}/scripts/sync-platforms.py" --check --root "${REPO_ROOT}" 2>&1)"; then
    record_pass "Platform sync parity (sync-platforms.py --check)"
  else
    record_fail "Platform sync parity (sync-platforms.py --check)"
    printf '%s\n' "${sync_out}" | sed 's/^/      /' >&2
  fi
else
  record_fail "Platform sync script missing: scripts/sync-platforms.py"
fi

# 2. Syntax & executable checks for shell and python scripts
sh_failed=0
sh_checked=0
while IFS= read -r -d '' sh_file; do
  sh_checked=$((sh_checked + 1))
  rel_sh="${sh_file#"${REPO_ROOT}/"}"
  if ! bash -n "${sh_file}" 2>/dev/null; then
    record_fail "bash -n syntax error: ${rel_sh}"
    sh_failed=1
  fi
  if [[ ! -x "${sh_file}" ]]; then
    record_warn "Shell script not executable (+x): ${rel_sh}"
  fi
done < <(find "${REPO_ROOT}/scripts" -maxdepth 2 -type f -name '*.sh' -print0 2>/dev/null | sort -z)

if [[ "${sh_checked}" -eq 0 ]]; then
  record_fail "No .sh scripts found under scripts/"
elif [[ "${sh_failed}" -eq 0 ]]; then
  record_pass "Shell syntax check (bash -n on ${sh_checked} scripts)"
fi

py_status="$(
  python3 -B - "${REPO_ROOT}" <<'PY'
import os
import py_compile
import sys
import tempfile
from pathlib import Path

root = Path(sys.argv[1])
root_resolved = root.resolve()


def has_symlink_in_path(rel_path: Path) -> bool:
    cur = root_resolved
    for part in rel_path.parts:
        cur = cur / part
        if os.path.islink(cur):
            return True
        try:
            cur.resolve().relative_to(root_resolved)
        except ValueError:
            return True
    return False


py_files = []
for rel_base in (Path("scripts"), Path(".agents/skills/ste-humanizer/scripts")):
    if has_symlink_in_path(rel_base):
        print(f"FAIL:Symlink forbidden in Python script search path: {rel_base.as_posix()}")
        sys.exit(0)
    base = root / rel_base
    if base.exists():
        py_files.extend(p for p in base.rglob("*.py") if p.is_file() and not p.is_symlink())
py_files = sorted(py_files)
if not py_files:
    print("FAIL:no .py scripts found under scripts/")
    sys.exit(0)

errors = []
warnings = []
with tempfile.TemporaryDirectory() as td:
    for idx, pf in enumerate(py_files):
        rel = pf.relative_to(root).as_posix()
        cfile = Path(td) / f"mod_{idx}.pyc"
        try:
            py_compile.compile(str(pf), cfile=str(cfile), doraise=True)
        except py_compile.PyCompileError as exc:
            errors.append(f"{rel}: {exc.msg}")
        if not os.access(pf, os.X_OK):
            warnings.append(f"{rel} is not executable (+x)")

for w in warnings:
    print(f"WARN:{w}")
if errors:
    for e in errors:
        print(f"FAIL:{e}")
else:
    print(f"PASS:Python syntax check (py_compile on {len(py_files)} scripts)")
PY
)"
while IFS= read -r line; do
  case "${line}" in
    PASS:*) record_pass "${line#PASS:}" ;;
    WARN:*) record_warn "${line#WARN:}" ;;
    FAIL:*) record_fail "${line#FAIL:}" ;;
  esac
done <<< "${py_status}"

# 3. Python comprehensive validator (structure, symlinks, frontmatter, budgets, links, content, docs, CLAUDE.md, secrets, openai.yaml)
py_report="$(
  python3 -B - "${REPO_ROOT}" <<'PY'
import os
import re
import subprocess
import sys
import unicodedata
from pathlib import Path

root = Path(sys.argv[1])
root_resolved = root.resolve()
canon = root / ".agents" / "skills" / "ste-humanizer"
skill_dirs = [
    root / ".agents" / "skills" / "ste-humanizer",
    root / ".claude" / "skills" / "ste-humanizer",
    root / ".cursor" / "skills" / "ste-humanizer",
]

ALLOWED_FRONTMATTER_KEYS = {"name", "description", "license", "metadata"}
NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")

results = []


def emit(level: str, msg: str) -> None:
    results.append((level, msg.replace("\n", " | ")))


# --- A1 / C4: Zero symlinks & single exact-case SKILL.md across all 3 skill dirs ---
symlink_hits = []
nested_or_bad_case = []
canon_safe = True
for sdir in skill_dirs:
    rel_sdir = sdir.relative_to(root).as_posix()
    cur = root_resolved
    path_blocked = False
    for part in sdir.relative_to(root).parts:
        cur = cur / part
        rel_cur = cur.relative_to(root_resolved).as_posix()
        if os.path.islink(cur):
            symlink_hits.append(f"{rel_cur} (symlink in path)")
            path_blocked = True
            break
        try:
            cur.resolve().relative_to(root_resolved)
        except ValueError:
            symlink_hits.append(f"{rel_cur} (escapes repo root)")
            path_blocked = True
            break
    if path_blocked:
        if sdir == canon:
            canon_safe = False
        continue
    if not sdir.exists():
        continue
    for dirpath, dirnames, filenames in os.walk(sdir, followlinks=False):
        cur = Path(dirpath)
        for d in sorted(dirnames):
            dp = cur / d
            if dp.is_symlink():
                symlink_hits.append(dp.relative_to(root).as_posix())
        for f in sorted(filenames):
            fp = cur / f
            rel_f = fp.relative_to(root).as_posix()
            if fp.is_symlink():
                symlink_hits.append(rel_f)
            if f.lower() == "skill.md":
                if cur == sdir and f != "SKILL.md":
                    nested_or_bad_case.append(f"{rel_f} (wrong casing; must be exact SKILL.md)")
                elif cur != sdir:
                    nested_or_bad_case.append(f"{rel_f} (nested SKILL.md forbidden)")

if symlink_hits:
    emit("FAIL", f"Symlinks found in skill dirs: {', '.join(symlink_hits)}")
else:
    emit("PASS", "Zero symlinks across .agents/, .claude/, .cursor/ skill directories")

if nested_or_bad_case:
    emit("FAIL", f"Invalid SKILL.md casing/nesting: {', '.join(nested_or_bad_case)}")
else:
    emit("PASS", "No wrong-case or nested SKILL.md files")


# --- Minimal strict YAML frontmatter parser (stdlib only) ---
def strip_quotes(val: str) -> tuple[str, bool]:
    if val and val[0] in ('"', "'"):
        if len(val) < 2 or val[-1] != val[0]:
            raise ValueError(f"Unterminated quoted scalar: {val}")
        if val[0] == '"':
            inner = val[1:-1]
            # Validate and decode basic YAML double-quoted escapes safely.
            out = []
            i = 0
            while i < len(inner):
                ch = inner[i]
                if ch == "\\":
                    if i + 1 >= len(inner):
                        raise ValueError(f"Trailing backslash in double-quoted scalar: {val}")
                    nxt = inner[i + 1]
                    if nxt == '"':
                        out.append('"')
                    elif nxt == "\\":
                        out.append("\\")
                    elif nxt == "n":
                        out.append("\n")
                    elif nxt == "t":
                        out.append("\t")
                    elif nxt == "r":
                        out.append("\r")
                    else:
                        raise ValueError(f"Invalid escape '\\{nxt}' in double-quoted scalar: {val}")
                    i += 2
                else:
                    out.append(ch)
                    i += 1
            return "".join(out), True
        return val[1:-1].replace("''", "'"), True
    return val, False


def fold_block(lines: list[str], style: str) -> str:
    if not lines:
        return ""
    non_empty_indents = [len(ln) - len(ln.lstrip(" ")) for ln in lines if ln.strip()]
    indent = min(non_empty_indents) if non_empty_indents else 0
    stripped = [ln[indent:] if len(ln) >= indent else "" for ln in lines]
    kind = style[0]
    chomp = style[1:] if len(style) > 1 else ""
    if kind == "|":
        text = "\n".join(stripped)
    else:
        # Folded scalar: blank lines become newlines; consecutive content lines join with spaces.
        paragraphs = []
        buf = []
        for ln in stripped:
            if ln.strip() == "":
                if buf:
                    paragraphs.append(" ".join(buf))
                    buf = []
                paragraphs.append("")
            else:
                buf.append(ln.strip())
        if buf:
            paragraphs.append(" ".join(buf))
        text = "\n".join(paragraphs)
        text = re.sub(r"\n{2,}", "\n\n", text)
    if chomp == "-":
        return text.rstrip("\n")
    if chomp == "+":
        return text + "\n"
    return text.rstrip("\n") + "\n"


def parse_frontmatter(fm_text: str) -> tuple[dict, list[str], dict[str, tuple[str, bool]]]:
    """Parse SKILL.md YAML frontmatter strictly.

    Returns (mapping, errors, metadata_raw_quoted).
    """
    errors: list[str] = []
    data: dict = {}
    meta_raw: dict[str, tuple[str, bool]] = {}
    lines = fm_text.splitlines()
    i = 0
    while i < len(lines):
        raw_line = lines[i]
        if raw_line.strip() == "" or raw_line.lstrip().startswith("#"):
            i += 1
            continue
        if "\t" in raw_line[: len(raw_line) - len(raw_line.lstrip())]:
            errors.append(f"Tab indentation on line {i + 1}")
            i += 1
            continue
        if raw_line.startswith(" "):
            errors.append(f"Unexpected indentation at top level on line {i + 1}: {raw_line.strip()}")
            i += 1
            continue
        m = re.match(r"^([A-Za-z0-9_-]+):(?:\s*(.*))?$", raw_line)
        if not m:
            errors.append(f"Invalid YAML mapping line {i + 1}: {raw_line}")
            i += 1
            continue
        key = m.group(1)
        rest = (m.group(2) or "").rstrip()
        if key in data:
            errors.append(f"Duplicate top-level key: {key}")
            i += 1
            continue

        if rest in ("|", ">", "|-", ">-", "|+", ">+"):
            block_lines: list[str] = []
            i += 1
            while i < len(lines):
                nxt = lines[i]
                if nxt.strip() == "" or nxt.startswith(" "):
                    block_lines.append(nxt)
                    i += 1
                else:
                    break
            data[key] = fold_block(block_lines, rest).strip() if rest.startswith(">") else fold_block(block_lines, rest).rstrip("\n")
            continue

        if rest == "":
            # Expect nested mapping (used for metadata:).
            nested: dict = {}
            i += 1
            while i < len(lines):
                nxt = lines[i]
                if nxt.strip() == "" or nxt.lstrip().startswith("#"):
                    i += 1
                    continue
                if not nxt.startswith(" "):
                    break
                if "\t" in nxt[: len(nxt) - len(nxt.lstrip())]:
                    errors.append(f"Tab indentation inside {key} on line {i + 1}")
                    i += 1
                    continue
                nm = re.match(r"^\s+([A-Za-z0-9_.-]+):(?:\s*(.*))?$", nxt)
                if not nm:
                    errors.append(f"Invalid nested YAML line inside {key} on line {i + 1}: {nxt.strip()}")
                    i += 1
                    continue
                nk = nm.group(1)
                nv_raw = (nm.group(2) or "").strip()
                if nk in nested:
                    errors.append(f"Duplicate key inside {key}: {nk}")
                nv, was_quoted = strip_quotes(nv_raw)
                if not was_quoted and ": " in nv_raw:
                    errors.append(f"Unquoted colon inside {key}.{nk}")
                if not was_quoted and re.fullmatch(r"(?i)(true|false|yes|no|null|~|-?\d+(?:\.\d+)?)", nv_raw):
                    errors.append(f"Unquoted non-string YAML scalar for {key}.{nk}: {nv_raw!r} (quote as string)")
                nested[nk] = nv
                if key == "metadata":
                    meta_raw[nk] = (nv_raw, was_quoted)
                i += 1
            data[key] = nested
            continue

        # Scalar value
        val, was_quoted = strip_quotes(rest)
        if not was_quoted and ": " in rest:
            errors.append(f"Unquoted colon in scalar value for '{key}' (use quotes or block scalar)")
        data[key] = val
        i += 1

    return data, errors, meta_raw


# --- A1-A9 + B1-B4: Canonical SKILL.md validation ---
skill_md = canon / "SKILL.md"
skill_text = ""
fm_data: dict = {}
if not canon_safe:
    emit("FAIL", "Skipped canonical SKILL.md validation due to symlink in path")
elif not skill_md.exists() or not skill_md.is_file():
    emit("FAIL", "Canonical SKILL.md missing: .agents/skills/ste-humanizer/SKILL.md")
else:
    raw = skill_md.read_bytes()
    skill_errors = []
    if raw.startswith(b"\xef\xbb\xbf"):
        skill_errors.append("UTF-8 BOM present")
    if b"\r" in raw:
        skill_errors.append("CRLF line endings detected (must be LF)")
    try:
        skill_text = raw.decode("utf-8")
    except UnicodeDecodeError as exc:
        skill_errors.append(f"Invalid UTF-8: {exc}")

    if skill_text:
        if not skill_text.startswith("---\n"):
            skill_errors.append("Missing opening YAML frontmatter '---' at byte 0")
            body = ""
        else:
            fm_match = re.match(r"\A---\n(.*?)\n---(?:\n|\Z)", skill_text, flags=re.DOTALL)
            if not fm_match:
                skill_errors.append("Missing closing YAML frontmatter delimiter '---'")
                body = ""
            else:
                fm_raw = fm_match.group(1)
                body = skill_text[fm_match.end():]
                fm_data, parse_errs, meta_raw = parse_frontmatter(fm_raw)
                skill_errors.extend(parse_errs)

                # Strict 4-key allowlist
                extra_keys = sorted(set(fm_data.keys()) - ALLOWED_FRONTMATTER_KEYS)
                if extra_keys:
                    skill_errors.append(
                        f"Disallowed frontmatter keys (4-key allowlist {sorted(ALLOWED_FRONTMATTER_KEYS)}): {extra_keys}"
                    )

                # name validation
                name = fm_data.get("name")
                if not isinstance(name, str) or not name.strip():
                    skill_errors.append("Missing or empty required frontmatter field 'name'")
                else:
                    nfkc_name = unicodedata.normalize("NFKC", name)
                    nfkc_dir = unicodedata.normalize("NFKC", canon.name)
                    if not (1 <= len(nfkc_name) <= 64):
                        skill_errors.append(f"'name' length {len(nfkc_name)} outside 1..64")
                    if not NAME_RE.match(nfkc_name):
                        skill_errors.append(f"'name' {nfkc_name!r} fails regex ^[a-z0-9]+(-[a-z0-9]+)*$")
                    if nfkc_name != nfkc_dir:
                        skill_errors.append(f"'name' {nfkc_name!r} != dir name {nfkc_dir!r}")

                # description validation
                desc = fm_data.get("description")
                if not isinstance(desc, str) or not desc.strip():
                    skill_errors.append("Missing or empty required frontmatter field 'description'")
                else:
                    desc_s = desc.strip()
                    if not (1 <= len(desc_s) <= 1024):
                        skill_errors.append(f"'description' length {len(desc_s)} outside 1..1024")
                    if "<" in desc_s or ">" in desc_s:
                        skill_errors.append("'description' must not contain '<' or '>' (Codex compatibility)")
                    if not re.search(r"\buse\s+(this\s+skill|when|for)\b", desc_s, flags=re.IGNORECASE):
                        emit("WARN", "SKILL.md description may lack imperative trigger wording ('Use when...' / 'Use this skill...')")
                    meta_tok_est = (len(str(name or "")) + len(desc_s)) / 4.0
                    if meta_tok_est > 250:
                        emit("WARN", f"SKILL.md metadata startup est. {meta_tok_est:.0f} tokens (>250)")

                # license validation
                if "license" in fm_data:
                    lic = fm_data["license"]
                    if not isinstance(lic, str) or not lic.strip():
                        skill_errors.append("'license' must be a non-empty string")
                    else:
                        for token in ("LICENSE.txt", "LICENSE"):
                            if token in lic and not (root / token).exists() and not (canon / token).exists():
                                skill_errors.append(f"'license' references {token} but file not found")
                                break

                # metadata validation
                if "metadata" in fm_data:
                    meta = fm_data["metadata"]
                    if not isinstance(meta, dict):
                        skill_errors.append("'metadata' must be a mapping of string keys to string values")
                    else:
                        for mk, mv in meta.items():
                            if not isinstance(mk, str) or not mk.strip():
                                skill_errors.append(f"Invalid empty metadata key: {mk!r}")
                            if not isinstance(mv, str):
                                skill_errors.append(f"metadata.{mk} value must be a string, got {type(mv).__name__}")

                if not body.strip():
                    skill_errors.append("SKILL.md Markdown body is empty")

        # Budgets for SKILL.md
        line_count = len(skill_text.splitlines())
        byte_count = len(raw)
        word_count = len(skill_text.split())
        tok_est = len(skill_text) / 4.0

        if line_count >= 500:
            skill_errors.append(f"SKILL.md line count {line_count} >= 500 limit")
        elif line_count > 400:
            emit("WARN", f"SKILL.md line count {line_count} > 400 warning threshold")

        if byte_count >= 24000:
            skill_errors.append(f"SKILL.md byte size {byte_count} >= 24,000 limit")

        if word_count > 1400:
            emit("WARN", f"SKILL.md word count {word_count} > 1,400 target cap")

        if tok_est >= 5000:
            skill_errors.append(f"SKILL.md est. tokens {tok_est:.0f} >= 5,000 limit (chars/4)")
        elif tok_est > 4000:
            emit("WARN", f"SKILL.md est. tokens {tok_est:.0f} > 4,000 warning threshold")

    if skill_errors:
        emit("FAIL", f"SKILL.md validation: {'; '.join(skill_errors)}")
    else:
        emit(
            "PASS",
            f"SKILL.md frontmatter (4-key allowlist) & budgets ({line_count} lines, {byte_count} B, {word_count} words, ~{tok_est:.0f} tok)",
        )


# --- B5: references/ & examples/ budgets + total bundle cap ---
ref_ex_errors = []
ref_ex_files = []
for subdir_name in ("references", "examples"):
    sdir = canon / subdir_name
    if not canon_safe or not sdir.exists():
        continue
    for fp in sorted(sdir.rglob("*")):
        if not fp.is_file() or fp.is_symlink():
            continue
        ref_ex_files.append(fp)
        rel = fp.relative_to(canon).as_posix()
        raw = fp.read_bytes()
        if len(raw) == 0:
            ref_ex_errors.append(f"{rel}: empty file")
            continue
        try:
            txt = raw.decode("utf-8")
        except UnicodeDecodeError:
            ref_ex_errors.append(f"{rel}: invalid UTF-8")
            continue
        lines = len(txt.splitlines())
        if len(raw) >= 24000:
            ref_ex_errors.append(f"{rel}: {len(raw)} B >= 24,000 B limit")
        if lines >= 800:
            ref_ex_errors.append(f"{rel}: {lines} lines >= 800 line limit")
        if skill_text and rel not in skill_text:
            emit("WARN", f"Orphaned resource not referenced in SKILL.md: {rel}")

if not ref_ex_files:
    emit("FAIL", "No files found in .agents/skills/ste-humanizer/references/ or examples/")
elif ref_ex_errors:
    emit("FAIL", f"Resource budgets (references/ & examples/): {'; '.join(ref_ex_errors)}")
else:
    emit("PASS", f"Resource budgets (<24,000 B & <800 lines) on {len(ref_ex_files)} files")

# Total bundle size (<2 MiB, <100 files for Antigravity Remote Agents)
if canon_safe and canon.exists() and not canon.is_symlink():
    bundle_files = [p for p in canon.rglob("*") if p.is_file() and not p.is_symlink()]
    bundle_bytes = sum(p.stat().st_size for p in bundle_files)
    if len(bundle_files) >= 100 or bundle_bytes >= 2 * 1024 * 1024:
        emit("FAIL", f"Bundle exceeds Remote Agents cap: {len(bundle_files)} files, {bundle_bytes} B (max <100 files, <2 MiB)")
    else:
        emit("PASS", f"Total bundle cap ({len(bundle_files)} files, {bundle_bytes} B)")


# --- Optional agents/openai.yaml validation ---
openai_yaml = canon / "agents" / "openai.yaml"
if canon_safe and openai_yaml.exists() and openai_yaml.is_file():
    oy_errs = []
    oy_text = openai_yaml.read_text(encoding="utf-8")
    for idx, ln in enumerate(oy_text.splitlines(), 1):
        s = ln.strip()
        if not s or s.startswith("#"):
            continue
        m = re.match(r'^([A-Za-z0-9_]+):(?:\s*(.*))?$', s)
        if not m:
            oy_errs.append(f"line {idx}: unquoted key or invalid syntax")
            continue
        k, v = m.group(1), (m.group(2) or "").strip()
        if v and not ((v.startswith('"') and v.endswith('"')) or (v.startswith("'") and v.endswith("'"))):
            oy_errs.append(f"line {idx}: value for '{k}' must be quoted")
    sd_m = re.search(r'^\s*short_description:\s*["\'](.*)["\']\s*$', oy_text, flags=re.MULTILINE)
    if sd_m:
        sdl = len(sd_m.group(1))
        if not (25 <= sdl <= 64):
            oy_errs.append(f"short_description length {sdl} outside 25..64")
    dp_m = re.search(r'^\s*default_prompt:\s*["\'](.*)["\']\s*$', oy_text, flags=re.MULTILINE)
    if dp_m and "$ste-humanizer" not in dp_m.group(1):
        oy_errs.append("default_prompt must mention $ste-humanizer")
    if oy_errs:
        emit("FAIL", f"agents/openai.yaml: {'; '.join(oy_errs)}")
    else:
        emit("PASS", "agents/openai.yaml schema checks")


# --- Category C: Relative Markdown link integrity ---
def strip_code(md: str) -> str:
    # Remove fenced code blocks, preserving line count roughly for reporting.
    out = re.sub(r"```.*?```", "", md, flags=re.DOTALL)
    out = re.sub(r"~~~.*?~~~", "", out, flags=re.DOTALL)
    out = re.sub(r"`[^`\n]+`", "", out)
    return out


link_errors = []
md_files = sorted(canon.rglob("*.md")) if canon_safe and canon.exists() else []
link_re = re.compile(r"!?\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
for mf in md_files:
    if mf.is_symlink():
        continue
    rel_mf = mf.relative_to(canon).as_posix()
    text = strip_code(mf.read_text(encoding="utf-8", errors="replace"))
    for target in link_re.findall(text):
        lower = target.lower()
        if lower.startswith(("http://", "https://", "mailto:", "#")):
            continue
        path_part = target.split("#", 1)[0]
        if not path_part:
            continue
        if (
            path_part.startswith(("/", "~/", "file://"))
            or re.match(r"^[A-Za-z]:[\\/]", path_part)
        ):
            link_errors.append(f"{rel_mf}: forbidden non-relative link '{target}'")
            continue

        cand_from_file = (mf.parent / path_part).resolve()
        cand_from_root = (canon / path_part).resolve()
        canon_resolved = canon.resolve()

        def inside_canon(p: Path) -> bool:
            try:
                p.relative_to(canon_resolved)
                return True
            except ValueError:
                return False

        if cand_from_file.exists() and inside_canon(cand_from_file):
            continue
        if (
            mf.parent != canon
            and not path_part.startswith("../")
            and cand_from_root.exists()
            and inside_canon(cand_from_root)
        ):
            continue
        if not inside_canon(cand_from_file):
            link_errors.append(f"{rel_mf}: link escapes skill root '{target}'")
        else:
            link_errors.append(f"{rel_mf}: broken relative link '{target}'")

if not md_files:
    emit("FAIL", "No Markdown files found inside canonical skill directory")
elif link_errors:
    emit("FAIL", f"Internal Markdown links: {'; '.join(link_errors)}")
else:
    emit("PASS", f"Internal Markdown links resolved ({len(md_files)} files checked)")


# --- Content completeness: 26 Humanizer patterns & 8 priority levels ---
hum_ref = canon / "references" / "humanizer-patterns.md"
if not canon_safe or not hum_ref.exists():
    emit("FAIL", "Missing references/humanizer-patterns.md (cannot verify 26 patterns)")
else:
    htxt = hum_ref.read_text(encoding="utf-8", errors="replace")
    missing_patterns = [
        n for n in range(1, 27) if not re.search(rf"^#{{3,4}}\s+{n}\.\s+", htxt, flags=re.MULTILINE)
    ]
    if missing_patterns:
        emit("FAIL", f"Missing Humanizer patterns in references/humanizer-patterns.md: {missing_patterns}")
    else:
        emit("PASS", "All 26 Humanizer patterns (### 1..26) present in references/humanizer-patterns.md")

PRIORITY_LEVELS = (
    (1, "factual and technical accuracy"),
    (2, "intended meaning"),
    (3, "necessary uncertainty and qualifications"),
    (4, "user instructions"),
    (5, "selected writing mode"),
    (6, "asd-ste100 guidance"),
    (7, "humanizer recommendations"),
    (8, "stylistic preferences"),
)

for label, fpath in (
    ("references/conflict-resolution.md", canon / "references" / "conflict-resolution.md"),
    ("SKILL.md", skill_md),
):
    if not canon_safe or not fpath.exists():
        emit("FAIL", f"Missing {label} (cannot verify 8 priority levels)")
        continue
    low = fpath.read_text(encoding="utf-8", errors="replace").lower()
    missing_lvls = [f"L{num} ({phrase})" for num, phrase in PRIORITY_LEVELS if phrase not in low]
    if missing_lvls:
        emit("FAIL", f"Missing priority levels in {label}: {', '.join(missing_lvls)}")
    else:
        emit("PASS", f"All 8 priority levels present in {label}")


# --- Required repository documentation files ---
required_docs = ["LICENSE", "THIRD-PARTY-NOTICES.md", "UPSTREAM.md", "README.md", "CHANGELOG.md"]
missing_docs = [d for d in required_docs if not (root / d).is_file() or (root / d).stat().st_size == 0]
if missing_docs:
    emit("FAIL", f"Missing or empty required repo files: {', '.join(missing_docs)}")
else:
    emit("PASS", f"Required repo files present ({', '.join(required_docs)})")


# --- CLAUDE.md @AGENTS.md import check ---
claude_md = root / "CLAUDE.md"
if not claude_md.is_file():
    emit("FAIL", "CLAUDE.md missing")
else:
    ctxt = claude_md.read_text(encoding="utf-8", errors="replace")
    if re.search(r"^@AGENTS\.md\s*$", ctxt, flags=re.MULTILINE):
        emit("PASS", "CLAUDE.md imports @AGENTS.md")
    else:
        emit("FAIL", "CLAUDE.md must contain a standalone '@AGENTS.md' import line (DR-04 / INT-02)")


# --- Version consistency check (E2) ---
changelog = root / "CHANGELOG.md"
meta_ver = None
if isinstance(fm_data.get("metadata"), dict):
    meta_ver = fm_data["metadata"].get("version")
if isinstance(meta_ver, str) and meta_ver and changelog.is_file():
    cl_txt = changelog.read_text(encoding="utf-8", errors="replace")
    if re.search(rf"^##\s+\[?{re.escape(meta_ver)}\]?(?:\s|$)", cl_txt, flags=re.MULTILINE):
        emit("PASS", f"Version parity: metadata.version={meta_ver} matches CHANGELOG.md")
    else:
        emit("WARN", f"metadata.version={meta_ver} not found as '## [{meta_ver}]' or '## {meta_ver}' heading in CHANGELOG.md")


# --- Secret scan across tracked (+ non-ignored untracked) files ---
SECRET_PATTERNS = [
    ("OpenAI API key", re.compile(r"\bsk-(?:proj-|live-)?[A-Za-z0-9_-]{24,}\b")),
    ("Anthropic API key", re.compile(r"\bsk-ant-[A-Za-z0-9_-]{20,}\b")),
    ("GitHub token", re.compile(r"\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b")),
    ("AWS access key ID", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("Google API key", re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b")),
    ("Slack token", re.compile(r"\bxox[baprs]-[0-9A-Za-z-]{16,}\b")),
    ("Firecrawl API key", re.compile(r"\bfc-[0-9a-fA-F]{24,}\b")),
    ("Vercel token", re.compile(r"\bvcp_[A-Za-z0-9_-]{20,}\b")),
    ("Hugging Face token", re.compile(r"\bhf_[A-Za-z0-9]{20,}\b")),
    ("Stripe API key", re.compile(r"\b(?:sk|pk)_(?:live|test)_[A-Za-z0-9_-]{16,}\b")),
    ("JWT token", re.compile(r"\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}(?:\.[A-Za-z0-9_-]+)?\b")),
    ("Private key block", re.compile(r"-----BEGIN (?:RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY-----")),
]

try:
    proc = subprocess.run(
        ["git", "-C", str(root), "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
        capture_output=True,
        check=True,
    )
    tracked_paths = [p.decode("utf-8", errors="ignore") for p in proc.stdout.split(b"\x00") if p]
except (OSError, subprocess.CalledProcessError):
    tracked_paths = [
        p.relative_to(root).as_posix()
        for p in root.rglob("*")
        if p.is_file() and ".git" not in p.parts
    ]

secret_hits = []
for rel in tracked_paths:
    fp = root / rel
    if not fp.is_file() or fp.is_symlink():
        continue
    try:
        fp.resolve().relative_to(root_resolved)
    except ValueError:
        continue
    if fp.stat().st_size > 2 * 1024 * 1024:
        continue
    raw = fp.read_bytes()
    if b"\x00" in raw[:4096]:
        continue
    text = raw.decode("utf-8", errors="ignore")
    for lineno, line in enumerate(text.splitlines(), 1):
        for rule_name, regex in SECRET_PATTERNS:
            if regex.search(line):
                # Never print the matched secret value!
                secret_hits.append(f"{rel}:{lineno} ({rule_name})")

if secret_hits:
    emit("FAIL", f"Potential secrets detected: {', '.join(secret_hits)}")
else:
    emit("PASS", f"Secret scan clean ({len(tracked_paths)} files scanned)")

for lvl, msg in results:
    print(f"{lvl}\t{msg}")
PY
)"

while IFS=$'\t' read -r lvl msg; do
  case "${lvl}" in
    PASS) record_pass "${msg}" ;;
    WARN) record_warn "${msg}" ;;
    FAIL) record_fail "${msg}" ;;
    SKIP) record_skip "${msg}" ;;
  esac
done <<< "${py_report}"

# 4. Optional reference validator (skills-ref)
if command -v skills-ref >/dev/null 2>&1; then
  if sr_out="$(skills-ref validate "${REPO_ROOT}/.agents/skills/ste-humanizer" 2>&1)"; then
    record_pass "Reference validator (skills-ref validate)"
  else
    record_fail "Reference validator (skills-ref validate)"
    printf '%s\n' "${sr_out}" | sed 's/^/      /' >&2
  fi
else
  record_skip "skills-ref validate (skills-ref CLI not installed)"
fi

echo
echo "Summary: PASS=${PASS_COUNT} WARN=${WARN_COUNT} FAIL=${FAIL_COUNT} SKIP=${SKIP_COUNT}"
if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  exit 1
fi
exit 0
