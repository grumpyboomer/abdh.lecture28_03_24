Accept both EPSG and EPSG: in crs.properties.name

The three places that read `crs.properties.name` expect different spellings, and two of them fail on the spelling another part of GeoMet uses. This is a concrete case of the inconsistency described in #107.

`wkb.loads` and `geopackage.loads` name the CRS `EPSG4326`, but `esri.dumps` only strips `EPSG:`:

```python
>>> from geomet import esri, wkb
>>> geom = wkb.loads(wkb.dumps({'type': 'Point', 'coordinates': [1.0, 2.0], 'meta': {'srid': 4326}}))
>>> esri.dumps(geom)
ValueError: Ambiguous CRS/SRID values: 4326 and EPSG4326
```

`wkt.dumps` only strips `EPSG`, so for the `EPSG:4326` form (used in the esri tests) it writes `SRID=:4326;POINT (...)`, which `wkt.loads` cannot read, or raises the same "Ambiguous" error if `meta.srid` is also set.

Both now accept either spelling. What the readers return is unchanged, and this does not decide the wider questions in #107 (whether to keep `crs` at all).

Checks, on Windows with Python 3.13: `pytest geomet --doctest-modules` gives 240 passed and 3 failed; the same 3 `test_cli` tests fail without the change. The 2 new tests fail without the fix. `flake8 geomet` is clean. Other Python versions were not run.

I added myself to `AUTHORS.txt` as CONTRIBUTING asks.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
