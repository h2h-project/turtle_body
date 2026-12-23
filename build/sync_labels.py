#!/usr/bin/env python3
"""Vendor turtle_labels master artwork into lib/labels/ as OpenSCAD outlines.

turtle_labels (the sibling repo, default ~/Repositories/WebstormProjects/turtle_labels) owns
the label artwork. Its masters keep LIVE text, which OpenSCAD's import() drops,
so each master listed in LABELS is flattened here:

  1. Inkscape: --export-text-to-path --export-plain-svg (needs the label fonts
     installed, as turtle_labels' own exporter does);
  2. OpenSCAD: import() the flat SVG and export it again as 2D SVG, which
     applies every transform, flattens curves and unions overlapping glyphs;
  3. Python: parse those polygons, drop points that lie within TOL mm of a
     straight line, centre the outline on the origin, and write
     lib/labels/<id>.scad -- functions + one module, nothing else, so
     build/bundle.py inlines it and every bundle stays a single file.

The generated file records the master's SHA-256. A run where the hash still
matches does nothing, so build/build.py can call this every time. --check only
compares hashes (no Inkscape needed) and fails on a stale label; lint uses it.
With no turtle_labels checkout the vendored files are used as they are.

Usage:
    build/sync_labels.py                 # refresh any stale label
    build/sync_labels.py --check         # nonzero exit if one is stale
    build/sync_labels.py --force         # re-flatten all
    build/sync_labels.py --labels-dir PATH
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_lib import find_openscad, repo_root  # noqa: E402

# id -> master SVG (relative to the turtle_labels root). The id names the
# generated lib/labels/<id>.scad and its lbl_<id>_*() functions / module.
LABELS = {
    "hopeturtles_org": "master/hopeturtles-org.svg",
    "aid": "master/aid.svg",
}

# Bump when the generated file's content rules change, so every label is
# re-flattened even though no master changed.
FORMAT = 3
TOL = 0.01          # mm at the master's own size: max deviation when thinning points
_HASH_LINE = re.compile(r"^// source-sha256: ([0-9a-f]{64}) format (\d+)", re.M)
_TOK = re.compile(r"[MLZmlz]|-?\d*\.?\d+(?:[eE][-+]?\d+)?")


def find_labels_dir(cli_value: str | None) -> Path | None:
    """--labels-dir, $TURTLE_LABELS_DIR, ~/Repositories/WebstormProjects/turtle_labels,
    then a ../turtle_labels sibling (same order as export_inventory.py)."""
    explicit = [cli_value, os.environ.get("TURTLE_LABELS_DIR")]
    for c in explicit + [Path.home() / "Repositories" / "WebstormProjects" / "turtle_labels",
                         repo_root().parent / "turtle_labels"]:
        if not c:
            continue
        p = Path(c).expanduser().resolve()
        if (p / "master").is_dir():
            return p
        if c in explicit:
            raise SystemExit(f"sync_labels: {p} is not a turtle_labels checkout")
    return None


def out_path(label_id: str) -> Path:
    return repo_root() / "lib" / "labels" / f"{label_id}.scad"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def vendored_hash(label_id: str) -> str | None:
    p = out_path(label_id)
    if not p.exists():
        return None
    m = _HASH_LINE.search(p.read_text(encoding="utf-8"))
    return f"{m.group(1)} format {m.group(2)}" if m else None


def labels_commit(labels: Path, master_rel: str) -> str:
    try:
        head = subprocess.run(["git", "-C", str(labels), "rev-parse", "--short", "HEAD"],
                              capture_output=True, text=True, timeout=10).stdout.strip()
        dirty = subprocess.run(["git", "-C", str(labels), "status", "--porcelain", "--", master_rel],
                               capture_output=True, text=True, timeout=10).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return "unknown"
    return (head or "unknown") + (" + uncommitted edits" if dirty else "")


# --------------------------------------------------------------------------- #
# flattening
# --------------------------------------------------------------------------- #

def parse_openscad_svg(text: str) -> list[list[tuple[float, float]]]:
    """Contours of an OpenSCAD 2D SVG export, back in OpenSCAD's Y-up frame."""
    polys = []
    for d in re.findall(r'<path[^>]*\sd="([^"]*)"', text):
        cur, nums = None, []
        for tk in _TOK.findall(d):
            if tk in "MLZmlz":
                if tk in "MmZz" and cur:
                    polys.append(cur)
                cur = [] if tk in "Mm" else (None if tk in "Zz" else cur)
                continue
            nums.append(float(tk))
            if len(nums) == 2:
                cur = [] if cur is None else cur
                cur.append((nums[0], -nums[1]))
                nums = []
        if cur:
            polys.append(cur)
    return [p for p in polys if len(p) >= 3]


