#!/usr/bin/env python3
"""Write the 1:1 drawings of the wooden control cap, bottom plug and circuit boards.

  scads_v1.2/wood_control_cap.pdf   (1 page)
  scads_v1.2/wood_bottom_plug.pdf   (2 pages: the turning, the two cheeks)
  scads_v1.2/circuit_board_and_spacer.pdf   (2 pages: the two boards, the spacer between them)

A4 landscape, millimetres, full size unless a view says otherwise. Every
dimension is read through OpenSCAD, so re-run this after a change. The wooden
bottom plug is FROZEN (v8.4.0): its sheets read scads_v1.2/wood_bottom_plug.scad,
not lib/, and its PDF is only rewritten with --frozen-plug.
Needs pycairo (system python3) as well as OpenSCAD; not part of build.py.
"""
from __future__ import annotations
import json
import math
import subprocess
import sys
import tempfile
from pathlib import Path

import cairo

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_lib import find_openscad, read_version, repo_root  # noqa: E402

VALUES = {
    'disk_d': 'p_cap_disk_d()', 'disk_t': 'wcc_disk_t()', 'ins_d': 'wcc_insert_d()',
    'ins_h': 'p_cap_insert_len()', 'cav_d': 'wcc_cavity_d()', 'gw': 'p_cap_seal_groove_w()',
    'root_d': 'p_cap_seal_groove_root_d()', 'gz': 'wcc_groove_z()',
    'bore': 'p_cap_axle_bore_d()', 'btn_d': 'wcc_button_d()', 'btn_r': 'p_cap_button_center_r()',
    'btn_x': 'p_cap_button_offset()', 'shaft': 'wcc_shaft_len()', 'rod': 'p_axle_round_d()',
    'pipe_id': 'p_ctrl_pipe_id()', 'or_id': 'p_cap_seal_oring_id()', 'or_cs': 'p_cap_seal_oring_cs()',
    'p_disk_d': 'p_ctrl_pipe_od()', 'p_disk_t': 'wbp_base_t()', 'p_ins_h': 'ct_plug_insert_h()',
    'p_g': 'p_plug_seal_groove_z()', 'usb': 'p_cap_usbc_d()', 'bx': 'ct_board_x()',
    'half': 'ct_board_gap()/2+ct_board_t()+wbp_cheek_clear()',
    'ch_h': 'ct_board_plug_gap()+ct_cheek_rise()', 'wire_d': 'wbp_wire_d()', 'wire_y': 'wbp_wire_y()',
    'sp_l': 'ct_wood_spacer_len()', 'sp_h': 'ct_wood_spacer_h()', 'sp_t': 'ct_board_gap()',
    'sp_r': 'ct_wood_spacer_corner_r()', 'm3_d': 'ct_board_m3_d()', 'm3_z': 'ct_board_m3_inset()',
    'm3_y': 'ct_board_w()/2-ct_board_m3_inset()',
    'b_w': 'ct_board_w()', 'b_h': 'ct_board_h()', 'b_t': 'ct_board_t()', 'b_r': 'ct_board_corner()',
    'big_d': 'ct_board_big_d()', 'big_n': 'ct_board_big_n()', 'big_p': 'ct_board_big_pitch()',
    'ax_a': 'ct_board_axis_d(1)', 'ax_b': 'ct_board_axis_d(-1)', 'clear': 'ct_board_bore_clearance()',
}
WOOD, WOOD2, INK, DIM, GREY = (.96, .88, .74), (.87, .72, .52), (0, 0, 0), (.05, .25, .6), (.45, .45, .45)


def read_values(root: Path, frozen: bool) -> dict:
    names = {k: e for k, e in VALUES.items() if frozen or 'wbp_' not in e}
    with tempfile.TemporaryDirectory() as td:
        src, out = Path(td) / 'v.scad', Path(td) / 'v.echo'
        libs = ('params', 'control_board', 'control_board_spacer', 'control_tower', 'bottom_plug', 'wood_control_cap')
        files = [root / 'scads_v1.2/wood_bottom_plug.scad'] if frozen else [root / f'lib/{n}.scad' for n in libs]
        src.write_text(''.join(f'use <{f}>\n' for f in files)
                       + 'echo(V=[' + ','.join(names.values()) + ']);\n')
        subprocess.run([find_openscad(), '-o', str(out), str(src)], check=True, capture_output=True)
        line = next(ln for ln in out.read_text().splitlines() if 'V = ' in ln)
    return dict(zip(names, json.loads(line.split('V = ')[1]), strict=True))


