#!/usr/bin/env python3
"""Validate the animejs skill source and optional installed copies."""

from __future__ import annotations

import argparse
import hashlib
import re
import sys
from pathlib import Path


PAYLOAD = (
    Path("SKILL.md"),
    Path("references/api-reference.md"),
    Path("references/examples.md"),
    Path("agents/openai.yaml"),
)

INSTALL_TARGETS = (
    Path(".claude/skills/animejs"),
    Path(".codex/skills/animejs"),
    Path(".agents/skills/animejs"),
    Path(".config/opencode/skills/animejs"),
)

ALLOWED_FRONTMATTER_KEYS = {"name", "description"}


def fail(message: str, errors: list[str]) -> None:
    errors.append(message)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def parse_frontmatter(skill_text: str, errors: list[str]) -> dict[str, str]:
    if not skill_text.startswith("---\n"):
        fail("SKILL.md must start with YAML frontmatter", errors)
        return {}

    try:
        frontmatter, _ = skill_text[4:].split("\n---", 1)
    except ValueError:
        fail("SKILL.md frontmatter is not terminated", errors)
        return {}

    fields: dict[str, str] = {}
    for line in frontmatter.splitlines():
        match = re.match(r"^([A-Za-z0-9_-]+):(?:\s*(.*))?$", line)
        if match:
            fields[match.group(1)] = (match.group(2) or "").strip()

    missing = ALLOWED_FRONTMATTER_KEYS - fields.keys()
    unknown = fields.keys() - ALLOWED_FRONTMATTER_KEYS
    if missing:
        fail(f"Missing frontmatter key(s): {', '.join(sorted(missing))}", errors)
    if unknown:
        fail(f"Unexpected frontmatter key(s): {', '.join(sorted(unknown))}", errors)
    if fields.get("name", "").strip("\"'") != "animejs":
        fail("SKILL.md name must be animejs", errors)
    return fields


def validate_source(source: Path, errors: list[str]) -> None:
    for relative in PAYLOAD:
        if not (source / relative).is_file():
            fail(f"Missing payload file: {relative.as_posix()}", errors)

    skill_path = source / "SKILL.md"
    if not skill_path.is_file():
        return

    skill_text = skill_path.read_text(encoding="utf-8")
    parse_frontmatter(skill_text, errors)

    references = sorted(set(re.findall(r"references/[A-Za-z0-9._/-]+\.md", skill_text)))
    for reference in references:
        if not (source / Path(reference)).is_file():
            fail(f"SKILL.md references missing file: {reference}", errors)

    metadata_path = source / "agents/openai.yaml"
    if metadata_path.is_file():
        metadata = metadata_path.read_text(encoding="utf-8")
        if "$animejs" not in metadata:
            fail("agents/openai.yaml default_prompt must mention $animejs", errors)


def validate_installed(source: Path, installed_root: Path, errors: list[str]) -> None:
    source_hashes = {relative: sha256(source / relative) for relative in PAYLOAD}
    for target in INSTALL_TARGETS:
        install_dir = installed_root / target
        for relative, expected_hash in source_hashes.items():
            installed_file = install_dir / relative
            if not installed_file.is_file():
                fail(f"Missing installed file: {installed_file}", errors)
                continue
            actual_hash = sha256(installed_file)
            if actual_hash != expected_hash:
                fail(f"SHA256 mismatch: {installed_file}", errors)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--installed-root", type=Path)
    args = parser.parse_args()

    source = args.source.resolve()
    errors: list[str] = []
    validate_source(source, errors)
    if args.installed_root is not None and not errors:
        validate_installed(source, args.installed_root.resolve(), errors)

    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1

    suffix = " and all four installed targets" if args.installed_root else ""
    print(f"Validated animejs skill source{suffix}: {len(PAYLOAD)} payload files")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
