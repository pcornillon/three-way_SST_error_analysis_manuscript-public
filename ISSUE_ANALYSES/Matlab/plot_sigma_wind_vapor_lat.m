function R = plot_sigma_wind_vapor_lat(varargin)
%PLOT_SIGMA_WIND_VAPOR_LAT  Three-way sigma against AMSR-E wind, AMSR-E vapour and latitude, one panel each (Task #79).
%
%   R = PLOT_SIGMA_WIND_VAPOR_LAT() reads the headline set (cascade_stage == 8) of the ten source files of
%   the current version (matchup_source('pcmask1c')), with A, M and B as PLOT_SIGMA_BY_VAPOR_CLW, and
%   solves the three-way system in
%     (a) 'NBins' (10) equal-count groups of l2eqa_amsre_wind_speed,
%     (b) 'NBins' equal-count groups of l2eqa_amsre_water_vapor,
%     (c) 'LatEdges' (default -60:5:60) bands of l2eqa_lat,
%   each group with at least 'MinN' (200) matchups, error bars the bootstrap SD redrawing whole orbits
%   ('Bootstrap', 200; CLUSTER_BOOTSTRAP_SIGMA). Groups are plotted at their median (a, b) or centre (c).
%   Output ISSUE_ANALYSES/amsre_water_vapour/sigma_wind_vapor_lat.pdf.
%   'FoldLat' true pools north and south: panel (c) bins |latitude| ('LatEdges' default then 0:5:60);
%   output sigma_wind_vapor_lat_folded.pdf.

    p = inputParser;
    p.addParameter('NBins', 10);
    p.addParameter('LatEdges', []);
    p.addParameter('FoldLat', false);
    p.addParameter('MinN', 200);
    p.addParameter('Bootstrap', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_water_vapour'));
    p.parse(varargin{:});  o = p.Results;
    if isempty(o.LatEdges)
        if o.FoldLat, o.LatEdges = 0:5:60; else, o.LatEdges = -60:5:60; end
    end
    S = matchup_source('pcmask1c');
    cols = {'L2eqa_AMSR_E_SST', 'l2eqa_conv_modis_sst', 'l2eqa_amsre_wind_speed', 'buoy_sst', ...
            'l2eqa_lat', 'orbit_number', 'cascade_stage', 'l2eqa_amsre_water_vapor'};
    A = [];  M = [];  B = [];  W = [];  V = [];  L = [];  orb = [];
    for y = 2002:2011
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        T = T(T.cascade_stage == 8, :);
        w = double(T.l2eqa_amsre_wind_speed);
        A = [A; double(T.L2eqa_AMSR_E_SST)];                                %#ok<AGROW>
        M = [M; double(T.l2eqa_conv_modis_sst) + 0.14 + 0.30 .* exp(-w ./ 3.7)]; %#ok<AGROW>
        B = [B; double(T.buoy_sst)];                                        %#ok<AGROW>
        W = [W; w];                                                         %#ok<AGROW>
        V = [V; double(T.l2eqa_amsre_water_vapor)];                         %#ok<AGROW>
        L = [L; double(T.l2eqa_lat)];                                       %#ok<AGROW>
        orb = [orb; double(T.orbit_number)];                                %#ok<AGROW>
    end
    fprintf('headline set: %d matchups\n', numel(A));
    if o.FoldLat, L = abs(L); end
    X = {W, V, L};
    name = {'AMSR-E wind speed', 'AMSR-E water vapour', 'latitude'};
    unit = {'m s^{-1}', 'mm', '°'};
    R = struct('var', name, 'x', [], 'N', [], 'sigma', [], 'sd', []);
    for v = 1:3
        x = X{v};  ok = isfinite(x);
        if v < 3
            q = quantile(x(ok), linspace(0, 1, o.NBins + 1));  q(1) = q(1) - eps;  q(end) = q(end) + eps;
        else
            q = o.LatEdges;
        end
        k = discretize(x, q);  nb = numel(q) - 1;
        xc = nan(nb, 1);  n = zeros(nb, 1);  sig = nan(nb, 3);  sd = nan(nb, 3);
        fprintf('\n%s\n%15s %8s %8s | %-19s | %s\n', name{v}, 'group', 'N', 'x', 'sigma A M buoy', 'boot SD');
        for b = 1:nb
            j = ok & k == b;  n(b) = nnz(j);
            if n(b) < o.MinN, continue, end
            if v < 3, xc(b) = median(x(j)); else, xc(b) = (q(b) + q(b + 1)) / 2; end
            [s, sg] = cluster_bootstrap_sigma(A(j), M(j), B(j), orb(j), o.Bootstrap, 1);
            sig(b, :) = sg;  sd(b, :) = s;
            fprintf('%6.1f-%7.1f %8d %8.2f | %.3f %.3f %.3f | %.4f %.4f %.4f\n', min(x(j)), max(x(j)), n(b), xc(b), sg, s);
        end
        if v == 3, fprintf('outside %g to %g: %d matchups\n', q(1), q(end), nnz(isnan(k))); end
        R(v).x = xc;  R(v).N = n;  R(v).sigma = sig;  R(v).sd = sd;
    end

    fh = figure('Color', 'w', 'Position', [80 80 560 900], 'Visible', 'off');
    tl = tiledlayout(fh, 3, 1, 'TileSpacing', 'compact');
    st = {'-o', '--s', ':^'};  cl = {[0.00 0.45 0.74], [0.85 0.33 0.10], [0.20 0.20 0.20]};
    pl = {'(a)', '(b)', '(c)'};
    for v = 1:3
        ax = nexttile(tl);  hold(ax, 'on');  h = gobjects(1, 3);
        for c = 1:3
            h(c) = errorbar(ax, R(v).x, R(v).sigma(:, c), R(v).sd(:, c), st{c}, 'Color', cl{c}, ...
                'MarkerFaceColor', cl{c}, 'LineWidth', 1.4, 'MarkerSize', 4, 'CapSize', 3);
        end
        grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
        if v < 3
            xlabel(ax, sprintf('%s, group median  [%s]', name{v}, unit{v}), 'FontSize', 11);
            title(ax, sprintf('%s %d equal-count groups of %s', pl{v}, o.NBins, name{v}), 'FontWeight', 'normal');
        else
            xlabel(ax, sprintf('%s, band centre  [%s]', name{v}, unit{v}), 'FontSize', 11);
            xlim(ax, o.LatEdges([1 end]));
            if o.FoldLat
                xlabel(ax, 'latitude N and S pooled, band centre  [°]', 'FontSize', 11);
                title(ax, sprintf('%s %g° latitude bands, north and south pooled (N ≥ %d)', pl{v}, diff(o.LatEdges(1:2)), o.MinN), 'FontWeight', 'normal');
            else
                title(ax, sprintf('%s %g° latitude bands (N ≥ %d)', pl{v}, diff(o.LatEdges(1:2)), o.MinN), 'FontWeight', 'normal');
            end
        end
        ylabel(ax, 'σ̂  [K]', 'FontSize', 11);
        if v == 1, legend(ax, h, {'AMSR-E', 'MODIS', 'buoy'}, 'Location', 'best', 'Box', 'off'); end
    end
    title(tl, sprintf('headline set, N = %s', num2str(numel(A))), 'FontSize', 11);
    sfx = '';  if o.FoldLat, sfx = '_folded'; end
    file = fullfile(o.OutDir, sprintf('sigma_wind_vapor_lat%s.pdf', sfx));
    exportgraphics(fh, file, 'ContentType', 'vector');  fprintf('wrote %s\n', file);
end
