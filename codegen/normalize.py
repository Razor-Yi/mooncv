"""Normalize extracted OpenCV metadata into MoonBit-friendly call specs.

Rules (M1):
- Only module-level functions from the allowlist.
- Variants must use supported input/output types (Mat + scalar/Size/Point/Scalar).
- OutputArray `dst`-like parameters are dropped from inputs and returned in Python order.
- Optional parameters are exposed as labelled optional arguments; `Mat()` / `Mat{}` /
  `noArray()` defaults map to MoonBit optional-Mat None semantics (empty Mat), while an
  unsupported type or other non-scalar default (e.g. Point(-1,-1), Scalar()) stops exposure
  before it and remaining optional arguments are left to C++ defaults.
- MoonBit-facing labels use snake_case; parameter label `type` is renamed to `typ`
  (MoonBit keyword) and other keyword conflicts get a trailing underscore.
"""

from __future__ import annotations

import json
import re
import tomllib
from pathlib import Path
from typing import Any

DEFAULT_ALLOWLIST = Path(__file__).parent / "allowlist.toml"
DEFAULT_OVERRIDES = Path(__file__).parent / "overrides.toml"

# OpenCV type name -> (kind, moon_type)
INPUT_TYPES: dict[str, tuple[str, str]] = {
    "Mat": ("mat", "Mat"),
    "int": ("int", "Int"),
    "double": ("double", "Double"),
    "float": ("float", "Float"),
    "bool": ("bool", "Bool"),
    "Size": ("size", "Size"),
    "Point": ("point", "Point"),
    "Scalar": ("scalar", "Scalar"),
    "String": ("string", "String"),
    "Point2f": ("point2f", "Point2f"),
    "vector_Mat": ("mat_array", "Array[Mat]"),
    "vector_int": ("int_array", "Array[Int]"),
    "vector_KeyPoint": ("keypoints_array", "Array[KeyPoint]"),
    "vector_float": ("float_array", "Array[Float]"),
    "vector_Point": ("point_array", "Array[Point]"),
    "vector_vector_Point": ("contours_array", "Array[Array[Point]]"),
    "AlgorithmHint": ("int", "Int"),
}

RETTYPE_TYPES: dict[str, tuple[str, str]] = {
    "Mat": ("mat", "Mat"),
    "double": ("double", "Double"),
    "float": ("float", "Float"),
    "int": ("int", "Int"),
    "bool": ("bool", "Bool"),
    "Rect": ("rect", "Rect"),
    "Point": ("point", "Point"),
    "Moments": ("moments", "Moments"),
    "String": ("string", "String"),
    "std::string": ("string", "String"),
    "Size": ("size", "Size"),
    "Point2f": ("point2f", "Point2f"),
    "vector_Point": ("points", "Array[Point]"),
    "vector_vector_Point": ("contours", "Array[Array[Point]]"),
}

OUTPUT_ARG_TYPES: dict[str, tuple[str, str]] = {
    "Mat": ("mat", "Mat"),
    "vector_Mat": ("mat_array", "Array[Mat]"),
    "vector_uchar": ("bytes", "Bytes"),
    "vector_KeyPoint": ("keypoints", "Array[KeyPoint]"),
    "double*": ("double", "Double"),
    "float*": ("float", "Float"),
    "int*": ("int", "Int"),
    "Point*": ("point", "Point"),
    "Rect*": ("rect", "Rect"),
    "Point2f*": ("point2f", "Point2f"),
    "Point2f": ("point2f", "Point2f"),
    "Size*": ("size", "Size"),
    "vector_Point": ("points", "Array[Point]"),
    "vector_vector_Point": ("contours", "Array[Array[Point]]"),
    "float": ("float", "Float"),
}

# Functions whose bool return value means success/failure rather than a result value.
BOOL_SUCCESS_FUNCS = {"imwrite", "imencode", "imwritemulti"}

