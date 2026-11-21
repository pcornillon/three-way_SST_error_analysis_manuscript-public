function R = stratum_bootstrap_bounds(nBoot, gen, edges, minN)
% STRATUM_BOOTSTRAP_BOUNDS  Sampling error of both ends of the bracket, per latitude-band stratum.
%
%   R = STRATUM_BOOTSTRAP_BOUNDS(NBOOT, GEN, EDGES, MINN) resamples each stratum of the post-clip
%   table (MATCHUP_SOURCE(GEN), default 'pcmask') with replacement to its own size NBOOT times
%   (default 500, seed 1), redrawing whole orbits (Task #63; single matchups before 2026-11-04).
%   From each resample it computes the three pairwise variances V_AM, V_AB,
%   V_MB of the SAME draw, and from them
%     lower bounds  sigma_A_hat, sigma_M_hat           (Equation tc_solution)
%     upper bounds  sd(A-B) = sqrt(V_AB), sd(M-B) = sqrt(V_MB)   (Equation tc_upper)
%     c_max = sigma_B_hat^2 and r_max = c_max / (sd(A-B) * sd(M-B))   (the largest c_AM, r_AM)
%     sign-free lower bounds  a/sd(A-M), m/sd(A-M), and the buoy-term upper bound
%       (b + a m/(a+m))^(1/2), a, m, b the recovered variances   (Equation tc_lower, D90, P758)
%   (the 'lo' columns are the recovered values, the lower bounds of D13 before D89; the sign-free
%   lower bounds are the 'lo1' columns).
%   and reports, per stratum, the point value and bootstrap SD of each, and the bracket widths.
%
%   Strata: the latitude bands of fig:hovmoller (EDGES, default [-70 -60 -50 -40:5:40 50 60 70 80])
%   x {all months: all / day / night} and x {DJF, MAM, JJA, SON: day and night pooled}, as in
%   ZONAL_SIGMA_BY_SEASON; strata with fewer than MINN (default 200) matchups are skipped. A
%   negative recovered variance gives a signed sigma (-sqrt(|v|)) so it is visible, not dropped.
%
%   Saves R to <three-way-analysis>/<GEN>/stratum_bootstrap_bounds.mat.
%   Used by: ISSUE_ANALYSES/bounds_sampling_error/ (Peter, LOG P676), ISSUE_ANALYSES/sign_of_cAM/ (P758).
%   See also HEADLINE_BOOTSTRAP_BOUNDS, ZONAL_SIGMA_BY_SEASON.

    if nargin < 1 || isempty(nBoot), nBoot = 500; end
    if nargin < 2 || isempty(gen), gen = 'pcmask'; end
    if nargin < 3 || isempty(edges), edges = [-70 -60 -50 -40:5:40 50 60 70 80]; end
    if nargin < 4 || isempty(minN), minN = 200; end
    S = matchup_source(gen);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_lat', 'is_day', 'month', 'orbit_number'});
    orb = double(T.orbit_number);
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    lat = double(T.l2eqa_lat);  day = logical(T.is_day);  mo = double(T.month);
    zb = discretize(lat, edges);  nb = numel(edges) - 1;
    seasons = {'DJF', 'MAM', 'JJA', 'SON', 'all'};  sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11], 1:12};
    branches = {'all', 'day', 'night'};  bsel = {true(size(day)), day, ~day};
    % configurations drawn in fig:hovmoller: all months x 3 branches, 4 seasons x branch 'all'
    cfg = [5 1; 5 2; 5 3; 1 1; 2 1; 3 1; 4 1];
    names = {'sigA_lo', 'sigA_hi', 'sigM_lo', 'sigM_hi', 'sigB_hat', 'c_max', 'r_max', 'sigA_lo1', 'sigM_lo1', 'buoy_hi1'};
    rows = {};  rng(1);
    for c = 1:size(cfg, 1)
        s = cfg(c, 1);  b = cfg(c, 2);  in = bsel{b} & ismember(mo, sm{s});
        for j = 1:nb
            i = find(in & zb == j);  n = numel(i);
            if n < minN, continue; end
            a = A(i);  m = M(i);  u = B(i);
            v0 = stat(a, m, u);  r = nan(nBoot, numel(v0));
            [~, ~, go] = unique(orb(i));  rowsOf = accumarray(go, (1:n)', [], @(v) {v});  no = numel(rowsOf);
            for q = 1:nBoot          % whole orbits redrawn (Task #63, 2026-11-04)
                w = vertcat(rowsOf{randi(no, no, 1)});  r(q, :) = stat(a(w), m(w), u(w));
            end
            rows(end + 1, :) = {seasons{s}, branches{b}, edges(j), edges(j + 1), n, v0, std(r)}; %#ok<AGROW>
        end
    end
    R = cell2struct(rows, {'season', 'branch', 'lat0', 'lat1', 'N', 'value', 'sd'}, 2);
    R = struct('strata', R, 'names', {names}, 'nBoot', nBoot, 'gen', gen, 'edges', edges, 'minN', minN);
    out = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', gen);
    if ~isfolder(out), mkdir(out); end
    save(fullfile(out, 'stratum_bootstrap_bounds.mat'), 'R');
    report(R);
end

function v = stat(a, m, u)
% bracket ends from the three pairwise variances of one draw
    VAM = var(a - m);  VAB = var(a - u);  VMB = var(m - u);
    sA2 = (VAM + VAB - VMB) / 2;  sM2 = (VAM + VMB - VAB) / 2;  sB2 = (VAB + VMB - VAM) / 2;
    sg = @(x) sign(x) .* sqrt(abs(x));
    v = [sg(sA2) sqrt(VAB) sg(sM2) sqrt(VMB) sg(sB2) sB2 sB2 / sqrt(VAB * VMB), ...
         sA2 / sqrt(VAM), sM2 / sqrt(VAM), sg(sB2 + sA2 * sM2 / VAM)];
end

function report(R)
    X = R.strata;  N = [X.N]';  V = vertcat(X.value);  D = vertcat(X.sd);
    fprintf('%d strata, N %d to %d, %d resamples each, generation %s\n', numel(X), min(N), max(N), R.nBoot, R.gen);
    fprintf('\n%-4s %-5s %-11s %8s | %s\n', 'seas', 'brnch', 'band', 'N', ...
        'value (boot SD): sigA lo, sigA hi, sigM lo, sigM hi, r_max | widths A, M');
    for k = 1:numel(X)
        v = V(k, :);  d = D(k, :);
        fprintf('%-4s %-5s %4d..%4d %8d | %.3f(%.3f) %.3f(%.3f) %.3f(%.3f) %.3f(%.3f) %.2f(%.2f) | %.3f %.3f\n', ...
            X(k).season, X(k).branch, X(k).lat0, X(k).lat1, N(k), v(1), d(1), v(2), d(2), v(3), d(3), ...
            v(4), d(4), v(7), d(7), v(2) - v(1), v(4) - v(3));
    end
    W = [V(:, 2) - V(:, 1), V(:, 4) - V(:, 3)];   % bracket widths, A and M
    fprintf('\nlargest boot SD over strata: sigA lo %.4f  sigA hi %.4f  sigM lo %.4f  sigM hi %.4f  r_max %.3f\n', ...
        max(D(:, [1 2 3 4 7])));
    fprintf('median boot SD over strata: sigA lo %.4f  sigA hi %.4f  sigM lo %.4f  sigM hi %.4f  r_max %.3f\n', ...
        median(D(:, [1 2 3 4 7])));
    for lim = [500 1000 5000 20000]
        k = N < lim;
        if any(k)
            fprintf('N < %5d (%2d strata): max boot SD  sigA lo %.4f hi %.4f  sigM lo %.4f hi %.4f\n', ...
                lim, nnz(k), max(D(k, 1)), max(D(k, 2)), max(D(k, 3)), max(D(k, 4)));
        end
    end
    fprintf('smallest bracket width / (2 x boot SD of lower bound): A %.1f, M %.1f\n', ...
        min(W(:, 1) ./ (2 * D(:, 1))), min(W(:, 2) ./ (2 * D(:, 3))));
    fprintf('strata with a negative recovered variance in the point estimate: A %d, M %d, B %d\n', ...
        nnz(V(:, 1) < 0), nnz(V(:, 3) < 0), nnz(V(:, 5) < 0));
    % sign-free lower bounds (eq:tc_lower, D90)
    fprintf('\nsign-free bounds, value (boot SD): sigA lo1, sigM lo1, buoy hi1\n');
    for k = 1:numel(X)
        fprintf('%-4s %-5s %4d..%4d %8d | %.3f(%.3f) %.3f(%.3f) %.3f(%.3f)\n', X(k).season, X(k).branch, ...
            X(k).lat0, X(k).lat1, N(k), V(k, 8), D(k, 8), V(k, 9), D(k, 9), V(k, 10), D(k, 10));
    end
    [mx, im] = max(D(:, [8 9]));
    fprintf('largest boot SD over strata: sigA lo1 %.4f (%s %s %d..%d, N %d)  sigM lo1 %.4f (%s %s %d..%d, N %d)\n', ...
        mx(1), X(im(1)).season, X(im(1)).branch, X(im(1)).lat0, X(im(1)).lat1, N(im(1)), ...
        mx(2), X(im(2)).season, X(im(2)).branch, X(im(2)).lat0, X(im(2)).lat1, N(im(2)));
    fprintf('median boot SD over strata: sigA lo1 %.4f  sigM lo1 %.4f  buoy hi1 %.4f\n', median(D(:, [8 9 10])));
    for lim = [500 1000]
        k = N < lim;
        fprintf('N >= %4d (%3d strata): max boot SD sigA lo1 %.4f  sigM lo1 %.4f\n', lim, nnz(~k), max(D(~k, 8)), max(D(~k, 9)));
    end
    D4 = D(:, 1:4);  [mx4, i4] = max(D4(:));  [kk, cc] = ind2sub(size(D4), i4);
    fprintf('largest boot SD of the four P677 columns: %.4f (column %s, %s %s %d..%d, N %d)\n', mx4, R.names{cc}, ...
        X(kk).season, X(kk).branch, X(kk).lat0, X(kk).lat1, N(kk));
    fprintf('strata with a sign-free lower bound above 0.03 boot SD only when N < 500: A %d, M %d over 0.03 with N >= 500\n', ...
        nnz(D(:, 8) > 0.03 & N >= 500), nnz(D(:, 9) > 0.03 & N >= 500));
end
