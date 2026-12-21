"""Extract Python-visible OpenCV API metadata by reusing OpenCV's own gen2/hdr_parser.

This module is intentionally self-contained and only used at code-generation time.
It imports hdr_parser.py and gen2.py from `<opencv_sources>/modules/python/src2`.
"""

from __future__ import annotations

import json
import os
import re
from pathlib import Path
from typing import Any

DEFAULT_OPENCV_SOURCES = r"C:\opencv\sources"


def _header_module(rel_header: str) -> str:
    """Map '../../imgproc/include/opencv2/imgproc.hpp' -> 'imgproc'."""
    parts = rel_header.replace("\\", "/").split("/")
    if len(parts) >= 3 and parts[0] == ".." and parts[1] == "..":
        return parts[2]
    return "unknown"


def _version_definitions(cv2_version: str) -> dict[str, Any]:
    nums = []
    for tok in cv2_version.split(".")[:3]:
        digits = "".join(ch for ch in tok if ch.isdigit())
        nums.append(int(digits) if digits else 0)
    while len(nums) < 3:
        nums.append(0)
    return {
        "CV_VERSION_MAJOR": nums[0],
        "CV_VERSION_MINOR": nums[1],
        "CV_VERSION_REVISION": nums[2],
        "CV_VERSION_STATUS": "",
    }


