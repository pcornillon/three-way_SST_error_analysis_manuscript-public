function R = plot_varAM_midline(varargin)
%PLOT_VARAM_MIDLINE  sigma_AMSR-E^2 and sigma_MODIS^2 about the midline V_AM/2, for latitude, wind and NaN count.
%
%   From the three-way solution (eq:tc_solution),
%       sigma_A^2 = V_AM/2 + (V_AB - V_MB)/2,   sigma_M^2 = V_AM/2 - (V_AB - V_MB)/2,
%   so the two estimated satellite variances are always mirror images about the midline V_AM/2.
%   The midline moving is the common part of a change (from A-M alone; it also absorbs any change
%   in c_AM, eq:tc_bias); the two curves spreading apart or closing up about it is the mirrored part
%   (from the buoy comparisons alone; c_AM cancels from it). Three panels:
%     (a) latitude: the 90 band x season strata of Figure 10 (ZONAL_SIGMA_BY_SEASON cache 'var',
%         day and night pooled, N >= 200), averaged over the seasons in each band;
%     (b) wind: the bins of PLOT_VARAM_COUPLING (Fig. 5 data), night solid, day dashed;
%     (c) 3x3 invalid-cell count: the bins of PLOT_VARAM_COUPLING (Fig. 6 data).
%   Mirrored half-gap (sigma_A^2 - sigma_M^2)/2 is shaded. Prints, per panel, the change from the
%   first to the last point split into common and mirrored parts.
%
%   Options: 'Generation' ('pcmask1c'), 'OutDir' (ISSUE_ANALYSES/sigma_annual_by_latitude),
%   'Save' (true).  LOG P835 (Peter, 2026-11-10).  See also PLOT_VARAM_COUPLING, PLOT_FA_COUPLING_STRATA.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sigma_annual_by_latitude'));
    p.addParameter('Save', true);
    p.addParameter('Paper', false);   % LOG P836: manuscript figure, panels NaN count | wind | latitude, vector PDF
    p.parse(varargin{:});  o = p.Results;

    C = plot_varAM_coupling('Generation', o.Generation, 'Save', false);  close all;
    P = plot_zonal_sigma_scatter('var', fullfile(tempdir, 'plot_varAM_midline_tmp.pdf'), 200, o.Generation, 0, 'b');
    V = [P.sdAM .^ 2, sign(P.sA) .* P.sA .^ 2, sign(P.sM) .* P.sM .^ 2];
    [u, ~, g] = unique(P.lat);
    Vl = [accumarray(g, V(:, 1), [], @mean), accumarray(g, V(:, 2), [], @mean), accumarray(g, V(:, 3), [], @mean)];

    if o.Paper
        fh = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 30 10.5]);
    else
        fh = figure('Color', 'w', 'Position', [60 60 1500 480]);
    end
    tl = tiledlayout(fh, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    if ~o.Paper
        title(tl, ['\sigma^2_{AMSR-E} and \sigma^2_{MODIS} are mirror images about V_{AM}/2: ' ...
            'midline moves = common change; curves spread or close = mirrored change'], 'FontSize', 12);
    end
    order = {'lat', 'wind', 'nan'};
    if o.Paper, order = {'nan', 'wind', 'lat'}; end
    for q = 1:3
        ax = nexttile(tl);  hold(ax, 'on');  lab = char('a' + q - 1);
        switch order{q}
            case 'lat'
                h = draw(ax, u, Vl, '-', true);
                xline(ax, 0, ':', 'Color', [0.5 0.5 0.5]);  xlim(ax, [-70 80]);
                if o.Paper, tt = sprintf('(%s) Latitude band', lab); else, tt = '(a) Fig. 10 strata, band mean over seasons'; end
                deco(ax, 'Band-centre latitude (\circ)', tt);
            case 'wind'
                h = draw(ax, C.wind(:), C.windV(:, :, 1), '-', true);
                draw(ax, C.wind(:), C.windV(:, :, 2), '--', false);
                if o.Paper, tt = sprintf('(%s) Wind speed: night solid, day dashed', lab); else, tt = '(b) Fig. 5 data: night solid, day dashed'; end
                deco(ax, 'AMSR-E wind speed, bin centre (m s^{-1})', tt);
            case 'nan'
                h = draw(ax, C.nan(:), C.nanV, '-', true);  xticks(ax, 0:8);
                if o.Paper, tt = sprintf('(%s) Invalid cells', lab); else, tt = '(c) Fig. 6 data'; end
                deco(ax, 'Invalid cells in the 3\times3 neighbourhood', tt);
        end
        if q == 1
            legend(ax, h, {'V_{AM}/2 (midline)', '\sigma^2_{AMSR-E}', '\sigma^2_{MODIS}'}, 'Location', 'southeast', 'Box', 'off', 'AutoUpdate', 'off');
        end
    end
    if o.Paper, fontsize(fh, 15, 'points'); end

    sets = {'latitude, 22.5S -> 65S', 'latitude, 22.5S -> 2.5N', 'wind night, 5 -> 17 m/s', 'NaN count, 0 -> 8'};
    j1 = find(u == -22.5);
    pairs = {Vl([j1 find(u == -65)], :), Vl([j1 find(u == 2.5)], :), C.windV([3 8], :, 1), C.nanV([1 9], :)};
    fprintf('\n%-26s %8s %8s %8s %8s\n', 'change', 'dsigA2', 'dsigM2', 'common', 'mirror');
    S = zeros(numel(sets), 4);
    for k = 1:numel(sets)
        d = diff(pairs{k}, 1, 1);
        S(k, :) = [d(2), d(3), d(1) / 2, (d(2) - d(3)) / 2];
        fprintf('%-26s %+8.4f %+8.4f %+8.4f %+8.4f\n', sets{k}, S(k, :));
    end

    file = '';
    if o.Save && o.Paper
        file = fullfile('LATEX', 'figures', 'varAM_midline.pdf');
        exportgraphics(fh, file, 'ContentType', 'vector');  fprintf('wrote %s\n', file);
    elseif o.Save
        file = fullfile(o.OutDir, 'varAM_midline_lat_wind_nan.png');
        exportgraphics(fh, file, 'Resolution', 200);  fprintf('wrote %s\n', file);
    end
    R = struct('lat', u, 'latV', Vl, 'coupling', C, 'changes', {sets}, 'split', S, 'file', file);
end

function h = draw(ax, x, V, ls, shade)
    col = {[0 0 0], [0.00 0.45 0.74], [0.85 0.33 0.10]};
    ok = all(isfinite(V), 2);  x = x(ok);  V = V(ok, :);  mid = V(:, 1) / 2;
    if shade
        fill(ax, [x; flipud(x)], [V(:, 2); flipud(V(:, 3))], [0.85 0.85 0.85], 'EdgeColor', 'none', 'FaceAlpha', 0.5);
    end
    h = gobjects(1, 3);
    h(1) = plot(ax, x, mid, ls, 'Color', col{1}, 'LineWidth', 2.4);
    for v = 2:3
        h(v) = plot(ax, x, V(:, v), [ls 'o'], 'Color', col{v}, 'MarkerFaceColor', col{v}, 'MarkerSize', 4, 'LineWidth', 1.6);
    end
end

function deco(ax, xl, tt)
    grid(ax, 'on');  box(ax, 'on');  xlabel(ax, xl);  ylabel(ax, 'Variance (\circC^2)');
    title(ax, tt, 'FontWeight', 'normal');  ylim(ax, [0 inf]);  set(ax, 'FontSize', 10);
end
