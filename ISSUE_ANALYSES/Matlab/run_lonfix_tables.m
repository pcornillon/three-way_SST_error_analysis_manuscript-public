function run_lonfix_tables(gen, figDir)
% RUN_LONFIX_TABLES  Task #38 step 3: the manuscript tables on the _lonfix matchups.
%
%   Run from the repo root after the builders (filter_matchups,
%   build_preclip_matchups, build_cloudbin_matchups with 'Generation','lonfix').
%   Writes .mat caches to the lonfix/ subfolder of the Dropbox three-way-analysis
%   folder (MATCHUP_SOURCE) and prints:
%     Table 3  replicate_table2               (tab:three_way_summary)
%     Table 2  define_sigma_regions           (tab:strata), boundary line fixed (D64)
%     Table 4  region_season_three_way, B=500 (tab:region_season)
%     Sec 6.8  modis_3x3_range_hist           (Delta T_3x3 statistics, Figure 5)
%
%   RUN_LONFIX_TABLES(GEN, FIGDIR) runs on another generation (Task #48: 'pcmask') and
%   writes the Delta T_3x3 figure to FIGDIR. Defaults: 'lonfix' and
%   ISSUE_ANALYSES/lonfix_regeneration/figures.

    if nargin < 1 || isempty(gen), gen = 'lonfix'; end
    if nargin < 2 || isempty(figDir), figDir = 'ISSUE_ANALYSES/lonfix_regeneration/figures'; end
    G = matchup_source(gen);
    if ~isfolder(G.matDir), mkdir(G.matDir); end

    % D64: carry the nearest-neighbour boundary line into the lonfix cache folder.
    V  = matchup_source('v2');
    L  = load(fullfile(V.matDir, 'sigma_regions_c8_r64.mat'), 'R');
    line = L.R(1).grid.line;
    if strcmp(G.regions, 'five')                                   % D76: flat at row 10
        line(isfinite(line)) = 10;  scheme = 'five';               %#ok<NASGU>
        save(fullfile(G.matDir, 'sigma_regions_fixed_line.mat'), 'line', 'scheme');
    else
        save(fullfile(G.matDir, 'sigma_regions_fixed_line.mat'), 'line');
    end

    fprintf('\n################ Table 3 ################\n');
    t = tic; replicate_table2('Generation', gen);
    fprintf('TIME table3 %.1f min\n', toc(t)/60);

    fprintf('\n################ orbit-position caches ################\n');
    t = tic;
    annual_orbit_position_datasets('Generation', gen, 'Rebuild', true);
    seasonal_orbit_position_datasets('Generation', gen, 'Rebuild', true);
    matchup_orbit_position_map('Generation', gen, 'Plot', false, 'Rebuild', true);
    fprintf('TIME caches %.1f min\n', toc(t)/60);

    fprintf('\n################ Table 2 ################\n');
    R = define_sigma_regions('DataDir', G.matDir, 'Years', 2002:2011, 'IncludeSparse', true, ...
        'Plot', false, 'Save', true);   % D65, D66; N = Table 4 region totals
    fprintf('%-3s %10s %8s  lat range\n', 'R', 'N', 'sd(A-B)');
    for k = 1:numel(R)
        fprintf('%-3s %10d %8.3f  %6.1f %6.1f\n', R(k).name, R(k).N, R(k).sigmaAB, R(k).latRange);
    end
    fprintf('total N %d\n', sum([R.N]));
    Lv = L.R; fprintf('line identical to v2: %d (%s regions)\n', isequaln(R(1).grid.line, Lv(1).grid.line), G.regions);

    fprintf('\n################ Table 4 ################\n');
    t = tic;
    T = region_season_three_way('Generation', gen, 'Regions', R, 'Source', 'matchups', 'Bootstrap', 500);
    disp(T);
    fprintf('TIME table4 %.1f min\n', toc(t)/60);

    fprintf('\n################ Delta T_3x3 ################\n');
    modis_3x3_range_hist('Generation', gen, 'OutDir', figDir);
end
