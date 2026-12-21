"""Pixel-level parity check: run the MoonBit native tests, then compare the exported
PNG outputs (`_parity_*.png`) against Python cv2 computed on the same input.

Usage (from project root):
    uv run python tests/parity.py [--openbin C:/opencv/build/x64/vc16/bin]
"""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path

import cv2
import numpy as np

ROOT = Path(__file__).resolve().parent.parent

CASES = ["gray", "threshold", "gaussian", "canny", "dilate"]


def compare(name: str, expected: np.ndarray) -> bool:
    path = ROOT / f"_parity_{name}.png"
    if not path.exists():
        print(f"FAIL {name}: missing {path}")
        return False
    actual = cv2.imread(str(path), cv2.IMREAD_UNCHANGED)
    if actual is None:
        print(f"FAIL {name}: could not read {path}")
        return False
    ok = actual.shape == expected.shape and actual.dtype == expected.dtype and np.array_equal(actual, expected)
    if ok:
        print(f"PASS {name}: shape={actual.shape} dtype={actual.dtype}")
    else:
        print(
            f"FAIL {name}: expected shape={expected.shape} dtype={expected.dtype}, "
            f"got shape={actual.shape} dtype={actual.dtype}"
        )
        if actual.shape == expected.shape:
            print("  expected:", expected.flatten().tolist()[:32])
            print("  actual:  ", actual.flatten().tolist()[:32])
    return ok


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--openbin", default=os.environ.get("OPENCV_BIN", r"C:\opencv\build\x64\vc16\bin"))
    ap.add_argument("--skip-moon-test", action="store_true")
    args = ap.parse_args()

    if not args.skip_moon_test:
        env = os.environ.copy()
        env["PATH"] = os.pathsep.join(
            [args.openbin, str(Path.home() / ".moon" / "bin"), env.get("PATH", "")]
        )
        proc = subprocess.run(["moon", "test", "--target", "native"], cwd=ROOT, env=env)
        if proc.returncode != 0:
            print("moon test failed")
            return proc.returncode

    # Same input as cv/parity_export_test.mbt: 2x2 BGR, bytes 1..12.
    data = np.frombuffer(bytes(range(1, 13)), dtype=np.uint8).reshape(2, 2, 3).copy()
    gray = cv2.cvtColor(data, cv2.COLOR_BGR2GRAY)
    _, binary = cv2.threshold(gray, 5.0, 255.0, cv2.THRESH_BINARY)
    gauss = cv2.GaussianBlur(data, (3, 3), 1.0)
    edges = cv2.Canny(gray, 10.0, 30.0)
    kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (3, 3))
    dilated = cv2.dilate(data, kernel)

    expected = {
        "gray": gray,
        "threshold": binary,
        "gaussian": gauss,
        "canny": edges,
        "dilate": dilated,
    }
    results = [compare(name, expected[name]) for name in CASES]

    for name in CASES:
        p = ROOT / f"_parity_{name}.png"
        if p.exists():
            p.unlink()

    passed = sum(1 for r in results if r)
    print(f"parity: {passed}/{len(CASES)} cases match Python cv2")
    return 0 if all(results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
