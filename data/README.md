# Data

**Source.** A. Meaney, F. Silva de Moura, M. Juvonen and S. Siltanen, *Helsinki Tomography
Challenge 2022 (HTC2022) open tomographic dataset*, version 1.4.0, Zenodo, 2023.
[doi:10.5281/zenodo.8041800](https://doi.org/10.5281/zenodo.8041800). Licence: CC BY 4.0.

The files are not stored in this repository. `scripts/s00_download.m` fetches them and
checks the MD5 sums published on Zenodo.

| Archive | Size | MD5 |
|---|---|---|
| `htc2022_teaching_data.zip` | 13.9 MB | `185a0ad518e4c6cd9c4153f6060ef327` |
| `htc2022_test_data.zip` | 109.8 MB | `d3ec3cac33ee3872329a466b19ae8146` |

## What was measured

Acrylic discs 7 cm across with holes cut into them, scanned in a cone-beam micro-CT scanner
(Mo target, 45 kV, 1 mA, 0.5 mm Al filter). Only the central detector row is used, which
gives a flat-detector fan beam. The sinograms are flat-field corrected and log-transformed.

| Set | Contents | Use here |
|---|---|---|
| Teaching | solid disc, and phantoms `ta` to `td` with holes, all full 360 degree scans | calibration and parameter selection |
| Test | 21 phantoms, levels 1 to 7 with three samples each (`01a` to `07c`) | final scoring only |

Level 1 has a 90 degree arc. Each level removes 10 degrees, down to 30 degrees at level 7.

## Data dictionary

Each sinogram file holds one struct, `CtDataFull` or `CtDataLimited`.

| Field | Meaning | Value or size |
|---|---|---|
| `sinogram` | log-attenuation, one row per view | 721 x 560 (full), 61 x 560 to 181 x 560 (limited) |
| `parameters.angles` | view angle, degrees, step 0.5 | 1 x views |
| `parameters.distanceSourceOrigin` | source to rotation axis | 410.66 mm |
| `parameters.distanceSourceDetector` | source to detector | 553.74 mm |
| `parameters.geometricMagnification` | ratio of the two | 1.3484 |
| `parameters.numDetectorsPost` | detector cells after 4 x 4 binning | 560 |
| `parameters.pixelSizePost` | cell width after binning | 0.2 mm |
| `parameters.effectivePixelSizePost` | cell width scaled to the axis, also the image pixel | 0.1483 mm |

Reference files used:

| File | Contents |
|---|---|
| `*_recon_fbp.mat` | organisers' filtered backprojection of the full scan, 512 x 512 |
| `*_recon_fbp_seg.mat` | ground-truth segmentation (Otsu threshold and closing of the full-scan image) |
| `*_recon_fbp_seg_limited.mat` | the same segmentation applied to limited-angle backprojection, used as baseline |