# Tuple of output kinds -> (MoonBit return type, guard helper in cv/ffi.mbt)
RETURN_SHAPES: dict[tuple[str, ...], tuple[str, str]] = {
    (): ("Unit", "expect_unit"),
    ("mat",): ("Mat", "expect_mat"),
    ("double",): ("Double", "expect_f64"),
    ("int",): ("Int", "expect_int"),
    ("bool",): ("Bool", "expect_bool"),
    ("double", "mat"): ("(Double, Mat)", "expect_f64_mat"),
    ("int", "mat"): ("(Int, Mat)", "expect_int_mat"),
    ("bool", "mat"): ("(Bool, Mat)", "expect_bool_mat"),
    ("mat_array",): ("Array[Mat]", "expect_mat_array"),
    ("mat_array", "mat"): ("(Array[Mat], Mat)", "expect_mat_array_mat"),
    ("bytes",): ("Bytes", "expect_bytes"),
    ("string",): ("String", "expect_string"),
    ("keypoints",): ("Array[KeyPoint]", "expect_keypoints"),
    ("keypoints", "mat"): ("(Array[KeyPoint], Mat)", "expect_keypoints_mat"),
    ("rect",): ("Rect", "expect_rect"),
    ("point",): ("Point", "expect_point"),
    ("size",): ("Size", "expect_size"),
    ("size", "int"): ("(Size, Int)", "expect_size_int"),
    ("point2f",): ("Point2f", "expect_point2f"),
    ("point2f", "float"): ("(Point2f, Double)", "expect_point2f_float"),
    ("points",): ("Array[Point]", "expect_points"),
    ("contours",): ("Array[Array[Point]]", "expect_contours"),
    ("double", "double", "point", "point"): ("(Double, Double, Point, Point)", "expect_minmax"),
    ("moments",): ("Moments", "expect_moments"),
}

MOONBIT_KEYWORDS = {
    "as", "async", "await", "break", "catch", "const", "continue", "defer", "derive",
    "else", "enum", "extern", "extend", "false", "fn", "for", "guard", "if", "impl",
    "import", "in", "init", "is", "let", "loop", "main", "match", "method", "mut", "not", "open",
    "priv", "pub", "raise", "return", "struct", "suberror", "test", "trait", "true",
    "try", "type", "using", "while", "with",
}

_INT_RE = re.compile(r"^[+-]?\d+$")
_FLOAT_RE = re.compile(r"^[+-]?(?:\d+\.\d*|\.\d+)(?:[eE][+-]?\d+)?$|^[+-]?\d+[eE][+-]?\d+$")
_IDENT_RE = re.compile(r"^(?:cv::)?([A-Za-z_][A-Za-z0-9_]*)$")


class Reject(Exception):
    pass


def _load_toml(path: Path) -> dict[str, Any]:
    if not path.exists():
        return {}
    return tomllib.loads(path.read_text(encoding="utf-8"))


def _snake_case(name: str) -> str:
    s = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1_\2", name)
    s = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", s)
    return s.lower()


def _clean_label(name: str, overrides_renames: dict[str, str], used: set[str]) -> str:
    base_name = overrides_renames.get(name, name)
    label = _snake_case(base_name)
    if label in MOONBIT_KEYWORDS:
        label = label + "_"
    if not re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", label):
        label = "arg_" + re.sub(r"\W", "_", label)
    base = label
    k = 2
    while label in used:
        label = f"{base}_{k}"
        k += 1
    used.add(label)
    return label


def _format_float_literal(s: str) -> str:
    if s.startswith("."):
        s = "0" + s
    elif s.startswith("+."):
        s = "+0" + s[1:]
    elif s.startswith("-."):
        s = "-0" + s[1:]
    if "." not in s and "e" not in s and "E" not in s:
        return s + ".0"
    if s.endswith("."):
        return s + "0"
    return s


def _parse_default(
    arg: dict[str, Any], kind: str, constants: dict[str, int], cv2: Any
) -> dict[str, Any] | None:
    """Return {'kind': 'literal', 'value': ...} or {'kind': 'const', 'name': ...}; None if unsupported."""
    raw = (arg.get("defval") or "").strip()
    if not raw:
        return None
    if kind == "mat" and raw in ("Mat()", "Mat{}", "cv::Mat()", "noArray()", "cv::noArray()"):
        return {"kind": "none"}
    if kind == "int_array":
        if raw in ("std::vector<int>()", "std::vector<int>{}", "std::vector<int>", "{}", "vector<int>()"):
            return {"kind": "literal", "value": "[]"}
        return None
    if kind in ("double", "float") and len(raw) > 1 and raw[-1] in "fF" and _FLOAT_RE.match(raw[:-1]):
        return {"kind": "literal", "value": raw[:-1]}
    if raw == "true" or raw == "false":
        if kind == "bool":
            return {"kind": "literal", "value": raw}
        return None
    if _INT_RE.match(raw):
        if kind == "bool":
            return {"kind": "literal", "value": "true" if int(raw) != 0 else "false"}
        if kind in ("double", "float"):
            return {"kind": "literal", "value": _format_float_literal(raw)}
        if kind == "int":
            return {"kind": "literal", "value": raw}
        return None
    if _FLOAT_RE.match(raw):
        if kind in ("double", "float"):
            return {"kind": "literal", "value": _format_float_literal(raw)}
        return None
    m = _IDENT_RE.match(raw)
    if m:
        name = m.group(1)
        val = constants.get(name, getattr(cv2, name, None))
        if isinstance(val, int) and not isinstance(val, bool):
            return {"kind": "const", "name": name, "value": int(val)}
    return None


