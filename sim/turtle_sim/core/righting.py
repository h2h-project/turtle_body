"""Self-righting check: every resting pose of the turtle in calm water.

For every body "up" direction u (which way the turtle's own +Z points), the
turtle is rotated so that u points to world up, the heave is solved so weight
equals buoyancy, and the floating energy

    E(u) = m g (z_G - z_B)

is recorded (z_G = height of the centre of mass, z_B = height of the centre of
buoyancy, both in world metres). The hydrostatic righting moment is the slope of
E: the turtle always turns downhill on this map. So every local minimum of E is
a pose it can rest in. If the only minimum is the upright one, the turtle rights
itself from any orientation (calm water, slow motion).

Yaw about the vertical does not change E, so u alone describes the orientation.
Directions are sampled on a near-uniform Fibonacci sphere. Basins are found by
flooding: points are visited in rising energy and joined to visited neighbours;
when two basins meet, the one with the higher floor ends there, and the energy
it took to reach that meeting point is its escape energy.

Port/starboard mirror (default): the turtle is treated as balanced side to
side, so E(ux, -uy, uz) = E(ux, uy, uz). Only the port-up half of the sphere is
computed and the starboard-up half is its mirror, which halves the run time.
Front and back are never mirrored (the solar panel makes them differ). The
centre of mass's small sideways offset is set to zero for the check and
reported, so a badly unbalanced build is visible.

Limits: calm water, no waves, wind or motion. A trap narrower than the grid
spacing (~180/sqrt(n) degrees) can be missed. The sand/cement layer is taken as
fixed in the body, as in the flotation calculation.
"""
import math
import numpy as np
from scipy.optimize import brentq
from turtle_sim.core.hydrostatics import submerged, G

# Pockets shallower than this are treated as numerical ripple, not traps.
MIN_ESCAPE_J = 0.01


def fibonacci_sphere(n):
    i = np.arange(n) + .5
    phi = np.arccos(1 - 2 * i / n)
    theta = np.pi * (1 + 5 ** .5) * i
    return np.c_[np.cos(theta) * np.sin(phi), np.sin(theta) * np.sin(phi), np.cos(phi)]


def rotation_to_up(u):
    """Rotation R (body -> world) that takes body vector u to world +Z."""
    z = np.array([0., 0., 1.])
    v = np.cross(u, z)
    s = np.linalg.norm(v)
    c = float(u @ z)
    if s < 1e-9:
        return np.eye(3) if c > 0 else np.diag([1., -1., -1.])
    k = v / s
    K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    a = math.atan2(s, c)
    return np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K


def energy_map(model, up):
    """Floating energy (J) for each body up direction."""
    energy = np.empty(len(up))
    heave = 0.
    for i, u in enumerate(up):
        R = rotation_to_up(u)

        def excess(z):
            return model.rho * submerged(model.obj, z, R)[0] - model.mass
        try:
            # Neighbouring rings float at similar heights: try a narrow bracket first.
            heave = brentq(excess, heave - .12, heave + .12, xtol=1e-5)
        except ValueError:
            heave = brentq(excess, -model.depth, model.depth, xtol=1e-5)
        _, cb = submerged(model.obj, heave, R)
        zg = (R @ model.com)[2] + heave
        energy[i] = model.mass * G * (zg - cb[2])
    return energy


def basins(up, energy, neighbours=7):
    """(deepest basin's minimum index, [(minimum index, escape energy J, merge
    index)] for every other basin). Equal minima (mirror twins) are settled by
    the merge order, so the deepest is the floor of the basin left at the end,
    not simply argmin (which could name the twin that ended)."""
    n = len(up)
    near = np.argsort(-(up @ up.T), axis=1)[:, 1:neighbours + 1]
    parent = list(range(n))
    floor = list(range(n))

    def root(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a
    visited = np.zeros(n, bool)
    ended = []
    for i in np.argsort(energy):
        visited[i] = True
        for j in near[i]:
            if not visited[j]:
                continue
            a, b = root(i), root(j)
            if a == b:
                continue
            high, low = (a, b) if energy[floor[a]] > energy[floor[b]] else (b, a)
            ended.append((floor[high], float(energy[i] - energy[floor[high]]), int(i)))
            parent[high] = low
    return floor[root(0)], ended


def describe(u):
    """Plain words for a resting pose whose body up direction is u."""
    tilt = math.degrees(math.acos(float(np.clip(u[2], -1, 1))))
    if tilt < 15:
        return 'upright'
    if tilt > 150:
        return 'upside down'
    down = -np.asarray(u[:2])          # the body side that now faces the water
    side = ('on its front (bow down)' if down[0] > 0 else 'on its back end (stern down)') \
        if abs(down[0]) >= abs(down[1]) else \
        ('on its port side' if down[1] > 0 else 'on its starboard side')
    return side if tilt <= 110 else side + ', mostly upside down'


def self_righting_map(model, n=600, mirror=True):
    """Resting poses of a Hydrostatics model over all orientations."""
    sphere = fibonacci_sphere(n)
    com_offset = float(model.com[1])
    if mirror:
        half = sphere[sphere[:, 1] >= 0]                 # port side up
        twins = half[:, 1] > 1e-9                        # points on the centreline are their own mirror
        up = np.r_[half, half[twins] * [1, -1, 1]]
        saved = model.com
        model.com = saved * [1, 0, 1]                    # balanced side to side
        try:
            computed = energy_map(model, half)
        finally:
            model.com = saved
        energy = np.r_[computed, computed[twins]]
    else:
        up = sphere
        energy = energy_map(model, up)
    upright = int(np.argmax(up[:, 2]))
    deepest, ended = basins(up, energy)
    deepest = int(deepest)
    poses = []
    # The deepest basin never ends; list it first with no escape energy.
    found = [(deepest, None)] + [(m, b) for m, b, _ in ended if b >= MIN_ESCAPE_J]
    for index, escape in found:
        u = up[index]
        poses.append({'tilt_deg': math.degrees(math.acos(float(np.clip(u[2], -1, 1)))),
                      'up_body': u.tolist(), 'description': describe(u),
                      'energy_above_lowest_j': float(energy[index] - energy[deepest]),
                      'escape_j': escape, 'lowest': index == deepest})
    # Judge by whether an upright resting pose exists, not by which pose is
    # lowest: symmetric bodies have equal minima and the order is noise.
    traps = [p for p in poses if p['tilt_deg'] >= 15]
    if len(traps) == len(poses):
        verdict = 'tipped'          # it has no upright resting pose at all
    elif traps:
        verdict = 'traps'
    else:
        verdict = 'self_rights'
    return {'verdict': verdict, 'traps': traps, 'poses': poses,
            'spacing_deg': math.degrees(math.sqrt(4 * math.pi / n)),
            'mirrored': mirror, 'com_sideways_offset_mm': com_offset * 1000,
            'points': np.c_[up, energy - energy[deepest]].round(5).tolist(),
            'upright_index': upright, 'mass_kg': model.mass}
