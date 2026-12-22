"""The voyage card (journey roadmap stage M2): a one-line verdict and summary.

Built from a finished run, its scenario and the coast it ran on. Everything is
measured from the run's samples and landfall; nothing here changes the physics.
Positions use the same local frame as the run (x east, y north, metres, start
at 0,0) and are reported as lat/lon via the coast's projection.
"""
import numpy as np
from turtle_sim.core import geography as geo


def span(t_s):
    """Trip time in words: '45 min', '5 h 20 min', '3 d 7 h'."""
    t = int(round(float(t_s)))
    if t < 3600:
        return f'{t // 60} min' if t >= 60 else f'{t} s'
    if t < 86400:
        return f'{t // 3600} h {(t % 3600) // 60} min'
    return f'{t // 86400} d {(t % 86400) // 3600} h'


def km(m):
    return f'{m / 1000:.0f} km' if m >= 10_000 else f'{m / 1000:.1f} km'


def time_within(t, d, limit):
    """Seconds with d <= limit, from sample intervals (each counted by its midpoint)."""
    t, d = np.asarray(t, float), np.asarray(d, float)
    if len(t) < 2:
        return 0.0
    mid = (d[1:] + d[:-1]) / 2
    return float(np.sum(np.diff(t)[mid <= limit]))


def voyage_report(run, scenario, coast):
    """Summary and verdict for a run on a map. None without a coast."""
    if coast is None:
        return None
    s = run['samples']
    t, xs, ys = s['t_s'], np.asarray(s['x_m'], float), np.asarray(s['y_m'], float)
    end_t = float(t[-1])
    lat0, lon0 = coast.projection.lat0, coast.projection.lon0
    gaza_d = np.asarray(coast.distance_to_gaza(xs, ys))
    i_close = int(np.argmin(gaza_d))
    end_d, end_dir = coast.gaza_relation(float(xs[-1]), float(ys[-1]))
    report = {
        'start_time_utc': scenario.get('start_time_utc'),
        'launch': {'lat': lat0, 'lon': lon0, 'near': coast.nearest_place(lat0, lon0)},
        'duration_s': end_t,
        'distance_made_good_m': float(np.hypot(xs[-1], ys[-1])),
        'distance_sailed_m': float(np.sum(np.hypot(np.diff(xs), np.diff(ys)))),
        'gaza': {'closest_m': float(gaza_d[i_close]), 'closest_t_s': float(t[i_close]),
                 'final_m': end_d, 'final_direction': end_dir,
                 'time_within_m': geo.GAZA_NEAR_M,
                 'time_within_s': time_within(t, gaza_d, geo.GAZA_NEAR_M)},
        'landfall': None,
    }
    dest = run.get('destination')
    lf = run.get('landfall')
    if lf:
        d, direction = coast.gaza_relation(lf['x_m'], lf['y_m'])
        on_gaza = d <= geo.GAZA_TOLERANCE_M
        near = coast.nearest_place(lf['lat'], lf['lon'], country='Gaza' if on_gaza else None)
        report['landfall'] = {'t_s': lf['t_s'], 'lat': lf['lat'], 'lon': lf['lon'], 'near': near,
                              'on_gaza_coast': on_gaza, 'gaza_m': d, 'gaza_direction': direction}
        if on_gaza:
            outcome, verdict = 'gaza', f'Landed at {near["name"]}, Gaza, after {span(lf["t_s"])}.'
        else:
            where = f'{near["name"]}, {near["country"]}' if near.get('country') else near['name']
            outcome = 'landfall'
            verdict = f'Landed near {where}, {km(d)} {direction} of Gaza, after {span(lf["t_s"])}.'
        if dest and dest['kind'] == 'point' and dest['arrived']:
            verdict += f' It passed within {km(dest["arrival_radius_m"])} of {dest["name"]} on the way.'
    elif dest and dest['arrived']:
        outcome = 'destination'
        verdict = (f'Reached {dest["name"]} (within {km(dest["arrival_radius_m"])}) '
                   f'after {span(dest["arrival_t_s"])}.')
    elif run.get('status') not in ('complete', 'landfall'):
        outcome = 'stopped'
        verdict = f'The run stopped early after {span(end_t)}: {run.get("message", "")}'
    else:
        outcome = 'at_sea'
        where = 'inside the Gaza segment' if end_dir is None else f'{km(end_d)} {end_dir} of Gaza'
        when = 'at the launch' if t[i_close] < 0.5 else f'after {span(t[i_close])}'
        verdict = f'Still at sea after {span(end_t)}, {where}; closest approach {km(gaza_d[i_close])} {when}.'
    report.update(outcome=outcome, verdict=verdict)
    return report
