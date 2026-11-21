function run_pcmask1_figures(steps, g)
% RUN_PCMASK1_FIGURES  Task #64 (D85): every data figure of the manuscript on 'pcmask1'.
%
%   Run from the repo root. Each step makes the installed figure with the call that made it,
%   'Generation','pcmask1' in place of 'pcmask5'/'pcmask', plus the binning Peter chose on
%   2026-11-04 (P716): map 5 deg, Hovmoller 5 deg x 3 months (seasonal), no red triangles.
%   Output: ISSUE_ANALYSES/one_per_satellite_cell/figures/_raw. Nothing is written to LATEX/.
%   RUN_PCMASK1_FIGURES(STEPS) runs only the listed steps. Fig. correlated_error_simulation
%   is synthetic and drawn by ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py.

    % RUN_PCMASK1_FIGURES(STEPS, GEN) uses generation GEN (default 'pcmask1'); 'pcmask1b' (D87,
    % Task #65) writes to ISSUE_ANALYSES/one_per_buoy_per_orbit/figures/_raw instead.
    if nargin < 2 || isempty(g), g = 'pcmask1'; end
    issue = 'one_per_satellite_cell';  if strcmpi(g, 'pcmask1b'), issue = 'one_per_buoy_per_orbit'; end
    if strcmpi(g, 'pcmask1c'), issue = 'buoy_id_iquam'; end   % D88, Task #65
    raw = fullfile('ISSUE_ANALYSES', issue, 'figures', '_raw');
    if ~isfolder(raw), mkdir(raw); end
    if ~isfolder(fullfile(raw, 'appendix')), mkdir(fullfile(raw, 'appendix')); end
    G = matchup_source(g);  if ~isfolder(G.matDir), mkdir(G.matDir); end
    zon = fullfile(G.matDir, 'zonal_sigma_var.mat');
    edges = [-70 -60 -50 -40:5:40 50 60 70 80];
    S = {
        @() run_lonfix_tables(g, raw),                                          'Tables (three-way summary etc.)'
        @() plot_residual_distribution('Generation', g, 'OutDir', raw),         'residual_distribution'
        @() plot_iter_sigma_sweep('Generation', g, 'OutDir', raw),              'iter_sigma_sweep'
        @() plot_wind_speed_bias('Generation', g, 'Table', 'stages13', 'OutDir', raw), 'wind_speed'
        @() plot_wind_matched_day_night('Generation', g, 'OutDir', raw),        'wind_matched_day_night'
        @() plot_cloud_proximity('Generation', g, 'OutDir', raw),               'cloud_proximity'
        @() zonal_sigma_by_season(g, raw, 200, edges, 'var', 200, 1000),        'zonal profiles cache'
        @() plot_spatial_sigma('Generation', g, 'Cell', 5, 'FlagHW', 0, 'OutDir', raw), 'spatial_sigma (5 deg)'
        @() plot_hovmoller('Generation', g, 'FlagHW', 0, 'MonthBin', 3, 'StartMonth', 9, 'LatBin', 5, ...
                'Zonal', zon, 'OutDir', raw),                                   'hovmoller_profiles (5 deg x 3 mo)'
        @() plot_sigma_sst_wind_map('Generation', g, 'Instruments', [1 2 3], 'CLim', [0.15 0.5], 'Title', false, ...
                'Size', [1150 400], 'FontSize', 18, 'WindEdges', 0:2:20, 'SSTEdges', -1:2:33, 'OutDir', raw), 'sigma_sst_wind_map'
        @() plot_zonal_sigma_scatter('var', fullfile(raw, 'sigma_scatter_pair.pdf'), 200, g), 'sigma_scatter_pair'
        @() appendix_region_sigma_profiles('Generation', g, 'Strata', 'latitude', 'CloudCheck', false, ...
                'OutDir', fullfile(raw, 'appendix'), 'PaperFile', fullfile(raw, 'latband_sigma_across_track')), 'latband_sigma_across_track'};
    if nargin < 1 || isempty(steps), steps = 1:size(S, 1); end
    for i = steps(:)'
        fprintf('\n################ %d. %s ################\n', i, S{i, 2});  t = tic;
        try
            S{i, 1}();
        catch err
            fprintf(2, 'FAILED %s: %s\n', S{i, 2}, getReport(err, 'extended'));
        end
        fprintf('TIME %s %.1f min\n', S{i, 2}, toc(t) / 60);
        close all
    end
end
