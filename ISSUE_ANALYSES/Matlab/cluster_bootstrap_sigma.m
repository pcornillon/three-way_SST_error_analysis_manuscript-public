function [sd, sig, ci, nc, r] = cluster_bootstrap_sigma(A, M, B, cluster, nBoot, seed)
% CLUSTER_BOOTSTRAP_SIGMA  Bootstrap SD of the three-way sigmas, resampling whole clusters.
%
%   [SD, SIG, CI, NC] = CLUSTER_BOOTSTRAP_SIGMA(A, M, B, CLUSTER, NBOOT, SEED) solves the three-way
%   sigmas of AMSR-E (A), MODIS (M) and buoy (B) and estimates their sampling SD by drawing the
%   distinct values of CLUSTER (normally orbit_number) with replacement, NBOOT times (default
%   1000, SEED default 1), keeping every matchup of a drawn cluster. Matchups in one orbit share
%   weather and are not independent, so resampling them one at a time understates the SD
%   (Task #63). SIG and SD are 1x3 [A M B]; CI is 2x3, the 2.5 and 97.5 percentiles; NC the
%   number of clusters; R the NBOOT x 3 resampled sigmas. A negative recovered variance gives a signed sigma (-sqrt(|v|)).
%
%   Fast: each cluster is reduced to its count and the sums of d and d^2 of the three pairwise
%   differences, so a resample is a weighted sum of cluster moments.
%   Used by: ISSUE_ANALYSES/bootstrap_by_orbit/ (Task #63).

    if nargin < 5 || isempty(nBoot), nBoot = 1000; end
    if nargin < 6 || isempty(seed), seed = 1; end
    A = double(A(:));  M = double(M(:));  B = double(B(:));
    [~, ~, g] = unique(cluster(:));  nc = max(g);
    D = [A - M, A - B, M - B];
    S = [accumarray(g, 1), zeros(nc, 6)];
    for j = 1:3
        S(:, 1 + j) = accumarray(g, D(:, j));  S(:, 4 + j) = accumarray(g, D(:, j) .^ 2);
    end
    sig = solve(sum(S, 1));
    rs = RandStream('mt19937ar', 'Seed', seed);
    r = zeros(nBoot, 3);  chunk = max(1, floor(2e7 / nc));
    for q0 = 1:chunk:nBoot
        q = q0:min(nBoot, q0 + chunk - 1);
        W = zeros(numel(q), nc);
        for t = 1:numel(q)
            W(t, :) = accumarray(randi(rs, nc, nc, 1), 1, [nc 1])';
        end
        r(q, :) = solve(W * S);
    end
    sd = std(r);  ci = prctile(r, [2.5 97.5]);
end

function s = solve(T)
% three-way sigmas from rows of summed moments [n, sum d1..d3, sum d1^2..d3^2]
    n = T(:, 1);  V = (T(:, 5:7) - T(:, 2:4) .^ 2 ./ n) ./ (n - 1);
    v = [V(:, 1) + V(:, 2) - V(:, 3), V(:, 1) + V(:, 3) - V(:, 2), V(:, 2) + V(:, 3) - V(:, 1)] / 2;
    s = sign(v) .* sqrt(abs(v));
end
