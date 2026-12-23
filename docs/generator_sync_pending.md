# Website generator synchronization — completed

Status: SYNCED (uncommitted), 2026-11-12, turtle_sim v6.6.0.

The website checkout is `/home/russs/Repositories/WebstormProjects/hopeTurtles.org`, rather than
beside this PyCharm checkout. Its generator has now been synchronized from
`/home/russs/Repositories/PycharmProjects/turtle_sim` using the explicit upstream path.

Delivered downstream:

- Refreshed parameter snapshot, version and all five wooden-component SCAD bundles.
- Head fin SCAD uses the upstream bundle. The existing rear template embeds the
  upstream engraving definitions and preserves its shaft/connection overrides.
- Shared Python ruler geometry feeds both fins' SVG, DXF and PDF writers without
  requiring OpenSCAD on the website server.
- Existing DXF cut geometry is retained; ruler paths use the separate ENGRAVE
  layer. Each request also includes a registered opposite-face engraving-only
  DXF. Both faces use the same zero and signed millimetres as the simulator.
- Ruler columns now follow joint placement when board dimensions change while
  retaining the reference build's X=30 / X=42 positions.
- PDF annotations were moved clear of the ruler glyphs. Manifests include ruler
  zero, sign, range, units and engraving depth.
- Updated website `generator/SYNC_LOG.md`, `generator/FIN_RULERS.md` and its
  `CLAUDE.md`, preserving unrelated existing changes.

Verification: 16 geometric footprint comparisons between generated SCAD and
Python paths, eight complete SCAD/SVG/DXF/PDF export sets, positive/negative
connection-fit offsets, changed bottle/stock dimensions, face registration,
invalid inputs, and all 81 shared-parameter checks. These checks do not establish
physical calibration or manufacturing validation.

## Two local upstream checkouts

The older checkout was renamed `/home/russs/Repositories/WebstormProjects/turtle_body_OLD- nov11`
(2026-11-12) and must not be used. This repo now lives in PycharmProjects, so the
website's `../turtle_sim` default finds nothing; website sync commands must name
the upstream explicitly:

```bash
cd /home/russs/Repositories/WebstormProjects/hopeTurtles.org
python3 generator/sync_from_turtle_sim.py --turtle-sim /home/russs/Repositories/PycharmProjects/turtle_sim
python3 generator/sync_from_turtle_sim.py --check --turtle-sim /home/russs/Repositories/PycharmProjects/turtle_sim
python3 generator/check_params_sync.py
generator/.venv/bin/python generator/verify_fin_rulers.py
```

Alternatively set `TURTLE_SIM_DIR` before `npm run generator:sync`. No commits,
pushes, production deployment or unrelated working-tree edits were performed.
