#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SKILL_NAME="ste-humanizer"
CANONICAL_SRC="${REPO_ROOT}/.agents/skills/${SKILL_NAME}"

PLATFORM=""
SCOPE="project"
TARGET=""
UPDATE=0
UNINSTALL=0
DRY_RUN=0
ASSUME_YES=0

usage() {
  cat <<'EOF'
Usage: scripts/install.sh --platform <codex|antigravity|claude|cursor|all> [options]

Install, update, or uninstall the ste-humanizer skill using regular file copies (no symlinks).

Options:
  --platform <name>   Target platform: codex, antigravity, claude, cursor, or all (required)
  --scope <scope>     Install scope: project (default) or user
  --target <dir>      Explicit project root directory (project scope only; default: $PWD)
  --update            Replace an existing ste-humanizer/ install (backs up previous copy)
  --uninstall         Remove only ste-humanizer/ from the target skill directory
  --dry-run           Show planned actions without modifying any files
  --yes               Skip interactive confirmation prompts (safe for automation)
  --help, -h          Show this help message and exit 0

Notes:
  - Copies real files only (zero symlinks) and verifies SHA-256 digests after install.
  - Never touches unrelated files or sibling skills outside ste-humanizer/.
  - Codex user installs target ~/.agents/skills/ste-humanizer/ (not ~/.codex/skills/).
  - Cursor project installs should keep one copy only (.cursor/skills/ste-humanizer/ or .agents/skills/ste-humanizer/).
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --platform)
      [[ $# -ge 2 ]] || { echo "ERROR: --platform requires a value." >&2; exit 2; }
      PLATFORM="$2"
      shift 2
      ;;
    --scope)
      [[ $# -ge 2 ]] || { echo "ERROR: --scope requires a value." >&2; exit 2; }
      SCOPE="$2"
      shift 2
      ;;
    --target)
      [[ $# -ge 2 ]] || { echo "ERROR: --target requires a value." >&2; exit 2; }
      TARGET="$2"
      shift 2
      ;;
    --update)
      UPDATE=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --yes|-y)
      ASSUME_YES=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "${PLATFORM}" in
  codex|antigravity|claude|cursor|all) ;;
  "")
    echo "ERROR: --platform is required." >&2
    usage >&2
    exit 2
    ;;
  *)
    echo "ERROR: Invalid --platform '${PLATFORM}'. Expected: codex, antigravity, claude, cursor, or all." >&2
    exit 2
    ;;
esac

case "${SCOPE}" in
  project|user) ;;
  *)
    echo "ERROR: Invalid --scope '${SCOPE}'. Expected: project or user." >&2
    exit 2
    ;;
esac

if [[ "${UPDATE}" -eq 1 && "${UNINSTALL}" -eq 1 ]]; then
  echo "ERROR: --update and --uninstall cannot be used together." >&2
  exit 2
fi

if [[ "${SCOPE}" == "user" && -n "${TARGET}" ]]; then
  echo "ERROR: --target applies only to --scope project (for user scope, set HOME)." >&2
  exit 2
fi

