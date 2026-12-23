# Development screenshots

Captured from the MATLAB R2024b session while the work was being done. They are cropped to the relevant window.

| File | What it shows |
|---|---|
| `01_environment.jpg` | Lab machine check before starting: memory, 20 cores, project drive available |
| `02_data_and_tests.jpg` | Final check: both data archives match their MD5 sums and all 13 unit tests pass |
| `03_projector_test_failure.jpg` | First run of the unit tests: 11 pass, `projectorMatchesDiscChords` fails. First 30 degree reconstruction below it |
| `04_beam_hardening_diagnosis.jpg` | Raw attenuation against chord length, projection profiles, and the error map that revealed the slow drift |
| `05_alternating_fit_diverges.jpg` | Alternating disc and hardening fits: the radius column does not settle |
| `06_first_parameter_search.jpg` | First parameter search, later discarded because some arcs were clipped |
| `07_clipped_arc_diagnosis.jpg` | Overlay of reconstruction and reference that exposed the clipped arcs. Green: material added, magenta: material missed |
| `08_parameter_selection.jpg` | Final parameter search on the teaching phantoms |
| `09_convergence_study.jpg` | Scores after 400, 1500 and 4000 iterations per pass |
| `10_benchmark.jpg` | Scores on the 21 test scans and level sums |
| `11_illposedness_visibility.jpg` | Calibration summary, singular value counts by arc, and boundary error by edge orientation |
| `12_ablation_and_noise.jpg` | Ablation scores by level, scores under added photon noise, and the resumed run |
| `13_arc_positions.jpg` | Resumed run finishing, and scores over eleven arc positions |
| `14_solver_code.jpg` | The primal-dual loop of `solveBinaryTV.m` in the editor |
| `15_single_reconstruction.jpg` | One run on scan `05c`: input sinogram, objective by iteration, reconstruction |
