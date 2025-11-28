HDRmerge.m — High Dynamic Range Image Reconstruction
This repository provides a MATLAB script for merging a set of Low Dynamic Range (LDR) images captured at different exposure times into a single High Dynamic Range (HDR) image. The method is part of the 21NRM01 HiDyn project, funded by the European Partnership on Metrology, co-financed by the European Union’s Horizon Europe Research and Innovation Programme and by the Participating States.
Project website: https://www.hidyn.ptb.de

% Overview %
HDRmerge.m merges multiple LDR images acquired at various exposure settings into one HDR image. The script supports several HDR reconstruction algorithms and includes options for dark-frame correction, camera parameter adjustments, and exporting the HDR result in both .mat and .hdr formats.

% Features %
Merges LDR image sequences into HDR
Multiple HDR merging algorithms are proposed
Optional dark-frame correction (pixel-wise or averaged)
User-driven selection of image files and exposure-time file
Customizable HDR output filename
Compatible with RAW/CR2 conversion workflows

% Repository Structure %
HDRmerge.m                # Main script
HDR_algo/                 # HDR reconstruction functions
    ├── best_exposure.m
    ├── linear_regression.m
    └── weighted_average_texp.m

% Dependencies %
MATLAB (R2022b or later)

% Script Dependencies %
Included in the HDR_algo folder:
- best_exposure.m
- linear_regression.m
- weighted_average_texp.m

% Input Requirements %
LDR images captured at different exposure times
A .txt file listing exposure values in a single column, in any consistent unit (seconds or milliseconds)
(Optional) Dark LDR images for dark-frame correction (must be selected in the same order as the exposure values)

% Outputs %
The script produces:
HDR image(s) saved as a .mat file (cell array, each cell containing the HDR image from one algo is all algo are applied)
HDR image saved as a .hdr (Radiance) file

% How to Run %
- Edit camera parameters in HDRmerge.m: dynamic range, file format, minimum and maximum thresholds.
- (Optional) Edit RAW/CR2-to-image conversion if required.
- (Optional) Configure dark-frame correction method:
Type 1 — pixel-by-pixel subtraction
Type 2 — average or median subtraction

- Run the script.
- Select the LDR images and the exposure times .txt file following the prompt boxes instructions
Images must be in the same order as the exposure values listed in the text file.

- (Optional) Select corresponding dark-frame LDR images.
- Choose the HDR merging algorithm.
- (Optional) Enter a custom filename for the HDR output.

% Authors %
Alice Dupiau & Lou Gevaux
Affiliation: Conservatoire National des Arts et Métiers, France

% Version Information %
Version: 1.4
Created: 2023-10-31
Last Updated: 2025-11-26

% License %
This project is licensed under the MIT License.
See the LICENSE file for full details.
© 2025 EPM 21NRM01 HiDyn

% Repository %
https://github.com/HiDyn-EURAMET-EPM-21NRM01/HDRmerge_HYDIN