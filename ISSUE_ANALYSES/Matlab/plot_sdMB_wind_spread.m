function R = plot_sdMB_wind_spread(varargin)
%PLOT_SDMB_WIND_SPREAD  sd(MODIS - buoy) on a wind-speed x 3x3-spread grid.
%
%   R = PLOT_SDMB_WIND_SPREAD(...) reads the post-clip (headline) table of
%   MATCHUP_SOURCE(Generation), day and night pooled, and bins the matchups by AMSR-E RSS wind
%   speed (horizontal axis) and by the spread of the 3 x 3 L2eqa MODIS neighbourhood -- the
%   standard deviation of its nine cell SSTs, as in PLOT_SIGMA_VS_3X3_SPREAD (vertical axis).
%   Each bin is coloured by the standard deviation of convolved MODIS minus buoy, sd(M-B).
%   Bins with fewer than MinN matchups are left blank.
%
%   Question (LOG P849, 2026-11-10): sd(M-B) falls with wind only poleward of 40 deg
%   (Task #58). Does that fall survive at fixed 3x3 spread, or is it the spread that falls?
%
%   Options: 'Generation' ('pcmask1c'), 'WindEdges' (0:1:20), 'SpreadEdges' (0:0.025:0.6),
%   'MinN' (200), 'OutDir' (ISSUE_ANALYSES/modis_sigma_vs_wind), 'Name'
%   ('sdMB_wind_spread'), 'Save' (true).
%   See also PLOT_SIGMA_VS_3X3_SPREAD, MODIS_SIGMA_VS_WIND.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('WindEdges', 0:1:20);
    p.addParameter('SpreadEdges', 0:0.025:0.6);
    p.addParameter('MinN', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'modis_sigma_vs_wind'));
    p.addParameter('Name', 'sdMB_wind_spread');
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'conv_modis_sst_cs', ...
        'l2eqa_modis_3x3', 'l2eqa_amsre_wind_speed'});
    M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    W = double(T.l2eqa_amsre_wind_speed);
    sp = cellfun(@(v) std(double(v), 'omitnan'), T.l2eqa_modis_3x3);
    d = M - B;
    ok = isfinite(d) & isfinite(W) & isfinite(sp);
    fprintf('generation %s: %d matchups, %d with finite M-B, wind and 3x3 spread\n', ...
        o.Generation, numel(d), nnz(ok));
    fprintf('outside the grid: wind %d, spread %d\n', ...
        nnz(ok & (W < o.WindEdges(1) | W >= o.WindEdges(end))), ...
        nnz(ok & (sp < o.SpreadEdges(1) | sp >= o.SpreadEdges(end))));
    fprintf('overall sd(M-B) = %.3f degC\n', std(d(ok)));

    iw = discretize(W, o.WindEdges);  is = discretize(sp, o.SpreadEdges);
    g = ok & isfinite(iw) & isfinite(is);
    nw = numel(o.WindEdges) - 1;  ns = numel(o.SpreadEdges) - 1;
    N = accumarray([is(g) iw(g)], 1, [ns nw]);
    SD = accumarray([is(g) iw(g)], d(g), [ns nw], @std, NaN);
    SD(N < o.MinN) = NaN;
    fprintf('%d of %d bins have N >= %d; they hold %d matchups\n', nnz(N >= o.MinN), ...
        ns * nw, o.MinN, sum(N(N >= o.MinN)));

    % Marginals: median spread and sd(M-B) per wind bin, all spreads pooled.
    fprintf('\n%-8s %8s %13s %9s\n', 'wind', 'N', 'median spread', 'sd(M-B)');
    for k = 1:nw
        j = g & iw == k;
        if nnz(j) >= o.MinN
            fprintf('%2g-%-5g %8d %13.3f %9.3f\n', o.WindEdges(k), o.WindEdges(k + 1), ...
                nnz(j), median(sp(j)), std(d(j)));
        end
    end

    fh = figure('Color', 'w', 'Position', [80 80 680 440]);
    ax = axes(fh);
    wc = o.WindEdges;  sc = o.SpreadEdges;
    Z = nan(ns + 1, nw + 1);  Z(1:ns, 1:nw) = SD;      % pcolor drops the last row/column
    pcolor(ax, wc, sc, Z);  shading(ax, 'flat');
    colormap(ax, parula(256));  cb = colorbar(ax);
    cb.Label.String = 'sd(MODIS - buoy)  [\circC]';  cb.Label.FontSize = 11;
    cv = SD(isfinite(SD));
    if ~isempty(cv), clim(ax, prctile(cv, [2 98])); end
    box(ax, 'on');  set(ax, 'FontSize', 10, 'Layer', 'top');
    xlabel(ax, 'AMSR-E wind speed  [m s^{-1}]', 'FontSize', 11);
    ylabel(ax, 'Spread of the 3\times3 L2eqa MODIS SST  [\circC]', 'FontSize', 11);
    title(ax, sprintf('All matchups, day and night, bins with N \\geq %d', o.MinN), ...
        'FontWeight', 'normal', 'FontSize', 10);

    file = '';
    if o.Save
        if ~isfolder(o.OutDir), mkdir(o.OutDir); end
        file = fullfile(o.OutDir, [o.Name '.pdf']);
        exportgraphics(fh, file, 'ContentType', 'vector');
        fprintf('wrote %s\n', file);
    end
    R = struct('N', N, 'sd', SD, 'windEdges', o.WindEdges, 'spreadEdges', o.SpreadEdges, ...
        'file', file, 'generation', o.Generation);
end
