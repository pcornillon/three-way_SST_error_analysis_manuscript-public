function HW = group_bootstrap_halfwidth(A, M, B, g, ids, nBoot, cluster)
% GROUP_BOOTSTRAP_HALFWIDTH  Bootstrap 95 % half-width of three-way sigma per group.
%
%   HW = GROUP_BOOTSTRAP_HALFWIDTH(A, M, B, g, ids, nBoot) resamples the matchups of each
%   group ids(k) (rows with g == ids(k)) with replacement nBoot times and returns the
%   numel(ids) x 3 half-width, (p97.5 - p2.5)/2, of sigma_A, sigma_M, sigma_B. A draw with
%   a negative recovered variance is NaN; where more than 2.5 % of draws are NaN the
%   half-width is Inf (undefined). Seeds rng(1), so the result is reproducible for a
%   given ids order. Used by PLOT_SPATIAL_SIGMA and PLOT_HOVMOLLER to flag cells.
%
%   With CLUSTER (one value per row, normally orbit_number) the whole clusters within each
%   group are resampled instead of single matchups (CLUSTER_BOOTSTRAP_SIGMA, seed k for group
%   k), because matchups in one orbit are not independent (Task #63, 2026-11-04).

    A = double(A);  M = double(M);  B = double(B);
    [tf, loc] = ismember(g, ids);
    rows = accumarray(loc(tf), find(tf), [numel(ids) 1], @(v) {v});
    rng(1);
    HW = NaN(numel(ids), 3);
    for k = 1:numel(ids)
        r = rows{k};  m = numel(r);
        if nargin >= 7 && ~isempty(cluster)
            [~, ~, ~, ~, sb] = cluster_bootstrap_sigma(A(r), M(r), B(r), cluster(r), nBoot, k);
            sb(sb < 0) = NaN;
        else
            q = r(randi(m, m, nBoot));
            sb = sig3(A(q), M(q), B(q));
        end
        for s = 1:3
            if mean(isnan(sb(:, s))) > 0.025, HW(k, s) = Inf;
            else, HW(k, s) = diff(prctile(sb(:, s), [2.5 97.5])) / 2; end
        end
    end
end

function s = sig3(A, M, B)
% Three-way sigma for each column (NaN where a recovered variance is negative).
    vam = var(A - M);  vab = var(A - B);  vmb = var(M - B);
    v = 0.5 * [vam + vab - vmb; vam + vmb - vab; vab + vmb - vam]';
    v(v < 0) = NaN;  s = sqrt(v);
end