if [[ "${SCOPE}" == "project" ]]; then
  if [[ -z "${TARGET}" ]]; then
    BASE_DIR="$(pwd -P)"
  else
    if [[ ! -d "${TARGET}" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        BASE_DIR="${TARGET%/}"
      else
        echo "ERROR: Target project directory does not exist: ${TARGET}" >&2
        exit 1
      fi
    else
      BASE_DIR="$(cd "${TARGET}" && pwd -P)"
    fi
  fi
else
  BASE_DIR="${HOME%/}"
  if [[ -z "${BASE_DIR}" ]]; then
    echo "ERROR: HOME is not set." >&2
    exit 1
  fi
fi

# Portable SHA-256 helper (Linux / macOS).
compute_sha256() {
  local file="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -- "${file}" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -- "${file}" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 -- "${file}" | awk '{print $NF}'
  else
    echo "ERROR: No SHA-256 tool found (sha256sum, shasum, or openssl)." >&2
    return 1
  fi
}

real_path_safe() {
  local p="$1"
  if command -v python3 >/dev/null 2>&1; then
    python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$p"
  elif [[ -d "$p" ]]; then
    (cd "$p" && pwd -P)
  else
    local dir base
    dir="$(dirname "$p")"
    base="$(basename "$p")"
    if [[ -d "$dir" ]]; then
      echo "$(cd "$dir" && pwd -P)/${base}"
    else
      echo "$p"
    fi
  fi
}

# Build sorted manifest "<sha256>  <relpath>" for a directory.
build_manifest() {
  local root="$1"
  local rel file hash
  (
    cd "${root}"
    find . -type f | sort | while IFS= read -r rel; do
      rel="${rel#./}"
      hash="$(compute_sha256 "${rel}")"
      printf '%s  %s\n' "${hash}" "${rel}"
    done
  )
}

check_no_symlinks() {
  local root="$1"
  if [[ -L "${root}" ]]; then
    echo "ERROR: Symlink directory is forbidden: ${root}" >&2
    return 1
  fi
  local found
  found="$(find "${root}" -type l 2>/dev/null || true)"
  if [[ -n "${found}" ]]; then
    echo "ERROR: Symlinks found inside ${root}:" >&2
    printf '%s\n' "${found}" | sed 's/^/  - /' >&2
    return 1
  fi
}

check_no_path_symlinks() {
  local base="$1"
  local dest="$2"
  local base_norm="${base%/}"
  if [[ -z "${base_norm}" ]]; then
    base_norm="/"
  fi
  local rel
  if [[ "${base_norm}" == "/" ]]; then
    rel="${dest#/}"
  elif [[ "${dest}" == "${base_norm}/"* ]]; then
    rel="${dest#"${base_norm}/"}"
  else
    echo "ERROR: Destination escapes base root (${base_norm}): ${dest}" >&2
    return 1
  fi
  local cur="${base_norm}"
  local part
  local -a parts=()
  IFS='/' read -r -a parts <<< "${rel}"
  for part in "${parts[@]}"; do
    [[ -z "${part}" || "${part}" == "." ]] && continue
    if [[ "${part}" == ".." ]]; then
      echo "ERROR: Refusing parent traversal in destination path: ${dest}" >&2
      return 1
    fi
    if [[ "${cur}" == "/" ]]; then
      cur="/${part}"
    else
      cur="${cur}/${part}"
    fi
    if [[ -L "${cur}" ]]; then
      echo "ERROR: Refusing to follow symlink path component: ${cur}" >&2
      return 1
    fi
  done
  local dest_real
  dest_real="$(real_path_safe "${dest}")"
  if [[ "${base_norm}" != "/" && "${dest_real}" != "${base_norm}/"* ]]; then
    echo "ERROR: Resolved destination escapes base root (${base_norm}): ${dest} -> ${dest_real}" >&2
    return 1
  fi
}

BASE_DIR="$(real_path_safe "${BASE_DIR}")"
if [[ "${BASE_DIR}" != "/" ]]; then
  BASE_DIR="${BASE_DIR%/}"
fi

# Emit platform-specific warnings from compatibility.md (DR-02).
if [[ "${PLATFORM}" == "cursor" || "${PLATFORM}" == "all" ]]; then
  if [[ "${SCOPE}" == "project" ]]; then
    echo "WARNING: Cursor Agents Window scans .agents/skills/, .cursor/skills/, .claude/skills/, and .codex/skills/ simultaneously." >&2
    echo "WARNING: For Cursor project installs, install ONE copy only (.cursor/skills/${SKILL_NAME}/ or .agents/skills/${SKILL_NAME}/) to avoid duplicate entries." >&2
  fi
fi

if [[ "${PLATFORM}" == "codex" || "${PLATFORM}" == "all" ]]; then
  if [[ "${SCOPE}" == "user" ]]; then
    echo "WARNING: Codex user installs must use ~/.agents/skills/${SKILL_NAME}/ (NOT ~/.codex/skills/). Installing in both causes duplicate entries (#44172)." >&2
  fi
fi

if [[ "${PLATFORM}" == "antigravity" && "${SCOPE}" == "user" ]]; then
  echo "NOTE: Installing to ~/.gemini/config/skills/${SKILL_NAME}/ (primary for Antigravity App + CLI + IDE). For cross-tool sharing with Codex, use --platform codex --scope user (~/.agents/skills/${SKILL_NAME}/)." >&2
fi

# Collect deduplicated destination paths.
DESTS=()
add_dest() {
  local candidate="$1"
  local existing
  for existing in "${DESTS[@]:-}"; do
    if [[ "${existing}" == "${candidate}" ]]; then
      return 0
    fi
  done
  DESTS+=("${candidate}")
}

if [[ "${SCOPE}" == "project" ]]; then
  case "${PLATFORM}" in
    codex|antigravity) add_dest "${BASE_DIR}/.agents/skills/${SKILL_NAME}" ;;
    claude)            add_dest "${BASE_DIR}/.claude/skills/${SKILL_NAME}" ;;
    cursor)            add_dest "${BASE_DIR}/.cursor/skills/${SKILL_NAME}" ;;
    all)
      add_dest "${BASE_DIR}/.agents/skills/${SKILL_NAME}"
      add_dest "${BASE_DIR}/.claude/skills/${SKILL_NAME}"
      add_dest "${BASE_DIR}/.cursor/skills/${SKILL_NAME}"
      ;;
  esac
