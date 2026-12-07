function R = plot_sigma_by_vapor_clw(varargin)
%PLOT_SIGMA_BY_VAPOR_CLW  Three-way sigma in equal-count groups of AMSR-E vapour or cloud water (Task #79).
%
%   R = PLOT_SIGMA_BY_VAPOR_CLW('Var','vapor') reads the headline set (cascade_stage == 8) of the ten
%   source files of the current version (matchup_source('pcmask1c')) -- A = L2eqa_AMSR_E_SST
%   (uncorrected), M = cool-skin-corrected convolved MODIS (Donlon 2002, as BUILD_PRECLIP_MATCHUPS),
%   B = buoy_sst -- prints the global three-way sigma as a check against the headline, cuts the
%   matchups into NBins equal-count groups of the chosen variable, and solves the three-way system in
%   each, with bootstrap SDs redrawing whole orbits (CLUSTER_BOOTSTRAP_SIGMA), as PLOT_SIGMA_VS_3X3_SPREAD.
%
%   'Var' 'vapor' (l2eqa_amsre_water_vapor) or 'clw' (l2eqa_amsre_cloud_liquid_water). 'Edges' gives
%   explicit group edges instead of quantiles (for cloud water, whose 0.01 mm storage step makes equal
%   counts impossible). 'PerValue' true makes one group per stored value (0.01 mm steps for cloud water)
%   and adds a second panel with the matchup count of each group. Options also 'NBins' (10), 'Bootstrap' (200), 'OutDir'
%   (ISSUE_ANALYSES/amsre_water_vapour), 'Save' (true).

    p = inputParser;
    p.addParameter('Var', 'vapor');
    p.addParameter('NBins', 10);
    p.addParameter('Edges', []);
    p.addParameter('PerValue', false);
    p.addParameter('Bootstrap', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_water_vapour'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;
    switch lower(o.Var)
        case 'vapor', col = 'l2eqa_amsre_water_vapor';         lab = 'AMSR-E water vapour';
        case 'clw',   col = 'l2eqa_amsre_cloud_liquid_water';  lab = 'AMSR-E cloud liquid water';
        otherwise, error('Var must be vapor or clw');
    end
    S = matchup_source('pcmask1c');
    cols = {'L2eqa_AMSR_E_SST', 'l2eqa_conv_modis_sst', 'l2eqa_amsre_wind_speed', 'buoy_sst', ...
            'orbit_number', 'cascade_stage', col};
    A = [];  M = [];  B = [];  orb = [];  x = [];
    for y = 2002:2011
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        T = T(T.cascade_stage == 8, :);
        dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
        A = [A; double(T.L2eqa_AMSR_E_SST)];              %#ok<AGROW>
        M = [M; double(T.l2eqa_conv_modis_sst) - dT];     %#ok<AGROW>
        B = [B; double(T.buoy_sst)];                      %#ok<AGROW>
        orb = [orb; double(T.orbit_number)];              %#ok<AGROW>
        x = [x; double(T.(col))];                         %#ok<AGROW>
    end
    sg0 = three_way_sigma_simple(A, M, B);
    fprintf('headline set from the source files: %d matchups; global sigma A %.3f  M %.3f  buoy %.3f (headline 0.317 / 0.270 / 0.233)\n', ...
        numel(A), sg0);
    ok = isfinite(x);
    fprintf('%s finite in %d of %d\n', col, nnz(ok), numel(x));
    if o.PerValue
        u = unique(round(x(ok) * 100)) / 100;
        q = [u(1) - 0.005; (u(1:end-1) + u(2:end)) / 2; u(end) + 0.005]';
    elseif isempty(o.Edges)
        q = quantile(x(ok), linspace(0, 1, o.NBins + 1));  q(1) = q(1) - eps;  q(end) = q(end) + eps;
    else
        q = o.Edges(:)';
    end
    k = discretize(x, q);  nb = numel(q) - 1;
    sig = nan(nb, 3);  sd = nan(nb, 3);  med = nan(nb, 1);  n = zeros(nb, 1);  lo = n;  hi = n;
    fprintf('%-15s %8s %7s | %-21s | %s\n', 'group (min-max)', 'N', 'median', 'sigma A  M  buoy', 'boot SD A M buoy');
    for b = 1:nb
        j = ok & k == b;  n(b) = nnz(j);
        if n(b) == 0, continue, end
        med(b) = median(x(j));  lo(b) = min(x(j));  hi(b) = max(x(j));
        if n(b) < 100, continue, end
        [s, sg] = cluster_bootstrap_sigma(A(j), M(j), B(j), orb(j), o.Bootstrap, 1);
        sig(b, :) = sg;  sd(b, :) = s;
        fprintf('%6.2f-%6.2f %8d %7.2f | %.3f %.3f %.3f | %.4f %.4f %.4f\n', lo(b), hi(b), n(b), med(b), sg, s);
    end

    if o.PerValue
        fh = figure('Color', 'w', 'Position', [80 80 560 640], 'Visible', 'off');
        tl = tiledlayout(fh, 3, 1, 'TileSpacing', 'compact');
        ax = nexttile(tl, [2 1]);  hold(ax, 'on');
    else
        fh = figure('Color', 'w', 'Position', [80 80 560 400], 'Visible', 'off');
        ax = axes(fh);  hold(ax, 'on');
    end
    st = {'-o', '--s', ':^'};  cl = {[0.00 0.45 0.74], [0.85 0.33 0.10], [0.20 0.20 0.20]};
    h = gobjects(1, 3);
    for c = 1:3
        h(c) = errorbar(ax, med, sig(:, c), sd(:, c), st{c}, 'Color', cl{c}, ...
            'MarkerFaceColor', cl{c}, 'LineWidth', 1.6, 'MarkerSize', 5, 'CapSize', 4);
    end
    grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
    xlabel(ax, sprintf('%s, group median  [mm]', lab), 'FontSize', 11);
    ylabel(ax, 'σ̂  [K]', 'FontSize', 11);
    legend(ax, h, {'AMSR-E', 'MODIS', 'buoy'}, 'Location', 'best', 'Box', 'off');
    title(ax, sprintf('headline set, %d groups, N = %s', nb, num2str(sum(n))), 'FontWeight', 'normal');
    if o.PerValue
        xl = xlim(ax);  xlabel(ax, '');
        ax2 = nexttile(tl);  g = n > 0;
        bar(ax2, med(g), n(g), 1, 'FaceColor', [0.5 0.5 0.5], 'EdgeColor', 'none');
        set(ax2, 'YScale', 'log', 'FontSize', 10);  grid(ax2, 'on');  box(ax2, 'on');  xlim(ax2, xl);
        yline(ax2, 100, ':k');
        xlabel(ax2, sprintf('%s, stored value  [mm]', lab), 'FontSize', 11);
        ylabel(ax2, 'matchups', 'FontSize', 11);
    end
    file = '';
    if o.Save
        sfx = '';  if o.PerValue, sfx = '_per_value'; end
        file = fullfile(o.OutDir, sprintf('sigma_by_%s%s.pdf', lower(o.Var), sfx));
        exportgraphics(fh, file, 'ContentType', 'vector');  fprintf('wrote %s\n', file);
    end
    R = struct('edges', q, 'median', med, 'N', n, 'sigma', sig, 'sd', sd, 'global', sg0, 'file', file);
end

function sg = three_way_sigma_simple(A, M, B)
% Three-way sigma from the pairwise difference variances (uncorrelated errors).
    ok = isfinite(A) & isfinite(M) & isfinite(B);
    vAM = var(A(ok) - M(ok));  vAB = var(A(ok) - B(ok));  vMB = var(M(ok) - B(ok));
    sg = sqrt(max([vAM + vAB - vMB, vAM + vMB - vAB, vAB + vMB - vAM] / 2, 0));
end
