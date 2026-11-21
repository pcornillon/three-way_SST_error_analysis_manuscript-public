function R = plot_fA_vs_sigmaAM(varargin)
%PLOT_FA_VS_SIGMAAM  Diagnostic: strata drawn in the two coordinates of Eq. 10 (eq:tc_identity).
%
%   By eq:tc_identity, sigma_AMSR-E^2 + sigma_MODIS^2 = Var(A-M), so every stratum lies on the
%   quarter-circle of radius sigma(A-M) in the (sigma_AMSR-E, sigma_MODIS) plane. Two panels:
%     (a) sigma_MODIS against sigma_AMSR-E, dotted circles of constant sigma(A-M);
%     (b) f_A = sigma_AMSR-E^2 / Var(A-M) (position along a circle) against sigma(A-M) (which circle).
%   Bars are +-1 SD over 'Boot' (200) bootstrap resamples redrawing whole orbits within the stratum.
%
%   'Mode' 'months' (default): one latitude band ('Band', [-40 -30]) and one Aug-Jul year ('Year',
%       5 = Aug 2006 - Jul 2007), one point per calendar month, joined in time order, each labelled;
%       the whole year is the large marker.
%   'Mode' 'bands': one season ('Season', 'DJF'), all years, one point per latitude band
%       ('Edges', those of Figure 8's profiles, [-70 -60 -50 -40:5:40 50 60 70 80]), joined from
%       south to north and coloured by latitude -- the DJF (blue) lines of Figure 8c and 8f.
%   Strata with N < 'MinN' (200) are left out.
%
%   Options also 'Generation' ('pcmask1c'), 'OutDir' (ISSUE_ANALYSES/sigma_annual_by_latitude),
%   'Save' (true).  LOG P826-P827 (Peter, 2026-11-09).

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('Mode', 'months');
    p.addParameter('Band', [-40 -30]);
    p.addParameter('Year', 5);
    p.addParameter('Season', 'DJF');
    p.addParameter('Edges', [-70 -60 -50 -40:5:40 50 60 70 80]);
    p.addParameter('Boot', 200);
    p.addParameter('MinN', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sigma_annual_by_latitude'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    D = read_matchup_table(S.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
        'buoy_sst', 'l2eqa_lat', 'year', 'month', 'orbit_number'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    lat = double(D.l2eqa_lat);  mo = double(D.month);  orb = double(D.orbit_number);
    rng(1);

    switch o.Mode
        case 'months'
            iy = floor((double(D.year) * 12 + mo - (2002 * 12 + 8)) / 12) + 1;
            base = lat >= o.Band(1) & lat < o.Band(2) & iy == o.Year;
            mon = [8:12 1:7];  ng = 12;
            grp = @(k) base & mo == mon(k);
            lab = arrayfun(@month3, mon, 'UniformOutput', false);
            whole = base;
            ttl = sprintf('%d\\circ to %d\\circ, Aug %d - Jul %d, by month', o.Band, 2001 + o.Year, 2002 + o.Year);
            name = sprintf('fA_vs_sigmaAM_%d_%d_year%d', o.Band, o.Year);
            cl = repmat([0.00 0.45 0.74], ng, 1);
        case 'bands'
            sm = struct('DJF', [12 1 2], 'MAM', [3 4 5], 'JJA', [6 7 8], 'SON', [9 10 11]);
            ins = ismember(mo, sm.(o.Season));
            E = o.Edges;  ng = numel(E) - 1;  ctr = (E(1:end - 1) + E(2:end)) / 2;
            grp = @(k) ins & lat >= E(k) & lat < E(k + 1);
            lab = arrayfun(@latlab, ctr, 'UniformOutput', false);
            whole = [];
            ttl = sprintf('%s, all years, by latitude band (Figure 8c, f)', o.Season);
            name = sprintf('fA_vs_sigmaAM_%s_bands', o.Season);
            cl = turbo(ng + 2);  cl = cl(2:end - 1, :);
        otherwise
            error('Mode must be ''months'' or ''bands''');
    end

    N = zeros(ng, 1);  F = nan(ng, 1);  T = F;  SA = F;  SM = F;  sF = F;  sT = F;  sA = F;  sM = F;
    for k = 1:ng
        j = grp(k);  N(k) = nnz(j);
        if N(k) < o.MinN, continue; end
        [F(k), T(k), SA(k), SM(k)] = fa(A(j), M(j), B(j));
        [b1, b2, b3, b4] = boot(A(j), M(j), B(j), orb(j), o.Boot);
        sF(k) = b1;  sT(k) = b2;  sA(k) = b3;  sM(k) = b4;
    end
    fprintf('%s: %s\n%8s %7s %7s %7s %8s %6s %7s\n', o.Generation, strrep(ttl, '\circ', ''), 'stratum', 'N', ...
        'sigA', 'sigM', 'sig(A-M)', 'f_A', 'SD f_A');
    for k = 1:ng
        fprintf('%8s %7d %7.3f %7.3f %8.3f %6.3f %7.3f\n', strrep(lab{k}, '\circ', ''), N(k), SA(k), SM(k), T(k), F(k), sF(k));
    end
    if ~isempty(whole)
        [FY, TY, SAY, SMY] = fa(A(whole), M(whole), B(whole));
        fprintf('%8s %7d %7.3f %7.3f %8.3f %6.3f\n', 'year', nnz(whole), SAY, SMY, TY, FY);
    end

    fh = figure('Color', 'w', 'Position', [60 60 1150 540]);
    tl = tiledlayout(fh, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, ttl, 'FontSize', 12);
    ok = isfinite(F);

    ax = nexttile(tl);  hold(ax, 'on');  pbaspect(ax, [1 1 1]);
    v = [SA(ok); SM(ok)];  lo = floor(20 * min(v)) / 20 - 0.03;  hi = ceil(20 * max(v)) / 20 + 0.03;
    lo = min(lo, hi - 0.12);  th = linspace(0, pi / 2, 400);
    for r = 0.20:0.025:0.70
        x = r * cos(th);  y = r * sin(th);
        plot(ax, x, y, ':', 'Color', [0.6 0.6 0.6]);
        j = find(x > lo & x < hi & y > lo & y < hi);
        if ~isempty(j), jj = j(round(numel(j) * 0.85));
            text(ax, x(jj), y(jj), sprintf('%.3f', r), 'FontSize', 8, 'Color', [0.45 0.45 0.45], 'Clipping', 'on'); end
    end
    plot(ax, SA(ok), SM(ok), '-', 'Color', [0.55 0.55 0.55], 'LineWidth', 0.8);
    for k = find(ok)'
        errorbar(ax, SA(k), SM(k), sM(k), sM(k), sA(k), sA(k), 'o', 'Color', cl(k, :), ...
            'MarkerFaceColor', cl(k, :), 'MarkerSize', 6, 'CapSize', 0, 'LineWidth', 0.8);
        text(ax, SA(k), SM(k), ['  ' lab{k}], 'FontSize', 8, 'Color', cl(k, :) * 0.75);
    end
    if ~isempty(whole)
        plot(ax, SAY, SMY, 'p', 'Color', 'k', 'MarkerFaceColor', 'y', 'MarkerSize', 16);
    end
    xlim(ax, [lo hi]);  ylim(ax, [lo hi]);  grid(ax, 'on');  box(ax, 'on');
    xlabel(ax, '\sigma_{AMSR-E} (\circC)');  ylabel(ax, '\sigma_{MODIS} (\circC)');
    title(ax, '(a) dotted: constant \sigma(A-M) (\circC)', 'FontWeight', 'normal');

    ax = nexttile(tl);  hold(ax, 'on');
    plot(ax, T(ok), F(ok), '-', 'Color', [0.55 0.55 0.55], 'LineWidth', 0.8);
    for k = find(ok)'
        errorbar(ax, T(k), F(k), sF(k), sF(k), sT(k), sT(k), 'o', 'Color', cl(k, :), ...
            'MarkerFaceColor', cl(k, :), 'MarkerSize', 6, 'CapSize', 0, 'LineWidth', 0.8);
        text(ax, T(k), F(k), ['  ' lab{k}], 'FontSize', 8, 'Color', cl(k, :) * 0.75);
    end
    if ~isempty(whole)
        plot(ax, TY, FY, 'p', 'Color', 'k', 'MarkerFaceColor', 'y', 'MarkerSize', 16);
    end
    grid(ax, 'on');  box(ax, 'on');
    xlabel(ax, '\sigma(A-M) (\circC): the total, i.e. which circle of (a)');
    ylabel(ax, 'f_A = \sigma^2_{AMSR-E} / Var(A-M): the AMSR-E share');
    title(ax, ternary(isempty(whole), '(b)', '(b) star: whole year'), 'FontWeight', 'normal');

    file = '';
    if o.Save
        file = fullfile(o.OutDir, [name '.png']);
        exportgraphics(fh, file, 'Resolution', 200);  fprintf('wrote %s\n', file);
    end
    R = struct('labels', {lab}, 'N', N, 'fA', F, 'sigAM', T, 'sigA', SA, 'sigM', SM, ...
        'sdfA', sF, 'sdsigAM', sT, 'file', file);
end

function [f, t, sa, sm] = fa(A, M, B)
    vAM = var(A - M);  vAB = var(A - B);  vMB = var(M - B);
    a2 = (vAM + vAB - vMB) / 2;  m2 = (vAM + vMB - vAB) / 2;
    f = a2 / vAM;  t = sqrt(vAM);  sa = sqrt(max(a2, 0));  sm = sqrt(max(m2, 0));
end

function [sf, st, sa, sm] = boot(A, M, B, orb, nb)
    [~, ~, c] = unique(orb);  members = accumarray(c, (1:numel(c))', [], @(v) {v});  nc = numel(members);
    r = nan(nb, 4);
    for b = 1:nb
        ii = vertcat(members{randi(nc, nc, 1)});
        [r(b, 1), r(b, 2), r(b, 3), r(b, 4)] = fa(A(ii), M(ii), B(ii));
    end
    s = std(r, 0, 1, 'omitnan');  sf = s(1);  st = s(2);  sa = s(3);  sm = s(4);
end

function s = month3(m)
    n = {'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'};  s = n{m};
end

function s = latlab(x)
    if x < 0, s = sprintf('%g\\circS', -x); elseif x > 0, s = sprintf('%g\\circN', x); else, s = '0\circ'; end
end

function v = ternary(c, a, b)
    if c, v = a; else, v = b; end
end