else
  case "${PLATFORM}" in
    codex)       add_dest "${BASE_DIR}/.agents/skills/${SKILL_NAME}" ;;
    antigravity) add_dest "${BASE_DIR}/.gemini/config/skills/${SKILL_NAME}" ;;
    claude)      add_dest "${BASE_DIR}/.claude/skills/${SKILL_NAME}" ;;
    cursor)      add_dest "${BASE_DIR}/.cursor/skills/${SKILL_NAME}" ;;
    all)
      add_dest "${BASE_DIR}/.agents/skills/${SKILL_NAME}"
      add_dest "${BASE_DIR}/.gemini/config/skills/${SKILL_NAME}"
      add_dest "${BASE_DIR}/.claude/skills/${SKILL_NAME}"
      add_dest "${BASE_DIR}/.cursor/skills/${SKILL_NAME}"
      ;;
  esac
fi

for dest in "${DESTS[@]}"; do
  check_no_path_symlinks "${BASE_DIR}" "${dest}" || exit 1
done

confirm_action() {
  local prompt="$1"
  if [[ "${ASSUME_YES}" -eq 1 ]]; then
    return 0
  fi
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    return 0
  fi
  if [[ ! -t 0 ]]; then
    echo "ERROR: Confirmation required in non-interactive mode. Re-run with --yes (or --update for installs)." >&2
    return 1
  fi
  local reply
  printf '%s [y/N]: ' "${prompt}"
  read -r reply
  case "${reply}" in
    y|Y|yes|YES) return 0 ;;
    *)
      echo "Aborted by user."
      return 1
      ;;
  esac
}

CANON_REAL="$(real_path_safe "${CANONICAL_SRC}")"

if [[ "${UNINSTALL}" -eq 1 ]]; then
  for dest in "${DESTS[@]}"; do
    dest_real="$(real_path_safe "${dest}")"
    if [[ "${dest_real}" == "${CANON_REAL}" ]]; then
      echo "ERROR: Refusing to uninstall canonical source directory: ${dest}" >&2
      exit 1
    fi
    if [[ -L "${dest}" ]]; then
      echo "ERROR: Refusing to recursively uninstall symlink target: ${dest}" >&2
      exit 1
    fi
    if [[ ! -e "${dest}" ]]; then
      echo "OK: Not installed (nothing to remove): ${dest}"
      continue
    fi
    if [[ ! -d "${dest}" ]]; then
      echo "ERROR: Destination exists and is not a directory: ${dest}" >&2
      exit 1
    fi
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Would remove directory: ${dest}"
      continue
    fi
    confirm_action "Remove ${dest}?" || exit 1
    rm -rf -- "${dest}"
    echo "OK: Uninstalled ${dest}"
  done
  exit 0
fi

# Validate canonical source before installing or updating.
check_no_path_symlinks "${REPO_ROOT}" "${CANONICAL_SRC}"
if [[ ! -d "${CANONICAL_SRC}" ]]; then
  echo "ERROR: Canonical skill source directory not found: ${CANONICAL_SRC}" >&2
  exit 1
