fix: read and write PDB files of non-orthogonal cells correctly

### What problem does this PR address?

PDB files with a non-orthogonal cell are exchanged incorrectly with other programs, without any error:

1. **Orientation.** The PDB format has **a** along x and **b** in the xy plane unless SCALE records say otherwise ([PDB v3.3, SCALEn](https://www.wwpdb.org/documentation/file-format-content/format33/sect8.html#SCALEn)). `Lattice` puts **c** along z, and the parser and the writer used that orientation without SCALE records. The fractional coordinates are therefore wrong whenever the two orientations differ.
2. **ANISOU.** These records are in the same Cartesian axes as the coordinates, but were copied to and from `Atom.U`, which refers to the lattice. Isotropic atoms in such cells also got an ANISOU record.

```python
from diffpy.structure import Structure

s = Structure()
s.read_structure(
    "CRYST1    4.760    4.760   12.990  90.00  90.00 120.00 P 1\n"
    "ATOM      1  O   UNK A   1       1.457   0.000   3.248  1.00 20.00           O",
    "pdb",
)
print(s[0].xyz)  # before: [0.353 0.177 0.25], now: [0.306 0. 0.25]
```

diffpy's own round trip hid this, because both directions had the same error.

Cells with three right angles are not affected, as both orientations are the same. SCALE records are still used when present.

**Changes in behavior to be aware of**

- Written Cartesian coordinates are now always in the PDB orientation, so a custom rotation of the lattice is not kept. Fractional coordinates and distances are.
- PDB files written by earlier versions for non-orthogonal cells contain the old orientation, so they are read differently now (as other programs already read them).
- SIGATM and SIGUIJ are left as they are.

**Checks** (Windows, Python 3.13)

- Full test suite: 244 passed. The 3 new tests fail without the fix.
- Comparison with [gemmi](https://gemmi.readthedocs.io) for 3000 random structures, in both directions: for all 2310 non-orthogonal cells the written coordinates were wrong before, and so were the ones read from files without SCALE. Now all 3000 agree, including ANISOU.
- black, flake8, isort, docformatter and codespell, in the pre-commit versions, pass on the changed files. The other pre-commit hooks were not run.

### What should the reviewer(s) do?

Please review the conversions in `p_pdb.py`, and whether the changes in behavior above are fine for you.

- [x] This PR introduces a public-facing change (e.g., figures, CLI input/output, API).
    - [ ] Documentation (e.g., tutorials, examples, README) has been updated.
    - [ ] A tracking issue or plan to update documentation exists.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