def n(v: float) -> str:
    return f'{round(v + 1e-9, 2):g}'


class Sheet:
    def __init__(self, surface):
        self.c = c = cairo.Context(surface)
        c.scale(72 / 25.4, 72 / 25.4)

    def text(self, x, y, s, size=3.0, color=INK, align='l', bold=False, rot=0, halo=False):
        c = self.c
        c.save()
        c.select_font_face('DejaVu Sans', 0, 1 if bold else 0)
        c.set_font_size(size)
        w = c.text_extents(s).x_advance
        c.translate(x, y)
        c.rotate(rot)
        dx = {'l': 0, 'c': -w / 2, 'r': -w}[align]
        if halo:
            c.set_source_rgb(1, 1, 1)
            c.rectangle(dx - .4, -size * .8, w + .8, size)
            c.fill()
        c.set_source_rgb(*color)
        c.move_to(dx, 0)
        c.show_text(s)
        c.restore()
        return w

    def line(self, *p, w=.18, color=INK, dash=()):
        c = self.c
        c.set_source_rgb(*color)
        c.set_line_width(w)
        c.set_dash(dash)
        c.move_to(*p[0])
        for q in p[1:]:
            c.line_to(*q)
        c.stroke()
        c.set_dash(())

    def poly(self, pts, fill=None, w=.4, hatch=False):
        c = self.c
        c.new_path()
        for q in pts:
            c.line_to(*q)
        c.close_path()
        if fill:
            c.set_source_rgb(*fill)
            c.fill_preserve()
        if hatch:
            xs, ys = [q[0] for q in pts], [q[1] for q in pts]
            path = c.copy_path()
            c.save()
            c.clip()
            h = max(ys) - min(ys)
            x = min(xs) - h
            while x < max(xs):
                self.line((x, max(ys)), (x + h, min(ys)), w=.1, color=GREY)
                x += 2.2
            c.restore()
            c.new_path()
            c.append_path(path)
        c.set_source_rgb(*INK)
        c.set_line_width(w)
        c.stroke()

    def circle(self, x, y, d, fill=None, w=.4, dash=(), color=INK):
        c = self.c
        c.new_path()
        c.arc(x, y, d / 2, 0, 2 * math.pi)
        if fill:
            c.set_source_rgb(*fill)
            c.fill_preserve()
        c.set_source_rgb(*color)
        c.set_line_width(w)
        c.set_dash(dash)
        c.stroke()
        c.set_dash(())

    def cross(self, x, y, r):
        for a, b in (((x - r, y), (x + r, y)), ((x, y - r), (x, y + r))):
            self.line(a, b, w=.13, color=GREY, dash=(3, .8, .6, .8))

    def arrow(self, x, y, ang):
        c = self.c
        c.set_source_rgb(*DIM)
        c.move_to(x, y)
        for s in (-.17, .17):
            c.line_to(x - 2 * math.cos(ang + s), y - 2 * math.sin(ang + s))
        c.close_path()
        c.fill()

    def dim(self, a, b, at, s, vert=False, ext=None, out=0):
        """Dimension a..b on the line `at`. ext = where the two extension lines
        start; out = +-1 puts the text beyond that end (short gaps)."""
        P = (lambda t, o: (o, t)) if vert else (lambda t, o: (t, o))
        a, b = min(a, b), max(a, b)
        if ext is not None:
            e = ext if isinstance(ext, tuple) else (ext, ext)
            for t, e0 in zip((a, b), e):
                d = 1 if at > e0 else -1
                self.line(P(t, e0 + .8 * d), P(t, at + 1.2 * d), w=.13, color=DIM)
        short = b - a < 6.5
        la, lb = (a - 4, b + 4) if short else (a, b)
        self.line(P(la, at), P(lb, at), w=.15, color=DIM)
        ang = math.pi / 2 if vert else 0
        self.arrow(*P(a, at), ang if short else ang + math.pi)
        self.arrow(*P(b, at), ang + math.pi if short else ang)
        m = (a + b) / 2
        if out:
            m = b + 5 + 1.1 * len(s) if out > 0 else a - 5 - 1.1 * len(s)
        if vert:
            self.text(at - .9, m, s, color=DIM, align='c', rot=-math.pi / 2, halo=not short)
        else:
            self.text(m, at - .9, s, color=DIM, align='c', halo=not short)

    def leader(self, x, y, tx, ty, s, align='l'):
        self.line((x, y), (tx, ty), w=.15, color=DIM)
        self.arrow(x, y, math.atan2(y - ty, x - tx))
        self.text(tx + (.8 if align == 'l' else -.8), ty + 1, s, color=DIM, align=align)

    def frame(self, title, sub, page, version, notes, ny):
        self.c.set_source_rgb(*INK)
        self.c.set_line_width(.4)
        self.c.rectangle(7, 7, 283, 196)
        self.c.stroke()
        self.text(12, 15, title, 5, bold=True)
        self.text(12, 20.5, sub, 3)
        for i, s in enumerate(notes):
            self.text(12, ny + i * 4.6, s, 2.9)
        self.line((190, 203), (190, 186), (290, 186), w=.3)
        self.text(193, 191.5, f'Hope Turtle  v{version}   {page}', 3, bold=True)
        self.text(193, 196, 'All dimensions in mm. Print at 100 %.', 2.6)
        self.text(193, 200.3, 'CERN-OHL-S-2.0. Not yet built or tested.', 2.6)
        self.line((258, 190), (258, 193), w=.25)
        self.line((258, 191.5), (283, 191.5), w=.25)
        self.line((283, 190), (283, 193), w=.25)
        self.text(270.5, 196, 'check: 25 mm', 2.6, align='c')

    def groove_detail(self, x, y, v, inner_d, k=4):
        """One O-ring groove at k:1. (x, y) = insert surface, groove centre."""
        g, dep = v['gw'] * k / 2, (v['ins_d'] - v['root_d']) / 2 * k
        wall = (v['ins_d'] - inner_d) / 2 * k if inner_d else 30
        h = g + 12
        self.poly([(x - wall, y - h), (x, y - h), (x, y - g), (x - dep, y - g), (x - dep, y + g),
                   (x, y + g), (x, y + h), (x - wall, y + h)], WOOD, hatch=True)
        self.text(x - wall / 2, y - h - 9 if inner_d else y - h - 3, f'O-RING GROOVE  ({k}:1)', 3, bold=True, align='c')
        self.dim(y - g, y + g, x + 9, n(v['gw']), vert=True, ext=x)
        self.dim(x - dep, x, y + h + 6, n(dep / k), ext=(y + g, y + h), out=1)
        if inner_d:
            self.dim(x - wall, x - dep, y + h + 6, n((wall - dep) / k), ext=(y + h, y + g), out=0)
            self.dim(x - wall, x, y - h - 4, n(wall / k), ext=y - h)
        self.leader(x - dep, y, x + 18, y - 9, f'groove floor Ø{n(v["root_d"])}')


