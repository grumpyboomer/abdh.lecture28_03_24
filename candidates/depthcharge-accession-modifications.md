Parse modification accessions as modifications instead of masses

ProForma modifications can be written with their accession, such as `C[UNIMOD:4]` for carbamidomethylation. depthcharge takes the accession number for a mass shift:

```python
>>> Peptide.from_proforma("C[UNIMOD:4]K").split()
['C[+4.000000]', 'K']            # expected: ['C[Carbamidomethyl]', 'K']
>>> PeptideTokenizer.from_proforma(["C[UNIMOD:4]K"]).residues["C[+4.000000]"]
107.009184505                    # expected: 160.03 for the modified residue
```

There is no error, so precursor and fragment masses are silently wrong, and `C[UNIMOD:4]` and `C[Carbamidomethyl]` become different tokens. `replace_n_and_q_deamidated_with_d_and_e` also misses `N[UNIMOD:7]`. The same happens with PSI-MOD (`S[MOD:00046]` becomes +46 Da), terminal modifications and fixed modifications.

**Cause:** Pyteomics parses `[UNIMOD:4]` into a tag with the value `"4"`. `_resolve_mod()` tries `float()` on that value first.

**Fix:** `_resolve_mod()` keeps tags whose value is an accession number as they are. Pyteomics then looks up their name and mass in the right vocabulary when needed. Mass shifts and named modifications are handled as before.

**Behavior changes:**
- Tokenizers created from sequences with accessions get other tokens and masses, so models trained with them need to be retrained. This is noted in the changelog.
- `Peptide.proforma` keeps the accession (`C[UNIMOD:4]K`) instead of writing `C[+4]K`.
- For PSI-MOD, the token uses the PSI-MOD name (`C[iodoacetamide derivatized residue]` for `MOD:00397`), which is not the same token as the Unimod name.

**Testing** (Windows, Python 3.13): 195 tests pass. The 4 `test_tdf` cases fail here because `timsrust_pyo3` has no Windows wheel for Python 3.13, so I replaced it with an empty stand-in; CI has to cover them. 8 test cases fail without the fix. `ruff check .` and `ruff format --check .` pass.

This change was found, written and tested with AI assistance (Claude Code), and so was this description.
