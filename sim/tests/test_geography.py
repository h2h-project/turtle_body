"""Geography: projection, coastline, landfall. Checks the map, not the weather."""
import math
import pytest
from pydantic import ValidationError
from turtle_sim.core import geography as geo
from turtle_sim.core.sailing import simulate
from test_sailing import vessel, scenario, CO


@pytest.fixture(scope='module')
def coast():
    return geo.coast('eastern_med', *geo.DEFAULT_START)


def test_projection_round_trip_and_exact_distance_from_centre():
    p = geo.Projection(*geo.DEFAULT_START)
    for lat, lon in [(31.52, 34.45), (35.34, 25.13), (36.59, 36.17), (32.0, 33.0)]:
        x, y = p.to_local(lat, lon)
        assert p.to_latlon(x, y) == pytest.approx((lat, lon), abs=1e-9)
        assert math.hypot(x, y) == pytest.approx(geo.great_circle_m(*geo.DEFAULT_START, lat, lon), rel=1e-9)
    x, y = p.to_local(geo.DEFAULT_START[0] + 0.1, geo.DEFAULT_START[1])
    assert abs(x) < 1e-6 and y > 0                       # north is +y


def test_default_start_is_100_km_off_gaza_at_sea(coast):
    assert geo.great_circle_m(*geo.GAZA, *geo.DEFAULT_START) == pytest.approx(100_000, rel=1e-4)
    assert not coast.is_land(0, 0)


@pytest.mark.parametrize('name,lat,lon,land', [
    ('Nicosia', 35.17, 33.36, True), ('Heraklion inland', 35.25, 25.2, True),
    ('Tel Aviv inland', 32.08, 34.85, True), ('Gaza inland', 31.5, 34.47, True),
    ('Rhodes', 36.25, 28.0, True), ('Cairo', 30.5, 31.2, True),
    ('Levantine basin', 33.5, 30.0, False), ('south of Cyprus', 34.0, 33.0, False),
    ('Gulf of Iskenderun', 36.6, 35.8, False),
])
def test_land_and_sea(coast, name, lat, lon, land):
    assert coast.is_land(*coast.projection.to_local(lat, lon)) is land


def test_first_landfall_on_an_eastward_line(coast):
    xs = [i * 1000.0 for i in range(200)]
    i, x, y = coast.first_landfall(xs, [0.0] * 200)
    assert xs[i - 1] < x <= xs[i] and y == pytest.approx(0, abs=1e-6)
    lat, lon = coast.projection.to_latlon(x, y)
    assert 34.6 < lon < 34.9                              # the Israeli coast near Tel Aviv
    assert coast.first_landfall([0, 1000, 2000], [0, 0, 0]) is None


def test_current_carries_the_turtle_ashore_and_the_trip_stops_there(coast):
    run = simulate(vessel(air_table=False), CO,
                   scenario(current_from_deg=270, current_speed_mps=1.0, until_landfall=True), coast=coast)
    s, lf = run['samples'], run['landfall']
    assert run['status'] == 'landfall'
    assert lf['t_s'] == s['t_s'][-1] and (lf['x_m'], lf['y_m']) == (s['x_m'][-1], s['y_m'][-1])
    assert lf['near']['name'] in ('Tel Aviv', 'Ashkelon')
    assert lf['x_m'] / 1.0 == pytest.approx(lf['t_s'], rel=0.02)   # drifting at 1 m/s
    assert len(s['t_s']) <= 20001 and run['output_step_s'] == pytest.approx(30 * 86400 / 20000)
    assert s['lat'][0] == pytest.approx(geo.DEFAULT_START[0]) and s['lon'][-1] == pytest.approx(lf['lon'])


def test_without_a_coast_the_trip_runs_its_full_length():
    run = simulate(vessel(air_table=False), CO, scenario(current_from_deg=270, current_speed_mps=1.0,
                                                          duration_s=7200))
    assert run['status'] == 'complete' and run['landfall'] is None
    assert run['samples']['lat'][0] is None


def test_scenario_rejects_a_start_on_land():
    with pytest.raises(ValidationError):
        scenario(start_lat=35.17, start_lon=33.36)          # Nicosia
    assert scenario(geography='none', start_lat=35.17, start_lon=33.36)['geography'] == 'none'


# ---- Stage M2: launch sites, Gaza segment, destinations and the voyage card.
from turtle_sim.core.voyage import voyage_report, span


def test_every_launch_site_is_at_sea_and_named(coast):
    sites = geo.launch_sites()
    assert len(sites) >= 5 and len({s['id'] for s in sites}) == len(sites)
    for s in sites:
        assert not coast.is_land(*coast.projection.to_local(s['lat'], s['lon'])), s['id']
    # Every place carries a country, used in the voyage verdict.
    assert all(p.get('country') for p in coast.places)


def test_destinations_sit_on_the_gaza_coast(coast):
    names = {d['name'] for d in coast.destinations}
    assert {'Al Mawasi', 'Deir al-Balah', 'Gaza City'} <= names
    for d in coast.destinations:
        x, y = coast.projection.to_local(d['lat'], d['lon'])
        assert coast.distance_to_gaza([x], [y])[0] == 0
        assert coast._boundary.distance(geo.Point(x, y)) < 1000      # on the simplified coastline


