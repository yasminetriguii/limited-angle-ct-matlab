# Limited-angle CT reconstruction in MATLAB

A CT scanner normally circles its object. This project reconstructs a cross-section when it can only cover 30 to 90 of the
360 degrees, using real X-ray measurements, a forward model written from scratch and no training data.

![Full scan, standard method on 50 degrees, this method on 50 degrees, reference](docs/figures/01_problem.png)

**Result.** On the 21 test scans of the [Helsinki Tomography Challenge 2022](https://fips.fi/?p=1089) the method scores higher than
the third-placed entry at all seven difficulty levels. That entry was, [according to its authors](https://doi.org/10.3934/ammc.2023011),
the only model-based one in the challenge. The two trained networks that took first and second place remain ahead overall.

| Angular range | 90° | 80° | 70° | 60° | 50° | 40° | 30° |
|---|---|---|---|---|---|---|---|
| Filtered backprojection | 1.962 | 2.055 | 1.903 | 1.843 | 1.559 | 1.181 | 0.851 |
| 3rd place, directional TV | 2.934 | 2.910 | 2.923 | 2.836 | 2.841 | 2.480 | 2.178 |
| 2nd place, model and network | 2.987 | 2.984 | 2.963 | 2.949 | 2.943 | 2.689 | 2.405 |
| 1st place, trained network | 2.959 | 2.969 | 2.932 | 2.916 | 2.926 | 2.815 | 2.410 |
| **This work** | **2.951** | **2.946** | **2.939** | **2.869** | **2.855** | **2.500** | **2.330** |

Scores are sums of three Matthews correlation coefficients, so 3 is perfect. The comparison is retrospective: challenge teams could
not see the test scans, which are public now. All settings here were fixed on separate teaching scans before the test set was scored.

[Technical report (PDF)](docs/report/limited_angle_ct_report.pdf) ·
[Derivations](docs/MATHEMATICS.md) ·
[Development log](DEVELOPMENT_LOG.md) ·
[Screenshots](docs/screenshots/README.md) ·
[Data](data/README.md) ·
[Portfolio](docs/PORTFOLIO.md)

## The problem

Breast tomosynthesis, C-arms beside an operating table, inspection of circuit boards and electron tomography all face the same limit:
part of the circle is blocked. The standard algorithm then fills the image with streaks. More computing does not solve this. An edge
that no measured ray touches tangentially leaves almost no trace in the data.

![Singular values of the projector for different arcs](docs/figures/07_illposedness.png)

The singular values make this concrete. For a 30 degree arc, fewer than half of the image components change the data by more than 1% of
the strongest one. The rest has to come from knowledge about the object. Here that knowledge is short enough to write down: a round
disc, one material, with holes.

## How it works

```mermaid
flowchart LR
  A[Sinogram<br/>limited arc] --> B[Remove air offset]
  B --> C[Convert to path length<br/>beam-hardening curve]
  K[Solid disc scan] -->|joint calibration| C
  C --> D[Fit disc from<br/>tangent rays]
  D --> E[Coarse solve 256²<br/>TV, then binary penalty]
  E --> F[Fine solve 512²<br/>warm start]
  F --> G[Threshold<br/>material map]
```

| Step | Method | Code |
|---|---|---|
| Forward model | Joseph's method for a flat-detector fan beam, stored as a sparse matrix with an exact adjoint | [`buildProjector.m`](src/buildProjector.m) |
| Calibration | Beam-hardening curve and disc geometry fitted together by variable projection with non-negative least squares | [`calibrateScanner.m`](src/calibrateScanner.m) |
| Object outline | Rays that graze the disc give equations linear in centre and radius, so no reconstruction is needed | [`fitDiscFromSinogram.m`](src/fitDiscFromSinogram.m) |
| Reconstruction | Primal-dual hybrid gradient with diagonal step sizes for direction-weighted total variation in a box | [`solveBinaryTV.m`](src/solveBinaryTV.m) |
| Two-valued image | Concave penalty `x(1-x)`, linearised in outer passes (difference of convex functions) | [`solveBinaryTV.m`](src/solveBinaryTV.m) |
| Scaling | Weights scaled by ray density and pixel size, so one setting serves every arc and both grids | [`solveLevel.m`](src/solveLevel.m) |

The mathematics behind each step is in [docs/MATHEMATICS.md](docs/MATHEMATICS.md).

## Results

![All test reconstructions with errors marked](docs/figures/05_gallery.png)

![Level scores against all ranked challenge entries](docs/figures/04_benchmark.png)

**Errors sit where theory predicts.** Microlocal analysis says which edge orientations a given arc can see. Of the hole boundary in that
set, 96% is recovered within 0.5 mm. The share falls steadily to 18% for the least visible orientations.

![Boundary error against edge orientation](docs/figures/08_visibility.png)

**What each component contributes.** The beam-hardening calibration matters most, followed by the disc constraint. Direction-weighted
total variation and the concave penalty help only at 30 degrees. For wider arcs the score without the concave penalty is slightly higher, by
up to 0.027. The full table is in [results/ablation.csv](results/ablation.csv).

![Ablation](docs/figures/06_ablation.png)

**Noise and arc position.** Added photon noise has little effect down to about 3000 photons per cell and breaks the method at 300. At 30
degrees the choice of arc matters more: one phantom scores between 0.77 and 0.96 depending on where the arc starts.

![Robustness](docs/figures/09_robustness.png)

## Validation

* The filtered backprojection matches the organisers' full-scan reconstruction with a correlation of 1.0000. Its limited-angle scores
  match theirs to within 0.007 at every level.
* The calibrated disc radius is 34.859 mm. The reference segmentation, not used in the fit, gives 34.866 mm.
* [Thirteen unit tests](tests/TestReconstruction.m) compare each component with an exact answer, including `quadprog` on a small dual problem.
* Raising the iteration count tenfold changes the mean score of the hardest teaching problems by less than 0.006.

## Running it

Requires MATLAB R2024b with the Image Processing, Optimization and Parallel Computing Toolboxes, and about 1 GB of disk space.

```matlab
addpath scripts
s00_download                              % 124 MB from Zenodo, checksums verified
runtests('tests')                         % 13 tests, about 10 seconds
s02_calibrate
s04_benchmark                             % all 21 test scans
```

One scan:

```matlab
setupPaths();
cal     = calibrateScanner('data');
[ct, G] = loadHTC('data', '05b', 'limited');
BW      = reconstructLA(ct, cal, defaultConfig());
mccScore(BW, G)
```

`s03_tune`, `s05_ablation` and `s08_robustness` are long. They save as they go and continue after an interruption.
`s09_figures` redraws every figure from the saved results.

## Repository

```
src/        reconstruction library, one function per step
scripts/    numbered experiments, s00 to s09
tests/      unit tests
data/       source, licence, checksums and data dictionary
results/    tables behind every figure and number
docs/       report, derivations, figures, screenshots, portfolio text
```

## Limitations

* The prior fits single-material parts with a known circular outline. It forces a two-valued image even if the object is not two-valued.
* Edges outside the visible range are filled in by the prior. They can look clean and still be wrong.
* On two of the 21 scans thin crescents of material at the rim are removed by mistake.
* A slow drift of the scanner over the rotation is measured but not corrected.
* The settings rest on four teaching phantoms and one scanner.

Next steps are a visibility map delivered with each reconstruction, estimation of the drift, and a matrix-free projector for GPU and
cone-beam data.

## Data and licence

Measurements: A. Meaney, F. Silva de Moura, M. Juvonen and S. Siltanen, *Helsinki Tomography Challenge 2022 (HTC2022) open tomographic
dataset*, [doi:10.5281/zenodo.8041800](https://doi.org/10.5281/zenodo.8041800), CC BY 4.0. Figures in this repository that show
reconstructions are derived from it. Code: [MIT](LICENSE).
