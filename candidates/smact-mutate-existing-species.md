fix(structure_prediction): keep all sites when a species is already present

## Description

`CationMutator.unary_substitute()` also yields substitutions by a species that the structure already contains. The new sites then overwrite the existing ones, so atoms are lost and the species is listed twice.

For a 10-atom cell of CaSrTi2O6, Ca2+ → Sr2+ (p = 0.063) and Sr2+ → Ca2+ (p = 0.097) gave 9 atoms:

```
[('O', -2, 6), ('Sr', 2, 1), ('Sr', 2, 1), ('Ti', 4, 2)]   # one Sr site left
```

`reduced_formula()` and `as_py_struct()` fail on such a structure. `_nary_mutate_structure()` had the same problem, and raised a `KeyError` when two species were swapped.

The sites and stoichiometries are now merged, so the example gives SrTiO3 with all 10 atoms. The stoichiometry is divided by the common factor that merging can introduce, as the constructors from pymatgen and POSCAR do. Other substitutions give the same result as before.

An alternative would be to skip these substitutions in `unary_substitute()`. I kept them because the merged structures are valid; I can change that if you prefer.

## Type of change

- [x] Bug fix (non-breaking change which fixes an issue)

## How Has This Been Tested?

- [x] Five new test cases in `test_structure.py`; all fail without the change.
- [x] The rest of the suite: 310 passed, 2 skipped. `test_utils.py` was not run, because `emmet` was not installed.
- [x] `ruff format` is clean, and `ruff check` reports nothing in the changed files.

**Test Configuration**:

- Python version: 3.13
- Operating System: Windows 11

## Checklist

- [x] My code follows the style guidelines of this project
- [ ] I have performed a self-review of my own code (not ticked: see the note below)
- [x] I have commented my code, particularly in hard-to-understand areas
- [x] I have added tests that prove my fix is effective or that my feature works
- [ ] New and existing unit tests pass locally with my changes (all but `test_utils.py`, see above)

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