def test_gaza_relation(coast):
    assert coast.gaza_relation(*coast.projection.to_local(31.43, 34.34))[1] is None    # inside
    d, direction = coast.gaza_relation(*coast.projection.to_local(31.80, 34.65))       # Ashdod
    assert 20_000 < d < 35_000 and direction in ('north', 'north-east')
    d, direction = coast.gaza_relation(*coast.projection.to_local(31.26, 32.30))       # Port Said
    assert d > 150_000 and direction == 'west'


def fake_run(coast, end_latlon, landfall=True, t_end=3 * 86400 + 7 * 3600):
    x1, y1 = coast.projection.to_local(*end_latlon)
    n = 50
    xs, ys = [x1 * i / n for i in range(n + 1)], [y1 * i / n for i in range(n + 1)]
    ts = [t_end * i / n for i in range(n + 1)]
    lf = None
    if landfall:
        lf = {'t_s': t_end, 'x_m': x1, 'y_m': y1, 'lat': end_latlon[0], 'lon': end_latlon[1]}
    return {'status': 'landfall' if landfall else 'complete', 'message': '', 'landfall': lf,
            'destination': None, 'samples': {'t_s': ts, 'x_m': xs, 'y_m': ys}}


def test_verdict_landed_on_gaza(coast):
    v = voyage_report(fake_run(coast, (31.4319, 34.3395)), {}, coast)
    assert v['outcome'] == 'gaza' and v['landfall']['on_gaza_coast']
    assert v['verdict'] == 'Landed at Deir al-Balah, Gaza, after 3 d 7 h.'
    assert v['gaza']['closest_m'] == 0 and v['gaza']['time_within_s'] > 0
    assert v['distance_made_good_m'] == pytest.approx(v['distance_sailed_m'])


def test_verdict_landed_near_ashdod(coast):
    v = voyage_report(fake_run(coast, (31.80, 34.645)), {}, coast)
    assert v['outcome'] == 'landfall' and not v['landfall']['on_gaza_coast']
    assert v['verdict'].startswith('Landed near Ashdod, Israel, ') and 'km north' in v['verdict']
    assert 20_000 < v['landfall']['gaza_m'] < 35_000


def test_verdict_still_at_sea(coast):
    v = voyage_report(fake_run(coast, (32.5, 32.0), landfall=False, t_end=7 * 86400), {}, coast)
    assert v['outcome'] == 'at_sea' and v['verdict'].startswith('Still at sea after 7 d 0 h, ')
    assert 'of Gaza; closest approach' in v['verdict']
    assert voyage_report(fake_run(coast, (32.5, 32.0)), {}, None) is None


def test_span_words():
    assert [span(t) for t in (30, 2700, 5 * 3600 + 1200, 3 * 86400 + 7 * 3600)] == \
        ['30 s', '45 min', '5 h 20 min', '3 d 7 h']


def test_current_carries_the_turtle_onto_the_gaza_coast():
    start = (31.43, 34.20)
    c = geo.coast('eastern_med', *start)
    sc = scenario(start_lat=start[0], start_lon=start[1], current_from_deg=270, current_speed_mps=1.0,
                  until_landfall=True, destination='gaza_coast')
    run = simulate(vessel(air_table=False), CO, sc, coast=c)
    d = run['destination']
    assert run['status'] == 'landfall' and d['kind'] == 'gaza_coast' and d['arrived']
    assert d['arrival_t_s'] == run['landfall']['t_s'] and d['final_m'] <= geo.GAZA_TOLERANCE_M
    v = voyage_report(run, sc, c)
    assert v['outcome'] == 'gaza' and v['verdict'].startswith('Landed at ')


def test_point_destination_by_lat_lon():
    start = (31.43, 34.20)
    c = geo.coast('eastern_med', *start)
    sc = scenario(start_lat=start[0], start_lon=start[1], current_from_deg=270, current_speed_mps=1.0,
                  duration_s=7200, destination='point', destination_lat=31.43, destination_lon=34.25,
                  destination_name='Test buoy', arrival_radius_m=1000, stop_at_destination=True)
    run = simulate(vessel(air_table=False), CO, sc, coast=c)
    d = run['destination']
    assert d['kind'] == 'point' and d['arrived'] and run['stopped_at_destination']
    assert voyage_report(run, sc, c)['verdict'].startswith('Reached Test buoy (within 1.0 km) after ')


def test_scenario_destination_and_launch_time_rules():
    with pytest.raises(ValidationError):
        scenario(destination='point')                                    # no lat/lon
    with pytest.raises(ValidationError):
        scenario(destination='gaza_coast', geography='none')
    with pytest.raises(ValidationError):
        scenario(start_time_utc='next tuesday')
    with pytest.raises(ValidationError):
        scenario(start_time_utc='2026-07-14T06:00:00+03:00')
    assert scenario(start_time_utc='2026-07-14T06:00:00Z')['start_time_utc'] == '2026-07-14T06:00:00Z'
    assert scenario(destination_distance_m=50)['destination'] == 'none'   # older bearing form still valid
