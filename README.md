# Limited-angle CT reconstruction in MATLAB

Reconstructing a cross-section from X-ray views that cover only 30 to 90 degrees of
the 360 degrees a normal scan uses.

## Problem

Filtered backprojection needs views from all directions. When part of the arc is
missing, edges that no ray grazes leave no stable trace in the data, and the image
fills with streaks. The [Helsinki Tomography Challenge 2022](https://fips.fi/?p=1089)
published real scanner measurements of this problem with known answers.

## Objectives

1. Build the fan-beam forward model and reconstruction in MATLAB without a tomography toolbox.
2. Use what is known about the object (a homogeneous plastic disc with holes) in place of training data.
3. Select every parameter on the five teaching scans, then score once on the 21 test scans.
4. Compare with filtered backprojection and with the published challenge results.

## Data

See [data/README.md](data/README.md).
