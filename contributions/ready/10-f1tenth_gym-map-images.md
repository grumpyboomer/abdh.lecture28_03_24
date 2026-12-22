# Support RGB, RGBA and palette map images

`set_map` thresholds the raw image array, which only works for grayscale images. RGB(A) images give a 3D map, and palette images threshold the palette indices.

Convert to grayscale first. The bundled maps load to identical arrays before and after. Alpha is ignored.

Ran the new test, `dynamics_test` and `collision_checks` on Python 3.9 with gym 0.19.0 and NumPy 1.22.0, plus a short two-car run on the bundled Berlin map. `collision_checks.test_fps` misses its speed threshold on my machine with and without this change.

AI assistance was used to investigate, implement and test this change and to draft this description.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