def cap_sheet(s, v, version):
    R, t, H = v['disk_d'] / 2, v['disk_t'], v['disk_t'] + v['ins_h']
    by = math.sqrt(v['btn_r'] ** 2 - v['btn_x'] ** 2)
    s.frame('WOODEN CONTROL CAP', 'Full size (1:1). Make 1.', 'sheet 1 of 1', version, [
        f'Blank: at least Ø{n(v["disk_d"])} x {n(H)}.',
        f'Insert goes into the Ø{n(v["pipe_id"])} pipe: measure your pipe first and leave 0.5 all round.',
        f'O-ring: one, {n(v["or_id"])} inside x {n(v["or_cs"])} thick. Ease the groove edges with sandpaper.',
        f'Steel shaft: Ø{n(v["rod"])} x {n(v["shaft"])} long.',
        'Seal all the wood, inside the holes and groove too.'], 180)
    # face view
    x, y = 72, 92
    s.text(x, 31, 'TOP FACE', 3.2, bold=True, align='c')
    s.circle(x, y, 2 * R, WOOD)
    s.circle(x, y, v['cav_d'], w=.2, dash=(2, 1))
    s.cross(x, y, R + 3)
    s.circle(x, y, 2 * v['btn_r'], w=.13, dash=(3, .8, .6, .8), color=GREY)
    s.circle(x, y, v['bore'], (1, 1, 1))
    bx = x + v['btn_x']
    s.line((bx, y - R - 8), (bx, y + by + 12), w=.13, color=GREY, dash=(3, .8, .6, .8))
    for sg in (-1, 1):
        s.circle(bx, y + sg * by, v['btn_d'], (1, 1, 1))
        s.cross(bx, y + sg * by, v['btn_d'] / 2 + 2)
    s.dim(x, bx, y - R - 5, n(v['btn_x']), ext=(y - R - 2, y - R - 2), out=1)
    s.dim(y - by, y, x + R + 7, n(round(by, 1)), vert=True, ext=(bx + 10, x + R + 3))
    s.dim(y, y + by, x + R + 7, n(round(by, 1)), vert=True, ext=(x + R + 3, bx + 10))
    s.leader(x - 2.1, y + 2.1, x - 14, y + 12, f'Ø{n(v["bore"])} shaft', 'r')
    a = math.radians(45)
    s.leader(bx - v['btn_d'] / 2 * math.cos(a), y + by + v['btn_d'] / 2 * math.sin(a), x - 13, y + R + 7,
             f'2 holes Ø{n(v["btn_d"])}, right through', 'r')
    s.text(x - R, y + R + 14, 'Dashed circle: the hollow underneath.', 2.7, GREY)
    s.text(x - 4, y - v['btn_r'] - 2, f'R{n(v["btn_r"])}', 2.8, DIM, 'r', halo=False)
    # section
    x, y = 212, 48
    s.text(x, 17, 'SECTION THROUGH THE CENTRE', 3.2, bold=True, align='c')
    ri, rc, rg, g = v['ins_d'] / 2, v['cav_d'] / 2, v['root_d'] / 2, v['gw'] / 2
    for sg in (-1, 1):
        pts = [(v['bore'] / 2, 0), (R, 0), (R, t), (ri, t)]
        z = t + v['gz']
        pts += [(ri, z - g), (rg, z - g), (rg, z + g), (ri, z + g)]
        pts += [(ri, H), (rc, H), (rc, t), (v['bore'] / 2, t)]
        s.poly([(x + sg * a_, y + b_) for a_, b_ in pts], WOOD, hatch=True)
    s.line((x - rc, y + H), (x + rc, y + H), w=.3)
    s.line((x, y - 4), (x, y + H + 4), w=.13, color=GREY, dash=(3, .8, .6, .8))
    s.dim(x - R, x + R, y - 15, f'Ø{n(v["disk_d"])}', ext=y)
    s.dim(x - v['bore'] / 2, x + v['bore'] / 2, y - 6, f'Ø{n(v["bore"])}', ext=y, out=1)
    s.dim(x - rc, x + rc, y + H + 8, f'Ø{n(v["cav_d"])}', ext=y + H)
    s.dim(x - ri, x + ri, y + H + 16, f'Ø{n(v["ins_d"])}', ext=y + H)
    s.dim(y, y + t, x + R + 8, n(t), vert=True, ext=x + R)
    s.dim(y + t, y + H, x + R + 8, n(v['ins_h']), vert=True, ext=(x + R, x + ri))
    s.dim(y, y + H, x + R + 16, n(H), vert=True, ext=(x + R, x + ri))
    edges = [0, v['gz'] - g, v['gz'] + g, v['ins_h']]
    for a_, b_ in zip(edges, edges[1:]):
        chain(s, y + t + a_, y + t + b_, x - R - 5, n(b_ - a_), x - ri)
    s.text(x, y + t + v['ins_h'] / 2, 'hollow, flat bottom', 2.9, GREY, 'c', halo=True)
    s.groove_detail(212, 151, v, v['cav_d'])


