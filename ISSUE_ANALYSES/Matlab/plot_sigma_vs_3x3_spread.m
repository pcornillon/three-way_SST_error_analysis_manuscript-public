function R = plot_sigma_vs_3x3_spread(varargin)
%PLOT_SIGMA_VS_3X3_SPREAD  Three-way sigma by decile of the 3 x 3 L2eqa MODIS SST spread.
%
%   R = PLOT_SIGMA_VS_3X3_SPREAD(...) reads the post-clip table of MATCHUP_SOURCE(Generation),
%   computes for each matchup the spread of the 3 x 3 L2eqa MODIS neighbourhood -- the standard
%   deviation of its nine cell SSTs (l2eqa_modis_3x3, about 30 km across), the definition of
%   SIGMA_BUOY_SOURCES -- cuts the matchups into equal-count deciles of that spread, and solves
%   the three-way system in each. Error bars are bootstrap SDs redrawing whole orbits
%   (CLUSTER_BOOTSTRAP_SIGMA, Task #63). The figure plots sigma_AMSR-E, sigma_MODIS and
%   sigma_buoy against the median spread of each decile.
%
%   Appendix "Area-mismatch terms in the three-way solution" (LOG P812, 2026-11-09).
%
%   Options: 'Generation' ('pcmask1c'), 'NBins' (10), 'Bootstrap' (200), 'OutDir'
%   (ISSUE_ANALYSES/area_mismatch_terms/figures), 'Name' ('sigma_vs_3x3_spread'), 'Save' (true).
%   See also SIGMA_BUOY_SOURCES, CLUSTER_BOOTSTRAP_SIGMA.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('NBins', 10);
    p.addParameter('Bootstrap', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'area_mismatch_terms', 'figures'));
    p.addParameter('Name', 'sigma_vs_3x3_spread');
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_modis_3x3', 'orbit_number'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    orb = double(T.orbit_number);
    sp = cellfun(@(v) std(double(v), 'omitnan'), T.l2eqa_modis_3x3);
    ok = isfinite(sp) & isfinite(A) & isfinite(M) & isfinite(B);
    fprintf('generation %s: %d matchups, %d with a finite 3x3 spread\n', o.Generation, numel(sp), nnz(ok));

    q = quantile(sp(ok), linspace(0, 1, o.NBins + 1));  q(1) = q(1) - eps;  q(end) = q(end) + eps;
    k = discretize(sp, q);
    nb = o.NBins;  sig = nan(nb, 3);  sd = nan(nb, 3);  med = nan(nb, 1);  n = zeros(nb, 1);
    fprintf('spread quantile edges (degC): %s\n', sprintf('%.3f ', q));
    fprintf('%-13s %8s %7s | %-21s | %s\n', 'spread', 'N', 'median', 'sigma A  M  buoy', 'boot SD A M buoy');
    for b = 1:nb
        j = ok & k == b;  n(b) = nnz(j);  med(b) = median(sp(j));
        [s, sg] = cluster_bootstrap_sigma(A(j), M(j), B(j), orb(j), o.Bootstrap, 1);
        sig(b, :) = sg;  sd(b, :) = s;
        fprintf('%.3f-%.3f %8d %7.3f | %.3f %.3f %.3f | %.4f %.4f %.4f\n', q(b), q(b + 1), n(b), ...
            med(b), sg, s);
    end
    fprintf('range over deciles: A %.3f  M %.3f  buoy %.3f\n', range(sig));

    fh = figure('Color', 'w', 'Position', [80 80 560 400]);
    ax = axes(fh);  hold(ax, 'on');
    st = {'-o', '--s', ':^'};  cl = {[0.00 0.45 0.74], [0.85 0.33 0.10], [0.20 0.20 0.20]};
    h = gobjects(1, 3);
    for c = 1:3
        h(c) = errorbar(ax, med, sig(:, c), sd(:, c), st{c}, 'Color', cl{c}, ...
            'MarkerFaceColor', cl{c}, 'LineWidth', 1.6, 'MarkerSize', 5, 'CapSize', 4);
    end
    grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
    xlabel(ax, 'Spread of the 3\times3 L2eqa MODIS SST, decile median  [\circC]', 'FontSize', 11);
    ylabel(ax, 'σ̂  [\circC]', 'FontSize', 11);
    legend(ax, h, {'AMSR-E', 'MODIS', 'buoy'}, 'Location', 'northwest', 'Box', 'off');
    hold(ax, 'off');

    file = '';
    if o.Save
        if ~isfolder(o.OutDir), mkdir(o.OutDir); end
        file = fullfile(o.OutDir, [o.Name '.pdf']);
        exportgraphics(fh, file, 'ContentType', 'vector');
        fprintf('wrote %s\n', file);
    end
    R = struct('edges', q, 'median', med, 'N', n, 'sigma', sig, 'sd', sd, 'file', file, ...
        'generation', o.Generation);
end
