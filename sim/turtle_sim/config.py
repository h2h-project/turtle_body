"""Validated measurement inputs, mass accounting and displacement policy."""
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field, FiniteFloat
import numpy as np
import trimesh
import manifold3d as md
from turtle_sim.geometry import COMPONENTS, GENERATED, SAND_BALLAST, load_mesh, valid_mesh
from turtle_sim.core.hydrostatics import Hydrostatics, as_manifold, as_trimesh

Vec3=tuple[FiniteFloat,FiniteFloat,FiniteFloat]

class Strict(BaseModel):
    model_config=ConfigDict(extra='forbid')

class Component(Strict):
    id: str
    installed: bool = True
    mass_kg: FiniteFloat | None = Field(default=None,ge=0)
    com_source: Literal['measured','cad_uniform'] = 'measured'
    com_m: Vec3 | None = None
    displacement: Literal['unknown','solid','sealed','flooded','contained'] = 'unknown'
    geometry_confirmed: bool = False
    uniform_shell_mm: FiniteFloat | None = Field(default=None,gt=0)
    displacement_mesh: str | None = None
    offset_m: Vec3 = (0,0,0)
    notes: str = ''

class Payload(Strict):
    id: str
    mass_kg: FiniteFloat | None = Field(default=None,gt=0)
    com_m: Vec3 | None = None
    displacement: Literal['contained','box'] = 'contained'
    size_m: Vec3 | None = None
    notes: str = ''

# Printed sand ballast container under the bottom bottle (CAD:
# lib/sand_ballast.scad). 'none' = not fitted; 'empty' = fitted, no sand;
# 'sand' = fitted, holding fill_percent of a full load. A full box of
# saturated sand is taken as full_sand_mass_kg (0.75 kg: ~355 cm3 at ~2.1
# g/cm3, pore water included). Sand settles to the floor as a level layer.
# Sealed (the default): the whole closed box displaces water, air above the
# sand. floods = True: water fills the rest of the box (and counts as mass).
# 'cement' = fitted, cast full of cement/concrete to fill_percent. Its mass is
# NOT a fixed kg: it is the CAD fill volume x cement_density_kg_m3 (2300 =
# typical hardened concrete; neat cement paste ~2000, mortar ~2100-2200).
# Weigh a test cast and enter its density for a real number.
PLA_DENSITY_KG_M3 = 1240   # estimate for the empty box when it is not weighed

class SandBallast(Strict):
    state: Literal['none','empty','sand','cement'] = 'none'
    fill_percent: FiniteFloat = Field(default=100, ge=0, le=100)
    full_sand_mass_kg: FiniteFloat = Field(default=0.75, gt=0)
    cement_density_kg_m3: FiniteFloat = Field(default=2300, gt=0)
    box_mass_kg: FiniteFloat | None = Field(default=None, gt=0)   # measured empty box (tray + lid)
    floods: bool = False

class Observation(Strict):
    id: str
    purpose: Literal['calibration','validation']='validation'
    configuration: str
    timestamp: str = ''
    water_density_kg_m3: FiniteFloat | None = Field(default=None,gt=0)
    readings_mm: dict[Literal['front_port','front_starboard','rear_port','rear_starboard'],FiniteFloat|None] = {}
    uncertainty_mm: FiniteFloat = Field(default=1,gt=0)
    roll_deg: FiniteFloat | None = None
    added_mass_kg: FiniteFloat | None = Field(default=None,ge=0)
    added_mass_position_m: Vec3 | None = None
    notes: str = ''

class Configuration(Strict):
    schema_version: Literal[1] = 1
    name: str = 'My turtle'
    density_kg_m3: FiniteFloat | None = Field(default=None,gt=0)
    density_source: Literal['measured','freshwater_reference','seawater_reference'] = 'freshwater_reference'
    assembled_mass_kg: FiniteFloat | None = Field(default=None,gt=0)
    dimensions_checked: bool = False
    bottle_dimensions_mm: dict[str,FiniteFloat|None] = {}
    components: list[Component]
    payloads: list[Payload] = []
    sand_ballast: SandBallast = SandBallast()
    observations: list[Observation] = []
    notes: str = ''


