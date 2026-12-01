import numpy as np
import pytest
import trimesh
from turtle_sim.core.hydrostatics import Hydrostatics
from turtle_sim.core.righting import self_righting_map, describe


def cube(com_z,density=100):
    # 0.2 m cube. Light (0.1 of water) so it floats flat on a face; a uniform
    # cube between ~0.21 and ~0.79 of water's density floats tilted instead.
    return Hydrostatics([trimesh.creation.box(extents=[.2,.2,.2])],.008*density,[0,0,com_z],1000)


def test_uniform_cube_rests_on_any_face():
    r=self_righting_map(cube(0.),n=300)
    assert r['verdict']=='traps'
    tilts=sorted(round(t['tilt_deg']/45)*45 for t in r['traps'])
    # four sides at 90 degrees and the upside-down face at 180
    assert tilts.count(90)==4 and tilts.count(180)==1
    # one face is the deepest (no escape energy); every other pose has one
    assert sum(t['escape_j'] is None for t in r['poses'])==1
    assert all(t['escape_j']>0 for t in r['poses'] if t['escape_j'] is not None)


def test_half_density_cube_floats_tilted():
    assert self_righting_map(cube(0.,density=500),n=300)['verdict']=='tipped'


def test_bottom_weighted_cube_always_rights_itself():
    r=self_righting_map(cube(-.07),n=300)
    assert r['verdict']=='self_rights' and not r['traps']
    assert len(r['poses'])==1 and r['poses'][0]['tilt_deg']<15 and r['poses'][0]['lowest']
    # energy rises from upright to upside down
    pts=np.array(r['points'])
    assert pts[np.argmin(pts[:,2]),3]>pts[np.argmax(pts[:,2]),3]


def test_pose_words():
    assert describe([0,0,1])=='upright'
    assert describe([0,0,-1])=='upside down'
    assert describe([0,.99,.1])=='on its starboard side'   # port faces the sky
    assert describe([-.99,0,.1])=='on its front (bow down)'


def test_mirror_matches_full_sphere_for_a_symmetric_body():
    # A box that differs front to back (offset centre of mass) but is
    # symmetric port/starboard: the mirrored half gives the same answer.
    model=Hydrostatics([trimesh.creation.box(extents=[.3,.2,.2])],1.2,[.04,0,-.02],1000)
    full=self_righting_map(model,n=300,mirror=False)
    half=self_righting_map(model,n=300,mirror=True)
    assert half['verdict']==full['verdict']
    assert sorted(round(p['tilt_deg']/10) for p in half['poses'])==sorted(round(p['tilt_deg']/10) for p in full['poses'])
    pts=np.array(half['points'])
    # every computed port-up point has a starboard-up twin with the same energy
    port=pts[pts[:,1]>1e-9]
    for p in port[:20]:
        twin=pts[np.argmin(np.linalg.norm(pts[:,:3]-p[:3]*[1,-1,1],axis=1))]
        assert np.allclose(twin[:3],p[:3]*[1,-1,1]) and twin[3]==p[3]


def test_mirror_reports_and_ignores_sideways_offset():
    model=Hydrostatics([trimesh.creation.box(extents=[.2,.2,.2])],.8,[0,.01,-.07],1000)
    r=self_righting_map(model,n=200)
    assert r['mirrored'] and r['com_sideways_offset_mm']==pytest.approx(10)
    assert model.com[1]==pytest.approx(.01)   # the model itself is left untouched


def test_mirror_twins_are_listed_once_each():
    # A uniform light cube rests on every face; the mirror makes the port and
    # starboard faces exact twins. Each face must appear exactly once.
    r=self_righting_map(cube(0.),n=300)
    words=sorted(p['description'] for p in r['poses'])
    assert words.count('on its port side')==1 and words.count('on its starboard side')==1
    assert len({tuple(np.round(p['up_body'],3)) for p in r['poses']})==len(r['poses'])
