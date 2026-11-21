function R = footprint_cloud_compare(gen)
% FOOTPRINT_CLOUD_COMPARE  Pairwise sd and three-way sigma by the footprint-weighted cloud measures.
%
%   R = FOOTPRINT_CLOUD_COMPARE(GEN) loads footprint_cloud_fraction.mat (written by
%   FOOTPRINT_CLOUD_FRACTION, GEN default 'pcmask') and bins the matchups by
%     ffp     footprint-weighted fraction of invalid 1 km pixels
%     fnanfp  footprint-weighted share of L2eqa cells with no valid pixel
%     nnan    the 3x3 invalid-cell count (the manuscript's measure), on the same rows
%   printing N, sd(A-M), sd(A-B), sd(M-B) and the three-way sigmas, with the iterative 3-sigma
%   clip of A-M within each bin, for (a) the all-valid rows (nnan == 0) and (b) all rows.
%   Also: ffp terciles within each nnan count (does ffp add information beyond nnan?), and
%   cuts on ffp under the 3x3 screen with one pooled clip.
%   Used by: ISSUE_ANALYSES/cloud_fraction_1km/ (Task #61).

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    out = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', gen);
    L = load(fullfile(out, 'footprint_cloud_fraction.mat'));  F = L.F;  C = F.rows;  clear L
    fprintf('%d orbits, %d matchups; ffp NaN in %d rows, fnanfp NaN in %d\n', F.nOrbits, height(C), ...
        nnz(isnan(C.ffp)), nnz(isnan(C.fnanfp)));
    C = C(~isnan(C.ffp) & ~isnan(C.fnanfp), :);
    fprintf('corr(ffp, nnan) all rows %.3f;  corr(fnanfp, nnan) %.3f;  corr(ffp, fnanfp) %.3f\n', ...
        corr(C.ffp, C.nnan), corr(C.fnanfp, C.nnan), corr(C.ffp, C.fnanfp));
    v = C.nnan == 0;
    fprintf('ffp percentiles 10/50/90: all rows %.2f %.2f %.2f;  all-valid rows %.2f %.2f %.2f\n', ...
        prctile(C.ffp, [10 50 90]), prctile(C.ffp(v), [10 50 90]));
    fprintf('fnanfp percentiles 10/50/90: all rows %.2f %.2f %.2f;  all-valid rows %.2f %.2f %.2f\n', ...
        prctile(C.fnanfp, [10 50 90]), prctile(C.fnanfp(v), [10 50 90]));

    E.ffp = [0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0001];
    E.fnanfp = [0 1e-9 0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0001];
    E.nnan = (0:9) - 0.5;   % bin labels lo/hi print as the edges (-0.5..8.5)
    R = struct();
    for sub = {'allvalid', 'all'}
        sel = true(height(C), 1);  if strcmp(sub{1}, 'allvalid'), sel = v; end
        for m = {'ffp', 'fnanfp', 'nnan'}
            if strcmp(sub{1}, 'allvalid') && strcmp(m{1}, 'nnan'), continue, end
            T = bin_table(C, sel, discretize(C.(m{1}), E.(m{1})), E.(m{1}));
            R.(sub{1}).(m{1}) = T;
            fprintf('\n%s, %s rows\n', m{1}, sub{1});  disp(T)
        end
    end

    % does ffp carry information beyond nnan? terciles of ffp within each nnan count
    fprintf('\nsd(M-B) [sigma_M] by ffp tercile within each nnan count (clip within cell)\n');
    X = nan(9, 9);
    for n = 0:8
        k0 = find(C.nnan == n);  q = prctile(C.ffp(k0), [100/3 200/3]);
        t = discretize(C.ffp(k0), [-Inf q Inf]);
        for j = 1:3
            k = k0(t == j);  if numel(k) < 2000, continue, end
            k = k(iterative_clip(C.A(k) - C.M(k), 3));  g = three_way_sigma(C.A(k), C.M(k), C.B(k));
            X(n + 1, 3 * j - 2:3 * j) = [median(C.ffp(k)) std(C.M(k) - C.B(k)) g.M];
        end
        fprintf('nnan %d: ', n);  fprintf('ffp~%.2f sdMB %.3f sigM %.3f | ', X(n + 1, :));  fprintf('\n');
    end
    R.tercile = X;

    % cuts on ffp under the 3x3 screen, pooled clip
    fprintf('\ncuts, 3x3 screen + ffp <= cut, one pooled clip\n');
    cuts = [Inf 0.8 0.6 0.5 0.4 0.3];  Y = nan(numel(cuts), 8);
    for j = 1:numel(cuts)
        k = find(v & C.ffp <= cuts(j));  k = k(iterative_clip(C.A(k) - C.M(k), 3));
        g = three_way_sigma(C.A(k), C.M(k), C.B(k));
        Y(j, :) = [cuts(j) numel(k) std(C.A(k) - C.M(k)) std(C.A(k) - C.B(k)) std(C.M(k) - C.B(k)) g.A g.M g.B];
    end
    R.cuts = array2table(Y, 'VariableNames', {'cut', 'N', 'sdAM', 'sdAB', 'sdMB', 'sigA', 'sigM', 'sigB'});
    disp(R.cuts)

    % same cuts on fnanfp under the 3x3 screen
    fprintf('\ncuts, 3x3 screen + fnanfp <= cut, one pooled clip\n');
    cuts = [Inf 0.3 0.2 0.1 0.05];  Y = nan(numel(cuts), 8);
    for j = 1:numel(cuts)
        k = find(v & C.fnanfp <= cuts(j));  k = k(iterative_clip(C.A(k) - C.M(k), 3));
        g = three_way_sigma(C.A(k), C.M(k), C.B(k));
        Y(j, :) = [cuts(j) numel(k) std(C.A(k) - C.M(k)) std(C.A(k) - C.B(k)) std(C.M(k) - C.B(k)) g.A g.M g.B];
    end
    R.cutsNan = array2table(Y, 'VariableNames', {'cut', 'N', 'sdAM', 'sdAB', 'sdMB', 'sigA', 'sigM', 'sigB'});
    disp(R.cutsNan)

    % equal-N screens: keep the same number of rows as the 3x3 all-valid screen (and half of it),
    % ranking by each measure (ties in nnan broken at random), one pooled clip
    fprintf('\nequal-N screens: keep the n least-cloudy rows by each measure\n');
    rng(2);  tie = rand(height(C), 1) * 1e-3;
    meas = {'nnan', C.nnan + tie; 'fnanfp', C.fnanfp + tie * 1e-6; 'ffp', C.ffp + tie * 1e-6; ...
        'nnan then fnanfp', C.nnan + C.fnanfp * 0.999};
    Z = {};
    for nk = [nnz(v) round(nnz(v) / 2)]
        for q = 1:size(meas, 1)
            [~, o] = sort(meas{q, 2});  k = o(1:nk);  k = k(iterative_clip(C.A(k) - C.M(k), 3));
            g = three_way_sigma(C.A(k), C.M(k), C.B(k));
            Z(end + 1, :) = {meas{q, 1}, nk, numel(k), std(C.A(k) - C.M(k)), std(C.A(k) - C.B(k)), ...
                std(C.M(k) - C.B(k)), g.A, g.M, g.B, mean(abs(C.lat(k)) < 20)}; %#ok<AGROW>
        end
    end
    R.equalN = cell2table(Z, 'VariableNames', {'measure', 'nKeep', 'Nclip', 'sdAM', 'sdAB', 'sdMB', ...
        'sigA', 'sigM', 'sigB', 'tropShare'});
    disp(R.equalN)

    % the same equal-N test within latitude zones and day/night (controls the regional mix):
    % in each zone keep as many rows as the 3x3 screen keeps there
    fprintf('\nequal-N screens within zones: nnan vs fnanfp\n');
    zn = {'|lat|<20', abs(C.lat) < 20; '20-40', abs(C.lat) >= 20 & abs(C.lat) < 40; ...
        '>=40', abs(C.lat) >= 40; 'day', C.day; 'night', ~C.day};
    Z = {};
    for zq = 1:size(zn, 1)
        iz = find(zn{zq, 2});  nk = nnz(v(iz));
        for q = 1:2
            x = meas{q, 2}(iz);  [~, o] = sort(x);  k = iz(o(1:nk));  k = k(iterative_clip(C.A(k) - C.M(k), 3));
            g = three_way_sigma(C.A(k), C.M(k), C.B(k));
            Z(end + 1, :) = {zn{zq, 1}, meas{q, 1}, numel(k), std(C.A(k) - C.M(k)), std(C.A(k) - C.B(k)), ...
                std(C.M(k) - C.B(k)), g.A, g.M, g.B}; %#ok<AGROW>
        end
    end
    R.equalNzone = cell2table(Z, 'VariableNames', {'zone', 'measure', 'Nclip', 'sdAM', 'sdAB', 'sdMB', ...
        'sigA', 'sigM', 'sigB'});
    disp(R.equalNzone)
    save(fullfile(out, 'footprint_cloud_compare.mat'), 'R');
end

function T = bin_table(C, sel, fb, e)
    T = nan(numel(e) - 1, 9);
    for j = 1:numel(e) - 1
        k = find(sel & fb == j);  T(j, 1:3) = [e(j) e(j + 1) numel(k)];
        if numel(k) < 2000, continue, end
        k = k(iterative_clip(C.A(k) - C.M(k), 3));  g = three_way_sigma(C.A(k), C.M(k), C.B(k));
        T(j, 3:9) = [numel(k) std(C.A(k) - C.M(k)) std(C.A(k) - C.B(k)) std(C.M(k) - C.B(k)) g.A g.M g.B];
    end
    T = array2table(T, 'VariableNames', {'lo', 'hi', 'N', 'sdAM', 'sdAB', 'sdMB', 'sigA', 'sigM', 'sigB'});
end
