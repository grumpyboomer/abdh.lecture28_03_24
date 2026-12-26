Apply the documented choice of closest neighbours in `distort`

The docstrings and the v3.4 changelog say that when there are several equidistant neighbours to choose from (e.g. 2 of 4 in a square), the combination with the distorted neighbours closest to each other (cis) is distorted. That code is never reached: `_get_nns_to_distort` only re-sorts if the number of neighbours within 1.05 times the furthest distorted distance is `< num_nearest_neighbours - 1`, but that number is always at least `num_nearest_neighbours`. So the choice falls back to the site index, and the same defect can get a cis or a trans distortion depending on the order of the sites. For an ideal square, 8 of the 24 site orders give trans; for an octahedron, 144 of 720.

`test_distort_degenerate_case` passes on `develop` because its first two sites happen to be cis.

I changed the condition to `> num_nearest_neighbours + 1`, which is what the comment above it describes (more than one equidistant neighbour is *not* distorted).

**This changes generated structures**, so please check that it is what you want. The Cd interstitial used in the tests (`CdTe_Int_Cd_2_POSCAR`) has 3 Cd and 3 Te at 2.71 Å. Before, Cd 9 and Cd 21 were distorted (4.63 Å apart); now it is Cd 9 and Te 53 (2.83 Å apart). I regenerated its two reference files (`-60%_Distortion_Unrattled` and `_Rattled`) and updated the matching expectations in `test_distortions.py`, `test_input.py` and `test_cli.py`. If you prefer to keep the current distortions for such sites, the docstrings should be changed instead.

The re-sorting only looks at the distance to the first distorted neighbour, as before. For 3 of 6 octahedral neighbours it therefore still gives either fac or mer, depending on the site order. I left that alone.

Tests, on Windows with Python 3.13 and `doped` `develop`:
- Full suite with `--mpl`: 175 passed, 1 skipped (`develop`: 174 passed, 1 skipped).
- The new test, which goes through the site orders of a square and an octahedron, fails without the change.
- 1500 random structures: the distances of the chosen neighbours are the same as before in all of them, and the choice differs in 8.
- `ruff check` is clean.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
