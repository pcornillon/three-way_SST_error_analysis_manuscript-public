function run_lonfix_missing_figures(gen, outDir)
% RUN_LONFIX_MISSING_FIGURES  Task #38: the six figures that had no MATLAB script.
%
%   Run from the repo root. Draws Figures residual_distribution, iter_sigma_sweep,
%   wind_speed, cloud_proximity, spatial_sigma and hovmoller on the lonfix matchups
%   into ISSUE_ANALYSES/lonfix_regeneration/figures; nothing is installed in
%   LATEX/figures. Each step is timed and wrapped so one failure does not stop the rest.
%   RUN_LONFIX_MISSING_FIGURES(GEN, OUTDIR): another generation and folder (Task #48).

    if nargin < 1 || isempty(gen), gen = 'lonfix'; end
    if nargin < 2 || isempty(outDir), outDir = fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures'); end
    o = {'Generation', gen, 'OutDir', outDir};
    steps = {@() plot_residual_distribution(o{:}), 'residual_distribution'
             @() plot_iter_sigma_sweep(o{:}),      'iter_sigma_sweep'
             @() plot_cloud_proximity(o{:}),       'cloud_proximity'
             @() plot_spatial_sigma(o{:}),         'spatial_sigma'
             @() plot_hovmoller(o{:}),             'hovmoller'
             @() plot_wind_speed_bias(o{:}),       'wind_speed'};
    for i = 1:size(steps, 1)
        fprintf('\n#### %s\n', steps{i, 2});  t = tic;
        try
            steps{i, 1}();
        catch err
            fprintf(2, 'FAILED %s: %s\n', steps{i, 2}, getReport(err, 'extended'));
        end
        fprintf('TIME %s %.1f min\n', steps{i, 2}, toc(t) / 60);
    end
end
