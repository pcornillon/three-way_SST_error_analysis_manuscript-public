function run_pcmask_all(steps, g)
% RUN_PCMASK_ALL  Task #48: every manuscript table, number and figure on the proximity-masked
%                 AMSR-E matchups (generation 'pcmask'), method unchanged.
%
%   Run from the repo root. The same steps as RUN_LONFIX_ALL plus the number scripts behind
%   the text (unscripted numbers, the Sec 7.1 robustness numbers, across-track, Appendix A),
%   all with 'Generation','pcmask' and the D66 period. Caches go to the pcmask/ subfolder of
%   the Dropbox three-way-analysis folder; derived tables to ~/Data/three-way/pcmask_derived.
%   Figures are drawn into ISSUE_ANALYSES/proximity_mask_rerun/figures/_raw under the
%   scripts' own names, then the manuscript's figures are moved up one level under the
%   manuscript file names with _masked appended. Nothing is written to LATEX/.
%
%   RUN_PCMASK_ALL(STEPS) runs only the listed step numbers (default: all).
%   RUN_PCMASK_ALL(STEPS, GEN) runs another generation -- 'v2rerun' for column (a) --
%   drawing into figures/_raw_<GEN>; the significance test and the renaming are skipped.
%   RUN_PCMASK_ALL(STEPS, 'pcmask5') is the headline (Task #49, D75, D76): the masked
%   matchups with five regions. It reads the pcmask derived tables (steps 1-3 skipped),
%   skips the b -> c test, and writes the figures under the manuscript's file names, no
%   suffix, to ISSUE_ANALYSES/masked_five_region_headline/figures.
%   Each step is timed and wrapped so one failure does not stop the rest.

    if nargin < 2 || isempty(g), g = 'pcmask'; end
    G   = matchup_source(g);
    top = fullfile('ISSUE_ANALYSES', 'proximity_mask_rerun', 'figures');
    raw = fullfile(top, '_raw');
    sfx = '_masked';
    if strcmp(g, 'pcmask5')
        top = fullfile('ISSUE_ANALYSES', 'masked_five_region_headline', 'figures');
        raw = fullfile(top, '_raw');  sfx = '';
    elseif ~strcmp(g, 'pcmask')
        raw = fullfile(top, ['_raw_' g]);
    end
    if ~isfolder(raw), mkdir(raw); end
    if ~isfolder(G.matDir), mkdir(G.matDir); end
    fprintf('generation %s, %s\n', g, G.dataDir);
    if ~isempty(G.period), fprintf('study period %d-%02d to %d-%02d (D66)\n', G.period); end
    S = {
        @() filter_matchups('Generation', g),                                   'filtered (Table 1 cascade)'
        @() build_preclip_matchups('Generation', g, 'Rebuild', true),           'preclip'
        @() build_cloudbin_matchups('Generation', g, 'Rebuild', true),          'cloudbin'
        @() run_lonfix_tables(g, raw),                                          'Tables 2, 3, 4 and Delta T_3x3'
        @() plot_orbit_sigma_pair('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', raw), 'orbit_sigma_pair'
        @() wind_matched_day_night('Generation', g),                            'wind_matched numbers'
        @() plot_wind_matched_day_night('Generation', g, 'OutDir', raw),        'wind_matched_day_night'
        @() plot_region_season_sigma_maps('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', raw), 'sigma_region_season_maps'
        @() plot_region_season_sigma_maps('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', raw, ...
                                          'Quantity', 'pairwise'),              'sd_pairwise_region_season_maps'
        @() plot_sigma_appendix_pair('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', raw), 'sigma_scatter_pair'
        @() run_lonfix_missing_figures(g, raw),                                 'six formerly unscripted figures'
        @() plot_wind_speed_bias('Generation', g, 'Table', 'stages13', 'OutDir', raw), 'wind_speed before the diurnal cut'
        @() unscripted_text_numbers('Generation', g),                           'unscripted text numbers'
        @() outlier_attribution('Generation', g, 'Plot', false),                'outlier attribution (Sec 7.1)'
        @() buoy_clip_gaussianity('Generation', g, 'Plot', false),              'buoy clip gaussianity (Sec 7.1)'
        @() sigma_ratio_bootstrap('Generation', g),                             'sigma ratio bootstrap (Sec 7.1)'
        @() run_extra_numbers(g),                                               'R3 day share, pre-clip A-M moments'
        @() across_track_bias_sigma('Generation', g, 'OutDir', raw),            'across-track (Sec 7.1)'
        @() appendix_region_sigma_profiles('Generation', g, 'OutDir', raw, ...
                'PaperFile', fullfile(raw, 'region_sigma_across_track')),       'Appendix A'
        @() mask_sigma_significance,                                            'significance of b -> c'
        @() rename_figures(raw, top, sfx),                                      'figures to manuscript names'};
    if nargin < 1 || isempty(steps), steps = 1:size(S, 1); end
    if strcmp(g, 'pcmask5')
        steps = setdiff(steps, [1 2 3 size(S, 1) - 1]);     % shared tables; no b -> c test
    elseif ~strcmp(g, 'pcmask')
        steps = setdiff(steps, size(S, 1) - [1 0]);
    end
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

function run_extra_numbers(gen) %#ok<INUSD>  read by the script below
    extra_text_numbers_20261009
end

function rename_figures(raw, top, sfx)
% script output name -> manuscript file name (LATEX/figures), with suffix SFX
    map = {'residual_distribution',              'residual_distribution'
           'iter_sigma_sweep',                   'iter_sigma_sweep'
           'orbit_sigma_pair',                   'orbit_sigma_pair'
           'modis_3x3_range_hist',               'modis_3x3_range'
           'wind_speed_stages13',                'wind_speed'
           'wind_matched_day_night',             'wind_matched_day_night'
           'cloud_proximity',                    'cloud_proximity'
           'spatial_sigma',                      'spatial_sigma'
           'hovmoller',                          'hovmoller'
           'sigma_region_season_maps_all',       'sigma_region_season_maps'
           'sd_pairwise_region_season_maps_all', 'sd_pairwise_region_season_maps'
           'sigma_appendix_pair',                'sigma_scatter_pair'
           'region_sigma_across_track',          'region_sigma_across_track'};
    for k = 1:size(map, 1)
        src = fullfile(raw, [map{k, 1} '.pdf']);
        dst = fullfile(top, [map{k, 2} sfx '.pdf']);
        if isfile(src)
            copyfile(src, dst);  fprintf('  %s -> %s\n', src, dst);
        else
            fprintf(2, '  MISSING %s\n', src);
        end
    end
end
