function R = buoy_sigma_trend_diagnostics(varargin)
%BUOY_SIGMA_TREND_DIAGNOSTICS  Why does the annual sigma_buoy fall over the record?
%
%   R = BUOY_SIGMA_TREND_DIAGNOSTICS(...) tests two explanations of the negative trends of
%   sigma_buoy found by PLOT_SIGMA_ANNUAL_BY_LATITUDE (LOG P822), on the same bins (10-degree
%   bands of l2eqa_lat, years from August 2002, 9 full years):
%
%     1. a change in the mix of buoy types: the fraction of tropical moored buoys (iQuam type 3)
%        per band and year, and sigma_buoy for drifting (type 2) and moored buoys separately;
%     2. a less variable ocean where the buoys are: the mean, per band and year, of the spread of
%        the 3 x 3 L2eqa MODIS neighbourhood (std of its nine cell SSTs).
%
%   It also computes, pooled over 60S-60N, a spread-standardised sigma_buoy per year: the
%   three-way solution in each decile of the spread (deciles over the whole record), with the
%   buoy variances averaged over the ten deciles with equal weight, so that a change in how
%   much variable water is sampled cannot move it.
%
%   Slopes are least squares per decade with standard errors, annual values treated as
%   independent. Bins with N < 'MinN' are left out.
%
%   Options: 'Generation' ('pcmask1c'), 'LatEdges' (-60:10:60), 'NYears' (9), 'MinN' (200),
%   'OutDir' (ISSUE_ANALYSES/sigma_annual_by_latitude), 'Save' (true).
%   LOG P823 (Peter, 2026-11-09).  See also PLOT_SIGMA_ANNUAL_BY_LATITUDE, GROUPED_THREE_WAY.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('LatEdges', -60:10:60);
    p.addParameter('NYears', 9);
    p.addParameter('MinN', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sigma_annual_by_latitude'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    D = read_matchup_table(S.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
        'buoy_sst', 'l2eqa_lat', 'year', 'month', 'buoy_platform_type', 'l2eqa_modis_3x3'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    lat = double(D.l2eqa_lat);  pt = string(D.buoy_platform_type);
    sp = cellfun(@(v) std(double(v), 'omitnan'), D.l2eqa_modis_3x3);
    it = floor((double(D.year) * 12 + double(D.month) - (2002 * 12 + 8)) / 12) + 1;
    il = discretize(lat, o.LatEdges);
    nl = numel(o.LatEdges) - 1;  nt = o.NYears;
    in = it >= 1 & it <= nt & ~isnan(il);
    g = nan(size(it));  g(in) = sub2ind([nl nt], il(in), it(in));
    t = 2002 + 7 / 12 + (0:nt - 1) + 0.5;
    latc = (o.LatEdges(1:end - 1) + o.LatEdges(2:end)) / 2;
    isM = pt == "3";  isD = pt == "2";

    sigB = @(k) bandyear(A, M, B, g, k, nl, nt, o.MinN);
    sAll = sigB(in);  sDr = sigB(in & isD);  sMo = sigB(in & isM);
    N = accumarray(g(in), 1, [nl * nt 1]);  NM = accumarray(g(in & isM), 1, [nl * nt 1]);
    fM = reshape(NM ./ N, nl, nt);
    ok = in & isfinite(sp);
    mSp = reshape(accumarray(g(ok), sp(ok), [nl * nt 1]) ./ accumarray(g(ok), 1, [nl * nt 1]), nl, nt);
    okD = ok & isD;
    mSpD = reshape(accumarray(g(okD), sp(okD), [nl * nt 1]) ./ accumarray(g(okD), 1, [nl * nt 1]), nl, nt);

    names = {'sigma_buoy all', 'sigma_buoy drifting', 'sigma_buoy moored', 'moored fraction', ...
             'mean spread all', 'mean spread drifting'};
    Z = {sAll, sDr, sMo, fM, mSp, mSpD};
    sl = nan(nl, numel(Z));  se = sl;
    for v = 1:numel(Z)
        for b = 1:nl, [sl(b, v), se(b, v)] = lsq(t, Z{v}(b, :)); end
    end
    fprintf('%s: %d matchups, %d in %d bands x %d years\n', o.Generation, numel(A), nnz(in), nl, nt);
    fprintf('\nSlopes per decade (+-2 SE), by band:\n%6s', 'lat');
    fprintf(' %22s', names{:});  fprintf('\n');
    for b = 1:nl
        fprintf('%6.0f', latc(b));
        fprintf(' %10.4f +- %8.4f', [10 * sl(b, :); 20 * se(b, :)]);  fprintf('\n');
    end
    fprintf('\nMeans over the record, by band:\n%6s %8s %8s %8s %8s %8s\n', 'lat', 'sigB', 'sigBdr', 'sigBmo', 'fMoor', 'spread');
    for b = 1:nl
        fprintf('%6.0f %8.3f %8.3f %8.3f %8.3f %8.3f\n', latc(b), mean(sAll(b, :), 'omitnan'), ...
            mean(sDr(b, :), 'omitnan'), mean(sMo(b, :), 'omitnan'), mean(fM(b, :)), mean(mSp(b, :)));
    end

    % ---- pooled 60S-60N, per year: raw, drifting only, spread-standardised
    q = quantile(sp(ok), 0:0.1:1);  q(1) = q(1) - eps;  q(end) = q(end) + eps;
    id = discretize(sp, q);
    P = nan(nt, 6);
    for y = 1:nt
        j = ok & it == y;
        P(y, 1) = nnz(j);
        [s3, ~] = three_way_sigma(A(j), M(j), B(j));  P(y, 2) = s3.B;
        jd = j & isD;  [s3, ~] = three_way_sigma(A(jd), M(jd), B(jd));  P(y, 3) = s3.B;
        P(y, 4) = mean(sp(j));  P(y, 5) = mean(isM(j));
        v = nan(10, 1);
        for d = 1:10
            jj = j & id == d;
            if nnz(jj) >= o.MinN, [s3, ~] = three_way_sigma(A(jj), M(jj), B(jj)); v(d) = s3.B ^ 2; end
        end
        P(y, 6) = sqrt(mean(v));                                   % NaN if any decile is short
    end
    pn = {'N', 'sigB all', 'sigB drifting', 'mean spread', 'moored frac', 'sigB spread-std'};
    fprintf('\nPooled 60S-60N, per year (year = Aug-Jul, labelled by its centre):\n%8s', 'year');
    fprintf(' %15s', pn{:});  fprintf('\n');
    for y = 1:nt, fprintf('%8.2f', t(y));  fprintf(' %15.4f', P(y, :));  fprintf('\n'); end
    fprintf('%8s', 'slope/10y');  fprintf(' %15s', '');
    psl = nan(1, 5);  pse = psl;
    for v = 2:6
        [a, e] = lsq(t, P(:, v)');  psl(v - 1) = 10 * a;  pse(v - 1) = 20 * e;
        fprintf(' %7.4f+-%6.4f', 10 * a, 20 * e);
    end
    fprintf('\n');

    % ---- figure: slopes by band for the diagnostics, plus the pooled years
    fh = figure('Color', 'w', 'Position', [60 60 1250 620]);
    tl = tiledlayout(fh, 1, 4, 'TileSpacing', 'compact', 'Padding', 'compact');
    ax = nexttile(tl);  hold(ax, 'on');
    st = {'o', 's', '^'};  cl = {[0.2 0.2 0.2], [0.85 0.33 0.10], [0.00 0.45 0.74]};  dy = [0 1.2 -1.2];
    for v = 1:3
        errorbar(ax, 10 * sl(:, v), latc + dy(v), 20 * se(:, v), 'horizontal', st{v}, 'Color', cl{v}, ...
            'MarkerFaceColor', cl{v}, 'MarkerSize', 5, 'LineWidth', 1.1);
    end
    xline(ax, 0, 'Color', [0.6 0.6 0.6]);  ylim(ax, [-62 62]);  set(ax, 'YTick', latc);  grid(ax, 'on');  box(ax, 'on');
    legend(ax, {'all', 'drifting', 'moored'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
    xlabel(ax, '\sigma_{buoy} slope (\circC per decade)');  ylabel(ax, 'Latitude band centre');
    title(ax, '(a) \sigma_{buoy} by platform', 'FontWeight', 'normal');
    ax = nexttile(tl);
    errorbar(ax, 10 * sl(:, 4), latc, 20 * se(:, 4), 'horizontal', 'o', 'Color', 'k', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
    xline(ax, 0, 'Color', [0.6 0.6 0.6]);  ylim(ax, [-62 62]);  set(ax, 'YTick', latc);  grid(ax, 'on');
    xlabel(ax, 'Moored-fraction slope (per decade)');  title(ax, '(b) Mix of buoy types', 'FontWeight', 'normal');
    ax = nexttile(tl);  hold(ax, 'on');
    errorbar(ax, 10 * sl(:, 5), latc, 20 * se(:, 5), 'horizontal', 'o', 'Color', 'k', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
    errorbar(ax, 10 * sl(:, 6), latc + 1.2, 20 * se(:, 6), 'horizontal', 's', 'Color', cl{2}, 'MarkerFaceColor', cl{2}, 'MarkerSize', 5);
    xline(ax, 0, 'Color', [0.6 0.6 0.6]);  ylim(ax, [-62 62]);  set(ax, 'YTick', latc);  grid(ax, 'on');  box(ax, 'on');
    legend(ax, {'all', 'drifting'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
    xlabel(ax, 'Mean 3\times3 spread slope (\circC per decade)');  title(ax, '(c) SST variability', 'FontWeight', 'normal');
    ax = nexttile(tl);  hold(ax, 'on');
    plot(ax, t, P(:, 2), '-o', 'Color', cl{1}, 'MarkerFaceColor', cl{1}, 'LineWidth', 1.3);
    plot(ax, t, P(:, 3), '-s', 'Color', cl{2}, 'MarkerFaceColor', cl{2}, 'LineWidth', 1.3);
    plot(ax, t, P(:, 6), '-d', 'Color', [0.47 0.67 0.19], 'MarkerFaceColor', [0.47 0.67 0.19], 'LineWidth', 1.3);
    grid(ax, 'on');  box(ax, 'on');  xlim(ax, [t(1) - 0.5, t(end) + 0.5]);
    legend(ax, {'all', 'drifting', 'spread-standardised'}, 'Location', 'southoutside', 'Box', 'off');
    xlabel(ax, 'Year (Aug-Jul, at centre)');  ylabel(ax, '\sigma_{buoy} (\circC)');
    title(ax, '(d) Pooled 60\circS-60\circN', 'FontWeight', 'normal');

    file = '';
    if o.Save
        file = fullfile(o.OutDir, 'buoy_sigma_trend_diagnostics.png');
        exportgraphics(fh, file, 'Resolution', 200);  fprintf('wrote %s\n', file);
    end
    R = struct('t', t, 'latc', latc, 'slope', 10 * sl, 'se2', 20 * se, 'names', {names}, ...
        'sigB', sAll, 'sigBdrift', sDr, 'sigBmoor', sMo, 'fMoored', fM, 'meanSpread', mSp, ...
        'pooled', P, 'pooledNames', {pn}, 'pooledSlope', psl, 'pooledSE2', pse, 'file', file);
end

function s = bandyear(A, M, B, g, k, nl, nt, minN)
    gg = g;  gg(~k) = NaN;
    [sig, N] = grouped_three_way(A, M, B, gg, nl * nt);
    s = sig(:, 3);  s(N < minN) = NaN;  s = reshape(s, nl, nt);
end

function [b, e] = lsq(t, y)
    j = isfinite(y);  b = NaN;  e = NaN;
    if nnz(j) < 3, return; end
    x = t(j) - mean(t(j));  y = y(j);
    b = sum(x .* (y - mean(y))) / sum(x .^ 2);
    r = y - mean(y) - b * x;
    e = sqrt(sum(r .^ 2) / (nnz(j) - 2) / sum(x .^ 2));
end
