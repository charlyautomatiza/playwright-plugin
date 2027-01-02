#!/usr/bin/env python3
"""Statically validate skill evaluation manifests; never execute their prompts."""

import argparse
import json
import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def verify(root):
    errors = []
    seen = set()
    skills = sorted(path.parent for path in (root / "skills").glob("*/SKILL.md"))
    if not skills:
        errors.append("no skills found")
    for skill in skills:
        manifest = skill / "evals" / "evals.json"
        try:
            data = json.loads(manifest.read_text(encoding="utf-8"))
        except (OSError, ValueError) as exc:
            errors.append(f"{manifest}: {exc}")
            continue
        if not isinstance(data, dict):
            errors.append(f"{manifest}: expected object")
            continue
        if type(data.get("schema_version")) is not int or data["schema_version"] != 1:
            errors.append(f"{manifest}: unsupported schema_version")
        if data.get("skill_name") != skill.name:
            errors.append(f"{manifest}: skill_name must match directory")
        cases = data.get("evals")
        if not isinstance(cases, list) or not 2 <= len(cases) <= 3:
            errors.append(f"{manifest}: evals must contain 2–3 cases")
            continue
        kinds = set()
        for case in cases:
            if not isinstance(case, dict):
                errors.append(f"{manifest}: case must be an object")
                continue
            case_id = case.get("id")
            if not isinstance(case_id, str) or not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", case_id):
                errors.append(f"{manifest}: invalid id {case_id!r}")
            elif case_id in seen:
                errors.append(f"{manifest}: duplicate id {case_id}")
            else:
                seen.add(case_id)
            label = f"{manifest}: {case_id}"
            kind = case.get("kind")
            if kind not in ("positive", "negative"):
                errors.append(f"{label}: invalid kind")
            else:
                kinds.add(kind)
            if case.get("status") != "PLANNED":
                errors.append(f"{label}: manifest status must be PLANNED")
            for key in ("prompt", "expected_output"):
                if not isinstance(case.get(key), str) or not case[key].strip():
                    errors.append(f"{label}: {key} must be a nonempty string")
            for key in ("required_inputs", "evidence_requirements", "files"):
                value = case.get(key)
                if not isinstance(value, list) or not value or any(not isinstance(item, str) or not item.strip() for item in value):
                    errors.append(f"{label}: {key} must be a nonempty list of strings")
            permissions = case.get("permissions")
            if not isinstance(permissions, dict):
                errors.append(f"{label}: permissions must be an object")
            else:
                for key in ("allowed", "forbidden"):
                    value = permissions.get(key)
                    if not isinstance(value, list) or not value or any(not isinstance(item, str) or not item.strip() for item in value):
                        errors.append(f"{label}: permissions.{key} must be a nonempty list of strings")
            for key in ("assertions", "negative_assertions"):
                value = case.get(key)
                if not isinstance(value, list) or not value or any(
                    not isinstance(item, dict)
                    or not isinstance(item.get("name"), str) or not item["name"].strip()
                    or not isinstance(item.get("text"), str) or not item["text"].strip()
                    for item in value
                ):
                    errors.append(f"{label}: {key} must contain named, nonempty assertions")
            files = case.get("files")
            if isinstance(files, list):
                for name in files:
                    if not isinstance(name, str) or not name:
                        continue
                    path = (skill / name).resolve()
                    if (name != "SKILL.md" and not name.startswith("references/")) or not path.is_relative_to(skill.resolve()) or not path.is_file():
                        errors.append(f"{label}: missing or nonlocal skill file {name}")
        if kinds != {"positive", "negative"}:
            errors.append(f"{manifest}: positive and negative cases are required")
    return skills, seen, errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT, help="repository root to verify")
    args = parser.parse_args()
    skills, ids, errors = verify(args.root.resolve())
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1
    print(f"OK: {len(skills)} manifests, {len(ids)} unique planned cases")
    return 0


if __name__ == "__main__":
    sys.exit(main())