def extract(opencv_sources: str = DEFAULT_OPENCV_SOURCES) -> dict[str, Any]:
    src2 = Path(opencv_sources) / "modules" / "python" / "src2"
    if not (src2 / "hdr_parser.py").exists() or not (src2 / "gen2.py").exists():
        raise FileNotFoundError(f"OpenCV python binding sources not found under {src2}")

    src2_str = str(src2)
    if src2_str not in os.sys.path:
        os.sys.path.insert(0, src2_str)

    import cv2  # type: ignore
    import hdr_parser  # type: ignore
    import gen2  # type: ignore

    defs = _version_definitions(getattr(cv2, "__version__", "5.0.0"))

    # Tag every FuncVariant with its source module/header while gen2 builds its model.
    current = {"module": "unknown", "header": ""}
    orig_add_variant = gen2.FuncInfo.add_variant

    def add_variant_patched(self, decl, known_classes, isphantom=False):
        before = len(self.variants)
        orig_add_variant(self, decl, known_classes, isphantom)
        for v in self.variants[before:]:
            v.source_module = current["module"]
            v.source_header = current["header"]

    gen2.FuncInfo.add_variant = add_variant_patched

    gen = gen2.PythonWrapperGenerator()
    gen.parser = hdr_parser.CppHeaderParser(
        generate_umat_decls=True,
        generate_gpumat_decls=True,
        preprocessor_definitions=defs,
    )

    parsed_headers: list[dict[str, str]] = []
    skipped_headers: list[str] = []
    header_list = list(hdr_parser.opencv_hdr_list)
    header_list.append("../../geometry/include/opencv2/geometry/2d.hpp")
    for rel in header_list:
        path = os.path.normpath(os.path.join(src2_str, rel))
        if not os.path.exists(path):
            skipped_headers.append(rel)
            continue
        current["module"] = _header_module(rel)
        current["header"] = rel
        try:
            decls = gen.parser.parse(path)
        except Exception as exc:  # pragma: no cover - depends on OpenCV tree
            skipped_headers.append(f"{rel} ({exc!r})")
            continue
        parsed_headers.append({"header": rel, "module": current["module"], "decls": str(len(decls))})
        for decl in decls:
            name = decl[0]
            try:
                if name.startswith("struct") or name.startswith("class"):
                    p = name.find(" ")
                    gen.add_class(name[:p], name[p + 1 :].strip(), decl)
                elif name.startswith("const"):
                    gen.add_const(name.replace("const ", "").strip(), decl)
                elif name.startswith("enum"):
                    gen.add_enum(name.rsplit(" ", 1)[1], decl)
                else:
                    gen.add_func(decl)
            except SystemExit:
                # gen2 prints an error and exits; tolerate individual declarations here.
                continue

    # Module-level (namespace) functions only. Class methods / constructors come later (M2).
    functions: dict[str, list[dict[str, Any]]] = {}
    for ns_name, ns in gen.namespaces.items():
        for fname, fi in ns.funcs.items():
            if fi.classname:
                continue
            for v in fi.variants:
                functions.setdefault(fname, []).append(
                    {
                        "namespace": ns_name,
                        "function_name": fi.name,
                        "cname": fi.cname,
                        "is_static": bool(fi.is_static),
                        "is_constructor": bool(fi.isconstructor),
                        "source_module": getattr(v, "source_module", "unknown"),
                        "source_header": getattr(v, "source_header", ""),
                        "py_prototype": v.py_prototype,
                        "py_arglist": [[n, int(a)] for n, a in v.py_arglist],
                        "py_noptargs": int(v.py_noptargs),
                        "py_outlist": [[n, int(a)] for n, a in v.py_outlist],
                        "rettype": v.rettype or "",
                        "args": [
                            {
                                "index": i,
                                "name": a.name,
                                "tp": a.tp,
                                "defval": a.defval,
                                "inputarg": bool(a.inputarg),
                                "outputarg": bool(a.outputarg),
                                "returnarg": bool(a.returnarg),
                                "export_name": a.export_name,
                                "isarray": bool(a.isarray),
                            }
                            for i, a in enumerate(v.args)
                        ],
                    }
                )

    def _variant_dict(v, fi):
        return {
            "namespace": getattr(fi, "namespace", ""),
            "function_name": fi.name,
            "cname": fi.cname,
            "is_static": bool(fi.is_static),
            "is_constructor": bool(fi.isconstructor),
            "source_module": getattr(v, "source_module", "unknown"),
            "source_header": getattr(v, "source_header", ""),
            "py_prototype": v.py_prototype,
            "py_arglist": [[n, int(a)] for n, a in v.py_arglist],
            "py_noptargs": int(v.py_noptargs),
            "py_outlist": [[n, int(a)] for n, a in v.py_outlist],
            "rettype": v.rettype or "",
            "args": [
                {"index": i, "name": a.name, "tp": a.tp, "defval": a.defval,
                 "inputarg": bool(a.inputarg), "outputarg": bool(a.outputarg),
                 "returnarg": bool(a.returnarg), "export_name": a.export_name,
                 "isarray": bool(a.isarray)}
                for i, a in enumerate(v.args)
            ],
        }

    classes: dict[str, Any] = {}
    for cname, ci in gen.classes.items():
        methods: dict[str, Any] = {}
        mods: list[str] = []
        own_mods = [getattr(v, "source_module", "unknown") for fi in ci.methods.values() if not fi.isconstructor for v in fi.variants]
        merged: dict[str, Any] = {}
        chain = []
        cur = ci
        seen: set[str] = set()
        while cur is not None and cur.name not in seen:
            seen.add(cur.name)
            chain.append(cur)
            cur = gen.classes.get(cur.base) if cur.base else None
        for base_ci in reversed(chain):
            for mname, fi in base_ci.methods.items():
                if fi.isconstructor:
                    continue
                merged[mname] = fi
        for mname, fi in merged.items():
            var_list = []
            for v in fi.variants:
                var_list.append(_variant_dict(v, fi))
                mods.append(getattr(v, "source_module", "unknown"))
            methods[mname] = {"name": fi.name, "cname": fi.cname, "is_static": bool(fi.is_static), "variants": var_list}
        constructors: list[dict[str, Any]] = []
        cfi = getattr(ci, "constructor", None)
        if cfi is not None:
            for v in cfi.variants:
                constructors.append(_variant_dict(v, cfi))
        source_module = next((m for m in own_mods if m and m != "unknown"), None)
        if not source_module:
            ctor_mods = [c["source_module"] for c in constructors if c["source_module"] not in ("", "unknown")]
            source_module = next((m for m in ctor_mods if m), None)
        if not source_module:
            source_module = next((m for m in mods if m and m != "unknown"), "unknown")
        classes[cname] = {"name": ci.name, "wname": ci.wname, "cname": ci.cname, "base": ci.base or "",
                          "source_module": source_module, "methods": methods, "constructors": constructors}

    # Constants exposed by cv2 (numeric values resolved via opencv-python).
    const_names = sorted({k for ns in gen.namespaces.values() for k in ns.consts})
    constants: dict[str, int] = {}
    for name in const_names:
        # MoonBit const names must start with an upper-case letter.
        if not re.match(r"^[A-Z][A-Za-z0-9_]*$", name):
            continue
        val = getattr(cv2, name, None)
        if isinstance(val, int) and not isinstance(val, bool):
            constants[name] = val
    # Also include cv2 numeric constants that are macros in C++ headers (e.g. CV_8UC1..CV_8UC4).
    for name in dir(cv2):
        if not re.match(r"^[A-Z][A-Za-z0-9_]*$", name):
            continue
        val = getattr(cv2, name, None)
        if isinstance(val, int) and not isinstance(val, bool):
            constants[name] = int(val)

    return {
        "opencv_sources": str(opencv_sources),
        "cv2_version": getattr(cv2, "__version__", ""),
        "parsed_headers": parsed_headers,
        "skipped_headers": skipped_headers,
        "constants": constants,
        "functions": functions,
        "classes": classes,
    }


def main() -> None:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--opencv", default=DEFAULT_OPENCV_SOURCES)
    ap.add_argument("--out", default=str(Path(__file__).parent / "out" / "raw_ir.json"))
    args = ap.parse_args()
    raw = extract(args.opencv)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(raw, indent=2, sort_keys=True), encoding="utf-8")
    print(
        f"extract: {len(raw['functions'])} functions, {len(raw['constants'])} constants, "
        f"{len(raw['parsed_headers'])} headers parsed, {len(raw['skipped_headers'])} skipped -> {out}"
    )


if __name__ == "__main__":
    main()
