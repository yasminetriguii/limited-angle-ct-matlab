# Project summary

## Overview

**Limited-Angle X-ray CT Reconstruction in MATLAB.** Reconstructs the interior of an object from X-ray views covering 30 to 90 degrees
of a circle. It combines a fan-beam forward model, calibration from a reference scan and a primal-dual optimisation method. Tested on real
measurements from the Helsinki Tomography Challenge 2022, it scores higher than the challenge's third-placed, model-based entry at all seven
difficulty levels without using training data.

## Résumé

**Limited-Angle CT Reconstruction** | MATLAB, Convex Optimization, Numerical Linear Algebra |
[GitHub](https://github.com/yasminetriguii/limited-angle-ct-matlab)

* Built a fan-beam X-ray CT reconstruction pipeline in MATLAB (sparse projector, calibration, primal-dual solver) that beat the 3rd-place
  Helsinki Tomography Challenge 2022 entry at all 7 difficulty levels on 21 real scans, with no training data
* Raised the 30-degree reconstruction score from 0.85 with filtered backprojection to 2.33 out of 3, against 2.41 for the winning neural network

One-line version:

* Reconstructed CT images from as little as 30 degrees of real X-ray data in MATLAB, scoring above the top model-based entry of an
  international challenge at every difficulty level

## LinkedIn

CT scanners usually need views from all around an object. This project looks at what can still be recovered from 30 to 90 degrees, which is
the situation in breast tomosynthesis, C-arm imaging and the inspection of flat parts.

The reconstruction is written in MATLAB from the forward model up: a sparse fan-beam projector, a calibration that fits beam hardening
and object geometry together, and a primal-dual solver for total variation with a penalty that favours two-valued images. It was tested
on real scans from the Helsinki Tomography Challenge 2022. It scores higher than the third-placed entry at all seven difficulty levels
and stays behind the two trained networks that led the ranking.

The most useful result was a check of the theory. The mathematics predicts which edges a short scan can see. 96% of those were recovered
within half a millimetre, against 18% of the least visible ones.

Code, report and development log: https://github.com/yasminetriguii/limited-angle-ct-matlab
