function sign_free_bounds_numbers(gen, nBoot)
% SIGN_FREE_BOUNDS_NUMBERS  Text numbers for the sign-free bounds of eq:tc_lower (D90, Task #68).
%
%   SIGN_FREE_BOUNDS_NUMBERS(GEN, NBOOT) (defaults 'pcmask1c', 1000) prints, on the filtered table:
%   (1) the global sign-free limits and their bootstrap SD, redrawing whole orbits (seed 1):
%         lower  sigma_A >= a/sd(A-M),  sigma_M >= m/sd(A-M)        (eq:tc_lower, r_AM = -1)
%         upper  sigma_A <= sd(A-B),    sigma_M <= sd(M-B)          (eq:tc_upper)
%         buoy   (sigma_buoy^2 + sigma_delta^2)^(1/2) <= (b + a m/(a+m))^(1/2)
%       where a, m, b are the recovered variances (eq:tc_solution);
%   (2) the night-time rows of tab:aatsr_comparison (all; north and south of 35 S, l2eqa_lat) with
%       the recovered sigma_A, its lower limit and sd(A-B), as PCMASK1_TEXT_NUMBERS selects them.
%   Each resample reduces orbits to their count and sums of d and d^2 of the three pairwise
%   differences, as CLUSTER_BOOTSTRAP_SIGMA does. Run from the repo root.
%   Used by: ISSUE_ANALYSES/sign_of_cAM/ (Peter, LOG.md P758).

    if nargin < 1 || isempty(gen), gen = 'pcmask1c'; end
    if nargin < 2 || isempty(nBoot), nBoot = 1000; end
    G = matchup_source(gen);
    F = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', ...
        'l2eqa_lat', 'orbit_number', 'is_day'});
    A = double(F.l2eqa_amsre_sst);  M = double(F.conv_modis_sst_cs);  B = double(F.buoy_sst);
    lat = double(F.l2eqa_lat);  o = double(F.orbit_number);  d = logical(F.is_day);
    names = {'recov A', 'recov M', 'lower A', 'lower M', 'upper A', 'upper M', 'buoy up'};

    [~, ~, g] = unique(o);  nc = max(g);
    D = [A - M, A - B, M - B];
    S = [accumarray(g, 1), zeros(nc, 6)];
    for j = 1:3
        S(:, 1 + j) = accumarray(g, D(:, j));  S(:, 4 + j) = accumarray(g, D(:, j) .^ 2);
    end
    v0 = bounds(sum(S, 1));
    rs = RandStream('mt19937ar', 'Seed', 1);  r = zeros(nBoot, numel(v0));
    for q = 1:nBoot
        w = accumarray(randi(rs, nc, nc, 1), 1, [nc 1])';
        r(q, :) = bounds(w * S);
    end
    fprintf('%s, filtered: N %d, %d orbits, %d orbit resamples (seed 1)\n', gen, numel(A), nc, nBoot);
    for k = 1:numel(names)
        fprintf('  %-8s %.4f  orbit-boot SD %.5f\n', names{k}, v0(k), std(r(:, k)));
    end

    fprintf('\nnight-time comparison rows (tab:aatsr_comparison):\n');
    for q = {'night, all', ~d; 'night, N of 35S', ~d & lat >= -35; 'night, S of 35S', ~d & lat < -35}'
        k = q{2};  T = [nnz(k), sum(D(k, :), 1), sum(D(k, :) .^ 2, 1)];  v = bounds(T);
        fprintf('%-16s N %7d  recovered sigA %.3f  lower %.3f  upper sd(A-B) %.3f\n', q{1}, nnz(k), v(1), v(3), v(5));
    end
end

function v = bounds(T)
% [recovered A M, lower A M, upper A M, buoy upper] from summed moments [n, sum d, sum d^2] of A-M, A-B, M-B
    n = T(1);  V = (T(5:7) - T(2:4) .^ 2 / n) / (n - 1);
    a = (V(1) + V(2) - V(3)) / 2;  m = (V(1) + V(3) - V(2)) / 2;  b = (V(2) + V(3) - V(1)) / 2;
    v = [sqrt(a), sqrt(m), a / sqrt(V(1)), m / sqrt(V(1)), sqrt(V(2)), sqrt(V(3)), sqrt(b + a * m / (a + m))];
end
