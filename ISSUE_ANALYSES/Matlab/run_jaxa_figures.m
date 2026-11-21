function run_jaxa_figures(steps, g)
% RUN_JAXA_FIGURES  Task #60: the manuscript's data figures again on the 'jaxa' generation --
%                   JAXA's AMSR-E SST in place of RSS's, RSS wind without RSS's mask.
%
%   Run from the repo root. Each figure is drawn with the call that made the version in
%   LATEX/figures (traced 2026-10-31 from the run logs, READMEs and session logs; see
%   ISSUE_ANALYSES/jaxa_amsre/README.md), with 'Generation','jaxa' in place of 'pcmask5'
%   or 'pcmask'. Figures are drawn into ISSUE_ANALYSES/jaxa_amsre/figures/_raw under the
%   scripts' own names, then copied up one level under the manuscript's file names.
%   Nothing is written to LATEX/. Fig. 3 (correlated_error_simulation) is synthetic and
%   is not redrawn.
%
%   RUN_JAXA_FIGURES(STEPS) runs only the listed step numbers (default: all). Each step is
%   timed and wrapped so one failure does not stop the rest.
%
%   RUN_JAXA_FIGURES(STEPS, 'jaxawind') does the same with JAXA's own wind, into
%   ISSUE_ANALYSES/jaxa_amsre/figures_jaxawind/.
%
%   RUN_JAXA_FIGURES(STEPS, 'pcmask5check') draws the same figures from the RSS headline
%   matchups into ISSUE_ANALYSES/jaxa_amsre/figures_pcmask5check/ (step 1 skipped), to check
%   that the calls reproduce the installed figures.
%
%   See also BUILD_JAXA_MATCHUPS, MATCHUP_SOURCE, RUN_PCMASK_ALL.

    if nargin < 2 || isempty(g), g = 'jaxa'; end
    G   = matchup_source(g);
    top = fullfile('ISSUE_ANALYSES', 'jaxa_amsre', 'figures');
    if ~strcmp(g, 'jaxa'), top = [top '_' g]; end
    raw = fullfile(top, '_raw');
    if ~isfolder(raw), mkdir(raw); end
    if ~isfolder(G.matDir), mkdir(G.matDir); end
    if ~isfolder(G.outDir), mkdir(G.outDir); end
    fprintf('generation %s, %s\nstudy period %d-%02d to %d-%02d (D66)\n', g, G.dataDir, G.period);
    edges = [-70 -60 -50 -40:5:40 50 60 70 80];
    S = {
        @() build_all_years(g),                                                    'JAXA matchups, 2002-2011'
        @() filter_matchups('Generation', g),                                   'filtered (Table 1 cascade)'
        @() build_preclip_matchups('Generation', g, 'Rebuild', true),           'preclip'
        @() build_cloudbin_matchups('Generation', g, 'Rebuild', true),          'cloudbin'
        @() run_lonfix_tables(g, raw),                                          'Tables 2-4, Fig. 4 (modis_3x3_range)'
        @() plot_residual_distribution('Generation', g, 'OutDir', raw),         'Fig. 1 residual_distribution'
        @() plot_iter_sigma_sweep('Generation', g, 'OutDir', raw),              'Fig. 2 iter_sigma_sweep'
        @() plot_wind_speed_bias('Generation', g, 'Table', 'stages13', 'OutDir', raw), 'Fig. 5 wind_speed'
        @() plot_wind_matched_day_night('Generation', g, 'OutDir', raw),        'Fig. 6 wind_matched_day_night'
        @() plot_cloud_proximity('Generation', g, 'OutDir', raw),               'Fig. 7 cloud_proximity'
        @() plot_spatial_sigma('Generation', g, 'OutDir', raw),                 'Fig. 8 spatial_sigma'
        @() plot_hovmoller('Generation', g, 'OutDir', raw),                     'Fig. 9 hovmoller'
        @() zonal_sigma_by_season(g, raw, 500, edges, 'var', 2000, 1000),       'Figs. 10, 11 zonal_sigma'
        @() plot_zonal_sigma_scatter('var', fullfile(raw, 'sigma_scatter_pair.pdf'), [], g), 'Fig. 12 sigma_scatter_pair'
        @() appendix_region_sigma_profiles('Generation', g, 'Strata', 'latitude', 'CloudCheck', false, ...
                'OutDir', raw, 'PaperFile', fullfile(raw, 'latband_sigma_across_track')), 'Fig. A1 latband_sigma_across_track'
        @() rename_figures(raw, top),                                           'figures to manuscript names'};
    if nargin < 1 || isempty(steps), steps = 1:size(S, 1); end
    if ~any(strcmp(g, {'jaxa', 'jaxawind'})), steps = setdiff(steps, 1); end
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

function build_all_years(g)
    w = 'rss';  if strcmp(g, 'jaxawind'), w = 'jaxa'; end
    for yr = 2002:2011
        build_jaxa_matchups(yr, 'Wind', w);
    end
end

function rename_figures(raw, top)
% script output name -> manuscript file name (LATEX/figures)
    map = {'residual_distribution',      'residual_distribution'        % 1
           'iter_sigma_sweep',           'iter_sigma_sweep'             % 2
           'modis_3x3_range_hist',       'modis_3x3_range'              % 4
           'wind_speed_stages13',        'wind_speed'                   % 5
           'wind_matched_day_night',     'wind_matched_day_night'       % 6
           'cloud_proximity',            'cloud_proximity'              % 7
           'spatial_sigma',              'spatial_sigma'                % 8
           'hovmoller',                  'hovmoller'                    % 9
           'zonal_sigma_var',            'zonal_sigma'                  % 10
           'zonal_sigma_var_season_all', 'zonal_sigma_season'           % 11
           'sigma_scatter_pair',         'sigma_scatter_pair'           % 12
           'latband_sigma_across_track', 'latband_sigma_across_track'}; % A1
    for k = 1:size(map, 1)
        src = fullfile(raw, [map{k, 1} '.pdf']);
        dst = fullfile(top, [map{k, 2} '.pdf']);
        if isfile(src)
            copyfile(src, dst);  fprintf('  %s -> %s\n', src, dst);
        else
            fprintf(2, '  MISSING %s\n', src);
        end
    end
end