def chain(s, a, b, at, txt, ext):
    """Vertical chain dimension with ticks, upright text beside it (fits 1 mm gaps)."""
    d = 1 if at > ext else -1
    for t in (a, b):
        s.line((ext + .8 * d, t), (at + d, t), w=.13, color=DIM)
        s.line((at - .7, t + .7), (at + .7, t - .7), w=.3, color=DIM)
    s.line((at, a), (at, b), w=.15, color=DIM)
    s.text(at + 1.6 * d, (a + b) / 2 + 1, txt, 2.9, DIM, 'l' if d > 0 else 'r')


def cheek_outline(v, sg):
    """One cheek, plan, as [along the flat face, distance out from the plug centre]."""
    r, f = v['ins_d'] / 2, sg * v['bx'] + v['half']
    end = math.sqrt(r * r - f * f)
    half = [(0, f), (end, f)]
    a0 = math.acos(end / r)
    half += [(r * math.cos(a0 + (math.pi / 2 - a0) * i / 40), r * math.sin(a0 + (math.pi / 2 - a0) * i / 40))
             for i in range(1, 41)]
    return half + [(-a, b) for a, b in reversed(half)], f, end


def plug_sheet(s, v, version):
    ri, R, rg, g = v['ins_d'] / 2, v['p_disk_d'] / 2, v['root_d'] / 2, v['gw'] / 2
    body = v['p_ins_h'] + v['p_disk_t']
    s.frame('WOODEN BOTTOM PLUG', 'Full size (1:1). Make 1.', 'sheet 1 of 2', version, [
        f'Blank: at least Ø{n(v["p_disk_d"])} x {n(body)}.',
        f'Insert goes into the Ø{n(v["pipe_id"])} pipe: measure your pipe first and leave 0.5 all round.',
        f'O-ring: one, {n(v["or_id"])} inside x {n(v["or_cs"])} thick. Ease the groove edges with sandpaper.',
        'Both holes go right through.',
        'Seal all the wood, inside the holes and groove too.'], 180)
    # top view
    x, y = 68, 88
    s.text(x, 33, 'TOP VIEW, CHEEKS GLUED ON', 3.2, bold=True, align='c')
    s.circle(x, y, 2 * R, WOOD)
    s.circle(x, y, 2 * ri, WOOD, w=.3)
    faces = []
    for sg in (-1, 1):
        pts, f, _ = cheek_outline(v, sg)
        faces.append(sg * f)
        s.poly([(x + sg * b, y + a) for a, b in pts], WOOD2)
    s.cross(x, y, R + 3)
    s.circle(x, y, v['usb'], (1, 1, 1))
    wy = y - v['wire_y']
    s.circle(x, wy, v['wire_d'], (1, 1, 1))
    s.cross(x, y, v['usb'] / 2 + 2)
    s.cross(x, wy, v['wire_d'] / 2 + 2)
    s.dim(wy, y, x - R - 7, n(v['wire_y']), vert=True, ext=(x - 6, x - R - 3))
    s.leader(x + 2.1, wy - 2.1, x + R + 4, y - R - 2, f'Ø{n(v["wire_d"])} wires', 'l')
    s.leader(x + 3.9, y - 3.9, x + R + 4, y - R + 14, f'Ø{n(v["usb"])} USB', 'l')
    s.dim(x + faces[0], x, y + R + 12, n(-faces[0]), ext=(y + ri - 2, y + R + 3))
    s.dim(x, x + faces[1], y + R + 12, n(faces[1]), ext=(y + R + 3, y + ri - 8))
    s.dim(x + faces[0], x + faces[1], y + R + 20, f'{n(faces[1] - faces[0])} between cheeks', ext=(y + R + 12, y + R + 12))
    # section across the cheeks; top of the cheeks at y
    x, y = 210, 41
    s.text(x, 17, 'SECTION THROUGH THE USB HOLE', 3.2, bold=True, align='c')
    z0 = y + v['ch_h']                                    # insert top
    z1 = z0 + v['p_ins_h']                                # base upper face
    z2 = z1 + v['p_disk_t']
    gz = z1 - v['p_g']
    for sg in (-1, 1):
        hole = sg * v['usb'] / 2
        prof = [(ri, z0), (ri, gz - g), (rg, gz - g), (rg, gz + g), (ri, gz + g), (ri, z1), (R, z1), (R, z2)]
        s.poly([(x + hole, z0)] + [(x + sg * a, b) for a, b in prof] + [(x + hole, z2)], WOOD, hatch=True)
        f = abs(faces[0] if sg < 0 else faces[1])
        s.poly([(x + sg * f, y), (x + sg * ri, y), (x + sg * ri, z0), (x + sg * f, z0)], WOOD2, hatch=True)
    s.line((x, y - 4), (x, z2 + 3), w=.13, color=GREY, dash=(3, .8, .6, .8))
    s.dim(x - v['usb'] / 2, x + v['usb'] / 2, z2 + 9, f'Ø{n(v["usb"])}', ext=z2)
    s.dim(x - ri, x + ri, y - 9, f'Ø{n(v["ins_d"])}', ext=y)
    s.dim(x - R, x + R, z2 + 17, f'Ø{n(v["p_disk_d"])}', ext=z2)
    at = x + R + 7
    for a, b, e in ((y, z0, ri), (z0, z1, ri), (z1, z2, R)):
        chain(s, a, b, at, n(b - a), x + e)
    s.dim(z0, z2, at + 13, n(body), vert=True, ext=(at + 6, at + 6))
    for a, b in ((z0, gz - g), (gz - g, gz + g), (gz + g, z1)):
        chain(s, a, b, x - R - 5, n(b - a), x - ri)
    s.groove_detail(216, 155, v, None)


