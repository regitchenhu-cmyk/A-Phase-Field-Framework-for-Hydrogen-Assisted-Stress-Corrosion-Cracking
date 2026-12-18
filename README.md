# Hydrogen-assisted fracture in elastic and elastic–plastic solids

**A dimensionless competition number for diffusion–loading interaction in hydrogen-assisted fracture of elastic and elastic–plastic solids**

Hu Chen, Pujiang Huang, Enze Zhu, Xingbo Fang, Xiaohui Wei, Zhenxing Gao and Hong Nie. *International Journal of Hydrogen Energy*. [Article DOI](https://doi.org/10.1016/j.ijhydene.2026.159310)

The R2 implementation compares an elastic solid with a J2 elastic–plastic solid under simultaneous hydrogen charging and displacement loading. The archived results let you inspect fracture events and redraw the figures without rerunning the nonlinear simulations.

**[Download the full R2 code and data](https://github.com/regitchenhu-cmyk/A-Phase-Field-Framework-for-Hydrogen-Assisted-Stress-Corrosion-Cracking/releases/download/R2/HE159310-R2-code-and-data.zip)** · [Release notes](https://github.com/regitchenhu-cmyk/A-Phase-Field-Framework-for-Hydrogen-Assisted-Stress-Corrosion-Cracking/releases/tag/R2) · [SHA-256](https://github.com/regitchenhu-cmyk/A-Phase-Field-Framework-for-Hydrogen-Assisted-Stress-Corrosion-Cracking/releases/download/R2/HE159310-R2-code-and-data.zip.sha256)

| What you need | Where to start |
| --- | --- |
| MATLAB source, simulation histories, fields, component tests and published figures | [Full archive, 59.8 MiB](https://github.com/regitchenhu-cmyk/A-Phase-Field-Framework-for-Hydrogen-Assisted-Stress-Corrosion-Cracking/releases/download/R2/HE159310-R2-code-and-data.zip) |
| MATLAB and Python source, case tables and inputs for all 12 figures | [Compact archive](HE159310-R2-source-and-figure-data.zip) |
| Case identifiers, run directories and termination status | [Index of 57 runs](R2-run-index.csv) |
| Displacements, event times and hydrogen concentrations | [27 main and comparison cases](R2-events.csv) · [Three higher-strength cases](R2-events-strength-ratio-3.csv) |
| Values used in the article | [Summary values](R2-numbers.json) |

The event tables report displacements in metres, time in seconds and lattice concentrations in mol/m³. Section 3.5 of the article defines the events. Two refined Galerkin comparison runs stopped early. Their last recorded states do not establish fracture events.

## Reproduce the figures

Extract either archive into a fresh folder. Change to the extracted directory that contains `verify_archive.py`. The plotting scripts use the saved arrays and run without MATLAB.

```sh
python verify_archive.py
python -m pip install -r requirements.txt
python code/figures/plot_figures_unified_v1.py
```

Plots are written to `regenerated/figures/`. Append `fig08` to the last command to reproduce just the competition curves shown below.

![Figure 8. Competition curves for the elastic and J2 elastic–plastic solids](R2-fig08.png)

## Recover the event table from saved histories

Use the **full archive** for this step. Start MATLAB in the extracted `HE159310-R2` directory. The following commands were tested in MATLAB R2025a.

```matlab
addpath('code')
out = fullfile(pwd,'regenerated');
if ~isfolder(out), mkdir(out); end
D = ep_paper_data_v1('data/runs_matrix',fullfile(out,'events'));
```

The enclosed README explains how to run the four component checks, export the field data and start a new simulation with `run_ep_competition_v2.m`. The R2 postprocessing check recovered all 164 summary fields and reproduced all 12 PNG files byte for byte in the tested environment. The original R2 production runs are preserved.

## Versions and attribution

The top-level `run_competition_sweep*.m` and `generate_paper_figures.m` scripts and their class folders preserve the [earlier elastic workflow](https://github.com/regitchenhu-cmyk/A-Phase-Field-Framework-for-Hydrogen-Assisted-Stress-Corrosion-Cracking/tree/ddd536fa46d15c1abb3152a9f657cdbadd6c000f). For R2, start MATLAB in a fresh session inside the extracted package to avoid class conflicts. GitHub’s automatic source downloads include the compact archive. The complete simulation histories are in the release asset named `HE159310-R2-code-and-data.zip`.

The [MIT license](LICENSE) covers the software. Please cite the article and credit [Isfandbod and Martínez-Pañeda (2021)](https://doi.org/10.1016/j.ijplas.2021.103044) for the digitized reference curve in supplementary Fig. S1. Both archives include the curve provenance in `data/benchmark/README.md`.
