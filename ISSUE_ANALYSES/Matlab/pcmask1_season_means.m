function pcmask1_season_means(gen)
% PCMASK1_SEASON_MEANS  Task #64: local-winter minus local-summer mean AMSR-E wind and buoy SST
%   per latitude band poleward of 30 deg (the Section 6.5 sentence on seasonal separation).
%   Winter is DJF north of the Equator and JJA south of it. Run from the repo root.
%   Used by: ISSUE_ANALYSES/one_per_satellite_cell/.
    if nargin < 1, gen = 'pcmask1'; end
    G = matchup_source(gen);
    F = read_matchup_table(G.derived('filtered'), {'buoy_sst', 'l2eqa_lat', 'l2eqa_amsre_wind_speed', 'month'});
    lat = double(F.l2eqa_lat);  w = double(F.l2eqa_amsre_wind_speed);  B = double(F.buoy_sst);  mo = double(F.month);
    djf = ismember(mo, [12 1 2]);  jja = ismember(mo, [6 7 8]);
    e = [-70 -60 -50 -40 -35 -30 30 35 40 50 60 70 80];
    fprintf('band        N_win  N_sum  wind win-sum  SST win-sum\n');
    for i = 1:numel(e) - 1
        if e(i) == -30, continue, end
        k = lat >= e(i) & lat < e(i + 1);
        if e(i) >= 0, kw = k & djf; ks = k & jja; else, kw = k & jja; ks = k & djf; end
        fprintf('%4d %4d  %6d %6d  %+.2f  %+.2f\n', e(i), e(i + 1), nnz(kw), nnz(ks), mean(w(kw)) - mean(w(ks)), mean(B(kw)) - mean(B(ks)));
    end
end