def cheek_sheet(s, v, version):
    s.frame('WOODEN BOTTOM PLUG: CHEEKS', 'Full size (1:1). Make 1 of each.', 'sheet 2 of 2', version, [
        f'Glue both cheeks on the flat top of the insert, round edges flush with it (R{n(v["ins_d"] / 2)}).',
        'The flat faces point at each other, with the circuit boards between them.',
        'Seal all the wood.'], 180)
    for sg, name, cx in ((-1, 'WIDE CHEEK', 78), (1, 'THIN CHEEK', 212)):
        pts, f, end = cheek_outline(v, sg)
        r, h = v['ins_d'] / 2, v['ch_h']
        base = 92                                          # page y of the flat face
        Y = lambda b: base - (b - f)                       # noqa: E731
        s.text(cx, 34, name, 3.6, bold=True, align='c')
        s.text(cx, 39, 'from above', 2.8, GREY, 'c')
        s.poly([(cx + a, Y(b)) for a, b in pts], WOOD2)
        s.line((cx, Y(r) - 3), (cx, base + 44), w=.13, color=GREY, dash=(3, .8, .6, .8))
        s.dim(base, Y(r), cx - end - 8, n(r - f), vert=True, ext=(cx - end if sg < 0 else cx - end, cx))
        a = math.radians(62)
        s.leader(cx + r * math.cos(a), Y(r * math.sin(a)), cx + r * math.cos(a) + 12, Y(r * math.sin(a)) - 8, f'R{n(r)}')
        # front face
        top = base + 22
        s.text(cx, top - 6, 'flat face, from the front', 2.8, GREY, 'c', halo=True)
        s.poly([(cx - end, top), (cx + end, top), (cx + end, top + h), (cx - end, top + h)], WOOD2)
        b = top + h
        s.dim(top, b, cx - end - 8, n(h), vert=True, ext=cx - end)
        s.dim(cx - end, cx + end, b + 7, n(round(2 * end, 1)), ext=b)


