function run_lonfix_seasons_and_figures
% RUN_LONFIX_SEASONS_AND_FIGURES  Task #38: partial-year check and Figures 7, 11, 12.
%
%   Run from the repo root after RUN_LONFIX_TABLES.
%   (1) Months contributing to each season over the record, from the data.
%   (2) Table 4 on 2003-2010 only, beside the all-years Table 4, to measure what the
%       partial years 2002 (Jul-Dec) and 2011 (Jan-Oct) do to the seasonal strata.
%   (3) Figure 7 (wind_matched_day_night) and its Section 7.2 numbers.
%   (4) Figures 11 and 12 (region x season maps and the two-panel scatter).
%   Figures go to ISSUE_ANALYSES/lonfix_regeneration/figures; nothing is installed in
%   LATEX/figures.

    G   = matchup_source('lonfix');
    out = 'ISSUE_ANALYSES/lonfix_regeneration/figures';

    % (1) months per season
    D = read_matchup_table(G.derived('filtered'), {'year', 'month'});
    ym = unique([D.year D.month], 'rows');
    S = struct('DJF', [12 1 2], 'MAM', [3 4 5], 'JJA', [6 7 8], 'SON', [9 10 11]);
    fprintf('\n#### months per season (from the data)\n');
    for s = fieldnames(S)'
        k = ismember(ym(:, 2), S.(s{1}));
        e = ym(k & (ym(:,1) == 2002 | ym(:,1) == 2011), :);
        fprintf('%s %d months; from 2002/2011: %s\n', s{1}, nnz(k), mat2str(e));
        n = nnz(ismember(D.month, S.(s{1})));
        n2 = nnz(ismember(D.month, S.(s{1})) & (D.year == 2002 | D.year == 2011));
        fprintf('     matchups %d, of which 2002/2011 %d (%.1f %%)\n', n, n2, 100*n2/n);
    end
    clear D

    % (2) Table 4, 2003-2010 vs all years
    L = load(fullfile(G.matDir, 'sigma_regions_c8_r64.mat'), 'R');  R = L.R;
    Ta = readtable(fullfile(G.matDir, 'region_season_three_way.csv'));
    Tb = region_season_three_way('Generation', 'lonfix', 'Regions', R, ...
        'Source', 'matchups', 'Select', @(D) D.year >= 2003 & D.year <= 2010, ...
        'OutName', 'region_season_three_way_2003_2010');
    fprintf('\n#### Table 4: all years minus 2003-2010 (degC)\n');
    fprintf('reg sea      N_all   N_0310    dSigA    dSigM    dSigB\n');
    d = [Ta.sigA - Tb.sigA, Ta.sigM - Tb.sigM, Ta.sigB - Tb.sigB];
    for i = 1:height(Ta)
        fprintf('%s %s %9d %9d %+8.4f %+8.4f %+8.4f\n', string(Ta.region(i)), ...
            string(Ta.season(i)), Ta.N(i), Tb.N(i), d(i, :));
    end
    fprintf('max |d|: A %.4f  M %.4f  B %.4f\n', max(abs(d)));

    % (3) Figure 7 and its numbers
    fprintf('\n#### Figure 7\n');
    wind_matched_day_night('Generation', 'lonfix');
    plot_wind_matched_day_night('Generation', 'lonfix', 'OutDir', out);

    % (4) Figures 11 and 12
    fprintf('\n#### Figures 11, 12\n');
    plot_region_season_sigma_maps('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', out);
    plot_sigma_appendix_pair('DataDir', G.matDir, 'Format', 'pdf', 'OutDir', out);
end