fi
check_no_symlinks "${CANONICAL_SRC}"
SRC_MANIFEST="$(build_manifest "${CANONICAL_SRC}")"
if [[ -z "${SRC_MANIFEST}" ]]; then
  echo "ERROR: Canonical skill source directory is empty: ${CANONICAL_SRC}" >&2
  exit 1
fi

BACKUP_ROOT=""

for dest in "${DESTS[@]}"; do
  dest_real="$(real_path_safe "${dest}")"
  if [[ "${dest_real}" == "${CANON_REAL}" ]]; then
    echo "OK: Skipping canonical source directory (already in place): ${dest}"
    continue
  fi

  if [[ -L "${dest}" ]]; then
    echo "ERROR: Destination is a symlink (symlinks are forbidden): ${dest}" >&2
    exit 1
  fi

  parent_dir="$(dirname "${dest}")"

  if [[ -e "${dest}" ]]; then
    if [[ ! -d "${dest}" ]]; then
      echo "ERROR: Destination exists and is not a directory: ${dest}" >&2
      exit 1
    fi

    # Check if existing copy already matches canonical SHA-256 manifest.
    if check_no_symlinks "${dest}" >/dev/null 2>&1; then
      existing_manifest="$(build_manifest "${dest}")"
      if [[ "${existing_manifest}" == "${SRC_MANIFEST}" ]]; then
        echo "OK: Already up to date (SHA-256 verified): ${dest}"
        continue
      fi
    fi

    if [[ "${UPDATE}" -ne 1 && "${ASSUME_YES}" -ne 1 ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] Existing install differs at ${dest}; pass --update or --yes to replace (with backup)."
        continue
      fi
      confirm_action "Existing install found at ${dest}. Back up and replace it?" || exit 1
    fi

    slug="$(printf '%s' "${dest}" | tr '/: ' '___' | sed 's/^_*//')"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Would back up existing ${dest} -> ${TMPDIR:-/tmp}/ste-humanizer-backup.XXXXXXXX/${slug}/${SKILL_NAME}"
      echo "[DRY-RUN] Would replace ${dest} from ${CANONICAL_SRC} (regular file copies)"
      continue
    fi

    if [[ -z "${BACKUP_ROOT}" ]]; then
      BACKUP_ROOT="$(umask 077 && mktemp -d "${TMPDIR:-/tmp}/ste-humanizer-backup.XXXXXXXX")"
      chmod 700 -- "${BACKUP_ROOT}"
    fi
    backup_dir="${BACKUP_ROOT}/${slug}/${SKILL_NAME}"
    (umask 077 && mkdir -p "$(dirname "${backup_dir}")")
    cp -RPp -- "${dest}" "${backup_dir}"
    echo "Backup saved: ${backup_dir}"
    rm -rf -- "${dest}"
  else
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Would create ${parent_dir} and copy ${CANONICAL_SRC} -> ${dest} (regular file copies)"
      continue
    fi
  fi

  mkdir -p "${parent_dir}"
  mkdir -p "${dest}"

  # Copy regular files only (no symlinks), preserving permissions/timestamps.
  (
    cd "${CANONICAL_SRC}"
    find . -type d | sort | while IFS= read -r reldir; do
      reldir="${reldir#./}"
      [[ -z "${reldir}" ]] && continue
      mkdir -p "${dest}/${reldir}"
    done
    find . -type f | sort | while IFS= read -r relfile; do
      relfile="${relfile#./}"
      cp -p -- "${relfile}" "${dest}/${relfile}"
    done
  )

  # Verify zero symlinks and exact SHA-256 parity.
  check_no_symlinks "${dest}"
  DST_MANIFEST="$(build_manifest "${dest}")"
  if [[ "${DST_MANIFEST}" != "${SRC_MANIFEST}" ]]; then
    echo "ERROR: SHA-256 verification failed after copying to ${dest}" >&2
    exit 1
  fi

  file_count="$(printf '%s\n' "${DST_MANIFEST}" | wc -l | tr -d ' ')"
  echo "OK: Installed ${dest} (${file_count} files, SHA-256 verified)"
done