def board_sheet(s, v, version):
    w, h, t, r = v['b_w'], v['b_h'], v['b_t'], v['b_r']
    s.frame('CIRCUIT BOARDS', 'Full size (1:1). Make 2: one of each edge shape.', 'sheet 1 of 2', version, [
        f'Both boards: {n(w)} x {n(h)} x {n(t)}. All holes go right through.',
        'Nominal sizes: check them against the real boards.'], 180)
    x0, y0 = 45, 42
    s.text(x0 + h / 2, 32, 'FACE (both boards)', 3.2, bold=True, align='c')
    pts = []
    for cx, cy, a0 in ((x0 + h - r, y0 + r, -90), (x0 + h - r, y0 + w - r, 0), (x0 + r, y0 + w - r, 90), (x0 + r, y0 + r, 180)):
        pts += [(cx + r * math.cos(math.radians(a0 + 9 * i)), cy + r * math.sin(math.radians(a0 + 9 * i))) for i in range(11)]
    s.poly(pts, WOOD)
    yc, i3 = y0 + w / 2, v['m3_z']
    s.line((x0 - 3, yc), (x0 + h + 3, yc), w=.13, color=GREY, dash=(3, .8, .6, .8))
    for a in (x0 + i3, x0 + h - i3):
        for b in (y0 + i3, y0 + w - i3):
            s.circle(a, b, v['m3_d'], (1, 1, 1), w=.3)
            s.cross(a, b, v['m3_d'] / 2 + 1.5)
    big = [x0 + h / 2 + (k - (v['big_n'] - 1) / 2) * v['big_p'] for k in range(int(v['big_n']))]
    for a in big:
        s.circle(a, yc, v['big_d'], (1, 1, 1))
        s.cross(a, yc, v['big_d'] / 2 + 2)
    s.text(x0 + 11, yc - 1.5, 'bottom end', 2.7, GREY)
    b = y0 + w
    for p, q in zip([x0] + big, big + [x0 + h]):
        s.dim(p, q, b + 7, n(q - p), ext=b)
    s.dim(x0, x0 + h, b + 15, n(h), ext=b + 7)
    s.dim(x0, x0 + i3, y0 - 5, n(i3), ext=y0, out=1)
    s.dim(y0 + i3, y0 + w - i3, x0 - 7, n(w - 2 * i3), vert=True, ext=x0)
    s.dim(y0, y0 + w, x0 - 15, n(w), vert=True, ext=x0)
    s.dim(y0, y0 + i3, x0 + h + 8, n(i3), vert=True, ext=x0 + h, out=1)
    s.leader(big[-1] + v['big_d'] * .354, yc - v['big_d'] * .354, big[-1] + 13, yc - 15, f'{n(v["big_n"])} holes Ø{n(v["big_d"])}')
    s.leader(x0 + h - i3 - 1.1, b - i3 - 1.1, x0 + h - 17, b - 14, f'4 holes Ø{n(v["m3_d"])}', 'r')
    s.leader(x0 + h - r * .29, b - r * .29, x0 + h + 8, b + 4, f'R{n(r)}')
    # end views: the long edges follow the pipe bore where the board needs it
    rr = v['pipe_id'] / 2 - v['clear']
    y = 151
    for cx, ax, name in ((82, v['ax_a'], 'BOARD A, beside the thin cheek'), (210, v['ax_b'], 'BOARD B, beside the wide cheek')):
        hw = [min(w / 2, math.sqrt(rr * rr - (ax + t * k / 20) ** 2)) for k in range(21)]
        s.text(cx, y - 13, name, 3, bold=True, align='c')
        s.poly([(cx + e, y - t * k / 20) for k, e in enumerate(hw)]
               + [(cx - e, y - t * k / 20) for k, e in reversed(list(enumerate(hw)))], WOOD)
        curved = w / 2 - hw[-1] > .05
        chain(s, y - t, y, cx + w / 2 + 6, n(t), cx + w / 2)
        s.dim(cx - hw[0], cx + hw[0], y + 7, n(round(2 * hw[0], 1)), ext=y)
        if curved:
            s.dim(cx - hw[-1], cx + hw[-1], y - t - 2.5, n(round(2 * hw[-1], 1)), ext=y - t)
            s.text(cx, y + 13, f'long edges rounded to R{n(rr)}; wide face inward', 2.8, GREY, 'c')
        else:
            s.text(cx, y + 13, 'long edges square', 2.8, GREY, 'c')


