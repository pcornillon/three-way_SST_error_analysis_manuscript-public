function R = clw_rounding_sigma_2002(varargin)
%CLW_ROUNDING_SIGMA_2002  Does the 0.01 mm storage of cloud water change the three-way sigma by cloud
%   water? (Task #79, the 2002 cloud-water rounding test.)
%
%   R = CLW_ROUNDING_SIGMA_2002() reads the 2002 headline rows (cascade_stage == 8) of
%   <MatchupDir>/matchups_2002.parquet and the sidecar clw_unrounded_2002.parquet written by
%   CLW_UNROUNDED (joined on its 1-based source row), and solves the three-way system per cloud-water
%   group, as PLOT_SIGMA_BY_VAPOR_CLW does (A = L2eqa_AMSR_E_SST, uncorrected; M = convolved MODIS,
%   Donlon 2002 cool-skin-corrected with AMSR-E wind; B = buoy_sst; bootstrap SDs redrawing whole
%   orbits, CLUSTER_BOOTSTRAP_SIGMA, seed 1), in three groupings:
%     (a) stored   one group per stored 0.01 mm value (PLOT_SIGMA_BY_VAPOR_CLW 'PerValue': edges midway
%                  between consecutive values)
%     (b) unrounded, the same 0.01 mm bins as (a)
%     (c) unrounded, NBins equal-count groups (quantiles)
%   Groups with fewer than MinN matchups are counted but not solved.
%
%   Checks printed: the sidecar's clw_stored equals the source file's l2eqa_amsre_cloud_liquid_water on
%   the headline rows; the number of headline rows that fall in a different 0.01 mm bin under (b) than
%   under (a).
%
%   Options: 'MatchupDir' (matchup_source('pcmask1c').dataDir), 'SidecarDir'
%   (matchup_source('pcmask1c').outDir), 'NBins' (10), 'MinN' (100), 'Bootstrap' (200), 'OutDir'
%   (ISSUE_ANALYSES/amsre_water_vapour), 'Save' (true: clw_rounding_sigma_2002.pdf).

    p = inputParser;
    p.addParameter('MatchupDir', '');
    p.addParameter('SidecarDir', '');
    p.addParameter('NBins', 10);
    p.addParameter('MinN', 100);
    p.addParameter('Bootstrap', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_water_vapour'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    if isempty(o.MatchupDir), o.MatchupDir = S.dataDir; end
    if isempty(o.SidecarDir), o.SidecarDir = S.outDir; end

    src = fullfile(o.MatchupDir, 'matchups_2002.parquet');
    T = parquetread(src, 'SelectedVariableNames', {'L2eqa_AMSR_E_SST', 'l2eqa_conv_modis_sst', ...
        'l2eqa_amsre_wind_speed', 'buoy_sst', 'orbit_number', 'cascade_stage', 'l2eqa_amsre_cloud_liquid_water'});
    U = parquetread(fullfile(o.SidecarDir, 'clw_unrounded_2002.parquet'));
    if height(U) ~= height(T) || any(U.row ~= (1:height(T))'), error('sidecar rows do not match %s', src); end
    h = T.cascade_stage == 8;
    fprintf('2002: %d rows in %s; %d headline (cascade_stage 8)\n', height(T), src, nnz(h));
    T = T(h, :);  U = U(h, :);

    dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
    A = double(T.L2eqa_AMSR_E_SST);  M = double(T.l2eqa_conv_modis_sst) - dT;  B = double(T.buoy_sst);
    orb = double(T.orbit_number);
    xs = double(T.l2eqa_amsre_cloud_liquid_water);  xu = U.clw_unrounded;
    st = U.clw_stored;  c = isfinite(st) & isfinite(xs);
    fprintf('check: sidecar clw_stored equals the source column in %d of %d headline rows (max |diff| %.3g mm)\n', ...
        nnz(abs(st(c) - xs(c)) < 1e-6), nnz(c), max(abs(st(c) - xs(c))));
    ok = isfinite(xs) & isfinite(xu) & isfinite(A) & isfinite(M) & isfinite(B);
    fprintf('cloud water: stored finite in %d, unrounded finite in %d, both (and A, M, B) in %d headline rows\n', ...
        nnz(isfinite(xs)), nnz(isfinite(xu)), nnz(ok));
    fprintf('unrounded - stored on those rows: mean %+.4f, sd %.4f, max |.| %.4f mm\n', ...
        mean(xu(ok) - xs(ok)), std(xu(ok) - xs(ok)), max(abs(xu(ok) - xs(ok))));
    [~, g0] = cluster_bootstrap_sigma(A(ok), M(ok), B(ok), orb(ok), 1, 1);
    fprintf('2002 headline, all rows with cloud water: sigma A %.3f  M %.3f  buoy %.3f\n', g0);

    u = unique(round(xs(ok) * 100)) / 100;
    qv = [u(1) - 0.005; (u(1:end-1) + u(2:end)) / 2; u(end) + 0.005]';
    qd = quantile(xu(ok), linspace(0, 1, o.NBins + 1));  qd(1) = qd(1) - eps;  qd(end) = qd(end) + eps;
    ka = discretize(xs, qv);  kb = discretize(xu, qv);
    fprintf('rows in a different 0.01 mm bin, unrounded vs stored: %d of %d (unrounded outside the stored range: %d)\n', ...
        nnz(ok & ka ~= kb & isfinite(kb)), nnz(ok), nnz(ok & isnan(kb)));

    R.stored    = groups('(a) stored, one group per 0.01 mm value', xs, qv);
    R.unr_bins  = groups('(b) unrounded, the same 0.01 mm bins', xu, qv);
    R.unr_equal = groups(sprintf('(c) unrounded, %d equal-count groups', o.NBins), xu, qd);
    R.global = g0;

    if o.Save
        fh = figure('Color', 'w', 'Position', [80 80 980 360], 'Visible', 'off');
        tl = tiledlayout(fh, 1, 3, 'TileSpacing', 'compact');
        nm = {'AMSR-E', 'MODIS', 'buoy'};
        for k = 1:3
            ax = nexttile(tl);  hold(ax, 'on');
            G = {R.stored, R.unr_bins, R.unr_equal};  sty = {'-o', '--s', ':^'};
            col = {[0.00 0.45 0.74], [0.85 0.33 0.10], [0.20 0.20 0.20]};
            hh = gobjects(1, 3);
            for j = 1:3
                g = G{j};  s = isfinite(g.sigma(:, k));
                hh(j) = errorbar(ax, g.median(s), g.sigma(s, k), g.sd(s, k), sty{j}, 'Color', col{j}, ...
                    'MarkerFaceColor', col{j}, 'LineWidth', 1.3, 'MarkerSize', 4, 'CapSize', 3);
            end
            grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
            title(ax, sprintf('σ̂ %s', nm{k}), 'FontWeight', 'normal');
            xlabel(ax, 'cloud liquid water, group median  [mm]');
            if k == 1, ylabel(ax, 'σ̂  [K]'); end
            if k == 3, legend(ax, hh, {'stored, per 0.01 mm', 'unrounded, same bins', ...
                    sprintf('unrounded, %d equal-count', o.NBins)}, 'Location', 'best', 'Box', 'off'); end
        end
        title(tl, sprintf('2002 headline set, N = %d', nnz(ok)), 'FontWeight', 'normal');
        R.file = fullfile(o.OutDir, 'clw_rounding_sigma_2002.pdf');
        exportgraphics(fh, R.file, 'ContentType', 'vector');  fprintf('wrote %s\n', R.file);
    end

    function G = groups(name, x, q)
        k = discretize(x, q);  nb = numel(q) - 1;
        G = struct('edges', q, 'N', zeros(nb, 1), 'median', nan(nb, 1), 'lo', nan(nb, 1), 'hi', nan(nb, 1), ...
            'sigma', nan(nb, 3), 'sd', nan(nb, 3));
        fprintf('\n%s\n%-17s %7s %8s | %-19s | %s\n', name, 'group (min-max)', 'N', 'median', 'sigma A  M  buoy', 'boot SD A M buoy');
        for b = 1:nb
            j = ok & k == b;  G.N(b) = nnz(j);
            if G.N(b) == 0, continue, end
            G.median(b) = median(x(j));  G.lo(b) = min(x(j));  G.hi(b) = max(x(j));
            if G.N(b) < o.MinN
                fprintf('%7.4f-%7.4f %7d %8.4f | (N < %d, not solved)\n', G.lo(b), G.hi(b), G.N(b), G.median(b), o.MinN);
                continue
            end
            [s, sg] = cluster_bootstrap_sigma(A(j), M(j), B(j), orb(j), o.Bootstrap, 1);
            G.sigma(b, :) = sg;  G.sd(b, :) = s;
            fprintf('%7.4f-%7.4f %7d %8.4f | %.3f %.3f %.3f | %.4f %.4f %.4f\n', G.lo(b), G.hi(b), G.N(b), G.median(b), sg, s);
        end
    end
end
