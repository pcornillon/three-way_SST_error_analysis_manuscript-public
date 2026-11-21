function R = across_track_bias_sigma(varargin)
% ACROSS_TRACK_BIAS_SIGMA  Task #6 steps 6.2 (redo), day/night, 3 and 4 on one dataset.
%
%   R = ACROSS_TRACK_BIAS_SIGMA() reads the filtered lonfix matchup table (D63,
%   D66 study period Sep 2002 - Aug 2011, already applied by READ_MATCHUP_YEAR when
%   the table was built) and answers, on that one dataset:
%
%   6.2  the latitude-adjusted across-track bias profile b(x) of A-M, A-B, M-B, its
%        count-weighted Var(b) and its split into components even and odd about
%        nadir -- for all matchups, and (step a) separately for day and night
%        (is_day, the same flag as the Day / Night columns of Table 3).
%   3    the three-way sigma pooled, and after removing the across-track-position
%        mean bias from each pairwise difference, several ways (see below).
%   4    stability: the same profile per study year (Sep-Aug, nine of them) and per
%        season (pooled over the record), its correlation with the whole-record
%        profile, the spread of Var(b), and the sigma change per stratum.
%
%   The profile machinery (8-px column bins, 64-px row bins, two-way additive fit
%   d_ij ~ a_i + s_j, even/odd about pixel 115.5, columns with >= 500 matchups) is
%   copied from MATCHUP_ORBIT_POSITION_MAP so the numbers are comparable with 6.2.
%
%   De-biasing variants for step 3. Each subtracts a per-matchup systematic term
%   c(.) from each pairwise difference. Because every variant is a linear operator
%   applied to the differences, c_AM = c_AB - c_MB holds exactly, so the three
%   de-biased differences remain those of a de-biased triple (A - c_AB, M - c_MB, B).
%     raw-col      mean of d in each single L2eqa pixel column (raw, not lat-adjusted)
%     dn-only      CONTROL: the day and the night mean of d only (no across-track term).
%                  The -dn variants include this offset; their across-track share is
%                  their difference from dn-only.
%     raw-col-dn   the same per column x day/night
%     adj-col      two-way across-track term a_i (8-px bins), all matchups
%     adj-col-dn   two-way across-track term fitted separately for day and night
%     native-col   mean of d in each AMSR-E native scan column (native_col)
%     cell (bound) mean of d in each 8x64 orbit-position cell -- removes latitude
%                  geophysics too, so it is an UPPER bound, not an across-track estimate
%
%   Options:
%     'Bootstrap'  200   resamples for the pooled-sigma 95% CI (0 to skip)
%     'Plot'       true  write the figure to ISSUE_ANALYSES/orbit_position_dependence
%     'OutDir'     ISSUE_ANALYSES/orbit_position_dependence
%     'Generation' 'lonfix' matchup generation (MATCHUP_SOURCE); 'pcmask' for Task #48
%
%   Caches R in ~/Dropbox/Data/MODIS_L2/three-way-analysis/lonfix/across_track_bias_sigma.mat.
%
%   See also MATCHUP_ORBIT_POSITION_MAP, THREE_WAY_SIGMA, MATCHUP_SOURCE.

    p = inputParser;
    p.addParameter('Bootstrap', 200, @(x) isscalar(x) && x >= 0);
    p.addParameter('Plot', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'orbit_position_dependence'), @ischar);
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));   % Task #48
    p.parse(varargin{:});
    opt = p.Results;

    G = matchup_source(char(opt.Generation));
    file = G.derived('filtered');
    want = {'l2eqa_col', 'l2eqa_row', 'native_col', 'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
            'buoy_sst', 'is_day', 'year', 'month'};
    fprintf('Reading %s ...\n', file);
    T = read_matchup_table(file, want);
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    col = double(T.l2eqa_col);  row = double(T.l2eqa_row);  ncol = double(T.native_col);
    day = logical(T.is_day);  yr = double(T.year);  mo = double(T.month);
    good = isfinite(A) & isfinite(M) & isfinite(B);
    fprintf('rows %d, finite triples %d\n', height(T), nnz(good));
    A = A(good); M = M(good); B = B(good); col = col(good); row = row(good);
    ncol = ncol(good); day = day(good); yr = yr(good); mo = mo(good);
    N = numel(A);
    fprintf('dates %d-%02d to %d-%02d\n', min(yr), min(mo(yr == min(yr))), max(yr), max(mo(yr == max(yr))));

    D = [A - M, A - B, M - B];     % columns: AM AB MB
    pn = {'AM', 'AB', 'MB'};

    % ---- Binning (as MATCHUP_ORBIT_POSITION_MAP) --------------------------
    P.ColBin = 8; P.RowBin = 64; P.NAcross = 232; P.NAlong = 4027; P.MinColCount = 500;
    ci = floor(col / P.ColBin) + 1;   nCB = ceil(P.NAcross / P.ColBin);
    ri = floor(row / P.RowBin) + 1;   nRB = ceil(max(max(row) + 1, P.NAlong) / P.RowBin);
    P.nCB = nCB; P.nRB = nRB;
    P.x0 = (P.NAcross - 1) / 2;
    P.xc = (((1:nCB)') - 0.5) * P.ColBin - 0.5;

    % ---- 3: pooled sigma -----------------------------------------------------
    s0 = tw(D);
    fprintf('\n==== POOLED  N = %d ====\n', N);
    fprintf('sigma A %.4f  M %.4f  B %.4f\n', s0);
    R.N = N;  R.pooled = s0;

    if opt.Bootstrap > 0
        rng(1);
        nb = opt.Bootstrap;  bs = zeros(nb, 3);
        for b = 1:nb
            k = randi(N, N, 1);
            bs(b, :) = tw(D(k, :));
        end
        ci95 = prctile(bs, [2.5 97.5]);
        R.bootCI = ci95;  R.bootWidth = diff(ci95);
        fprintf('bootstrap (B=%d) 95%% CI: A [%.4f %.4f]  M [%.4f %.4f]  B [%.4f %.4f]\n', nb, ci95);
        fprintf('            CI widths: A %.4f  M %.4f  B %.4f\n', diff(ci95));
    end

    % ---- 6.2 and (a): profiles all / day / night -------------------------------
    subs = {'all', true(N, 1); 'day', day; 'night', ~day};
    fprintf('\n==== 6.2 profile statistics (latitude-adjusted, %d-px bins) ====\n', P.ColBin);
    for s = 1:size(subs, 1)
        k = subs{s, 2};
        Q = profile_stats(D(k, :), ci(k), ri(k), P);
        R.prof.(subs{s, 1}) = Q;
        fprintf('-- %s  (N = %d)\n', subs{s, 1}, nnz(k));
        for j = 1:3
            fprintf('   %s  Var(b) %.5f  sd(b) %.4f  range %.4f  Var(even) %.5f  Var(odd) %.5f  odd %.0f%%\n', ...
                pn{j}, Q.varb(j), sqrt(Q.varb(j)), Q.range(j), Q.vEven(j), Q.vOdd(j), 100 * Q.oddFrac(j));
        end
        % Var(b) -> implied sigma change if one instrument carries it all
        fprintf('   implied: sigma_A %.4f -> %.4f ; sigma_M %.4f -> %.4f (if Var(b_AB), Var(b_MB) were all A, all M)\n', ...
            s0(1), sqrt(max(s0(1)^2 - Q.varb(2), 0)), s0(2), sqrt(max(s0(2)^2 - Q.varb(3), 0)));
    end

    % ---- 3: de-biased sigma ------------------------------------------------------
    fprintf('\n==== 3: sigma after removing across-track systematic terms ====\n');
    V = struct();
    V.pooled = D;
    V.raw_col    = D - group_mean(D, col + 1);
    V.dn_only    = D - group_mean(D, 1 + day);   % control: day/night mean offset only, no x-dependence
    V.raw_col_dn = D - group_mean(D, (col + 1) * 2 - day);
    Qa = R.prof.all;
    V.adj_col    = D - Qa.adj(ci, :);
    adjDN = zeros(size(D));
    for s = 2:3
        k = subs{s, 2};  Q = R.prof.(subs{s, 1});
        a = Q.adj;  a(~isfinite(a)) = 0;           % columns < 500 matchups: no correction
        adjDN(k, :) = a(ci(k), :);
    end
    V.adj_col_dn = D - adjDN;
    okN = isfinite(ncol);
    gN = ncol;  gN(~okN) = -1;  [~, ~, gN] = unique(gN);
    V.native_col = D - group_mean(D, gN);
    V.cell_bound = D - group_mean(D, sub2ind([nCB nRB], ci, ri));
    names = fieldnames(V);
    fprintf('%-12s %8s %8s %8s   %9s %9s %9s\n', 'variant', 'sigA', 'sigM', 'sigB', 'dA', 'dM', 'dB');
    for i = 1:numel(names)
        Dv = V.(names{i});  Dv(~isfinite(Dv)) = D(~isfinite(Dv));   % no correction where undefined
        s = tw(Dv);
        R.debias.(names{i}) = s;
        fprintf('%-12s %8.4f %8.4f %8.4f   %+9.5f %+9.5f %+9.5f\n', names{i}, s, s - s0);
    end
    fprintf('(adj_col uses columns with >= %d matchups; %d matchups outside them uncorrected)\n', ...
        P.MinColCount, nnz(~isfinite(Qa.adj(ci, 1))));
    fprintf('native_col: %d matchups with no native_col, uncorrected\n', nnz(~okN));

    % day / night separately, pooled vs de-biased with that branch's own profile
    for s = 2:3
        k = subs{s, 2};
        a0 = tw(D(k, :));  a1 = tw(V.adj_col_dn(k, :));
        R.debiasDN.(subs{s, 1}) = [a0; a1];
        fprintf('%-6s pooled %.4f %.4f %.4f | adj-dn %.4f %.4f %.4f | d %+.5f %+.5f %+.5f\n', ...
            subs{s, 1}, a0, a1, a1 - a0);
    end

    % ---- 4: stability across study years and seasons ----------------------------
    fprintf('\n==== 4: stability of the profile ====\n');
    sy = yr + (mo >= 9);                  % study year ending in August: Sep 2002-Aug 2003 -> 2003
    sylist = unique(sy)';
    seas = {'DJF', [12 1 2]; 'MAM', [3 4 5]; 'JJA', [6 7 8]; 'SON', [9 10 11]};
    strata = {};
    for y = sylist, strata(end+1, :) = {sprintf('SY%d', y), sy == y}; end %#ok<AGROW>
    for q = 1:4, strata(end+1, :) = {seas{q, 1}, ismember(mo, seas{q, 2})}; end %#ok<AGROW>
    for q = 1:4                          % season x branch: the case where AMSR-E's day effect lives
        strata(end+1, :) = {[seas{q, 1} '-day'],   ismember(mo, seas{q, 2}) & day};  %#ok<AGROW>
        strata(end+1, :) = {[seas{q, 1} '-night'], ismember(mo, seas{q, 2}) & ~day}; %#ok<AGROW>
    end
    ref = Qa.adj;
    refD = R.prof.day.adj;  refN = R.prof.night.adj;
    fprintf(['%-10s %8s | %8s %6s %5s | %8s %6s %5s | %8s %8s | %8s %8s %8s\n'], 'stratum', 'N', ...
        'VarbAB', 'rAB', 'odd%', 'VarbMB', 'rMB', 'odd%', 'sigA', 'sigM', 'dA_own', 'dM_own', 'dA_rec');
    St = struct('name', {}, 'N', {}, 'varb', {}, 'r', {}, 'oddFrac', {}, 'sig', {}, 'dOwn', {}, 'dRec', {}, 'adj', {});
    for i = 1:size(strata, 1)
        k = strata{i, 2};
        Q = profile_stats(D(k, :), ci(k), ri(k), P);
        nm = strata{i, 1};
        if endsWith(nm, '-day'), rf = refD; elseif endsWith(nm, '-night'), rf = refN; else, rf = ref; end
        r = nan(1, 3);
        for j = 1:3
            g = isfinite(Q.adj(:, j)) & isfinite(rf(:, j));
            w = Q.colCount(g);
            r(j) = wcorr(Q.adj(g, j), rf(g, j), w);
        end
        sOwn0 = tw(D(k, :));
        a = Q.adj;  a(~isfinite(a)) = 0;
        sOwn = tw(D(k, :) - a(ci(k), :));
        rr = rf;  rr(~isfinite(rr)) = 0;
        sRec = tw(D(k, :) - rr(ci(k), :));
        St(i) = struct('name', nm, 'N', nnz(k), 'varb', Q.varb, 'r', r, 'oddFrac', Q.oddFrac, ...
                       'sig', sOwn0, 'dOwn', sOwn - sOwn0, 'dRec', sRec - sOwn0, 'adj', Q.adj);
        fprintf('%-10s %8d | %8.5f %6.3f %5.0f | %8.5f %6.3f %5.0f | %8.4f %8.4f | %+8.5f %+8.5f %+8.5f\n', ...
            nm, nnz(k), Q.varb(2), r(2), 100 * Q.oddFrac(2), Q.varb(3), r(3), 100 * Q.oddFrac(3), ...
            sOwn0(1), sOwn0(2), sOwn(1) - sOwn0(1), sOwn(2) - sOwn0(2), sRec(1) - sOwn0(1));
    end
    R.strata = St;
    isY = startsWith({St.name}, 'SY');
    vAB = arrayfun(@(s) s.varb(2), St(isY));  vMB = arrayfun(@(s) s.varb(3), St(isY));
    rAB = arrayfun(@(s) s.r(2), St(isY));     rMB = arrayfun(@(s) s.r(3), St(isY));
    fprintf('\nstudy years (n=%d): Var(b) A-B min %.5f median %.5f max %.5f ; M-B min %.5f median %.5f max %.5f\n', ...
        nnz(isY), min(vAB), median(vAB), max(vAB), min(vMB), median(vMB), max(vMB));
    fprintf('                  r(year, record) A-B min %.3f median %.3f ; M-B min %.3f median %.3f\n', ...
        min(rAB), median(rAB), min(rMB), median(rMB));
    % pairwise year-year correlation of the A-B and M-B profiles
    Y = St(isY);  ny = numel(Y);
    for j = 2:3
        C = nan(ny);
        for u = 1:ny
            for v = u+1:ny
                g = isfinite(Y(u).adj(:, j)) & isfinite(Y(v).adj(:, j));
                C(u, v) = wcorr(Y(u).adj(g, j), Y(v).adj(g, j), ones(nnz(g), 1));
            end
        end
        c = C(isfinite(C));
        fprintf('  year-year profile correlation %s: %d pairs, min %.3f median %.3f max %.3f\n', ...
            pn{j}, numel(c), min(c), median(c), max(c));
        R.yearPairCorr.(pn{j}) = C;
    end
    R.P = P;  R.studyYears = sylist;

    out = fullfile(G.matDir, 'across_track_bias_sigma.mat');
    save(out, 'R', '-v7.3');
    fprintf('\nsaved %s\n', out);

    if opt.Plot, make_figure(R, opt.OutDir); end
end

% ======================================================================
function s = tw(D)
    V = var(D, 0, 1);
    v2 = 0.5 * [V(1) + V(2) - V(3), V(1) + V(3) - V(2), V(2) + V(3) - V(1)];
    s = sqrt(v2);
end

function G = group_mean(D, g)
    n = accumarray(g, 1);
    G = zeros(size(D));
    for j = 1:size(D, 2)
        m = accumarray(g, D(:, j)) ./ n;
        G(:, j) = m(g);
    end
end

function r = wcorr(x, y, w)
    w = w(:) / sum(w);
    mx = sum(w .* x);  my = sum(w .* y);
    r = sum(w .* (x - mx) .* (y - my)) / sqrt(sum(w .* (x - mx).^2) * sum(w .* (y - my).^2));
end

function Q = profile_stats(D, ci, ri, P)
    sz = [P.nCB P.nRB];
    cnt = accumarray([ci ri], 1, sz);
    Q.colCount = sum(cnt, 2);
    ok = Q.colCount >= P.MinColCount;
    w = Q.colCount;
    Q.adj = nan(P.nCB, 3);
    for j = 1:3
        s1 = accumarray([ci ri], D(:, j), sz);
        mn = s1 ./ cnt;  mn(cnt == 0) = NaN;
        a = twoway_profile(mn, cnt);
        a(~ok) = NaN;
        Q.adj(:, j) = a;
        g = isfinite(a);
        mu = sum(w(g) .* a(g)) / sum(w(g));
        Q.varb(j) = sum(w(g) .* (a(g) - mu).^2) / sum(w(g));
        Q.range(j) = max(a(g)) - min(a(g));
        [ev, od] = even_odd(P.xc, a, P.x0, ok);
        g = isfinite(ev) & isfinite(od) & ok;
        me = sum(w(g) .* ev(g)) / sum(w(g));
        Q.vEven(j) = sum(w(g) .* (ev(g) - me).^2) / sum(w(g));
        Q.vOdd(j)  = sum(w(g) .* od(g).^2) / sum(w(g));
        Q.oddFrac(j) = Q.vOdd(j) / (Q.vEven(j) + Q.vOdd(j));
        Q.even(:, j) = ev;  Q.odd(:, j) = od;
    end
end

% --- copied verbatim from MATCHUP_ORBIT_POSITION_MAP -----------------
function a = twoway_profile(Dm, W)
    [nC, nR] = size(Dm);
    D0 = Dm;  D0(W == 0) = 0;
    nCol = sum(W, 2);
    nRow = sum(W, 1);
    s = zeros(1, nR);
    a = zeros(nC, 1);
    for it = 1:200
        E = D0 - repmat(s, nC, 1);   E(W == 0) = 0;
        aNew = sum(E .* W, 2) ./ max(nCol, eps);
        F = D0 - repmat(aNew, 1, nR);  F(W == 0) = 0;
        s = sum(F .* W, 1) ./ max(nRow, eps);
        s = s - sum(s .* nRow) / max(sum(nRow), eps);
        if it > 1 && max(abs(aNew - a)) < 1e-9, a = aNew; break; end
        a = aNew;
    end
    a(nCol == 0) = NaN;
end

function [ev, od] = even_odd(x, b, x0, ok)
    ev = nan(size(b));  od = nan(size(b));
    g = isfinite(b) & ok;
    if nnz(g) < 2, return; end
    bm = interp1(x(g), b(g), 2*x0 - x, 'linear', NaN);
    ev = (b + bm) / 2;
    od = (b - bm) / 2;
    ev(~g) = NaN;  od(~g) = NaN;
end

% ======================================================================
function make_figure(R, outDir)
    P = R.P;  dn = P.xc - P.x0;
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 18 8.5]);
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    ttl = {'AMSR-E - buoy', 'MODIS - buoy'};
    isY = startsWith({R.strata.name}, 'SY');
    Y = R.strata(isY);
    for j = 2:3
        ax = nexttile(tl);  hold(ax, 'on');  box(ax, 'on');  grid(ax, 'on');
        for u = 1:numel(Y)
            hy = plot(ax, dn, Y(u).adj(:, j), '-', 'Color', [0.75 0.75 0.75], 'LineWidth', 0.6);
        end
        hd = plot(ax, dn, R.prof.day.adj(:, j),   '-', 'Color', [0.85 0.37 0.0], 'LineWidth', 1.4);
        hn = plot(ax, dn, R.prof.night.adj(:, j), '-', 'Color', [0.0 0.45 0.70], 'LineWidth', 1.4);
        ha = plot(ax, dn, R.prof.all.adj(:, j),   'k-', 'LineWidth', 1.8);
        xline(ax, 0, 'k:');  yline(ax, 0, 'k:');
        xlabel(ax, 'across-track distance from nadir (L2eqa pixels)');
        if j == 2, ylabel(ax, 'across-track bias b(x) (^{\circ}C)'); end
        title(ax, {ttl{j - 1}, sprintf('all: Var(b) = %.5f ^{\\circ}C^2, %.0f%% odd about nadir', ...
              R.prof.all.varb(j), 100 * R.prof.all.oddFrac(j))}, 'FontWeight', 'normal', 'FontSize', 9);
        if j == 2
            legend(ax, [ha hd hn hy], {'all', 'day', 'night', 'study years'}, 'Location', 'best');
        end
    end
    lim = [-0.12 0.12];
    yl = cell2mat(arrayfun(@(a) ylim(a), findobj(f, 'Type', 'axes'), 'UniformOutput', false));
    lim = [min([yl(:); lim(1)]) max([yl(:); lim(2)])];
    set(findobj(f, 'Type', 'axes'), 'YLim', lim);
    exportgraphics(f, fullfile(outDir, 'across_track_bias_profiles.png'), 'Resolution', 200);
    save_figure(f, outDir, 'across_track_bias_profiles', 'pdf');     % closes f
end
