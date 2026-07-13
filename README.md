# Phase-field HASCC competition-number model

This repository contains the minimum MATLAB source code needed to reproduce the
phase-field simulations and paper figures for the hydrogen-assisted stress
corrosion cracking competition-number study.

## What Is Included

- `run_competition_sweep.m` - canonical driver for Group A, Group B, and the
  no-hydrogen reference case.
- `generate_paper_figures.m` - regenerates paper figures from the simulation
  results written by the driver.
- `@Mesh`, `@Physics`, `@Solver`, `@DofSpace` - finite-element infrastructure.
- `Models/@PhaseFieldDamage`, `Models/@HydrogenDiffusion`,
  `Models/@Constrainer`, `Models/@BaseModel` - physics models used by the
  canonical sweep.
- `Shapes/@Q9`, `Shapes/@L3` - element shape functions required by the mesh.

Generated result folders, paper Word files, reviewer-response files, old sweep
scripts, and generated figures are intentionally excluded.

## Requirements

- MATLAB with Parallel Computing Toolbox.
- The default workflow uses thread-based `parpool` and `parfor`.

## Reproduce The Simulations

Open MATLAB in this repository folder and run:

```matlab
run_competition_sweep
```

The driver writes results to:

```text
Results_Sweep/
```

By default, this GitHub-ready version recomputes all Group A, Group B, and
no-hydrogen reference cases from scratch. To reuse existing results, edit the
`RUN_GROUP_*` and `FORCE_RERUN_*` flags near the top of
`run_competition_sweep.m`.

## Regenerate Figures

After `Results_Sweep/summary.mat` has been created, run:

```matlab
generate_paper_figures
```

Figures are written to:

```text
Figures_Paper/
```

## Scope

This is a minimal reproducibility release. It contains only the source files
needed for the submitted competition-number simulations. Legacy
electrolyte-coupled models, deprecated parameter sweeps, generated `.mat`
results, and manuscript/reviewer documents are not part of this source release.

