# R2 source manifest

The [compact archive](HE159310-R2-source-and-figure-data.zip) and [full release](https://github.com/regitchenhu-cmyk/A-Phase-Field-Framework-for-Hydrogen-Assisted-Stress-Corrosion-Cracking/releases/tag/R2) contain identical files under `code/`. Each archive contains its own `SHA256SUMS` and `verify_archive.py`.

| Archive | SHA-256 |
| --- | --- |
| Compact | `6aede134ad1efc40f7cef8c633d96a66cf54ec06515b57390c47fab769bb16f4` |
| Full | `f8465dcefe70c12e9d5b8b4833785002ab6ad3156baf155f76650249b60af97f` |

## MATLAB and Python source in R2

```text
code/@DofSpace/DofSpace.m
code/@Mesh/Fracture_Generator.m
code/@Mesh/Mesh.m
code/@Mesh/Square_Generator.m
code/@Mesh/Square_Generator_Graded.m
code/@Mesh/Square_Generator_WithDisc.m
code/@Mesh/check.m
code/@Mesh/getG2.m
code/@Mesh/getIPCoords.m
code/@Mesh/getNormals.m
code/@Mesh/getVals.m
code/@Mesh/plot.m
code/@Physics/Physics.m
code/@Physics/PlotIP.m
code/@Physics/PlotNodal.m
code/@Solver/PhaseBoundsProject.m
code/@Solver/PhaseBoundsSetup.m
code/@Solver/Solve.m
code/@Solver/Solver.m
code/Models/@BaseModel/BaseModel.m
code/Models/@Constrainer/Constrainer.m
code/Models/@Electrolyte/Electrolyte.m
code/Models/@ElectrolyteInterface/ElectrolyteInterface.m
code/Models/@HydrogenDiffusion/HydrogenDiffusion.m
code/Models/@HydrogenDiffusionPlastic/HydrogenDiffusionPlastic.m
code/Models/@HydrogenDiffusionUnDamaged/HydrogenDiffusionUnDamaged.m
code/Models/@LinearElastic/LinearElastic.m
code/Models/@PhaseFieldDamage/PhaseFieldDamage.m
code/Models/@PhaseFieldDamagePlastic/PhaseFieldDamagePlastic.m
code/Models/@PhaseFieldElectrolyte/PhaseFieldElectrolyte.m
code/Shapes/@L3/L3.m
code/Shapes/@L3B/L3B.m
code/Shapes/@LI6/LI6.m
code/Shapes/@Q9/Q9.m
code/Shapes/@T6/T6.m
code/compute_extras_v7.py
code/ep_components/@HydrogenDiffusionFastV3R3/HydrogenDiffusionFastV3R3.m
code/ep_components/@HydrogenDiffusionFastV3R4/HydrogenDiffusionFastV3R4.m
code/ep_components/@HydrogenDiffusionFastV3R4E/HydrogenDiffusionFastV3R4E.m
code/ep_components/@HydrogenDiffusionFastV3R4S/HydrogenDiffusionFastV3R4S.m
code/ep_components/@HydrogenDiffusionTwoTrapEP/HydrogenDiffusionTwoTrapEP.m
code/ep_components/@HydrogenDiffusionTwoTrapEP2/HydrogenDiffusionTwoTrapEP2.m
code/ep_components/@HydrogenDiffusionTwoTrapEP2E/HydrogenDiffusionTwoTrapEP2E.m
code/ep_components/@HydrogenDiffusionTwoTrapEP2S/HydrogenDiffusionTwoTrapEP2S.m
code/ep_components/@Q9CorrectedR3/Q9CorrectedR3.m
code/ep_components/SolverAA.m
code/ep_components/SolverStall.m
code/ep_components/r3_constant_trap_storage_v2.m
code/ep_figure_export_v1.m
code/ep_gamma_partition_v1.m
code/ep_numbers_v1.m
code/ep_paper_data_v1.m
code/figures/figstyle.py
code/figures/plot_figures_unified_v1.py
code/run_ep_competition_v2.m
code/solve_phase_bounds_frozen.m
code/solve_phase_bounds_screened.m
code/solve_phase_linear_bounds.m
code/verify_consistent_drift_v1.m
code/verify_drift_ep_v1.m
code/verify_drift_stabilisation_v1.m
code/verify_twotrap_ep_v1.m
```

## Earlier elastic workflow

These files remain at the repository root for readers using the earlier version.

```text
README.md
.gitignore
LICENSE_NOTICE.txt
SOURCE_MANIFEST.md
run_competition_sweep.m
run_competition_sweep_rate_controlled.m
generate_paper_figures.m
@DofSpace/DofSpace.m
@Mesh/Mesh.m
@Mesh/Square_Generator.m
@Mesh/check.m
@Mesh/getG2.m
@Mesh/getIPCoords.m
@Mesh/getNormals.m
@Mesh/getVals.m
@Mesh/plot.m
@Physics/Physics.m
@Physics/PlotIP.m
@Physics/PlotNodal.m
@Solver/Solver.m
@Solver/Solve.m
Models/@BaseModel/BaseModel.m
Models/@Constrainer/Constrainer.m
Models/@HydrogenDiffusion/HydrogenDiffusion.m
Models/@PhaseFieldDamage/PhaseFieldDamage.m
Shapes/@L3/L3.m
Shapes/@Q9/Q9.m
```
