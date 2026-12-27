Use the viscosity of water vapor in gas mixtures below the boiling point

The `ideal` and `ideal-cond` mixing rules evaluate the viscosity of water at the pressure of the mixture. Below the boiling point at that pressure (100 °C at 1 atm), this gives the viscosity of liquid water, about 40 times that of vapor at 60 °C, although the water is part of the gas mixture.

Flue gas with mass fractions of 0.72 N2, 0.18 CO2, 0.05 O2 and 0.05 H2O at 1.013 bar:

| T in °C | viscosity on `dev` in Pa s |
|---|---|
| 101 | 2.03e-5 |
| 99 | 3.77e-5 |
| 60 | 4.77e-5 |
| 40 | 5.88e-5 |

The viscosity is used for the Reynolds number in `darcy_func`. For 0.02 kg/s of this gas at 60 °C and 1.1 bar in an adiabatic pipe (100 m, D = 0.1 m, ks = 1e-5 m), the calculated pressure drop is 103.2 Pa on `dev` and 78.8 Pa with this change.

**Change:** if water would be liquid at the pressure of the mixture, `viscosity_mix_pT_ideal` uses the viscosity of saturated vapor at the temperature of the mixture. The result is then continuous at the boiling point. All other components and states are calculated as before.

For humid air (1 % water by mass, 1 bar), I compared with `HAPropsSI` at seven temperatures from 273.16 K to 500 K: the results agree within 0.6 %. On `dev` they were up to 131 % too high.

If water condenses with `ideal-cond`, the result is a gas viscosity: the condensed water is still counted in the molar fractions, as before, but with the viscosity of vapor.

**Tests:** 10 new cases compare the mixture with its gaseous components and check that the viscosity is continuous at the boiling point; all of them fail without the change. Full test suite on Windows with Python 3.13: 3272 passed, 147 skipped (among them the tests that need REFPROP). `isort` is clean, with warnings that it could not parse ten files with non-ASCII characters here. The documentation was not built.

- [x] Implement unit tests for the changes
- [x] Update the documentation (docstring)
- [ ] For a new feature: Implement an example and a system test (not a new feature)
- [x] Update the changelog at docs/whats_new/* (the link to this PR is still missing)
- [ ] (Optional) update the CITATION.cff file

This change was found, written and tested with AI assistance (Claude Code), and so was this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
