function run_lonfix_all
% RUN_LONFIX_ALL  Task #38: every lonfix table and figure, on the D66 study period.
%
%   Run from the repo root. Rebuilds the three derived tables from the per-year
%   files (READ_MATCHUP_YEAR keeps Sep 2002 - Aug 2011, D66), then Tables 2, 3, 4,
%   the Delta T_3x3 statistics and every figure with a script, into
%   ISSUE_ANALYSES/lonfix_regeneration/figures. Nothing is installed in LATEX/figures.
%   Each step is timed and wrapped so one failure does not stop the rest.

    G   = matchup_source('lonfix');
    out = fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures');
    fprintf('study period %d-%02d to %d-%02d (D66)\n', G.period);
    steps = {
        @() filter_matchups('Generation', 'lonfix'),                       'filtered (Table 1 cascade)'
        @() build_preclip_matchups('Generation', 'lonfix', 'Rebuild', true), 'preclip'
        @() build_cloudbin_matchups('Generation', 'lonfix', 'Rebuild', true), 'cloudbin'
        @() run_lonfix_tables,                                            'Tables 2, 3, 4 and Delta T_3x3'
        @() plot_orbit_sigma_pair('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', out), 'orbit_sigma_pair'
        @() wind_matched_day_night('Generation', 'lonfix'),               'wind_matched numbers'
        @() plot_wind_matched_day_night('Generation', 'lonfix', 'OutDir', out), 'wind_matched_day_night'
        @() plot_region_season_sigma_maps('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', out), 'sigma_region_season_maps'
        @() plot_sigma_appendix_pair('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', out), 'sigma_scatter_pair'
        @() run_lonfix_missing_figures,                                   'six formerly unscripted figures'
        @() plot_wind_speed_bias('Generation', 'lonfix', 'Table', 'stages13'), 'wind_speed before the diurnal cut'};
    for i = 1:size(steps, 1)
        fprintf('\n################ %s ################\n', steps{i, 2});  t = tic;
        try
            steps{i, 1}();
        catch err
            fprintf(2, 'FAILED %s: %s\n', steps{i, 2}, getReport(err, 'extended'));
        end
        fprintf('TIME %s %.1f min\n', steps{i, 2}, toc(t) / 60);
    end
end
