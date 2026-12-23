# Development screenshots

Captured from the MATLAB R2024b session while the work was being done. They are cropped to the MATLAB window.

| File | What it shows |
|---|---|
| `01_environment.jpg` | Lab machine check before starting: memory, 20 cores, project drive available |
| `03_projector_test_failure.jpg` | First run of the unit tests: 11 pass, `projectorMatchesDiscChords` fails. First 30 degree reconstruction below it |
| `04_beam_hardening_diagnosis.jpg` | Raw attenuation against chord length, projection profiles, and the error map that revealed the slow drift |
| `05_alternating_fit_diverges.jpg` | Alternating disc and hardening fits: the radius column does not settle |
| `06_first_parameter_search.jpg` | First parameter search, later discarded because some arcs were clipped |
| `07_clipped_arc_diagnosis.jpg` | Overlay of reconstruction and reference that exposed the clipped arcs. Green: material added, magenta: material missed |
| `08_parameter_selection.jpg` | Final parameter search on the teaching phantoms |
| `09_convergence_study.jpg` | Scores after 400, 1500 and 4000 iterations per pass |
| `10_benchmark.jpg` | Scores on the 21 test scans and level sums |
| `11_illposedness_visibility.jpg` | Calibration summary, singular value counts by arc, and boundary error by edge orientation |