def missing(config, manifest):
    errors=[]
    if config.density_kg_m3 is None: errors.append('Select or measure water density')
    reference={'freshwater_reference':1000,'seawater_reference':1025}.get(config.density_source)
    if config.density_kg_m3 is not None and reference is not None and config.density_kg_m3 != reference:
        errors.append('Density differs from its selected reference; mark it as measured or select the reference again')
    if not config.dimensions_checked: errors.append('Verify the physical build and bottle dimensions against CAD')
    ids=[c.id for c in config.components]
    expected={c['id'] for c in manifest['components']}
    if len(ids)!=len(set(ids)): errors.append('Duplicate component IDs would count mass twice')
    if set(ids)!=expected: errors.append('Component inventory differs from the current CAD export; reload the inventory')
    if len({p.id for p in config.payloads})!=len(config.payloads) or any(p.id in ids for p in config.payloads):
        errors.append('Payload IDs must be unique and distinct from CAD components')
    for c in config.components:
        if not c.installed: continue
        prefix=COMPONENTS.get(c.id,(c.id,''))[0]
        if c.mass_kg is None: errors.append(f'{prefix}: measured mass required')
        if c.com_source=='cad_uniform' and COMPONENTS.get(c.id,('',None))[1]!='uniform':
            errors.append(f'{prefix}: measure a balance point; this group is not uniform')
        if c.com_source=='measured' and c.com_m is None:
            errors.append(f'{prefix}: measured centre of mass required')
        if not c.geometry_confirmed: errors.append(f'{prefix}: confirm displacement geometry and sealed/flooded status')
        if c.displacement=='unknown': errors.append(f'{prefix}: select displacement treatment')
        if c.displacement=='contained' and not c.notes.strip(): errors.append(f'{prefix}: identify the enclosing displaced component in notes')
        if c.displacement=='sealed' and COMPONENTS.get(c.id,('',None))[1] not in ('bottle','housing'):
            errors.append(f'{prefix}: sealed treatment is only for bottles/housings')
        if COMPONENTS.get(c.id,('',None))[1] in ('bottle','housing') and c.displacement=='solid':
            errors.append(f'{prefix}: choose sealed or flooded, not solid')
        if c.displacement=='flooded' and not c.displacement_mesh:
            if not c.uniform_shell_mm or COMPONENTS.get(c.id,('',None))[1]!='bottle':
                errors.append(f'{prefix}: flooded cavity needs an uploaded solid-wall mesh (ordinary bottles may use a measured uniform shell thickness)')
    for p in config.payloads:
        if p.mass_kg is None: errors.append(f'{p.id}: measured load mass required')
        if p.com_m is None: errors.append(f'{p.id}: measured load centre required')
        if p.displacement=='box' and (p.size_m is None or min(p.size_m)<=0):
            errors.append(f'{p.id}: immersed box needs three positive measured dimensions')
        if p.displacement=='contained' and not p.notes.strip():
            errors.append(f'{p.id}: identify its enclosing displaced component in notes')
    if config.sand_ballast.state!='none':
        if 'sand_ballast' not in manifest:
            errors.append('Sand ballast container: export CAD again to include it')
        frame=next((c for c in config.components if c.id=='ballast_frame'),None)
        if frame is None or not frame.installed:
            errors.append('Sand ballast container: it sits on the ballast frame; install that group first')
    return errors


def shell(mesh, thickness_mm):
    obj=as_manifold(mesh)
    # Explicit uniform-wall model; all closure walls have this thickness too.
    inner=obj.minkowski_difference(md.Manifold.sphere(thickness_mm/1000,8))
    if inner.is_empty():
        raise ValueError('Uniform shell thickness removes the entire bottle interior')
    return valid_mesh(as_trimesh(obj-inner),'Flooded uniform shell')


