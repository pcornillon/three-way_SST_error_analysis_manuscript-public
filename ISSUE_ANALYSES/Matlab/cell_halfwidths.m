function R = cell_halfwidths(varargin)
% CELL_HALFWIDTHS  Bootstrap 95 % half-width of sigma in every cell of Figures 8 and 9.
%
%   R = CELL_HALFWIDTHS(Name, Value) groups the filtered table as Figure fig:spatial_sigma
%   ('Cell'-degree squares, default 3) and Figure fig:hovmoller ('Cell'-degree bands x
%   'MonthBin' months, default 2), keeps groups with N >= 'MinN' (200), resamples each
%   with replacement 'NBoot' times (1000), and returns per group N, sigma and the 95 %
%   percentile half-width of sigma_A, _M, _B. A draw with a negative recovered variance
%   is NaN; if more than 2.5 % of draws are NaN the half-width is Inf (undefined).
%   Prints how many displayed cells each candidate flagging rule would mark.
%   Options: 'Generation' ('pcmask5'), 'Cell', 'MonthBin', 'MinN', 'NBoot', 'RelCut', 'AbsCut'.
%   Used by: ISSUE_ANALYSES/spatial_sigma_min500/ (LOG P634).

    p = inputParser;
    p.addParameter('Generation', 'pcmask5', @(x) ischar(x) || isstring(x));
    p.addParameter('Cell', 3, @isscalar);
    p.addParameter('MonthBin', 2, @isscalar);
    p.addParameter('MinN', 200, @isscalar);
    p.addParameter('NBoot', 1000, @isscalar);
    p.addParameter('RelCut', [0.1 0.2], @isnumeric);
    p.addParameter('AbsCut', [0.03 0.05], @isnumeric);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));
    D = read_matchup_table(G.derived('filtered'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_lat', 'l2eqa_lon', 'year', 'month'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    lat = double(D.l2eqa_lat);  lon = mod(double(D.l2eqa_lon) + 180, 360) - 180;
    ny = 180 / o.Cell;  iy = min(floor((lat + 90) / o.Cell) + 1, ny);
    nx = 360 / o.Cell;  ix = min(floor((lon + 180) / o.Cell) + 1, nx);
    it = floor((double(D.year) * 12 + double(D.month) - (2002 * 12 + 7)) / o.MonthBin) + 1;
    grp = {'Fig8_map', sub2ind([ny nx], iy, ix); 'Fig9_hovmoller', sub2ind([ny max(it)], iy, it)};
    rng(1);
    names = {'AMSR-E', 'MODIS', 'buoy'};
    for k = 1:2
        g = grp{k, 2};
        [u, ~, j] = unique(g);  N = accumarray(j, 1);
        keep = find(N >= o.MinN);  n = numel(keep);
        S = NaN(n, 3);  HW = NaN(n, 3);  rows = accumarray(j, (1:numel(g))', [], @(v) {v});
        for c = 1:n
            r = rows{keep(c)};  m = numel(r);
            S(c, :) = sig3(A(r), M(r), B(r));
            q = r(randi(m, m, o.NBoot));
            sb = sig3(A(q), M(q), B(q));            % NBoot x 3
            for s = 1:3
                if mean(isnan(sb(:, s))) > 0.025, HW(c, s) = Inf;
                else, HW(c, s) = diff(prctile(sb(:, s), [2.5 97.5])) / 2; end
            end
        end
        R.(grp{k, 1}) = struct('id', u(keep), 'N', N(keep), 'sigma', S, 'hw', HW);
        fprintf('\n=== %s: %d cells shown (N >= %d) ===\n', grp{k, 1}, n, o.MinN);
        fprintf('%-8s %8s %8s', 'sigma', 'N<500', 'undef');
        fprintf(' %9s', string([compose('rel>%g%%', 100 * o.RelCut), compose('abs>%.2f', o.AbsCut)]));  fprintf('\n');
        for s = 1:3
            ok = isfinite(S(:, s));  h = HW(ok, s);  v = S(ok, s);
            fprintf('%-8s %8d %8d', names{s}, nnz(N(keep(ok)) < 500), nnz(isinf(h)));
            fprintf(' %9d', arrayfun(@(t) nnz(h ./ v > t), o.RelCut), arrayfun(@(t) nnz(h > t), o.AbsCut));
            fprintf('   (of %d with a sigma)\n', nnz(ok));
        end
        for s = 1:3
            ok = isfinite(S(:, s)) & isfinite(HW(:, s));
            fprintf('median half-width %s: N<500 %.3f, N>=500 %.3f; median rel %s: N<500 %.1f%%, N>=500 %.1f%%\n', ...
                names{s}, median(HW(ok & N(keep) < 500, s)), median(HW(ok & N(keep) >= 500, s)), names{s}, ...
                100 * median(HW(ok & N(keep) < 500, s) ./ S(ok & N(keep) < 500, s)), ...
                100 * median(HW(ok & N(keep) >= 500, s) ./ S(ok & N(keep) >= 500, s)));
        end
    end
end

function s = sig3(A, M, B)
% Three-way sigma for each column (NaN where a recovered variance is negative).
    vam = var(A - M);  vab = var(A - B);  vmb = var(M - B);
    v = 0.5 * [vam + vab - vmb; vam + vmb - vab; vab + vmb - vam]';
    v(v < 0) = NaN;  s = sqrt(v);
end
