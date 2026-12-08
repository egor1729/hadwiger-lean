#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Validate formalization.yaml (v0.4) and comparator.json cross-file consistency.

Schema validation is delegated to the official mathlib-initiative v0.4 JSON Schema
via `--schema <path>`. This script performs only the repository-specific checks
that JSON Schema cannot express:
1. No unresolved `TEMPLATE` placeholders in `formalization.yaml`.
2. `comparator.json` structure, standard-only `permitted_axioms`, no committed
   `external_kernels`, and no duplicate `theorem_names`.
3. Cross-file consistency between `formalization.yaml` `status.main_results`,
   repository files, and `comparator.json`.
4. The challenge and the statement definitions import only Lean core or Mathlib,
   as Palomar requires of the challenge's transitive import closure.
5. Palomar's closed source-type vocabulary and its single result-origin rule.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

import yaml

TEMPLATE_RE = re.compile(r"^\s*TEMPLATE(?::|\Z)")
IMPORT_RE = re.compile(r"^\s*(?:(?:public|meta)\s+)*import\s+(\S+)", re.MULTILINE)
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
SOURCE_TYPES = {"paper", "book", "web discussion", "folklore", "original-proof", "other"}
SOURCE_RELATIONSHIPS = {"formalizes", "adapts", "independently-proves", "background", "other"}


def find_template_placeholders(obj: Any, path: str = "$") -> list[str]:
    hits: list[str] = []
    if isinstance(obj, dict):
        for k, v in obj.items():
            hits.extend(find_template_placeholders(v, f"{path}.{k}"))
    elif isinstance(obj, list):
        for idx, v in enumerate(obj):
            hits.extend(find_template_placeholders(v, f"{path}[{idx}]"))
    elif isinstance(obj, str) and TEMPLATE_RE.match(obj):
        hits.append(path)
    return hits


