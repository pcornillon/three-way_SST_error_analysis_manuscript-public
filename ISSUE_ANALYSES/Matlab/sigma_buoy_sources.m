function R = sigma_buoy_sources(varargin)
% SIGMA_BUOY_SOURCES  What sets the pattern of sigma_buoy on the SST x wind grid?
%
%   R = SIGMA_BUOY_SOURCES() tests two of the candidate contributions to the recovered buoy
%   variance (Peter, LOG P660): the buoy platform (drifting vs tropical moored, which sit in
%   different water) and representativeness, for which the proxy is the standard deviation
%   of the nine L2eqa MODIS cell means of the 3 x 3 neighbourhood (l2eqa_modis_3x3, ~30 km).
%   Platform codes are iQuam's: 2 drifting, 3 tropical moored (the two the paper keeps). Draws three panels of sigma_buoy, each binned by buoy SST: (a) drifters only and
%   (b) moored only, against AMSR-E wind; (c) all matchups against the 3 x 3 spread.
%   Bins with fewer than 'MinN' matchups are blank (200, D81). Prints the platform codes and
%   counts, the spread quantiles used as bin edges, and sigma_buoy by spread quintile.
%
%   Options: 'Generation' ('pcmask5'), 'SSTEdges' (-2:2:32), 'WindEdges' (0:1:20),
%   'NStd' (10, quantile bins of the spread), 'MinN' (200), 'CLim' ([0.15 0.5]), 'OutDir', 'Format'.
%
%   Used by: ISSUE_ANALYSES/amsre_sigma_sst_vs_wind/.  See also PLOT_SIGMA_SST_WIND_MAP.

    p = inputParser;
    p.addParameter('Generation', 'pcmask5');
    p.addParameter('SSTEdges', -2:2:32);
    p.addParameter('WindEdges', 0:1:20);
    p.addParameter('NStd', 10);
    p.addParameter('MinN', 200);
    p.addParameter('CLim', [0.15 0.5]);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_sigma_sst_vs_wind'));
    p.addParameter('Format', 'pdf');
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_amsre_wind_speed', 'buoy_platform_type', 'l2eqa_modis_3x3'});
    A = T.l2eqa_amsre_sst;  M = T.conv_modis_sst_cs;  B = T.buoy_sst;
    w = double(T.l2eqa_amsre_wind_speed);
    sd = cellfun(@(v) std(double(v), 'omitnan'), T.l2eqa_modis_3x3);
    pt = string(T.buoy_platform_type);
    [u, ~, j] = unique(pt);  n = accumarray(j, 1);
    fprintf('platform types:\n');  for k = 1:numel(u), fprintf('  %-12s %9d\n', u(k), n(k)); end
    t = three_way_sigma(A, M, B);  fprintf('all: sigma_buoy %.3f\n', t.B);
    for k = 1:numel(u)
        i = pt == u(k);
        if nnz(i) >= o.MinN, t = three_way_sigma(A(i), M(i), B(i)); fprintf('  %-12s A %.3f  M %.3f  B %.3f\n', u(k), t.A, t.M, t.B); end
    end

    is = discretize(double(B), o.SSTEdges);  ns = numel(o.SSTEdges) - 1;
    q = quantile(sd(isfinite(sd)), linspace(0, 1, o.NStd + 1));  q(1) = q(1) - eps;  q(end) = q(end) + eps;
    fprintf('3x3 spread quantile edges (degC): %s\n', sprintf('%.3f ', q));
    iq = discretize(sd, q);
    fprintf('sigma by 3x3-spread decile (all SST):\n');
    for k = 1:o.NStd
        i = iq == k;  t = three_way_sigma(A(i), M(i), B(i));
        fprintf('  %.3f-%.3f  N %8d  A %.3f  M %.3f  B %.3f\n', q(k), q(k + 1), nnz(i), t.A, t.M, t.B);
    end

    drift = pt == "2";  moor = pt == "3";
    panels = {drift, is, discretize(w, o.WindEdges), o.WindEdges, 'AMSR-E wind speed (m s^{-1})', '(a) \sigma_{buoy}, drifting buoys';
              moor,  is, discretize(w, o.WindEdges), o.WindEdges, 'AMSR-E wind speed (m s^{-1})', '(b) \sigma_{buoy}, moored buoys';
              true(size(B)), is, iq, 1:o.NStd + 1, sprintf('3\\times3 MODIS SST spread, decile'), '(c) \sigma_{buoy}, all buoys'};
    f = figure('Visible', 'off', 'Position', [50 50 2300 650]);
    tl = tiledlayout(f, 1, 3, 'TileSpacing', 'compact');
    for k = 1:3
        sel = panels{k, 1};  ix = panels{k, 3};  nx = numel(panels{k, 4}) - 1;
        g = nan(size(B));  ok = sel & ~isnan(is) & ~isnan(ix);  g(ok) = sub2ind([ns nx], is(ok), ix(ok));
        [sig, N] = grouped_three_way(A, M, B, g, ns * nx);  sig(N < o.MinN, :) = NaN;
        Z = reshape(sig(:, 3), ns, nx);  R.(sprintf('p%d', k)) = struct('sigB', Z, 'N', reshape(N, ns, nx));
        e = panels{k, 4};  xc = (e(1:end - 1) + e(2:end)) / 2;  yc = (o.SSTEdges(1:end - 1) + o.SSTEdges(2:end)) / 2;
        ax = nexttile(tl);  imagesc(ax, xc, yc, Z, 'AlphaData', ~isnan(Z));
        set(ax, 'YDir', 'normal');  clim(ax, o.CLim);  colormap(ax, parula);  box(ax, 'on');
        xlabel(ax, panels{k, 5});  title(ax, panels{k, 6});
        if k == 1, ylabel(ax, 'Buoy SST (°C)'); end
    end
    cb = colorbar(ax);  cb.Layout.Tile = 'east';  cb.Label.String = '\sigma_{buoy} (°C)';
    fontsize(f, 14, 'points');
    save_figure(f, o.OutDir, 'sigma_buoy_sources', o.Format);
end