def _seg_dist(p, a, b) -> float:
    (px, py), (ax, ay), (bx, by) = p, a, b
    dx, dy = bx - ax, by - ay
    L2 = dx * dx + dy * dy
    if L2 == 0:
        return ((px - ax) ** 2 + (py - ay) ** 2) ** 0.5
    t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / L2))
    return ((px - ax - t * dx) ** 2 + (py - ay - t * dy) ** 2) ** 0.5


def _dp(pts, tol):
    """Douglas-Peucker on an open polyline (iterative)."""
    keep = [False] * len(pts)
    keep[0] = keep[-1] = True
    stack = [(0, len(pts) - 1)]
    while stack:
        i, j = stack.pop()
        best, k = -1.0, -1
        for m in range(i + 1, j):
            d = _seg_dist(pts[m], pts[i], pts[j])
            if d > best:
                best, k = d, m
        if best > tol:
            keep[k] = True
            stack += [(i, k), (k, j)]
    return [p for p, f in zip(pts, keep) if f]


def simplify(ring, tol):
    """Thin a closed ring; split at the vertex farthest from the first."""
    if len(ring) < 8:
        return ring
    far = max(range(len(ring)), key=lambda i: (ring[i][0] - ring[0][0]) ** 2
              + (ring[i][1] - ring[0][1]) ** 2)
    a = _dp(ring[:far + 1], tol)
    b = _dp(ring[far:] + [ring[0]], tol)
    out = a[:-1] + b[:-1]
    return out if len(out) >= 3 else ring


def flatten(master: Path, osc: str, inkscape: str) -> list[list[tuple[float, float]]]:
    # Snap Inkscape cannot write to /tmp or to hidden folders in $HOME, so the
    # scratch folder lives (briefly) in the repo root.
    work = Path(tempfile.mkdtemp(prefix="tmp-labels-", dir=repo_root()))
    try:
        flat = work / "flat.svg"
        # object-stroke-to-path: OpenSCAD's import() ignores fill:none and fills a
        # stroked outline solid (aid.svg's border swallowed its text), so
        # strokes become filled outlines first.
        proc = subprocess.run([inkscape, "--actions=select-all:all;object-stroke-to-path",
                               "--export-text-to-path", "--export-plain-svg",
                               "--export-type=svg", f"--export-filename={flat}", str(master)],
                              capture_output=True, text=True, timeout=180)
        if not flat.exists():
            raise RuntimeError(f"Inkscape did not write {flat}:\n{proc.stderr[-800:]}")
        if "<text" in flat.read_text(encoding="utf-8"):
            raise RuntimeError("text survived Inkscape's text-to-path (missing font?)")
        scad, svg = work / "imp.scad", work / "out.svg"
        scad.write_text(f'import("{flat.as_posix()}");\n', encoding="utf-8")
        proc = subprocess.run([osc, "-o", str(svg), str(scad)],
                              capture_output=True, text=True, timeout=300)
        if not svg.exists():
            raise RuntimeError(f"OpenSCAD could not flatten the SVG:\n{proc.stderr[-800:]}")
        return parse_openscad_svg(svg.read_text(encoding="utf-8"))
    finally:
        shutil.rmtree(work, ignore_errors=True)