def build_model(config, manifest):
    issues=missing(config,manifest)
    if issues: raise ValueError('\n'.join(issues))
    data={c['id']:c for c in manifest['components']}
    total=0.; weighted=np.zeros(3); meshes=[]
    for c in config.components:
        if not c.installed: continue
        part=data[c.id]
        center=np.array(part['centroid_m'] if c.com_source=='cad_uniform' else c.com_m)+c.offset_m
        total+=c.mass_kg; weighted+=c.mass_kg*center
        if c.displacement=='contained': continue
        if c.displacement_mesh:
            # Only server-issued upload IDs, never arbitrary paths.
            import re
            if not re.fullmatch(r'[a-f0-9]{32}\.stl',c.displacement_mesh):
                raise ValueError(f'{c.id}: invalid displacement upload ID')
            from turtle_sim.geometry import ROOT
            import os
            from pathlib import Path
            mesh=load_mesh(Path(os.environ.get('TURTLE_SIM_DATA', str(ROOT/'sim/data')))/'meshes'/c.displacement_mesh,c.id)
        else:
            mesh=load_mesh(GENERATED/part['mesh'],c.id)
            if c.displacement=='flooded': mesh=shell(mesh,c.uniform_shell_mm)
        mesh.apply_translation(c.offset_m)
        meshes.append(mesh)
    for p in config.payloads:
        total+=p.mass_kg;weighted+=p.mass_kg*np.array(p.com_m)
        if p.displacement=='box':
            mesh=trimesh.creation.box(extents=p.size_m)
            mesh.apply_translation(p.com_m);meshes.append(mesh)
    sand=sand_ballast_loads(config,manifest)
    if sand:
        for mass,com in sand['loads']:
            total+=mass;weighted+=mass*np.array(com)
        meshes.append(sand['envelope'])
    if total<=0: raise ValueError('Total measured mass must be positive')
    return Hydrostatics(meshes,total,weighted/total,config.density_kg_m3)


def settled_layer(fill, fraction):
    """Volume and centroid of the lowest `fraction` of a fill space, cut level (body Z)."""
    obj=as_manifold(fill)
    lo,hi=fill.bounds[:,2]
    target=fraction*obj.volume()
    for _ in range(50):
        h=(lo+hi)/2
        # trim_by_plane keeps the side the normal points to: -z >= -h, i.e. z <= h
        if obj.trim_by_plane((0.,0.,-1.),-h).volume()<target: lo=h
        else: hi=h
    layer=obj.trim_by_plane((0.,0.,-1.),-(lo+hi)/2)
    m=as_trimesh(layer)
    return layer.volume(),m.center_mass


def sand_ballast_loads(config, manifest):
    """Mass loads (kg, body-frame centre) and displacement mesh of the sand box."""
    sb=config.sand_ballast
    if sb.state=='none': return None
    info=manifest['sand_ballast']
    env=load_mesh(GENERATED/info['mesh'],SAND_BALLAST)
    fill=load_mesh(GENERATED/info['fill_mesh'],SAND_BALLAST+' fill')
    v_env,v_fill=info['envelope_volume_m3'],info['fill_volume_m3']
    c_env,c_fill=np.array(info['centroid_m']),np.array(info['fill_centroid_m'])
    shell_c=(v_env*c_env-v_fill*c_fill)/(v_env-v_fill)
    box_kg=sb.box_mass_kg if sb.box_mass_kg is not None else (v_env-v_fill)*PLA_DENSITY_KG_M3
    loads=[(box_kg,shell_c)]
    fraction=sb.fill_percent/100 if sb.state in ('sand','cement') else 0.
    # Sand: a full load is a fixed kg. Cement: fill volume x density.
    sand_kg=fraction*(v_fill*sb.cement_density_kg_m3 if sb.state=='cement' else sb.full_sand_mass_kg)
    v_sand,c_sand=0.,c_fill
    if sand_kg>0:
        v_sand,c_sand=(v_fill,c_fill) if fraction>=1 else settled_layer(fill,fraction)
        loads.append((sand_kg,c_sand))
    water_kg=0.
    if sb.floods and v_fill-v_sand>1e-12:
        water_kg=(v_fill-v_sand)*config.density_kg_m3
        loads.append((water_kg,(v_fill*c_fill-v_sand*np.asarray(c_sand))/(v_fill-v_sand)))
    total=sum(m for m,_ in loads)
    com=sum(m*np.asarray(c) for m,c in loads)/total
    summary={'state':sb.state,'fill_percent':fraction*100,'box_kg':box_kg,
             'box_mass_source':'measured' if sb.box_mass_kg is not None else 'estimated_pla',
             'fill_material':sb.state if sb.state in ('sand','cement') else None,
             'sand_kg':sand_kg,'fill_kg':sand_kg,'water_kg':water_kg,'total_kg':total,'centre_m':com.tolist(),
             'displaced_m3':v_env,'floods':sb.floods}
    return {'loads':loads,'envelope':env,'summary':summary}


