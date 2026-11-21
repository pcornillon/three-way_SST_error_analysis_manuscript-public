function Q = zonal_sigma_bootstrap(nBoot, edges, minN)
% ZONAL_SIGMA_BOOTSTRAP  Sampling uncertainty of the latitude-band three-way sigma.
%
%   Q = ZONAL_SIGMA_BOOTSTRAP() resamples each stratum of ZONAL_SIGMA_BY_SEASON with
%   replacement to its own size nBoot times (default 1000), solves THREE_WAY_SIGMA on
%   each resample, and prints, per stratum family (band x branch all/day/night with
%   seasons pooled; band x season with day and night pooled), the largest and median
%   bootstrap SD and 95 % percentile width of sigma_A, sigma_M, sigma_B, with the
%   matchup count of the stratum that gives the largest.  Also the global values.
%   Strata with fewer than minN matchups (default 500) are skipped.
%
%   Used by: ISSUE_ANALYSES/geo_vs_orbit_strata/ (D78 follow-up, LOG P567).
%   See also ZONAL_SIGMA_BY_SEASON, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(nBoot), nBoot = 1000; end
    if nargin < 2 || isempty(edges), edges = [-70 -60 -50 -40:5:40 50 60 70 80]; end
    if nargin < 3 || isempty(minN), minN = 500; end
    S = matchup_source('pcmask');
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_lat', 'is_day', 'month'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    zb = discretize(double(T.l2eqa_lat), edges);  day = logical(T.is_day);  mo = double(T.month);
    rng(1);
    sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};
    fam = {'global', {true(size(A))}};
    br = {true(size(A)), day, ~day};  c = {};
    for b = 1:3, for j = 1:numel(edges) - 1, c{end+1} = br{b} & zb == j; end, end %#ok<AGROW>
    fam(2, :) = {'band x branch (seasons pooled)', c};  c = {};
    for s = 1:4, for j = 1:numel(edges) - 1, c{end+1} = ismember(mo, sm{s}) & zb == j; end, end %#ok<AGROW>
    fam(3, :) = {'band x season (day+night pooled)', c};
    for f = 1:size(fam, 1)
        sets = fam{f, 2};  R = nan(numel(sets), 7);
        for k = 1:numel(sets)
            i = find(sets{k});  n = numel(i);
            if n < minN, continue; end
            a = A(i);  m = M(i);  b = B(i);  v = nan(nBoot, 3);
            for r = 1:nBoot
                w = randi(n, n, 1);  t = three_way_sigma(a(w), m(w), b(w));
                v(r, :) = [t.A t.M t.B];
            end
            R(k, :) = [n std(v) diff(prctile(v, [2.5 97.5]))];
        end
        R = R(~isnan(R(:, 1)), :);
        [~, kx] = max(R(:, 4));
        fprintf('\n%s: %d strata, N %d-%d\n', fam{f, 1}, size(R, 1), min(R(:, 1)), max(R(:, 1)));
        fprintf('  bootstrap SD   max  A %.4f M %.4f B %.4f   median A %.4f M %.4f B %.4f\n', max(R(:, 2:4)), median(R(:, 2:4)));
        fprintf('  95%% width      max  A %.4f M %.4f B %.4f   median A %.4f M %.4f B %.4f\n', max(R(:, 5:7)), median(R(:, 5:7)));
        fprintf('  largest sigma_B SD in the stratum of N = %d\n', R(kx, 1));
        Q.(sprintf('f%d', f)) = R;
    end
end
