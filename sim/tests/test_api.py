import pytest
import yaml
from fastapi.testclient import TestClient
from turtle_sim.api import app as module
from turtle_sim.geometry import ROOT


def test_missing_measurements_save_load_and_import(tmp_path,monkeypatch):
    monkeypatch.setattr(module,'DATA',tmp_path)
    with TestClient(module.app) as client:
        c=client.get('/api/config').json()
        assert c['density_kg_m3'] is None
        assert client.put('/api/config',json=c).status_code==200
        assert client.get('/api/config').json()==c
        assert client.post('/api/import',content=yaml.safe_dump(c)).json()==c
        assert client.post('/api/import',content='schema_version: 999').status_code==422
        problems=client.post('/api/validate',json=c).json()['missing']
        assert problems
        assert client.post('/api/solve',json=c).status_code in (409,422)
        assert client.get('/api/config.yaml').status_code==200
        assert client.get('/measurement-guide').status_code==200
        assert client.get('/vendor/three.module.js').status_code==200
        assert client.get('/api/mesh/unknown').status_code==404
        assert client.put('/api/config',json=c,headers={'Origin':'https://unrelated.example'}).status_code==403


def test_invalid_mesh_upload_removed(tmp_path,monkeypatch):
    monkeypatch.setattr(module,'DATA',tmp_path)
    with TestClient(module.app) as client:
        assert client.post('/api/mesh-upload/front_fin',content=b'not STL').status_code==422
    assert not list((tmp_path/'meshes').glob('*.stl'))


def test_background_calculation_returns_snapshot(tmp_path,monkeypatch):
    import time
    from turtle_sim.config import Configuration,Component,Payload
    from turtle_sim.geometry import COMPONENTS
    # Synthetic reference shape only; these are not turtle measurements.
    m={'fingerprint':'synthetic-test','components':[{'id':k} for k in COMPONENTS],'rulers':[]}
    monkeypatch.setattr(module,'DATA',tmp_path)
    monkeypatch.setattr(module,'manifest',lambda:m)
    module.JOBS.clear()
    config=Configuration(name='synthetic-box',density_kg_m3=1000,dimensions_checked=True,
        components=[Component(id=k,installed=False) for k in COMPONENTS],
        payloads=[Payload(id='reference-box',mass_kg=4,com_m=(0,0,0),displacement='box',size_m=(.4,.3,.1))])
    with TestClient(module.app) as client:
        response=client.post('/api/solve',json=config.model_dump(mode='json'))
        assert response.status_code==200
        key=response.json()['job_id']
        for _ in range(100):
            job=client.get('/api/jobs/'+key).json()
            if job['status']!='running':break
            time.sleep(.05)
        assert job['status']=='complete',job
        result=job['result']
        assert result['status']=='equilibrium'
        assert result['configuration']['name']=='synthetic-box'
        assert result['cad_fingerprint']=='synthetic-test'
        assert (tmp_path/'runs'/f'{key}.json').exists()


def test_sailing_endpoints(tmp_path,monkeypatch):
    import time
    from turtle_sim.config import Configuration,Component,Payload
    from turtle_sim.geometry import COMPONENTS
    m={'fingerprint':'synthetic-test','components':[{'id':k} for k in COMPONENTS],'rulers':[]}
    monkeypatch.setattr(module,'DATA',tmp_path)
    monkeypatch.setattr(module,'manifest',lambda:m)
    module.JOBS.clear()
    config=Configuration(name='synthetic-box',density_kg_m3=1000,dimensions_checked=True,
        components=[Component(id=k,installed=False) for k in COMPONENTS],
        payloads=[Payload(id='reference-box',mass_kg=4,com_m=(0,0,0),displacement='box',size_m=(.4,.3,.1))])
    with TestClient(module.app) as client:
        scenarios=client.get('/api/scenarios').json()
        assert {s['id'] for s in scenarios}>={'still_water','sail_45_fixed'}
        hydro=client.get('/api/hydrodynamics').json()
        assert 'hull_cd_water_beam' in hydro['placeholders']
        body={'configuration':config.model_dump(mode='json'),'scenario':scenarios[0]}
        bad={**body,'scenario':{**scenarios[0],'servo_schedule':[]}}
        assert client.post('/api/sail/run',json=bad).status_code==422
        key=client.post('/api/sail/run',json=body).json()['job_id']
        for _ in range(200):
            job=client.get('/api/jobs/'+key).json()
            if job['status']!='running':break
            time.sleep(.05)
        # A turtle without its sail unit cannot sail; the job says so instead of crashing.
        assert job['status']=='failed' and 'sail' in job['message']


def test_geography_is_projected_about_the_start():
    with TestClient(module.app) as client:
        g=client.get('/api/geography').json()
        assert g['start']==g['default_start'] or g['start']['lat']==g['default_start']['lat']
        assert not g['start_on_land'] and len(g['land'])>10
        x0,y0,x1,y1=g['view_extent_m']
        assert x0<0<x1 and y0<0<y1                      # the start is inside the whole-sea view
        gaza=next(p for p in g['places'] if p['name']=='Gaza')
        assert gaza['country']=='Gaza' and len(g['gaza'][0])>4
        assert {'gaza_100km','antalya_20km'}<={s['id'] for s in g['launch_sites']}
        assert {'Al Mawasi','Deir al-Balah','Gaza City'}<={d['name'] for d in g['destinations']}
        assert all('x_m' in d for d in g['destinations']+g['launch_sites'])
        assert (gaza['x_m']**2+gaza['y_m']**2)**0.5==pytest.approx(100_000,rel=1e-3)
        assert client.get('/api/geography?lat=35.17&lon=33.36').json()['start_on_land']
        assert client.get('/api/geography?name=atlantis').status_code==404
        assert client.get('/api/geography?lat=95&lon=0').status_code==422