def spacer_sheet(s, v, version):
    s.frame('BOARD SPACER (WOOD)', 'Full size (1:1). Make 1.', 'sheet 2 of 2', version, [
        'Sits between the two circuit boards, rounded corners down.',
        'For the wooden bottom plug. The open slot faces the WIDE cheek: both openings then sit over the holes in the plug.',
        'Seal all the wood.'], 180)
    hl, t, h, r = v['sp_l'] / 2, v['sp_t'], v['sp_h'], v['usb'] / 2
    # from above: the slotted face at the top of the page
    x, y = 148, 62
    yc = y + t / 2 - v['bx']                              # centre line of the two openings
    s.text(x, y - 24, 'FROM ABOVE', 3.2, bold=True, align='c')
    arc = [(x - r * math.cos(math.pi * i / 40), yc + r * math.sin(math.pi * i / 40)) for i in range(41)]
    s.poly([(x - hl, y), (x - r, y)] + arc + [(x + r, y), (x + hl, y), (x + hl, y + t), (x - hl, y + t)], WOOD)
    wx = x + v['wire_y']
    s.circle(wx, yc, v['wire_d'], (1, 1, 1))
    s.cross(wx, yc, v['wire_d'] / 2 + 2)
    s.line((x, y - 3), (x, y + t + 3), w=.13, color=GREY, dash=(3, .8, .6, .8))
    s.dim(x - r, x + r, y - 6, n(2 * r), ext=y)
    s.dim(x, wx, y - 14, n(v['wire_y']), ext=(y - 4, yc - 6))
    s.dim(y, yc + r, x - hl - 8, n(yc + r - y), vert=True, ext=(x - hl, x - 2))
    s.dim(y, yc, x + hl + 8, n(yc - y), vert=True, ext=(x + hl, wx + 6), out=-1)
    s.dim(y, y + t, x + hl + 18, n(t), vert=True, ext=x + hl)
    s.leader(wx + 2.1, yc + 2.1, x + hl + 5, y + t + 7, f'Ø{n(v["wire_d"])} wires, right through')
    s.leader(x - r * .7, yc + r * .7, x - 14, y + t + 7, f'USB slot, round end R{n(r)}', 'r')
    # from the side
    y = 117
    s.text(x, y - 8, 'FROM THE SIDE', 3.2, bold=True, align='c')
    b, cr = y + h, v['sp_r']
    q = [(math.pi / 2 * i / 20) for i in range(21)]
    s.poly([(x - hl, y), (x + hl, y)]
           + [(x + hl - cr + cr * math.cos(a), b - cr + cr * math.sin(a)) for a in q]
           + [(x - hl + cr - cr * math.sin(a), b - cr + cr * math.cos(a)) for a in q], WOOD)
    for m in (-1, 1):
        s.circle(x + m * v['m3_y'], b - v['m3_z'], v['m3_d'], (1, 1, 1), w=.3)
        s.cross(x + m * v['m3_y'], b - v['m3_z'], v['m3_d'] / 2 + 1.5)
    s.dim(x - v['m3_y'], x + v['m3_y'], b + 7, n(2 * v['m3_y']), ext=b - v['m3_z'] + 3)
    s.dim(x - hl, x + hl, b + 15, n(2 * hl), ext=b - cr)
    s.dim(y, b, x - hl - 8, n(h), vert=True, ext=(x - hl, x - hl + cr))
    s.dim(b - v['m3_z'], b, x + hl + 8, n(v['m3_z']), vert=True, ext=(x + hl, x + hl - cr), out=-1)
    s.leader(x + v['m3_y'] - 1.1, b - v['m3_z'] - 1.1, x + 12, y + 3, f'2 holes Ø{n(v["m3_d"])}', 'r')
    s.leader(x + hl - cr * .29, b - cr * .29, x + hl + 14, b + 8, f'R{n(cr)}')


def main() -> int:
    root, version = repo_root(), read_version()
    lib_v, frozen_v = read_values(root, False), read_values(root, True)
    frozen_sheets = (plug_sheet, cheek_sheet, spacer_sheet)
    for name, sheets in (('wood_control_cap', [cap_sheet]), ('wood_bottom_plug', [plug_sheet, cheek_sheet]),
                         ('circuit_board_and_spacer', [board_sheet, spacer_sheet])):
        if name == 'wood_bottom_plug' and '--frozen-plug' not in sys.argv[1:]:
            print('kept  scads_v1.2/wood_bottom_plug.pdf (frozen)')
            continue
        out = root / 'scads_v1.2' / f'{name}.pdf'
        surf = cairo.PDFSurface(str(out), 297 * 72 / 25.4, 210 * 72 / 25.4)
        surf.set_metadata(cairo.PDF_METADATA_TITLE, f'Hope Turtle {name} v{version}')
        for draw in sheets:
            draw(Sheet(surf), frozen_v if draw in frozen_sheets else lib_v, version)
            surf.show_page()
        surf.finish()
        print(f'wrote {out.relative_to(root)}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