def validate(root: Path, yaml_path: Path, schema_path: Path | None) -> list[str]:
    errors: list[str] = []
    if not yaml_path.exists():
        return [f"Missing {yaml_path}"]

    doc = yaml.safe_load(yaml_path.read_text(encoding="utf-8"))
    if not isinstance(doc, dict):
        return [f"{yaml_path}: root must be a YAML mapping"]

    if schema_path is not None:
        import jsonschema

        schema = json.loads(schema_path.read_text(encoding="utf-8"))
        try:
            jsonschema.validate(instance=doc, schema=schema)
        except jsonschema.ValidationError as exc:
            errors.append(f"JSON Schema validation failed: {exc.message}")

    for hit in find_template_placeholders(doc):
        errors.append(f"formalization.yaml: unresolved TEMPLATE placeholder at {hit}")

    # Validate comparator.json
    comp_path = root / "comparator.json"
    if not comp_path.exists():
        errors.append("Missing comparator.json")
        return errors

    comp = json.loads(comp_path.read_text(encoding="utf-8"))
    if not isinstance(comp, dict):
        errors.append("comparator.json must be a JSON object")
        return errors

    if "external_kernels" in comp or "enable_nanoda" in comp:
        errors.append(
            "comparator.json: `external_kernels` must not be committed "
            "(pass bundled kernels via scripts/verify-comparator.sh)"
        )

    for req_key in ("challenge_module", "solution_module", "theorem_names", "permitted_axioms"):
        if req_key not in comp:
            errors.append(f"comparator.json: missing required field `{req_key}`")

    axioms = set(comp.get("permitted_axioms", []))
    if not axioms.issubset(STANDARD_AXIOMS):
        errors.append(
            f"comparator.json: non-standard permitted_axioms {sorted(axioms - STANDARD_AXIOMS)}"
        )

    theorem_names = comp.get("theorem_names", [])
    if not isinstance(theorem_names, list) or not theorem_names:
        errors.append("comparator.json: theorem_names must be nonempty")
    elif not all(isinstance(n, str) and n for n in theorem_names):
        errors.append("comparator.json: theorem names must be nonempty strings")
    elif len(theorem_names) != len(set(theorem_names)):
        errors.append("comparator.json: duplicate entries in theorem_names")

    # Every comparator theorem has a matching metadata entry.
    status = doc.get("status", {})
    results = status.get("main_results", []) if isinstance(status, dict) else []
    if not isinstance(results, list):
        return [*errors, "formalization.yaml: main_results must be a list"]
    compared = set()
    for i, result in enumerate(results):
        if not isinstance(result, dict):
            errors.append(f"formalization.yaml: main_results[{i}] must be a mapping")
            continue
        declaration = result.get("declaration", "")
        file = result.get("file", "")
        if file != f"{comp.get('solution_module')}.lean" or not (root / file).is_file():
            errors.append(f"formalization.yaml: main_results[{i}] must point to the solution")
        if result.get("comparator_config") != "comparator.json":
            errors.append(f"formalization.yaml: main_results[{i}] must use comparator.json")
        if not isinstance(declaration, str) or not declaration:
            errors.append(f"formalization.yaml: main_results[{i}] requires a declaration")
        else:
            if declaration in compared:
                errors.append(f"formalization.yaml: repeated result {declaration}")
            compared.add(declaration)
    if isinstance(theorem_names, list) and all(isinstance(n, str) for n in theorem_names):
        if compared != set(theorem_names):
            errors.append("formalization.yaml: main_results and comparator theorem_names differ")

    # Palomar compiles the challenge against Lean core and Mathlib alone, so it may
    # import no project module. The library's statement definitions, which the
    # challenge restates verbatim, keep the same restriction.
    challenge = f"{str(comp.get('challenge_module', '')).replace('.', '/')}.lean"
    for rel in (challenge, "Hadwiger/Statements.lean"):
        path = root / rel
        if not path.is_file():
            errors.append(f"Missing {rel}")
            continue
        for match in IMPORT_RE.finditer(path.read_text(encoding="utf-8")):
            mod = match.group(1)
            prefix = mod.split(".", 1)[0]
            if prefix not in {"Mathlib", "Init", "Lean", "Std"}:
                errors.append(f"{rel}: disallowed import {mod}")

    # Palomar's source vocabulary is closed and derives one result origin.
    sources = doc.get("sources", [])
    if not isinstance(sources, list) or not sources:
        errors.append("formalization.yaml: sources must be a nonempty list")
        sources = []
    relationships = []
    original = False
    for i, source in enumerate(sources):
        if not isinstance(source, dict):
            errors.append(f"formalization.yaml: sources[{i}] must be a mapping")
            continue
        relationships.append(source.get("relationship"))
        if source.get("relationship") not in SOURCE_RELATIONSHIPS:
            errors.append(f"formalization.yaml: sources[{i}] has an unknown relationship")
        if "type" in source and source["type"] not in SOURCE_TYPES:
            errors.append(
                f"formalization.yaml: sources[{i}].type must be one of {sorted(SOURCE_TYPES)}"
            )
        original = original or source.get("type") == "original-proof"
    if original:
        if not all(r in {"background", "other"} for r in relationships):
            errors.append("formalization.yaml: an original result admits only background or other")
    elif not any(r in {"formalizes", "adapts", "independently-proves"} for r in relationships):
        errors.append("formalization.yaml: no source declares the result's origin")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--file", default="formalization.yaml", help="Path to formalization.yaml")
    parser.add_argument("--schema", default=None, help="Path to official v0.4.schema.json")
    parser.add_argument("--citation-schema", default=None, help="Path to official CFF 1.2.0 schema")
    args = parser.parse_args()

    root = Path(__file__).resolve().parents[1]
    yaml_path = (root / args.file).resolve()
    schema_path = Path(args.schema).resolve() if args.schema else None

    errors = validate(root, yaml_path, schema_path)
    if args.citation_schema:
        import jsonschema

        citation = yaml.safe_load((root / "CITATION.cff").read_text(encoding="utf-8"))
        schema = json.loads(Path(args.citation_schema).read_text(encoding="utf-8"))
        try:
            jsonschema.validate(instance=citation, schema=schema)
        except jsonschema.ValidationError as exc:
            errors.append(f"CITATION.cff schema validation failed: {exc.message}")
    if errors:
        print("Metadata validation FAILED:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"Metadata validation PASSED ({args.file} + comparator.json).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
