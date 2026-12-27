Fix the properties and environments of MDAnalysis atom groups

For an `MDAnalysis.AtomGroup`, the output of `extract_properties()` and `all_atomic_environments()` cannot be used in `create_input()` or `show()`:

- `extract_properties(ag)` returns velocities and forces with the shape `(structures, atoms, 3)` instead of one row for each atom, so `create_input()` raises `Exception: unsupported ndarray property`.
- `extract_properties(ag, environments=...)` always raises `IndexError: boolean index did not match indexed array`, for the same reason.
- `all_atomic_environments(ag)` counts the atoms of the whole universe. For a selection such as `universe.select_atoms("protein")` it returns too many environments, and `create_input()` raises `ValueError: invalid center index in environments`.
- The first structure was read from the current position of the trajectory, not from its start, so the values were wrong if the trajectory had been moved before. A property missing in some structures was announced as ignored, but still returned.

This makes the values one row for each atom of the group, in the order of the structures, as for ASE and chemfiles, and numbers the environments inside the group.

`test_properties` compared with an array of shape `(2, 3, 3)`; it now expects `(6, 3)`. This changes the shape for anyone who used the returned array directly.

`hetatom` and `bonds` have a similar problem with selections in `_mda_to_json`. #625 already fixes that, so I left it alone. Both changes apply together, and the MDAnalysis tests of both pass.

Tests: five of the seven tests in `mda_structures.py` (four new ones and `test_properties`) fail without the change. I ran the ase, chemfiles, stk, mda, create_input, write_input and shapes tests (43 passed) and ruff, on Windows with Python 3.13. I also compared the values for four selections of a small TRR file written by MDAnalysis. Not run here: the openmm, explore and headless tests.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
