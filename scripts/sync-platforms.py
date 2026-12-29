#!/usr/bin/env python3
"""Synchronize the canonical ste-humanizer skill to generated platform mirrors.

Canonical source:
  .agents/skills/ste-humanizer/

Generated mirror targets (regular file copies, zero symlinks):
  .claude/skills/ste-humanizer/
  .cursor/skills/ste-humanizer/

No .codex/skills/ mirror is generated because Codex reads .agents/skills/ natively.
Zero external dependencies (Python 3 standard library only).
"""

from __future__ import annotations

import argparse
import hashlib
import os
import shutil
import sys
from pathlib import Path

CANONICAL_REL = Path(".agents/skills/ste-humanizer")
TARGET_RELS = (
    Path(".claude/skills/ste-humanizer"),
    Path(".cursor/skills/ste-humanizer"),
)


def find_path_symlink(root: Path, rel_path: Path) -> str | None:
    root_resolved = root.resolve()
    cur = root_resolved
    for part in rel_path.parts:
        cur = cur / part
        if os.path.islink(cur):
            return cur.relative_to(root_resolved).as_posix()
        try:
            cur.resolve().relative_to(root_resolved)
        except ValueError:
            return cur.relative_to(root_resolved).as_posix()
    return None


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def scan_tree(root: Path) -> tuple[dict[str, str], list[str], list[str]]:
    """Return (files_sha256, symlinks, empty_dirs) relative to root (POSIX paths)."""
    files: dict[str, str] = {}
    symlinks: list[str] = []
    empty_dirs: list[str] = []

    if root.is_symlink():
        symlinks.append(".")
        return files, symlinks, empty_dirs

    if not root.exists():
        return files, symlinks, empty_dirs

    def _raise_walk_error(exc: OSError) -> None:
        raise exc

    for dirpath, dirnames, filenames in os.walk(root, followlinks=False, onerror=_raise_walk_error):
        current = Path(dirpath)
        rel_dir = current.relative_to(root)

        # Detect symlinked directories and do not descend into them.
        kept_dirs: list[str] = []
        for d in sorted(dirnames):
            dp = current / d
            if dp.is_symlink():
                symlinks.append((rel_dir / d).as_posix() + "/")
            else:
                kept_dirs.append(d)
        dirnames[:] = kept_dirs

        for f in sorted(filenames):
            fp = current / f
            rel = (rel_dir / f).as_posix()
            if fp.is_symlink():
                symlinks.append(rel)
            elif fp.is_file():
                files[rel] = sha256_file(fp)

        if current != root and not kept_dirs and not filenames:
            empty_dirs.append(rel_dir.as_posix())

    return files, symlinks, empty_dirs


def compare_target(
    canonical_files: dict[str, str], target_dir: Path
) -> tuple[list[str], list[str], list[str], list[str]]:
    """Compare target_dir against canonical_files.

    Returns (missing, extra, modified, symlinks).
    """
    if target_dir.is_symlink():
        return sorted(canonical_files.keys()), [], [], ["."]

    if not target_dir.exists():
        return sorted(canonical_files.keys()), [], [], []

    target_files, target_symlinks, _ = scan_tree(target_dir)
    canon_keys = set(canonical_files.keys())
    target_keys = set(target_files.keys())

    missing = sorted(canon_keys - target_keys)
    extra = sorted(target_keys - canon_keys)
    modified = sorted(
        k for k in (canon_keys & target_keys) if canonical_files[k] != target_files[k]
    )
    return missing, extra, modified, sorted(target_symlinks)


def remove_empty_dirs(target_dir: Path) -> None:
    if not target_dir.exists() or target_dir.is_symlink():
        return
    for dirpath, dirnames, filenames in os.walk(target_dir, topdown=False, followlinks=False):
        current = Path(dirpath)
        if current == target_dir:
            continue
        try:
            if not any(current.iterdir()):
                current.rmdir()
        except OSError:
            pass


