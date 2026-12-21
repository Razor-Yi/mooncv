"""M1 code generator entry point.

Usage:
    uv run python codegen/generate.py --opencv C:\\opencv\\sources
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import emit  # noqa: E402
import emit_classes  # noqa: E402
import extract  # noqa: E402
import normalize  # noqa: E402


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--opencv", default=extract.DEFAULT_OPENCV_SOURCES, help="OpenCV source tree root")
    ap.add_argument("--project", default=str(HERE.parent), help="moonbit-opencv project root")
    ap.add_argument("--allowlist", default=str(HERE / "allowlist.toml"))
    ap.add_argument("--overrides", default=str(HERE / "overrides.toml"))
    ap.add_argument("--check", action="store_true", help="verify generated files are up to date; exit 1 if stale")
    args = ap.parse_args()

    project = Path(args.project).resolve()
    out_dir = HERE / "out"
    out_dir.mkdir(parents=True, exist_ok=True)

    print(f"[1/4] extracting metadata from {args.opencv} ...")
    raw = extract.extract(args.opencv)
    (out_dir / "raw_ir.json").write_text(json.dumps(raw, indent=2, sort_keys=True), encoding="utf-8")
    print(
        f"      functions={len(raw['functions'])} constants={len(raw['constants'])} "
        f"headers={len(raw['parsed_headers'])} skipped={len(raw['skipped_headers'])}"
    )

    print("[2/4] normalizing ...")
    import cv2  # type: ignore

    entries, unsupported, report = normalize.normalize(raw, args.allowlist, args.overrides, cv2)
    (out_dir / "normalized.json").write_text(json.dumps(entries, indent=2, sort_keys=True), encoding="utf-8")
    (out_dir / "unsupported.json").write_text(json.dumps(unsupported, indent=2), encoding="utf-8")
    (out_dir / "overload_report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"      selected={len(entries)} unsupported={len(unsupported)}")
    for u in unsupported:
        print(f"      SKIP {u['module']}.{u['function']}: {u['reasons'][:2]}")

    classes, factories, method_entries, constructor_entries, class_unsupported = normalize.normalize_classes(
        raw, args.allowlist, args.overrides, cv2, set(report.get("used_constants", []))
    )
    (out_dir / "classes.json").write_text(
        json.dumps({"classes": classes, "factories": factories, "methods": method_entries, "constructors": constructor_entries}, indent=2, sort_keys=True),
        encoding="utf-8",
    )
    print(f"      classes={len(classes)} factories={len(factories)} constructors={len(constructor_entries)} methods={len(method_entries)}")
    for u in class_unsupported:
        print(f"      SKIP {u['function']}: {u['reasons'][:2]}")

    print("[3/4] emitting C/C++ shim + adapters ...")
    by_module: dict[str, list[dict]] = {}
    for entry in entries:
        by_module.setdefault(entry["module"], []).append(entry)

    patterns = (
        "shim/src/generated_*.cpp",
        "shim/src/generated_mbt_*.c",
        "cv/*_generated.mbt",
        "docs/api_mapping.md",
    )

    def snapshot() -> dict[str, bytes]:
        snap: dict[str, bytes] = {}
        for pat in patterns:
            for path in project.glob(pat):
                snap[path.relative_to(project).as_posix()] = path.read_bytes()
        return snap

    before = snapshot()

    # Remove stale generated module files no longer produced.
    for stale in (project / "shim" / "src").glob("generated_*.cpp"):
        stale.unlink()
    for stale in (project / "shim" / "src").glob("generated_mbt_*.c"):
        stale.unlink()
    for stale in (project / "cv").glob("*_generated.mbt"):
        stale.unlink()

    for module, mod_entries in sorted(by_module.items()):
        shim_entries = [e for e in mod_entries if not e.get("skip_shim")]
        emit.emit_shim(shim_entries, module, project / "shim" / "src" / f"generated_{module}.cpp")
        emit.emit_adapter(mod_entries, project / "shim" / "src" / f"generated_mbt_{module}.c")
        emit.emit_wrappers(mod_entries, module, project / "cv" / f"{module}_generated.mbt")

    classes_by_module: dict[str, list[dict]] = {}
    for cls in classes:
        classes_by_module.setdefault(cls["module"], []).append(cls)
    for module, mod_classes in sorted(classes_by_module.items()):
        names = {c["name"] for c in mod_classes}
        mod_methods = [m for m in method_entries if m.get("owner_class") in names]
        mod_ctors = [c for c in constructor_entries if c.get("owner_class") in names]
        emit_classes.emit_class_shim(module, mod_classes, factories, mod_methods, project / "shim" / "src" / f"generated_classes_{module}.cpp", constructors=mod_ctors)
        emit_classes.emit_class_adapter(module, mod_classes, factories, mod_methods, project / "shim" / "src" / f"generated_mbt_classes_{module}.c", constructors=mod_ctors)
        emit_classes.emit_class_wrappers(module, mod_classes, factories, mod_methods, project / "cv" / f"classes_{module}_generated.mbt", constructors=mod_ctors)

    print("[4/4] emitting MoonBit sys + constants ...")
    emit.emit_sys(entries, project / "cv" / "sys_generated.mbt")

    constants = dict(raw.get("constants", {}))
    for name in report.get("used_constants", []):
        if name not in constants:
            val = getattr(cv2, name, None)
            if isinstance(val, int) and not isinstance(val, bool):
                constants[name] = val
    emit.emit_constants(constants, raw.get("cv2_version", ""), project / "cv" / "constants_generated.mbt")

    docs_dir = project / "docs"
    docs_dir.mkdir(parents=True, exist_ok=True)
    emit.emit_api_mapping(entries, unsupported, docs_dir / "api_mapping.md")
    mapping = docs_dir / "api_mapping.md"
    with mapping.open("a", encoding="utf-8") as fh:
        fh.write(emit_classes.api_mapping_section(classes, factories, method_entries, constructor_entries))

    print(
        f"done: {len(entries)} functions generated across modules {sorted(by_module)}, "
        f"{len(constants)} constants emitted."
    )

    after = snapshot()
    changed = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
    if args.check:
        if changed:
            for k in set(before) | set(after):
                target = project / k
                if k in before:
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(before[k])
                elif target.exists():
                    target.unlink()
            print("[check] stale generated files: " + ", ".join(changed))
            raise SystemExit(1)
        print("[check] generated files are up to date")
    elif changed:
        print(f"wrote/updated {len(changed)} generated files")


if __name__ == "__main__":
    main()
