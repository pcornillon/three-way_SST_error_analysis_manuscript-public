function S = spread_min_count(gen, minCount)
% SPREAD_MIN_COUNT  The Sec 6.7 within-region spread of per-bin sigma(A-B), at a stated
%                   minimum count per orbit-position bin (Task #48).
%
%   S = SPREAD_MIN_COUNT(GEN, MINCOUNT) repeats UNSCRIPTED_TEXT_NUMBERS's 'spread' part
%   on the annual orbit-position caches of generation GEN (MATCHUP_SOURCE), keeping bins
%   with at least MINCOUNT matchups (default 200, the minimum the text states, D68)
%   instead of the region definition's 10. Also counts the region bins that hold 10 to
%   MINCOUNT-1 matchups and the matchups in them ("excludes 104 bins holding 0.3 %").

    if nargin < 2, minCount = 200; end
    G = matchup_source(gen);
    L = load(fullfile(G.matDir, 'sigma_regions_c8_r64.mat'), 'R');  R = L.R;
    cnt = 0;  s1 = 0;  s2 = 0;
    for y = 2002:2011
        f = fullfile(G.matDir, sprintf('matchups_filtered_orbitpos_all_%d_c8_r64.mat', y));
        if ~isfile(f), continue, end
        C = load(f, 'S');
        cnt = cnt + C.S.count;  s1 = s1 + C.S.sumAB;  s2 = s2 + C.S.sumsqAB;
    end
    v = (s2 - s1 .^ 2 ./ max(cnt, 1)) ./ max(cnt - 1, 1);  v(v < 0) = 0;
    sd = sqrt(v);  sd(cnt < minCount) = NaN;  occ = isfinite(sd);
    inReg = any(cat(3, R.mask), 3);
    within = nan(1, numel(R));
    for k = 1:numel(R)
        x = sd(R(k).mask & occ);  within(k) = std(x);
        if strcmp(R(k).name, 'R3'), S.R3range = [min(x) max(x)]; end
    end
    sparse = inReg & cnt >= R(1).grid.minCount & cnt < minCount;
    S.gen = gen;  S.minCount = minCount;  S.within = within;  S.meanWithin = mean(within);
    S.whole = std(sd(occ));  S.nSparseBins = nnz(sparse);  S.nSparseMatchups = sum(cnt(sparse));
    S.fracSparse = S.nSparseMatchups / sum(cnt(inReg));
    fprintf('%s, bins >= %d: mean within-region sd %.4f  whole grid %.4f  R3 %.3f-%.3f | excluded %d bins, %d matchups (%.2f %%)\n', ...
        gen, minCount, S.meanWithin, S.whole, S.R3range, S.nSparseBins, S.nSparseMatchups, 100 * S.fracSparse);
end