def _try_variant(
    fname: str,
    module: str,
    variant: dict[str, Any],
    variant_index: int,
    constants: dict[str, int],
    cv2: Any,
    overrides_renames: dict[str, str],
    used_constants: set[str],
    ptr_classes: set[str] | None = None,
) -> dict[str, Any]:
    if variant.get("is_constructor"):
        raise Reject("constructor")

    args = variant["args"]
    py_arglist: list[list[Any]] = variant["py_arglist"]
    nopt = int(variant["py_noptargs"])
    first_optional = len(py_arglist) - nopt

    # ---- outputs ----
    outputs: list[dict[str, Any]] = []
    out_arg_indices: set[int] = set()
    for oname, argno in variant["py_outlist"]:
        if argno == -1:
            rettype = variant["rettype"]
            if not rettype:
                raise Reject("retval entry without C++ return type")
            pm = re.match(r"^Ptr<([A-Za-z_][A-Za-z0-9_]*)>$", rettype)
            if pm and ptr_classes and pm.group(1) in ptr_classes:
                cls = pm.group(1)
                outputs.append({"name": oname, "source": "retval", "kind": "ptr", "moon_type": cls, "cpp_type": rettype, "class": cls})
                continue
            if rettype not in RETTYPE_TYPES:
                raise Reject(f"unsupported return type {rettype!r}")
            kind, moon = RETTYPE_TYPES[rettype]
            outputs.append(
                {"name": oname, "source": "retval", "kind": kind, "moon_type": moon, "cpp_type": rettype}
            )
        elif argno >= 0:
            a = args[argno]
            if not a["outputarg"]:
                raise Reject(f"output list references non-output arg {a['name']!r}")
            if a["tp"] not in OUTPUT_ARG_TYPES:
                raise Reject(f"unsupported output arg type {a['tp']!r} ({a['name']})")
            okind, omoon = OUTPUT_ARG_TYPES[a["tp"]]
            out_arg_indices.add(argno)
            outputs.append(
                {"name": oname, "source": "arg", "kind": okind, "moon_type": omoon, "cpp_type": a["tp"],
                 "io": bool(a["inputarg"] and a["outputarg"])}
            )
        else:
            raise Reject(f"unsupported output index {argno}")

    factory_cls = None
    success_flag = False
    if len(outputs) == 1 and outputs[0]["kind"] == "ptr" and outputs[0]["source"] == "retval":
        factory_cls = outputs[0]["class"]
        moon_return = factory_cls
        helper = "expect_object"
        shape = ("ptr",)
    else:
        if (
            fname in BOOL_SUCCESS_FUNCS
            and outputs
            and outputs[0]["source"] == "retval"
            and outputs[0]["kind"] == "bool"
        ):
            outputs = outputs[1:]
            success_flag = True
        shape = tuple(o["kind"] for o in outputs)
        if shape not in RETURN_SHAPES:
            raise Reject(f"unsupported return shape {shape!r}")
        moon_return, helper = RETURN_SHAPES[shape]

    # ---- inputs ----
    inputs: list[dict[str, Any]] = []
    input_by_argno: dict[int, dict[str, Any]] = {}
    skipped_argnos: set[int] = set()
    skipped_optional: list[str] = []
    used_labels: set[str] = set()
    stopped = False

    for pos, (argname, argno) in enumerate(py_arglist):
        a = args[argno]
        if a["outputarg"] and not a["inputarg"]:
            # Pure output arg (e.g. dst) that Python exposes as optional input slot: dropped.
            continue
        if a["inputarg"] and a["outputarg"] and a["tp"] not in ("vector_KeyPoint", "Mat"):
            raise Reject(f"in/out argument {a['name']!r} not supported")
        is_optional = pos >= first_optional
        if stopped:
            skipped_argnos.add(argno)
            skipped_optional.append(a["name"])
            continue

        tp = a["tp"]
        if tp not in INPUT_TYPES:
            if is_optional:
                stopped = True
                skipped_argnos.add(argno)
                skipped_optional.append(a["name"])
                continue
            raise Reject(f"unsupported input type {tp!r} for required arg {a['name']!r}")
        kind, moon_type = INPUT_TYPES[tp]

        if not is_optional:
            if a.get("defval"):
                raise Reject(f"required arg {a['name']!r} unexpectedly has a default")
            default = None
        else:
            default = _parse_default(a, kind, constants, cv2)
            if default is None:
                stopped = True
                skipped_argnos.add(argno)
                skipped_optional.append(a["name"])
                continue

        label = _clean_label(a["name"], overrides_renames, used_labels)
        if a["inputarg"] and a["outputarg"]:
            base_label = label + "_in"
            label = base_label
            k = 2
            while label in used_labels:
                label = f"{base_label}_{k}"
                k += 1
            used_labels.add(label)
        entry = {
            "name": a["name"],
            "label": label,
            "kind": kind,
            "moon_type": moon_type,
            "cpp_type": tp,
            "required": not is_optional,
            "default": default,
        }
        inputs.append(entry)
        input_by_argno[argno] = entry
        if default is not None and default["kind"] == "const":
            used_constants.add(default["name"])

    # Required inputs must precede optional ones (MoonBit signature validity).
    seen_optional = False
    for inp in inputs:
        if not inp["required"]:
            seen_optional = True
        elif seen_optional:
            raise Reject("required input after optional input after dropping dst")

    # ---- C++ call order ----
    # All output args and exposed inputs must appear before the first skipped arg in C++ order.
    first_skipped = min(skipped_argnos) if skipped_argnos else len(args) + 1
    cpp_call_order: list[dict[str, str]] = []
    for i, a in enumerate(args):
        if a["outputarg"] and not a["inputarg"]:
            if i > first_skipped:
                raise Reject(f"output arg {a['name']!r} appears after a skipped optional arg")
            cpp_call_order.append({"dir": "out", "ref": a["name"]})
            continue
        if not a["inputarg"]:
            raise Reject(f"unknown argument kind for {a['name']!r}")
        if i in input_by_argno:
            if i > first_skipped:
                raise Reject(f"exposed input {a['name']!r} appears after a skipped optional arg")
            if a["inputarg"] and a["outputarg"]:
                cpp_call_order.append({"dir": "out", "ref": a["name"]})
            else:
                cpp_call_order.append({"dir": "in", "ref": input_by_argno[i]["label"]})
        elif i in skipped_argnos:
            continue
        else:
            raise Reject(f"argument {a['name']!r} missing from Python arg list")

    return {
        "name": fname,
        "module": module,
        "namespace": variant.get("namespace", "cv"),
        "variant_index": variant_index,
        "py_prototype": variant["py_prototype"],
        "inputs": inputs,
        "outputs": outputs,
        "cpp_call_order": cpp_call_order,
        "moon_return": moon_return,
        "helper": helper,
        "success_flag": success_flag,
        "factory_class": factory_cls,
        "is_method": False,
        "owner_class": None,
        "method_name": None,
        "skip_shim": False,
        "shim_symbol": f"mbcv_{module}_{fname}",
        "adapter_symbol": f"mbcv_mbt_{module}_{fname}",
        "skipped_optional": skipped_optional,
    }


