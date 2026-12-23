# Development log

Work was done on 23 December 2026 in MATLAB R2024b on a 20-core Windows lab machine. Entries follow the order in
which things happened, including the steps that failed.

## 1. Choosing the problem

**Candidates considered.** Accelerated MRI (open raw data is large and needs registration), fetal ECG extraction
(well covered elsewhere), sparse-view CT on the Helsinki walnut data, and limited-angle CT.

**Decision.** Limited-angle CT with the Helsinki Tomography Challenge 2022 data. It is real scanner data, it has ground
truth, and the organisers publish the score of every entry, so results can be compared with something other than a
self-made baseline. MATLAB has `fanbeam` and `ifanbeam`, but they provide neither a system matrix nor the exact adjoint an
iterative solver needs, so the forward model has to be built.

## 2. Data and geometry

* Downloaded both archives from Zenodo inside MATLAB. MD5 sums match the published ones.
* The first request failed because `webread` stops after 5 seconds by default. Timeout raised to 600 seconds.
* Wrote the fan-beam geometry and a filtered backprojection. Tested all eight flips and rotations against the
  organisers' reconstruction of phantom `07a`. The unrotated one has correlation 1.0000, the next best 0.70.
* The sinograms are close to zero in air but not exactly: a residual offset of about 0.012 is removed per view.

## 3. Solver, first version

* Joseph projector as a sparse matrix, primal-dual solver with diagonal step sizes, tests against analytic answers.
* **Problem.** At full resolution a set of four trial reconstructions had not finished after five minutes. No C compiler
  is installed on the lab machine, so a MEX kernel was not an option.
* **Change.** Storing only `A` and using `A'*p` halves the memory. A coarse level (256 grid, detector binned by 2, every
  second view) solves the hard part, and a short run at 512 refines it. The 30 degree arc of phantom `ta` then took
  6 seconds on the coarse grid and scored 0.97.

## 4. Test failure

`projectorMatchesDiscChords` failed on its first run in MATLAB. The projector was correct. The test compared all rays,
and close to a tangent the chord length changes by several millimetres within one pixel. The test now checks rays with chords above
15 mm tightly and checks the mean error over all rays.

## 5. Calibration, three attempts

1. Fit the disc on raw data, then the beam-hardening curve. RMS error 0.78 mm, but the fitted curve had an attenuation of
   0.032 per mm for thin objects, below the average for thick ones. That is impossible for a hardening beam.
2. Alternate the two fits. The radius went 34.93, 35.09, 35.37, 35.82, 35.96, 35.68, 36.06, 35.59 mm. No convergence.
3. Fit disc and curve together, with non-negative polynomial coefficients. Radius 34.859 mm against 34.866 mm from the
   reference segmentation, thin-object attenuation 0.0417 per mm.

The remaining 0.78 mm is not noise. It varies smoothly with the view angle, so it looks like slow drift in the source or
detector. It is left uncorrected because a limited arc offers no way to estimate it.

## 6. Parameter selection, first round discarded

The first grid search gave a mean MCC of 0.92, but 60 degree arcs scored no better than 30 degree arcs, and `tc` scored
worse. Plotting the reconstructions showed whole holes displaced along the beam, which 60 degrees of data should prevent.

**Cause.** The arcs for `tb`, `tc` and `td` ran past 360 degrees and were silently cut, in one case to 10 degrees.
**Fix.** `limitArc` now rejects an arc outside the measured range, and a unit test covers it. The whole search was repeated
with corrected arcs. The best penalty ratio had also been on the edge of the grid, so the new grid extends further, and it adds
the choice between uniform and photon-statistics weights.

## 7. Lost session

The lab session restarted during the second search and took the results with it. Long runs now go through `runTasks`,
which saves finished tasks and resumes from the saved file.

## 8. Second parameter search and convergence check

With valid arcs the scores order as expected: 60 degrees above 45 above 30. The 20 best of 54 settings lie between 0.9348 and
0.9380 in mean MCC, so the optimum is flat. Near-ties (within 0.001) were decided by the mean on the 30 degree arcs. Selected:
`lambda` 0.03, `ratio` 0.33, `gamma` 0.1, photon-statistics weights.

Six of the hardest teaching problems were solved again with 1500 and 4000 iterations per pass. The mean MCC changed from
0.894 to 0.888 and 0.890. More iterations do not help, so 400 was kept.

## 9. Test-set benchmark

The configuration was frozen and the 21 test scans were scored once. Level sums from 90 to 30 degrees:
2.951, 2.946, 2.939, 2.869, 2.855, 2.500, 2.330. The filtered backprojection written for this project agrees with the organisers'
own to within 0.007 at every level, which confirms that both the baseline and the scoring are correct.

## 10. Where the errors are

The distance from each true hole edge to the reconstructed one was grouped by edge orientation. 96% of the boundary is within
0.5 mm where a measured ray is tangent to it. This falls steadily to 18% for orientations 60 to 75 degrees away from the measured range.

## 11. Two more interruptions

* The project drive went offline during the ablation run and left a cache file of zero bytes. `runTasks` now writes to a temporary file and
  swaps it in after a complete write. Work moved to a local copy, with results copied back.
* MATLAB then stopped while 20 full-resolution problems ran at once. One projector at 512 resolution takes 1 to 2 GB, so memory is the
  likely cause. The remaining 45 tasks were resumed from the cache with 10 workers and finished without trouble.

## 12. Ablation and robustness

* Removing the beam-hardening curve costs 0.82 points of 21. Removing the disc constraint costs 0.43.
* Direction weighting and the concave penalty matter only at 30 degrees. For arcs from 90 to 40 degrees the concave penalty lowers the score
  slightly, by up to 0.027. This differs from the teaching phantoms, where it helped on average. The configuration was not changed in response,
  because that would have been tuning on the test set.
* Noise: stable down to about 3000 photons per cell, broken at 300.
* Arc position: at 30 degrees, phantom `tc` ranges from 0.77 to 0.96.
* The gallery shows a failure not anticipated earlier: on `06c` and `07b` thin crescents at the rim of the disc are removed. The rim carries no
  total-variation penalty, so nothing discourages this.

## 13. Final state

All 13 unit tests pass, both data archives verify against their checksums, and every figure is drawn by `s09_figures.m` from the saved tables.

**What the project achieved**

* A complete fan-beam reconstruction chain in MATLAB, checked against exact answers and an independent reference.
* Scores above the third-placed challenge entry at all seven levels without training data.
* A measured confirmation that the errors sit at the edge orientations that theory marks as invisible.
