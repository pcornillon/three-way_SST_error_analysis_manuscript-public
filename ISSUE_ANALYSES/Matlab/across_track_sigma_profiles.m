function R = across_track_sigma_profiles(varargin)
% ACROSS_TRACK_SIGMA_PROFILES  Diagnostic companion to ACROSS_TRACK_BIAS_SIGMA's
% across_track_bias_profiles figure: the SPREAD, not the bias, against across-track
% position.
%
%   R = ACROSS_TRACK_SIGMA_PROFILES() reads the filtered lonfix matchup table (D63, D66
%   period, the same table ACROSS_TRACK_BIAS_SIGMA uses), bins matchups into 8-px
%   L2eqa column bins, and in each bin computes
%
%     - the three-way sigma of AMSR-E, MODIS and buoy (the THREE_WAY_SIGMA inversion,
%       sample variances of the three pairwise differences, no further clip);
%     - the pairwise sd(A-B) and sd(M-B), which involve no inversion;
%
%   for all matchups, day, night (is_day) and each study year (Sep-Aug, nine).
%   A bin is drawn only if it holds >= 'MinCount' matchups in that subset (default
%   500, the same count as the bias figure's column rule). A bin whose inversion
%   gives a negative variance is left blank.
%
%   NOT latitude-adjusted. The bias figure removes latitude dependence with the
%   additive two-way fit d_ij ~ a_i + s_j; there is no equally clean adjustment for
%   a variance, so these are the raw per-column values and carry whatever latitude
%   mix each column samples.
%
%   Options: 'MinCount' (500), 'OutDir' (ISSUE_ANALYSES/orbit_position_dependence).
%   Caches R in ~/Dropbox/Data/MODIS_L2/three-way-analysis/lonfix/across_track_sigma_profiles.mat.
%
%   See also ACROSS_TRACK_BIAS_SIGMA, THREE_WAY_SIGMA.

    p = inputParser;
    p.addParameter('MinCount', 500, @(x) isscalar(x) && x > 2);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'orbit_position_dependence'), @ischar);
    p.parse(varargin{:});  opt = p.Results;

    G = matchup_source('lonfix');
    file = G.derived('filtered');
    fprintf('Reading %s ...\n', file);
    T = read_matchup_table(file, {'l2eqa_col', 'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
                                  'buoy_sst', 'is_day', 'year', 'month'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    col = double(T.l2eqa_col);  day = logical(T.is_day);  yr = double(T.year);  mo = double(T.month);
    clear T
    good = isfinite(A) & isfinite(M) & isfinite(B);
    A = A(good); M = M(good); B = B(good); col = col(good); day = day(good); yr = yr(good); mo = mo(good);
    N = numel(A);
    fprintf('finite triples %d, dates %d-%02d to %d-%02d\n', N, min(yr), min(mo(yr == min(yr))), ...
            max(yr), max(mo(yr == max(yr))));

    P.ColBin = 8;  P.NAcross = 232;  P.MinCount = opt.MinCount;
    ci = floor(col / P.ColBin) + 1;  nCB = ceil(P.NAcross / P.ColBin);
    P.nCB = nCB;  P.x0 = (P.NAcross - 1) / 2;  P.xc = (((1:nCB)') - 0.5) * P.ColBin - 0.5;

    D = [A - M, A - B, M - B];
    sy = yr + (mo >= 9);  sylist = unique(sy)';
    subs = {'all', true(N, 1); 'day', day; 'night', ~day};
    for y = sylist, subs(end+1, :) = {sprintf('SY%d', y), sy == y}; end %#ok<AGROW>

    for s = 1:size(subs, 1)
        k = subs{s, 2};
        Q = col_stats(D(k, :), ci(k), P);
        Q.name = subs{s, 1};  Q.N = nnz(k);
        Q.pooled = tw(var(D(k, :), 0, 1));
        Q.pooledSd = std(D(k, :), 0, 1);
        R.prof(s) = Q; %#ok<AGROW>
    end
    R.P = P;

    fprintf('\nPer-subset summary over column bins with >= %d matchups (sigma in degC)\n', P.MinCount);
    fprintf('%-7s %8s %4s | %-22s | %-22s | %-22s | %-15s | %-15s\n', 'subset', 'N', 'bins', ...
            'sigA pooled min max', 'sigM pooled min max', 'sigB pooled min max', 'sdAB min max', 'sdMB min max');
    for s = 1:numel(R.prof)
        Q = R.prof(s);
        fprintf('%-7s %8d %4d | %.4f %.4f %.4f | %.4f %.4f %.4f | %.4f %.4f %.4f | %.4f %.4f | %.4f %.4f\n', ...
            Q.name, Q.N, nnz(Q.ok), Q.pooled(1), mm(Q.sig(:, 1)), Q.pooled(2), mm(Q.sig(:, 2)), ...
            Q.pooled(3), mm(Q.sig(:, 3)), mm(Q.sd(:, 2)), mm(Q.sd(:, 3)));
    end
    % side asymmetry: count-weighted mean on the x > nadir side minus the x < nadir side
    fprintf('\nPositive-side minus negative-side (x > nadir minus x < nadir), count-weighted, sigma in degC\n');
    fprintf('%-7s %9s %9s %9s %9s %9s\n', 'subset', 'sigA', 'sigM', 'sigB', 'sdAB', 'sdMB');
    for s = 1:3
        Q = R.prof(s);  dn = P.xc - P.x0;
        V = [Q.sig Q.sd(:, 2:3)];  w = Q.n;
        d = nan(1, 5);
        for j = 1:5
            g = isfinite(V(:, j));
            r = g & dn > 0;  l = g & dn < 0;
            d(j) = sum(w(r) .* V(r, j)) / sum(w(r)) - sum(w(l) .* V(l, j)) / sum(w(l));
        end
        R.prof(s).rightMinusLeft = d;
        fprintf('%-7s %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f\n', Q.name, d);
    end

    out = fullfile(G.matDir, 'across_track_sigma_profiles.mat');
    save(out, 'R');
    fprintf('saved %s\n', out);
    make_figure(R, opt.OutDir);
end

% ======================================================================
function s = tw(V)
    v2 = 0.5 * [V(1) + V(2) - V(3), V(1) + V(3) - V(2), V(2) + V(3) - V(1)];
    v2(v2 < 0) = NaN;
    s = sqrt(v2);
end

function Q = col_stats(D, ci, P)
    Q.n = accumarray(ci, 1, [P.nCB 1]);
    Q.ok = Q.n >= P.MinCount;
    Q.sig = nan(P.nCB, 3);  Q.sd = nan(P.nCB, 3);
    for c = find(Q.ok)'
        V = var(D(ci == c, :), 0, 1);
        Q.sig(c, :) = tw(V);
        Q.sd(c, :) = sqrt(V);
    end
end

function v = mm(x)
    v = [min(x, [], 'omitnan') max(x, [], 'omitnan')];
end

% ======================================================================
function make_figure(R, outDir)
    P = R.P;  dn = P.xc - P.x0;
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 24 16]);
    tl = tiledlayout(f, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    isY = startsWith({R.prof.name}, 'SY');
    Y = R.prof(isY);  pa = R.prof(1);  pd = R.prof(2);  pnn = R.prof(3);
    cD = [0.85 0.37 0.0];  cN = [0.0 0.45 0.70];  cY = [0.75 0.75 0.75];
    panels = {'sig', 1, '\sigma_{AMSR-E} (three-way)'; 'sig', 2, '\sigma_{MODIS} (three-way)'; ...
              'sig', 3, '\sigma_{buoy} (three-way)';   'sd', 2, 'sd(A - B) (pairwise, no inversion)'; ...
              'sd', 3, 'sd(M - B) (pairwise, no inversion)'};
    for i = 1:size(panels, 1)
        fld = panels{i, 1};  j = panels{i, 2};
        ax = nexttile(tl);  hold(ax, 'on');  box(ax, 'on');  grid(ax, 'on');
        for u = 1:numel(Y)
            hy = plot(ax, dn, Y(u).(fld)(:, j), '-', 'Color', cY, 'LineWidth', 0.6);
        end
        hd = plot(ax, dn, pd.(fld)(:, j),  '-', 'Color', cD, 'LineWidth', 1.4);
        hn = plot(ax, dn, pnn.(fld)(:, j), '-', 'Color', cN, 'LineWidth', 1.4);
        ha = plot(ax, dn, pa.(fld)(:, j),  'k-', 'LineWidth', 1.8);
        xline(ax, 0, 'k:');
        if strcmp(fld, 'sig'), pooled = pa.pooled(j); else, pooled = pa.pooledSd(j); end
        sub = sprintf('all matchups pooled: %.4f ^{\\circ}C', pooled);
        title(ax, {panels{i, 3}, sub}, 'FontWeight', 'normal', 'FontSize', 9);
        if i == 1 || i == 4, ylabel(ax, '^{\circ}C'); end
        xlim(ax, [-100 100]);
    end
    % count panel
    ax = nexttile(tl);  hold(ax, 'on');  box(ax, 'on');  grid(ax, 'on');
    for u = 1:numel(Y), plot(ax, dn, Y(u).n, '-', 'Color', cY, 'LineWidth', 0.6); end
    plot(ax, dn, pd.n, '-', 'Color', cD, 'LineWidth', 1.4);
    plot(ax, dn, pnn.n, '-', 'Color', cN, 'LineWidth', 1.4);
    plot(ax, dn, pa.n, 'k-', 'LineWidth', 1.8);
    hm = yline(ax, P.MinCount, 'r--', 'LineWidth', 1);
    set(ax, 'YScale', 'log');  xline(ax, 0, 'k:');  xlim(ax, [-100 100]);
    title(ax, {'matchups per 8-px column bin', sprintf('bins below %d (red) not drawn', P.MinCount)}, ...
          'FontWeight', 'normal', 'FontSize', 9);
    xlabel(tl, 'across-track distance from nadir (L2eqa pixels; positive = higher l2eqa\_col, the same axis as across\_track\_bias\_profiles)');
    lg = legend(ax, [ha hd hn hy hm], {'all', 'day', 'night', 'study years (Sep-Aug)', ...
                sprintf('minimum count %d', P.MinCount)}, 'NumColumns', 5);
    lg.Layout.Tile = 'south';
    title(tl, {'Across-track \sigma, lonfix filtered matchups, Sep 2002 - Aug 2011', ...
               'raw per-column values, NOT latitude-adjusted (no clean additive adjustment exists for a variance)'}, ...
          'FontSize', 10);
    exportgraphics(f, fullfile(outDir, 'across_track_sigma_profiles.png'), 'Resolution', 200);
    save_figure(f, outDir, 'across_track_sigma_profiles', 'pdf');
end