def normalize(
    raw: dict[str, Any],
    allowlist_path: str | Path = DEFAULT_ALLOWLIST,
    overrides_path: str | Path = DEFAULT_OVERRIDES,
    cv2_module: Any = None,
) -> tuple[list[dict[str, Any]], list[dict[str, Any]], dict[str, Any]]:
    if cv2_module is None:
        import cv2 as cv2_module  # type: ignore

    allow = _load_toml(Path(allowlist_path))
    overrides = _load_toml(Path(overrides_path))
    renames: dict[str, str] = dict(overrides.get("param_renames", {}))
    skip_shim = set(overrides.get("skip_shim", {}).get("symbols", []))

    constants: dict[str, int] = dict(raw.get("constants", {}))
    used_constants: set[str] = set()

    entries: list[dict[str, Any]] = []
    unsupported: list[dict[str, Any]] = []
    report: dict[str, Any] = {"functions": []}

    for module, cfg in allow.items():
        for fname in cfg.get("functions", []):
            variants = raw.get("functions", {}).get(fname, [])
            mod_variants = [
                (idx, v)
                for idx, v in enumerate(variants)
                if v.get("source_module") == module and not v.get("is_constructor")
            ]
            fn_report: dict[str, Any] = {
                "module": module,
                "function": fname,
                "variant_count": len(mod_variants),
                "attempts": [],
                "selected": None,
            }
            if not mod_variants:
                unsupported.append({"module": module, "function": fname, "reasons": ["not found in parsed headers"]})
                fn_report["error"] = "not found"
                report["functions"].append(fn_report)
                continue

            selected_entry: dict[str, Any] | None = None
            for idx, v in mod_variants:
                try:
                    entry = _try_variant(
                        fname, module, v, idx, constants, cv2_module, renames, used_constants
                    )
                except Reject as exc:
                    fn_report["attempts"].append(
                        {"variant": idx, "py_prototype": v.get("py_prototype", ""), "rejected": str(exc)}
                    )
                    continue
                fn_report["attempts"].append(
                    {"variant": idx, "py_prototype": v.get("py_prototype", ""), "selected": True}
                )
                entry["skip_shim"] = f"{module}.{fname}" in skip_shim
                selected_entry = entry
                break

            if selected_entry is None:
                reasons = [a["rejected"] for a in fn_report["attempts"]]
                unsupported.append({"module": module, "function": fname, "reasons": reasons})
                fn_report["error"] = "no supported variant"
            else:
                entries.append(selected_entry)
                fn_report["selected"] = selected_entry["variant_index"]
                fn_report["py_prototype"] = selected_entry["py_prototype"]
                fn_report["moon_return"] = selected_entry["moon_return"]
                fn_report["skipped_optional"] = selected_entry["skipped_optional"]
            report["functions"].append(fn_report)

    report["selected_count"] = len(entries)
    report["unsupported_count"] = len(unsupported)
    report["used_constants"] = sorted(used_constants)
    return entries, unsupported, report


