Fix marker positions in CrossSectionCollection.to_geopandas(mode="markers")

`CrossSectionCollection.to_geopandas(mode="markers")` finds the position of a marker along the cross section line with `point.X / xs.max_width`. `max_width` is the width between the levee bank markers, while the line covers all raw points. So the markers are misplaced as soon as the levee banks are not at the ends of the raw data, and also when x does not start at 0. Positions past the end are clamped, so several markers often end up on the last point of the line.

```python
from mikeio1d.cross_sections import CrossSection, CrossSectionCollection, Marker

xs = CrossSection.from_xz(
    [0, 10, 20, 30, 40, 50], [5, 4, 0, 1, 4, 6], location_id="loc", chainage=0, topo_id="topo"
)
xs.set_marker(Marker.LEFT_LEVEE_BANK, 10)
xs.set_marker(Marker.RIGHT_LEVEE_BANK, 40)
xs.coords = [(0, 0), (0, 50)]
print(CrossSectionCollection([xs]).to_geopandas(mode="markers").geometry.y.to_list())
# before: [16.67, 33.33, 50.0]
# after:  [10.0, 20.0, 40.0]
```

In `tests/testdata/xsections.xns11` the length of the lines agrees with the range of the raw x values. Of the 132 points with markers on such lines, 125 were more than 1 m from their x position (up to 69 m); now all are within 0.05 m.

The position is now calculated from the range of the raw x coordinates. As before, a section without any width gives no markers.

**Tests**
- The new test (three x offsets) fails on `main` and passes with the change. `tests/test_cross_section_collection.py`: 24 passed on `main` with the change.
- I could not build the C# library here, so I ran the full suite with the changed file on the released 1.6.0 package, on Windows with Python 3.13 and .NET 8 or later (CoreCLR): 811 passed, 15 skipped, 1 failed. `test_dotnet_add_seconds_ticks` also fails there without the change. I left out `test_result_reader_copier.py`, because it tests the C# change of #274, which is not in 1.6.0.
- `ruff check`, `ruff format --check` and the `lint-changed` rules are clean. I added a changelog entry.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
