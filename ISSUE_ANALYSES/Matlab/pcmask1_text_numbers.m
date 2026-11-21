function pcmask1_text_numbers(gen)
% PCMASK1_TEXT_NUMBERS  Task #64 (D85): the text numbers no figure or table script prints.
%
%   PCMASK1_TEXT_NUMBERS(GEN) (default 'pcmask1') prints, section by section, every number of
%   the manuscript text that is computed directly from the matchup tables rather than read
%   off a figure log: global sigmas and bracket, bootstrap SDs (whole orbits), the pre-clip
%   residual statistics, the 4-sigma clip, the cool-skin test, latitude-band sample sizes,
%   cell counts below 500, the SST-wind correlation, the Fig. 9 cells quoted in the text,
%   the pooled SST classes, the night-time comparison table. Bootstraps use
%   CLUSTER_BOOTSTRAP_SIGMA (whole orbits) unless stated. Run from the repo root.
%   Used by: ISSUE_ANALYSES/one_per_satellite_cell/.

    if nargin < 1 || isempty(gen), gen = 'pcmask1'; end
    G = matchup_source(gen);
    F = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', ...
        'l2eqa_lat', 'l2eqa_lon', 'orbit_number', 'is_day', 'l2eqa_amsre_wind_speed', 'month', 'year'});
    A = double(F.l2eqa_amsre_sst);  M = double(F.conv_modis_sst_cs);  B = double(F.buoy_sst);
    lat = double(F.l2eqa_lat);  lon = mod(double(F.l2eqa_lon) + 180, 360) - 180;
    o = double(F.orbit_number);  d = logical(F.is_day);  w = double(F.l2eqa_amsre_wind_speed);
    mo = double(F.month);  n = numel(A);
    s3 = @(k) solve3(A(k), M(k), B(k));

    hdr('GLOBAL (filtered, post-clip)');
    v = s3(true(n, 1));
    fprintf('N %d | sigA %.4f sigM %.4f sigB %.4f | sdAM %.4f sdAB %.4f sdMB %.4f\n', n, v);
    sB2 = v(3)^2;  fprintf('sigB^2 = c_max %.4f | upper sigA = sdAB %.4f, upper sigM = sdMB %.4f | r_max %.3f\n', ...
        sB2, v(5), v(6), sB2 / (v(5) * v(6)));
    [sd, ~, ci] = cluster_bootstrap_sigma(A, M, B, o, 1000);
    [sd1, ~, ci1] = cluster_bootstrap_sigma(A, M, B, (1:n)', 1000);
    fprintf('boot SD by orbit %.5f %.5f %.5f (95%% width %.4f %.4f %.4f) | by matchup %.5f %.5f %.5f (width %.4f %.4f %.4f) | ratio %.2f %.2f %.2f\n', ...
        sd, diff(ci), sd1, diff(ci1), sd ./ sd1);
    bsd = boot_pair_sd(A - B, M - B, o, 1000);
    fprintf('orbit-boot SD of sd(A-B) %.5f, sd(M-B) %.5f\n', bsd);
    for q = {'day', d; 'night', ~d}'
        k = q{2};  v = s3(k);
        fprintf('%-5s N %7d | sigA %.4f sigM %.4f sigB %.4f | sdAM %.4f sdAB %.4f sdMB %.4f\n', q{1}, nnz(k), v);
    end
    fprintf('night mean latitude %.2f\n', mean(lat(~d)));
    for q = {'night, all', ~d; 'night, N of 35S', ~d & lat >= -35; 'night, S of 35S', ~d & lat < -35}'
        k = q{2};  v = s3(k);  fprintf('%-16s N %7d sigA %.3f sdAB %.3f\n', q{1}, nnz(k), v(1), v(5));
    end
    fprintf('corr(buoy SST, AMSR-E wind) %.3f\n', corr(B, w));

    hdr('ORBIT vs MATCHUP BOOTSTRAP IN 5-DEG MAP CELLS (300 random cells, 500 resamples)');
    g = sub2ind([36 72], min(floor((lat + 90) / 5) + 1, 36), min(floor((lon + 180) / 5) + 1, 72));
    N5 = accumarray(g, 1, [36 * 72 1]);  ids = find(N5 >= 200);  rng(5);  pick = ids(randperm(numel(ids), min(300, numel(ids))));
    H0 = group_bootstrap_halfwidth(A, M, B, g, pick, 500);  H1 = group_bootstrap_halfwidth(A, M, B, g, pick, 500, o);
    ok = all(isfinite([H0 H1]), 2);
    fprintf('%d cells: median half-width matchup %.4f %.4f %.4f, orbit %.4f %.4f %.4f, median ratio %.2f %.2f %.2f\n', ...
        nnz(ok), median(H0(ok, :)), median(H1(ok, :)), median(H1(ok, :) ./ H0(ok, :)));

    hdr('PRE-CLIP RESIDUAL, CLIP, 4-SIGMA, COOL SKIN');
    P = read_matchup_table(G.derived('preclip'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_amsre_wind_speed', 'orbit_number'});
    pA = double(P.l2eqa_amsre_sst);  pM = double(P.conv_modis_sst_cs);  pB = double(P.buoy_sst);  r = pA - pM;
    k3 = iterative_clip(r, 3);  k4 = iterative_clip(r, 4);
    fprintf('preclip N %d; 3-sigma keeps %d, removes %.2f%%; 4-sigma removes %.2f%%\n', numel(r), nnz(k3), 100 * (1 - mean(k3)), 100 * (1 - mean(k4)));
    fprintf('A-M all: mu %.3f sd %.3f | after 3-sigma clip: mu %.3f sd %.3f\n', mean(r), std(r), mean(r(k3)), std(r(k3)));
    z = (r - mean(r)) / std(r);
    fprintf('excess kurtosis %.2f, skewness %.3f, beyond +-3sd %.4f%% vs Gaussian 0.2700%% -> factor %.2f\n', ...
        kurtosis(r) - 3, skewness(r), 100 * mean(abs(z) > 3), mean(abs(z) > 3) / 0.0027);
    v3 = solve3(pA(k3), pM(k3), pB(k3));  v4 = solve3(pA(k4), pM(k4), pB(k4));
    fprintf('3-sigma: sig %.4f %.4f %.4f | 4-sigma: sig %.4f %.4f %.4f, A +%.1f%% M +%.1f%%\n', v3(1:3), v4(1:3), ...
        100 * (v4(1) / v3(1) - 1), 100 * (v4(2) / v3(2) - 1));
    ws = double(P.l2eqa_amsre_wind_speed);  dT = -0.14 - 0.30 .* exp(-ws ./ 3.7);  Mu = pM + dT;   % uncorrected
    ku = iterative_clip(pA - Mu, 3);  vu = solve3(pA(ku), Mu(ku), pB(ku));
    fprintf('cool skin: correction mean %+.3f sd %.3f | mean(M-B) uncorrected %+.3f corrected %+.3f (post-clip rows) | sig without %.4f %.4f %.4f vs with %.4f %.4f %.4f\n', ...
        mean(-dT), std(dT), mean(Mu(k3) - pB(k3)), mean(pM(k3) - pB(k3)), vu(1:3), v3(1:3));
    [sdp, ~, cip] = cluster_bootstrap_sigma(pA(k3), pM(k3), pB(k3), double(P.orbit_number(k3)), 200);
    fprintf('(check) clipped preclip sigmas boot SD %.4f %.4f %.4f\n', sdp);

    hdr('LATITUDE BANDS (5 deg within 40, 10 deg poleward)');
    e = [-70 -60 -50 -40:5:40 50 60 70 80];  zb = discretize(lat, e);
    Nb = accumarray(zb(~isnan(zb)), 1, [numel(e) - 1 1]);
    lo = e(1:end - 1)';  in40 = lo >= -40 & e(2:end)' <= 40;
    fprintf('bands within 40: min N %d | poleward: %d to %d excluding 70S-60S | 70S-60S %d\n', min(Nb(in40)), ...
        min(Nb(~in40 & lo ~= -70)), max(Nb(~in40 & lo ~= -70)), Nb(1));
    Nd = accumarray(zb(d & ~isnan(zb)), 1, [numel(e) - 1 1]);  Nn = accumarray(zb(~d & ~isnan(zb)), 1, [numel(e) - 1 1]);
    fprintf('smallest band, all months: all %d, day %d, night %d\n', min(Nb), min(Nd), min(Nn));
    sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};  sn = {'DJF', 'MAM', 'JJA', 'SON'};
    for s = 1:4
        k = ismember(mo, sm{s}) & ~isnan(zb);  Ns = accumarray(zb(k), 1, [numel(e) - 1 1]);
        q5 = find(Ns < 500);
        fprintf('%s: strata < 500 (south edge, N): %s | < 200: %s\n', sn{s}, mat2str([lo(q5) Ns(q5)]), mat2str(lo(Ns < 200)'));
    end

    hdr('CELLS / BINS BELOW 500 (of those with N >= 200)');
    c5 = N5(N5 >= 200);  fprintf('5-deg map: %d cells shown, %d below 500\n', numel(c5), nnz(c5 < 500));
    it = floor((double(F.year) * 12 + mo - (2002 * 12 + 9)) / 3) + 1;  iy = min(floor((lat + 90) / 5) + 1, 36);
    Nh = accumarray(sub2ind([36 max(it)], iy, it), 1, [36 * max(it) 1]);  ch = Nh(Nh >= 200);
    fprintf('Hovmoller 5 deg x 3 months: %d bins shown, %d below 500\n', numel(ch), nnz(ch < 500));
    sb = discretize(B, -1:2:33);  wb = discretize(w, 0:2:20);  okb = ~isnan(sb) & ~isnan(wb);
    N9 = accumarray(sub2ind([17 10], sb(okb), wb(okb)), 1, [170 1]);  c9 = N9(N9 >= 200);
    fprintf('Fig. 9: %d bins shown, %d below 500\n', numel(c9), nnz(c9 < 500));

    hdr('FIG. 9 CELLS QUOTED IN THE TEXT (orbit-boot SD, 1000)');
    cells = [27 29 2 4; 27 29 6 8; 27 29 10 12; 3 5 2 4; 3 5 6 8];
    for c = cells'
        k = B >= c(1) & B < c(2) & w >= c(3) & w < c(4);  [sdc, vc] = cluster_bootstrap_sigma(A(k), M(k), B(k), o(k), 1000);
        fprintf('SST %2d-%2d wind %2d-%2d N %6d sig %.3f %.3f %.3f SD %.4f %.4f %.4f\n', c, nnz(k), vc, sdc);
    end
    for wl = 0:2:16
        k = B >= 3 & B < 5 & w >= wl & w < wl + 2;  if nnz(k) < 200, continue, end
        [sdc, vc] = cluster_bootstrap_sigma(A(k), M(k), B(k), o(k), 1000);
        fprintf('cold row 3-5 C, wind %2d-%2d N %6d sigA %.3f SD %.4f\n', wl, wl + 2, nnz(k), vc(1), sdc(1));
    end
    for wl = 0:2:16
        k = B >= 27 & B < 29 & w >= wl & w < wl + 2;  if nnz(k) < 200, continue, end
        [sdc, vc] = cluster_bootstrap_sigma(A(k), M(k), B(k), o(k), 1000);
        fprintf('warm row 27-29 C, wind %2d-%2d N %6d sigA %.3f SD %.4f\n', wl, wl + 2, nnz(k), vc(1), sdc(1));
    end

    hdr('POOLED SST CLASSES');
    k = w >= 5 & w < 7;
    for c = {'>25', B > 25; '5-15', B >= 5 & B < 15; '5-10', B >= 5 & B < 10; '10-15', B >= 10 & B < 15}'
        v = s3(k & c{2});  fprintf('wind 5-7, SST %-6s N %7d sig %.3f %.3f %.3f\n', c{1}, nnz(k & c{2}), v(1:3));
    end
    fprintf('ratio sigA(<5)/sigA(>25) at fixed wind:\n');
    for wl = 2:2:12
        k = w >= wl & w < wl + 2;  vc = s3(k & B < 5);  vw = s3(k & B > 25);
        fprintf('  wind %2d-%2d: cold %.3f (N %d) warm %.3f (N %d) ratio %.2f\n', wl, wl + 2, vc(1), nnz(k & B < 5), vw(1), nnz(k & B > 25), vc(1) / vw(1));
    end
end

function v = solve3(A, M, B)
    VAM = var(A - M);  VAB = var(A - B);  VMB = var(M - B);
    s = [VAM + VAB - VMB, VAM + VMB - VAB, VAB + VMB - VAM] / 2;
    v = [sign(s) .* sqrt(abs(s)), sqrt([VAM VAB VMB])];
end

function sd = boot_pair_sd(x, y, cl, nBoot)
    [~, ~, g] = unique(cl);  nc = max(g);
    S = [accumarray(g, 1), accumarray(g, x), accumarray(g, x .^ 2), accumarray(g, y), accumarray(g, y .^ 2)];
    rs = RandStream('mt19937ar', 'Seed', 1);  r = zeros(nBoot, 2);
    for q = 1:nBoot
        c = accumarray(randi(rs, nc, nc, 1), 1, [nc 1]);  T = c' * S;  m = T(1);
        r(q, :) = sqrt([(T(3) - T(2)^2 / m), (T(5) - T(4)^2 / m)] / (m - 1));
    end
    sd = std(r);
end

function hdr(s)
    fprintf('\n=== %s ===\n', s);
end
