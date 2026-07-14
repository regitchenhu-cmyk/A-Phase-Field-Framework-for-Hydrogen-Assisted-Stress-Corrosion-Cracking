function run_competition_sweep(run_sims)
%RUN_COMPETITION_SWEEP Compatibility entry point for the revised release.
%   run_competition_sweep() runs the rate-controlled reproducibility sweep.
%   run_competition_sweep(false) regenerates summaries and figures from
%   existing Results_Sweep data without launching simulations.

if nargin < 1, run_sims = true; end
run_competition_sweep_rate_controlled(run_sims);
end