def calculate(config_dict, manifest):
    config=Configuration.model_validate(config_dict)
    model=build_model(config,manifest)
    rulers=[]
    for r in manifest['rulers']:
        fin_id='front_fin' if r['fin']=='front' else 'rear_fin'
        c=next(c for c in config.components if c.id==fin_id)
        if c.installed:
            rulers.append({**r,'zero_m':(np.array(r['zero_m'])+c.offset_m).tolist()})
    result=model.solve(rulers)
    result['configuration']=config.model_dump(mode='json')
    result['cad_fingerprint']=manifest['fingerprint']
    result['warnings']=[]
    sand=sand_ballast_loads(config,manifest)
    if sand:
        result['sand_ballast']=sand['summary']
        if sand['summary']['box_mass_source']=='estimated_pla':
            result['warnings'].append('Sand ballast box mass is estimated from its CAD plastic volume; weigh the empty tray + lid.')
    if config.assembled_mass_kg:
        result['assembled_mass_difference_kg']=model.mass-config.assembled_mass_kg
        if abs(model.mass-config.assembled_mass_kg)>0.01*config.assembled_mass_kg:
            result['warnings'].append('Component total differs from independent assembled mass by more than 1%; check missing or double-counted equipment.')
    if result['status']=='equilibrium':
        predicted={r['id']:r for r in result['equilibria'][result['selected']]['rulers']}
        comparisons=[]
        for obs in config.observations:
            # A historical observation must not silently validate today's loading.
            if obs.configuration!=config.name or obs.water_density_kg_m3 is None or not np.isclose(obs.water_density_kg_m3,config.density_kg_m3):
                continue
            comparisons.append({'id':obs.id,'purpose':obs.purpose,'uncertainty_mm':obs.uncertainty_mm,
                'residuals_mm':{key:predicted[key]['reading_mm']-value
                    for key,value in obs.readings_mm.items() if key in predicted and value is not None and predicted[key]['in_range']}})
        result['comparisons']=comparisons
    return result


def self_righting(config_dict, manifest, n=600):
    """Every calm-water resting pose over all orientations (core/righting.py)."""
    from turtle_sim.core.righting import self_righting_map
    config=Configuration.model_validate(config_dict)
    model=build_model(config,manifest)
    if model.rho*model.obj.volume()<=model.mass*(1+1e-6):
        raise ValueError('The turtle does not float with these measurements, so there is no resting pose to check.')
    result=self_righting_map(model,n)
    result.update({'kind':'self_righting','configuration':config.model_dump(mode='json'),
                   'cad_fingerprint':manifest['fingerprint'],
                   'conventions':{'up_body':'the body direction (+X forward, +Y port, +Z up) that points to the sky in that pose',
                                  'energy_j':'m g (z_G - z_B) above the lowest pose; the turtle turns downhill',
                                  'escape_j':'extra energy needed to leave that pose toward a lower one'},
                   'warnings':['Calm water only: waves, wind on the sail and motion are not modelled.',
                               f"Orientations are checked about every {result['spacing_deg']:.0f}°; a narrower trap can be missed.",
                               'Sand or cement is held fixed in the box, as in the flotation calculation.']})
    offset=result['com_sideways_offset_mm']
    result['warnings'].append(
        'Port and starboard are treated as mirror images (balanced side to side); front and back are checked separately. '
        +(f"The measured centre of mass is {abs(offset):.1f} mm to {'port' if offset>0 else 'starboard'}: "
          'balance the bottles, or the real turtle favours that side.' if abs(offset)>=2 else
          f"The measured centre of mass is within {max(abs(offset),0.1):.1f} mm of the centreline."))
    sand=sand_ballast_loads(config,manifest)
    if sand and sand['summary']['box_mass_source']=='estimated_pla':
        result['warnings'].append('Sand ballast box mass is estimated from its CAD plastic volume; weigh the empty tray + lid.')
    return result
