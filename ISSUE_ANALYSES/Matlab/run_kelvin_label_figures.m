function run_kelvin_label_figures(outDir)
%RUN_KELVIN_LABEL_FIGURES  Redraw every installed data figure with differences labelled in K.
%
%   RUN_KELVIN_LABEL_FIGURES(OUTDIR) repeats RUN_HAT_LABEL_FIGURES (the calls that made the
%   installed figures, generation 'pcmask1c'), plus the residual-distribution and wind-speed-bias
%   figures (RUN_PCMASK1_FIGURES steps 2 and 4; wind_speed_error_bars/README.md), writing to
%   OUTDIR. Only the labels changed: sigma, differences and bin widths in K, water temperature
%   (the SST axis of sigma_sst_wind_map) still in degrees C (LOG P1118). Run from the repo root.
%   Fig. correlated_error_simulation is Python: ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py.

    if nargin < 1, outDir = fullfile('ISSUE_ANALYSES', 'figure_label_typesetting', 'kelvin_2026-11-22'); end
    if ~isfolder(fullfile(outDir, 'appendix')), mkdir(fullfile(outDir, 'appendix')); end
    g = 'pcmask1c';  G = matchup_source(g);  zon = fullfile(G.matDir, 'zonal_sigma_var.mat');
    S = {
        @() plot_residual_distribution('Generation', g, 'OutDir', outDir),                  'residual_distribution'
        @() plot_wind_speed_bias('Generation', g, 'Table', 'stages13', 'XMax', 10, 'OutDir', outDir),   'wind_speed'   % to 10 m/s from LOG P1210
        @() plot_iter_sigma_sweep('Generation', g, 'OutDir', outDir),                       'iter_sigma_sweep'
        @() plot_wind_matched_day_night('Generation', g, 'Buoy', true, 'OutDir', outDir, ...
                'Name', 'wind_matched_day_night'),                                          'wind_matched_day_night'
        @() plot_cloud_proximity('Generation', g, 'OutDir', outDir),                        'cloud_proximity'
        @() plot_spatial_sigma('Generation', g, 'Cell', 5, 'FlagHW', 0, 'OutDir', outDir),  'spatial_sigma'
        @() plot_hovmoller('Generation', g, 'FlagHW', 0, 'MonthBin', 3, 'StartMonth', 9, 'LatBin', 5, ...
                'Zonal', zon, 'OutDir', outDir),                                            'hovmoller_profiles'
        @() plot_sigma_sst_wind_map('Generation', g, 'Instruments', [1 2 3], 'CLim', [0.15 0.5], 'Title', false, ...
                'Size', [1150 400], 'FontSize', 18, 'WindEdges', 0:2:20, 'SSTEdges', -1:2:33, 'Counts', true, 'OutDir', outDir), 'sigma_sst_wind_map'   % 2 x 2 with counts from LOG P1209 (writes sigma_sst_wind_map_counts)
        @() plot_sigma_vs_3x3_spread('Generation', g, 'OutDir', outDir),                    'sigma_vs_3x3_spread'
        @() appendix_region_sigma_profiles('Generation', g, 'Strata', 'latitude', 'CloudCheck', false, ...
                'OutDir', fullfile(outDir, 'appendix'), 'PaperFile', fullfile(outDir, 'latband_sigma_across_track')), 'latband_sigma_across_track'};
    for i = 1:size(S, 1)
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