def main() -> None:
    import argparse

    here = Path(__file__).parent
    ap = argparse.ArgumentParser()
    ap.add_argument("--raw", default=str(here / "out" / "raw_ir.json"))
    ap.add_argument("--out", default=str(here / "out" / "normalized.json"))
    ap.add_argument("--allowlist", default=str(DEFAULT_ALLOWLIST))
    ap.add_argument("--overrides", default=str(DEFAULT_OVERRIDES))
    args = ap.parse_args()
    raw = json.loads(Path(args.raw).read_text(encoding="utf-8"))
    entries, unsupported, report = normalize(raw, args.allowlist, args.overrides)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(entries, indent=2, sort_keys=True), encoding="utf-8")
    (out.parent / "unsupported.json").write_text(json.dumps(unsupported, indent=2), encoding="utf-8")
    print(f"normalize: {len(entries)} functions selected, {len(unsupported)} unsupported")
    for u in unsupported:
        print(f"  SKIP {u['module']}.{u['function']}: {u['reasons'][:2]}")


if __name__ == "__main__":
    main()


def normalize_classes(
    raw: dict[str, Any],
    allowlist_path: str | Path = DEFAULT_ALLOWLIST,
    overrides_path: str | Path = DEFAULT_OVERRIDES,
    cv2_module: Any = None,
    used_constants: set[str] | None = None,
) -> tuple[list[dict[str, Any]], dict[str, dict[str, Any]], list[dict[str, Any]], list[dict[str, Any]], list[dict[str, Any]]]:
    """Normalize class factories (Ptr<Class>), constructors and bound methods.

    Returns (classes, factories_by_class, method_entries, constructor_entries, unsupported).
    """
    if cv2_module is None:
        import cv2 as cv2_module  # type: ignore
    allow = _load_toml(Path(allowlist_path))
    overrides = _load_toml(Path(overrides_path))
    renames: dict[str, str] = dict(overrides.get("param_renames", {}))
    constants: dict[str, int] = dict(raw.get("constants", {}))
    if used_constants is None:
        used_constants = set()

    classes_out: list[dict[str, Any]] = []
    factories: dict[str, dict[str, Any]] = {}
    method_entries: list[dict[str, Any]] = []
    constructor_entries: list[dict[str, Any]] = []
    unsupported: list[dict[str, Any]] = []

    for cname, cfg in allow.get("classes", {}).items():
        meta = raw.get("classes", {}).get(cname)
        if not meta:
            unsupported.append({"module": "classes", "function": cname, "reasons": ["class not found in parsed headers"]})
            continue
        fact_name = cfg.get("factory")
        if isinstance(fact_name, str) and fact_name.lower() == "auto":
            fact_name = None
        auto_found = False
        if not fact_name:
            candidates: list[str] = []
            for fn_name, fvs in raw.get("functions", {}).items():
                if any(v.get("rettype") == f"Ptr<{cname}>" for v in fvs):
                    if fn_name not in candidates:
                        candidates.append(fn_name)
            if candidates:
                pref = [fn_name for fn_name in candidates if fn_name.lower() == cname.lower() + "_create"]
                pref += [fn_name for fn_name in candidates if fn_name.lower() == "create" + cname.lower()]
                pref += [fn_name for fn_name in candidates if fn_name.lower().endswith("_create")]
                fact_name = (pref or sorted(candidates))[0]
                auto_found = True
        fact_variants = raw.get("functions", {}).get(fact_name, []) if fact_name else []
        module = meta.get("source_module") or "unknown"
        if module == "unknown" and fact_variants:
            module = fact_variants[0].get("source_module", "unknown")
        factory_entry: dict[str, Any] | None = None
        if fact_name:
            last_err = "no supported variant"
            for idx, v in enumerate(fact_variants):
                try:
                    e = _try_variant(fact_name, module, v, idx, constants, cv2_module, renames, used_constants, ptr_classes={cname})
                except Reject as exc:
                    last_err = str(exc)
                    continue
                if e.get("factory_class") != cname:
                    last_err = f"factory returns {e.get('factory_class')!r}, expected {cname!r}"
                    continue
                e["is_method"] = False
                e["owner_class"] = None
                e["method_name"] = None
                e["skip_shim"] = False
                factory_entry = e
                factories[cname] = e
                break
            if factory_entry is None:
                unsupported.append({"module": module, "function": str(fact_name), "reasons": [last_err]})
        for mname in cfg.get("methods", []):
            minfo = meta.get("methods", {}).get(mname)
            if not minfo:
                unsupported.append({"module": module, "function": f"{cname}.{mname}", "reasons": ["method not found"]})
                continue
            selected = None
            reasons: list[str] = []
            for idx, v in enumerate(minfo.get("variants", [])):
                try:
                    e = _try_variant(f"{cname}_{mname}", module, v, idx, constants, cv2_module, renames, used_constants)
                except Reject as exc:
                    reasons.append(str(exc))
                    continue
                e["is_method"] = True
                e["owner_class"] = cname
                e["method_name"] = mname
                e["skip_shim"] = False
                selected = e
                break
            if selected is None:
                unsupported.append({"module": module, "function": f"{cname}.{mname}", "reasons": reasons[:2]})
            else:
                method_entries.append(selected)
        ctor_cfg = cfg.get("constructors", {})
        for ctor_name, vidx in ctor_cfg.items():
            ctors = meta.get("constructors", [])
            if not isinstance(vidx, int) or vidx < 0 or vidx >= len(ctors):
                unsupported.append({"module": module, "function": f"{cname}.{ctor_name}", "reasons": ["constructor variant index out of range"]})
                continue
            v = dict(ctors[vidx])
            v["is_constructor"] = False
            v["rettype"] = f"Ptr<{cname}>"
            v["py_outlist"] = [["retval", -1]]
            try:
                e = _try_variant(f"{cname}_{ctor_name}", module, v, vidx, constants, cv2_module, renames, used_constants, ptr_classes={cname})
            except Reject as exc:
                unsupported.append({"module": module, "function": f"{cname}.{ctor_name}", "reasons": [str(exc)]})
                continue
            e["is_method"] = False
            e["is_constructor"] = True
            e["owner_class"] = cname
            e["method_name"] = ctor_name
            e["skip_shim"] = False
            constructor_entries.append(e)
        storage = "value" if constructor_entries and not any(c["name"] == cname for c in classes_out) else "ptr"
        has_ctors = any(e["owner_class"] == cname for e in constructor_entries)
        classes_out.append({"name": cname, "module": module, "factory": fact_name, "factory_auto": auto_found, "has_factory": factory_entry is not None, "storage": "value" if has_ctors else "ptr"})

    return classes_out, factories, method_entries, constructor_entries, unsupported