def write_scad(label_id: str, master_rel: str, digest: str, commit: str, polys) -> tuple[int, list]:
    polys = [simplify(p, TOL) for p in polys]
    xs = [x for p in polys for x, _ in p]
    ys = [y for p in polys for _, y in p]
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    size = [max(xs) - min(xs), max(ys) - min(ys)]
    pts, paths = [], []
    for p in polys:
        paths.append(list(range(len(pts), len(pts) + len(p))))
        pts += [(x - cx, y - cy) for x, y in p]

    def row(items, per):
        return ",\n".join("    " + ",".join(items[i:i + per]) for i in range(0, len(items), per))

    f = lambda v: f"{v:.3f}".rstrip("0").rstrip(".")  # noqa: E731
    pts_s = row([f"[{f(x)},{f(y)}]" for x, y in pts], 8)
    paths_s = ",\n".join("    [" + ",".join(map(str, p)) + "]" for p in paths)
    n = f"lbl_{label_id}"
    text = f"""\
// ==========================================================================
//  GENERATED FILE -- DO NOT EDIT. Written by build/sync_labels.py from the
//  turtle_labels repository. Edit the master SVG there (in Inkscape), then
//  run: python3 build/build.py   (or build/sync_labels.py)
//
//  source: turtle_labels/{master_rel}
// source-sha256: {digest} format {FORMAT}
//  turtle_labels commit: {commit}
//  Artwork: CC BY-SA 4.0 (turtle_labels). Glyph outlines from OFL fonts.
//
//  Outline in mm at the master's own size, centred on the origin, Y up as
//  the artwork reads. {len(paths)} contours, {len(pts)} points (thinned to {TOL} mm).
// ==========================================================================

function {n}_size() = [{f(size[0])}, {f(size[1])}];

// offset: glyph contours touch at single points (serif joins, overlapping
// variable-font outlines); extruded as is, that is a non-closed mesh that CGAL
// silently drops from a difference(). A 1 um grow separates them.
module {n}() offset(delta = 0.001) polygon({n}_points(), {n}_paths());

function {n}_paths() = [
{paths_s}
];

function {n}_points() = [
{pts_s}
];
"""
    o = out_path(label_id)
    o.parent.mkdir(parents=True, exist_ok=True)
    o.write_text(text, encoding="utf-8")
    return len(pts), size


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="fail if a vendored label is stale")
    ap.add_argument("--force", action="store_true", help="re-flatten even if up to date")
    ap.add_argument("--labels-dir")
    args = ap.parse_args(argv)

    labels = find_labels_dir(args.labels_dir)
    if labels is None:
        print("turtle_labels checkout not found: using the vendored lib/labels/ as is "
              "(set TURTLE_LABELS_DIR to link it)")
        return 0

    stale = []
    for lid, rel in LABELS.items():
        master = labels / rel
        if not master.exists():
            print(f"FAIL  {lid}: {master} is missing in turtle_labels")
            return 1
        digest = sha256(master)
        if f"{digest} format {FORMAT}" == vendored_hash(lid) and not args.force:
            print(f"ok    {lid} ({rel})")
        else:
            stale.append((lid, rel, master, digest))

    if not stale:
        return 0
    if args.check:
        for lid, rel, *_ in stale:
            print(f"STALE lib/labels/{lid}.scad -- {rel} (or sync_labels.py) changed; "
                  f"run: python3 build/build.py")
        return 1

    inkscape = shutil.which("inkscape")
    if not inkscape:
        print("WARNING: Inkscape not found; stale labels left as they are: "
              + ", ".join(s[0] for s in stale))
        return 1
    osc = find_openscad()
    for lid, rel, master, digest in stale:
        polys = flatten(master, osc, inkscape)
        npts, size = write_scad(lid, rel, digest, labels_commit(labels, rel), polys)
        print(f"wrote lib/labels/{lid}.scad from {rel}: {len(polys)} contours, "
              f"{npts} points, {size[0]:.1f} x {size[1]:.1f} mm")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