def _clear_path_conflicts(target_dir: Path, rel: str) -> None:
    """Remove file/dir type collisions along ancestor paths and at destination."""
    dst = target_dir / rel
    rel_parts = Path(rel).parts
    cur = target_dir
    for part in rel_parts[:-1]:
        cur = cur / part
        if cur.is_symlink() or (cur.exists() and not cur.is_dir()):
            cur.unlink()
    if dst.is_symlink():
        dst.unlink()
    elif dst.is_dir():
        shutil.rmtree(dst)


def _copy_replacing(src: Path, dst: Path) -> None:
    """Copy src to dst using a temp file + os.replace so hard links are never mutated."""
    import tempfile

    dst.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(prefix=".sync-tmp-", dir=str(dst.parent))
    os.close(fd)
    tmp_path = Path(tmp_name)
    try:
        shutil.copy2(src, tmp_path, follow_symlinks=False)
        os.replace(tmp_path, dst)
    except Exception:
        if tmp_path.exists():
            tmp_path.unlink()
        raise


def sync_target(canonical_dir: Path, canonical_files: dict[str, str], target_dir: Path, dry_run: bool) -> dict[str, int]:
    counts = {"copied": 0, "updated": 0, "removed": 0, "unlinked_symlinks": 0}

    if target_dir.is_symlink():
        print(f"  [UNLINK] symlink target root: {target_dir}")
        counts["unlinked_symlinks"] += 1
        if not dry_run:
            target_dir.unlink()

    if not dry_run:
        target_dir.mkdir(parents=True, exist_ok=True)

    missing, extra, modified, symlinks = compare_target(canonical_files, target_dir)

    # Remove symlinked entries inside target first (never follow them).
    for sym in symlinks:
        if sym == ".":
            continue
        sym_path = target_dir / sym.rstrip("/")
        print(f"  [UNLINK] symlink in target: {sym_path}")
        counts["unlinked_symlinks"] += 1
        if not dry_run and sym_path.is_symlink():
            sym_path.unlink()

    # Remove stale files before copying so file-to-dir / dir-to-file collisions clear cleanly.
    for rel in extra:
        dst = target_dir / rel
        print(f"  [DELETE] {rel}")
        counts["removed"] += 1
        if not dry_run and (dst.exists() or dst.is_symlink()):
            dst.unlink()

    # Copy missing and modified files as real regular files (never mutating hard links).
    for rel in missing:
        src = canonical_dir / rel
        dst = target_dir / rel
        print(f"  [COPY]   {rel}")
        counts["copied"] += 1
        if not dry_run:
            _clear_path_conflicts(target_dir, rel)
            _copy_replacing(src, dst)

    for rel in modified:
        src = canonical_dir / rel
        dst = target_dir / rel
        print(f"  [UPDATE] {rel}")
        counts["updated"] += 1
        if not dry_run:
            _clear_path_conflicts(target_dir, rel)
            _copy_replacing(src, dst)

    # Handle case where a symlink replaced a file that is also in canonical source.
    for sym in symlinks:
        if sym == "." or sym.endswith("/"):
            continue
        if sym in canonical_files and sym not in missing and sym not in modified:
            src = canonical_dir / sym
            dst = target_dir / sym
            print(f"  [COPY]   {sym} (replaced symlink)")
            counts["copied"] += 1
            if not dry_run:
                _clear_path_conflicts(target_dir, sym)
                _copy_replacing(src, dst)

    if not dry_run:
        remove_empty_dirs(target_dir)

    return counts


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    default_root = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(
        description=(
            "Copy canonical .agents/skills/ste-humanizer/ to .claude/skills/ste-humanizer/ "
            "and .cursor/skills/ste-humanizer/ using regular files (no symlinks)."
        )
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify byte-level SHA-256 parity without modifying files; exit non-zero on drift.",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Show planned sync operations without writing or deleting files.",
    )
    parser.add_argument(
        "--root",
        type=Path,
        default=default_root,
        help=f"Repository root path (default: {default_root}).",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    try:
        root = args.root.resolve()
        canonical_dir = root / CANONICAL_REL

        canon_sym = find_path_symlink(root, CANONICAL_REL)
        if canon_sym is not None:
            print(f"ERROR: Canonical source path must not contain symlinks: {canon_sym}", file=sys.stderr)
            return 1

        if canonical_dir.is_symlink():
            print(f"ERROR: Canonical source must not be a symlink: {canonical_dir}", file=sys.stderr)
            return 1

        if not canonical_dir.is_dir():
            print(f"ERROR: Canonical source directory not found: {canonical_dir}", file=sys.stderr)
            return 1

        canonical_files, canonical_symlinks, _ = scan_tree(canonical_dir)
        if canonical_symlinks:
            print("ERROR: Symlinks are forbidden inside canonical skill directory:", file=sys.stderr)
            for sym in sorted(canonical_symlinks):
                print(f"  - {CANONICAL_REL.as_posix()}/{sym}", file=sys.stderr)
            return 1

        if not canonical_files:
            print(f"ERROR: Canonical source directory is empty: {canonical_dir}", file=sys.stderr)
            return 1

        if args.check:
            drift_found = False
            print(f"Checking platform mirrors against {CANONICAL_REL.as_posix()}/ ({len(canonical_files)} files)")
            for target_rel in TARGET_RELS:
                target_sym = find_path_symlink(root, target_rel)
                if target_sym is not None:
                    drift_found = True
                    print(
                        f"FAIL: Symlink forbidden in path for {target_rel.as_posix()}/: {target_sym}",
                        file=sys.stderr,
                    )
                    continue
                target_dir = root / target_rel
                missing, extra, modified, symlinks = compare_target(canonical_files, target_dir)
                if not (missing or extra or modified or symlinks):
                    print(f"PASS: {target_rel.as_posix()}/ matches canonical ({len(canonical_files)} files, SHA-256 verified)")
                    continue

                drift_found = True
                print(f"FAIL: Drift detected in {target_rel.as_posix()}/", file=sys.stderr)
                for sym in symlinks:
                    print(f"  SYMLINK : {sym}", file=sys.stderr)
                for rel in missing:
                    print(f"  MISSING : {rel}", file=sys.stderr)
                for rel in modified:
                    print(f"  MODIFIED: {rel}", file=sys.stderr)
                for rel in extra:
                    print(f"  EXTRA   : {rel}", file=sys.stderr)

            return 1 if drift_found else 0

        for target_rel in TARGET_RELS:
            target_sym = find_path_symlink(root, target_rel)
            if target_sym is not None:
                print(f"ERROR: Refusing to sync through symlink path component: {target_sym}", file=sys.stderr)
                return 1

        mode_label = "Dry-run sync" if args.dry_run else "Syncing"
        print(f"{mode_label} from {CANONICAL_REL.as_posix()}/ ({len(canonical_files)} files)")
        for target_rel in TARGET_RELS:
            target_dir = root / target_rel
            print(f"Target: {target_rel.as_posix()}/")
            counts = sync_target(canonical_dir, canonical_files, target_dir, dry_run=args.dry_run)
            if not any(counts.values()):
                print("  Already in sync.")
            else:
                print(
                    f"  Summary: copied={counts['copied']} updated={counts['updated']} "
                    f"removed={counts['removed']} unlinked_symlinks={counts['unlinked_symlinks']}"
                )

        if not args.dry_run:
            # Post-sync verification guarantees exact SHA-256 parity.
            for target_rel in TARGET_RELS:
                target_sym = find_path_symlink(root, target_rel)
                if target_sym is not None:
                    print(f"ERROR: Symlink forbidden in path for {target_rel.as_posix()}/: {target_sym}", file=sys.stderr)
                    return 1
                target_dir = root / target_rel
                missing, extra, modified, symlinks = compare_target(canonical_files, target_dir)
                if missing or extra or modified or symlinks:
                    print(f"ERROR: Post-sync verification failed for {target_rel.as_posix()}/", file=sys.stderr)
                    return 1
            print("OK: All platform mirrors verified byte-identical (SHA-256).")

        return 0
    except OSError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
