function mask_extra_numbers(gens)
% MASK_EXTRA_NUMBERS  Text numbers the Task #48 driver does not print, per generation.
%
%   MASK_EXTRA_NUMBERS(GENS) prints, for each generation in the cellstr GENS (default
%   {'v2rerun','lonfixrerun','pcmask'}), from its caches:
%     Sec 6.8  matchups with Delta T_3x3 < 0.155 degC (the lowest decile) and their share,
%              and the share with Delta T_3x3 > 3 degC        (modis_3x3_range.mat)
%     Sec 6.7  the within-region spread at the 200-matchup minimum   (SPREAD_MIN_COUNT)
%   One line per number, prefixed 'EXTRA <gen>', so the table builder can read them.

    if nargin < 1, gens = {'v2rerun', 'lonfixrerun', 'pcmask'}; end
    for i = 1:numel(gens)
        g = gens{i};  G = matchup_source(g);
        S = load(fullfile(G.matDir, 'modis_3x3_range.mat'), 'dT');  d = S.dT;
        lo = d < 0.1525;   % quantized at 0.005 (D48): below the 0.155 edge = at most 0.150
        fprintf('EXTRA %s dT_below_0155 %d %.4f\n', g, nnz(lo), mean(lo));
        fprintf('EXTRA %s dT_above_3 %.5f\n', g, mean(d > 3));
        P = spread_min_count(g, 200);
        fprintf('EXTRA %s spread200 %.4f %.4f %.3f %.3f %d %d %.5f\n', g, P.meanWithin, P.whole, ...
                P.R3range, P.nSparseBins, P.nSparseMatchups, P.fracSparse);
    end
end
