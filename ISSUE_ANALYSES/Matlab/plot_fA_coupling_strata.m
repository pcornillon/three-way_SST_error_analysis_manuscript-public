function R = plot_fA_coupling_strata(varargin)
%PLOT_FA_COUPLING_STRATA  Diagnostics for Discussion 7.4: the Eq. 10 coordinates of Figs 5, 6 and 10.
%
%   Two figures, in the spirit of VARAM_COUPLING_FIGS3_5_6.PNG (PLOT_VARAM_COUPLING):
%
%   fA_vs_sigmaAM_wind_nan.png -- like Figure 10 (fig:sigma_scatter): f_A = sigma_A^2/Var(A-M)
%     against sigma(A-M), for
%       (a) the AMSR-E wind bins of fig:wind_matched as in PLOT_VARAM_COUPLING: post-clip table,
%           all latitudes, bins [0 2 4 6 8 10 12 14 20] m/s, night from 0, day from 6, N >= 500;
%           colour = bin-centre wind, circle night, square day;
%       (b) the 3x3 invalid-cell count of fig:cloud_proximity: cloudbin table, n3x3_nan 0..8,
%           iterative 3-sigma clip of A-M within each bin; colour = count.
%     Grey bars +-1 SD over 'Boot' (200) whole-orbit bootstrap resamples, as in Figure 10.
%
%   varAM_by_latitude_season.png -- V_AM = Var(A-M), sigma_A^2 and sigma_M^2 against band-centre
%     latitude for the 90 band x season strata of Figure 10 (ZONAL_SIGMA_BY_SEASON cache 'var',
%     day and night pooled, N >= 200): markers are the strata (season by marker, as Figure 10),
%     thick lines the mean over the seasons present in each band.
%
%   Options: 'Generation' ('pcmask1c'), 'Boot' (200), 'OutDir'
%   (ISSUE_ANALYSES/sigma_annual_by_latitude), 'Save' (true).  LOG P832 (Peter, 2026-11-10).
%   See also PLOT_VARAM_COUPLING, PLOT_ZONAL_SIGMA_SCATTER, CLUSTER_BOOTSTRAP_SIGMA.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('Boot', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sigma_annual_by_latitude'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(o.Generation);

    % ---- (a) wind bins
    D = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
        'buoy_sst', 'is_day', 'l2eqa_amsre_wind_speed', 'orbit_number'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    W = double(D.l2eqa_amsre_wind_speed);  day = logical(D.is_day);  orb = double(D.orbit_number);
    e = [0 2 4 6 8 10 12 14 20];  wc = (e(1:end - 1) + e(2:end)) / 2;  nb = numel(wc);
    Wd = nan(nb, 2, 5);                     % [N T F sdT sdF] per bin x branch (night, day)
    for b = 1:nb
        inb = W >= e(b) & W < e(b + 1);
        for br = 1:2
            if br == 1, j = inb & ~day; else, j = inb & day & W >= 6; end
            Wd(b, br, 1) = nnz(j);
            if nnz(j) >= 500, Wd(b, br, 2:5) = coords(A(j), M(j), B(j), orb(j), o.Boot); end
        end
    end
    fprintf('(a) wind, %s filtered\n%6s %6s %8s %9s %6s %7s %7s\n', o.Generation, 'wind', 'branch', 'N', 'sig(A-M)', 'f_A', 'SD T', 'SD f');
    bn = {'night', 'day'};
    for br = 1:2, for b = 1:nb
        if isfinite(Wd(b, br, 2)), fprintf('%6.0f %6s %8d %9.3f %6.3f %7.4f %7.3f\n', wc(b), bn{br}, Wd(b, br, :)); end
    end, end

    % ---- (b) NaN count
    D = read_matchup_table(G.derived('cloudbin'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
        'buoy_sst', 'n3x3_nan', 'orbit_number'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    nn = double(D.n3x3_nan);  orb = double(D.orbit_number);
    Cn = nan(9, 5);
    for c = 0:8
        k = find(nn == c);  k = k(iterative_clip(A(k) - M(k), 3));
        Cn(c + 1, 1) = numel(k);
        if numel(k) >= 500, Cn(c + 1, 2:5) = coords(A(k), M(k), B(k), orb(k), o.Boot); end
    end
    fprintf('\n(b) NaN count, %s cloudbin, per-bin 3-sigma clip\n%6s %8s %9s %6s %7s %7s\n', o.Generation, 'nNaN', 'N', 'sig(A-M)', 'f_A', 'SD T', 'SD f');
    fprintf('%6d %8d %9.3f %6.3f %7.4f %7.3f\n', [(0:8)' Cn]');

    fh = figure('Color', 'w', 'Position', [60 60 1150 520]);
    tl = tiledlayout(fh, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, 'Equation 10 coordinates: f_A = \sigma^2_{AMSR-E} / Var(A-M) against \sigma(A-M)', 'FontSize', 12);
    ax = nexttile(tl);  hold(ax, 'on');  mk = {'o', 's'};
    for br = 1:2
        ok = isfinite(Wd(:, br, 2));
        plot(ax, Wd(ok, br, 2), Wd(ok, br, 3), '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.8);
        bars(ax, Wd(ok, br, 2), Wd(ok, br, 3), Wd(ok, br, 4), Wd(ok, br, 5));
        scatter(ax, Wd(ok, br, 2), Wd(ok, br, 3), 64, wc(ok), mk{br}, 'filled', 'MarkerEdgeColor', 'k');
    end
    h = [scatter(ax, NaN, NaN, 64, [0.5 0.5 0.5], 'o', 'filled', 'MarkerEdgeColor', 'k'), ...
         scatter(ax, NaN, NaN, 64, [0.5 0.5 0.5], 's', 'filled', 'MarkerEdgeColor', 'k')];
    legend(ax, h, {'night', 'day (\geq 6 m s^{-1})'}, 'Location', 'southeast');
    colormap(ax, turbo(256));  clim(ax, [0 20]);
    cb = colorbar(ax);  cb.Label.String = 'AMSR-E wind speed, bin centre (m s^{-1})';
    deco(ax, '(a) Fig. 5: AMSR-E wind bins');
    ax = nexttile(tl);  hold(ax, 'on');
    ok = isfinite(Cn(:, 2));
    plot(ax, Cn(ok, 2), Cn(ok, 3), '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.8);
    bars(ax, Cn(ok, 2), Cn(ok, 3), Cn(ok, 4), Cn(ok, 5));
    nv = (0:8)';
    scatter(ax, Cn(ok, 2), Cn(ok, 3), 64, nv(ok), 'o', 'filled', 'MarkerEdgeColor', 'k');
    colormap(ax, parula(9));  clim(ax, [-0.5 8.5]);
    cb = colorbar(ax);  cb.Label.String = 'Invalid cells in the 3\times3 neighbourhood';  cb.Ticks = 0:8;
    deco(ax, '(b) Fig. 6: 3\times3 invalid-cell count');
    f1 = '';
    if o.Save
        f1 = fullfile(o.OutDir, 'fA_vs_sigmaAM_wind_nan.png');
        exportgraphics(fh, f1, 'Resolution', 200);  fprintf('wrote %s\n', f1);
    end

    % ---- Figure 10 strata: variances against latitude
    P = plot_zonal_sigma_scatter('var', fullfile(tempdir, 'plot_fA_coupling_strata_tmp.pdf'), 200, o.Generation, 0, 'b');
    V = [P.sdAM .^ 2, sign(P.sA) .* P.sA .^ 2, sign(P.sM) .* P.sM .^ 2];
    [u, ~, g] = unique(P.lat);
    Vm = [accumarray(g, V(:, 1), [], @mean), accumarray(g, V(:, 2), [], @mean), accumarray(g, V(:, 3), [], @mean)];
    fprintf('\nFigure 10 strata, band means over seasons (degC^2)\n%7s %7s %7s %7s\n', 'lat', 'V_AM', 'sigA2', 'sigM2');
    fprintf('%7.1f %7.4f %7.4f %7.4f\n', [u Vm]');
    cs = -cov(V(:, 2), V(:, 3));  cs = cs(1, 2) / var(V(:, 2));
    fprintf('share of var(sigA2) offset by sigM2 over the %d strata: %.2f\n', numel(g), cs);

    fh2 = figure('Color', 'w', 'Position', [60 60 900 520]);  ax = axes(fh2);  hold(ax, 'on');
    col = {[0 0 0], [0.00 0.45 0.74], [0.85 0.33 0.10]};
    nm = {'V_{AM} = Var(A-M)', '\sigma^2_{AMSR-E}', '\sigma^2_{MODIS}'};  smk = {'o', 's', '^', 'd'};
    h = gobjects(1, 3);
    for v = 1:3
        for s = 1:4
            w = P.season == s;
            plot(ax, P.lat(w), V(w, v), smk{s}, 'Color', col{v}, 'MarkerSize', 5, 'MarkerFaceColor', 'w');
        end
        h(v) = plot(ax, u, Vm(:, v), '-', 'Color', col{v}, 'LineWidth', 2.2);
    end
    hs = gobjects(1, 4);
    for s = 1:4, hs(s) = plot(ax, NaN, NaN, smk{s}, 'Color', [0.4 0.4 0.4], 'MarkerFaceColor', 'w'); end
    legend(ax, [h hs], [nm, {'DJF', 'MAM', 'JJA', 'SON'}], 'Location', 'north', 'NumColumns', 2, 'Box', 'off', 'AutoUpdate', 'off');
    xline(ax, 0, ':', 'Color', [0.5 0.5 0.5]);
    grid(ax, 'on');  box(ax, 'on');  xlim(ax, [-70 80]);  ylim(ax, [0 inf]);  set(ax, 'FontSize', 10);
    xlabel(ax, 'Band-centre latitude (\circ)');  ylabel(ax, 'Variance (\circC^2)');
    title(ax, sprintf('Figure 10 strata (%d band \\times season): markers = strata, lines = band mean over seasons', ...
        numel(g)), 'FontWeight', 'normal');
    f2 = '';
    if o.Save
        f2 = fullfile(o.OutDir, 'varAM_by_latitude_season.png');
        exportgraphics(fh2, f2, 'Resolution', 200);  fprintf('wrote %s\n', f2);
    end
    R = struct('wind', wc, 'windCoords', Wd, 'nanCoords', Cn, 'lat', u, 'bandVar', Vm, ...
        'strataVar', V, 'couplingShare', cs, 'files', {{f1, f2}});
end

function v = coords(A, M, B, orb, nb)
% [sigma(A-M) f_A SD(sigma(A-M)) SD(f_A)], SDs over whole-orbit bootstrap resamples
    vAM = var(A - M);  vA = (vAM + var(A - B) - var(M - B)) / 2;
    v = [sqrt(vAM), vA / vAM, 0, 0];
    if nb > 0
        [~, ~, ~, ~, rb] = cluster_bootstrap_sigma(A, M, B, orb, nb);
        a2 = sign(rb(:, 1)) .* rb(:, 1) .^ 2;  m2 = sign(rb(:, 2)) .* rb(:, 2) .^ 2;
        v(3) = std(sqrt(a2 + m2));  v(4) = std(a2 ./ (a2 + m2));
    end
end

function bars(ax, x, y, ex, ey)
    errorbar(ax, x, y, ey, ey, ex, ex, 'LineStyle', 'none', 'Color', [0.45 0.45 0.45], 'CapSize', 0, 'LineWidth', 0.8);
end

function deco(ax, tt)
    grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10);
    xlabel(ax, '\sigma(A-M) (\circC)');
    ylabel(ax, 'f_A = \sigma^2_{AMSR-E} / Var(A-M)');
    title(ax, tt, 'FontWeight', 'normal');
end
