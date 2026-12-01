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
