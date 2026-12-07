function G = plot_sigma_sst_wind_map(varargin)
% PLOT_SIGMA_SST_WIND_MAP  Three-way sigma_AMSR-E as an image on a buoy-SST x AMSR-E-wind grid.
%
%   G = PLOT_SIGMA_SST_WIND_MAP() bins the filtered table by l2eqa_amsre_wind_speed and
%   buoy_sst, solves the three-way sigma in every bin with GROUPED_THREE_WAY, and draws
%   sigma_AMSR-E as a 2-D image; bins with fewer than 'MinN' matchups are blank (200, as
%   D81). A finer, single-picture version of SIGMA_SST_WIND_GRID (LOG P657). There is one
%   sigma per bin, not a distribution of per-matchup sigmas, so no median is taken.
%
%   'Instruments' (default 1) picks the sigmas drawn, one panel each: 1 AMSR-E, 2 MODIS,
%   3 buoy; [1 2] draws AMSR-E and MODIS side by side as sigma_sst_wind_map_amsre_modis (LOG P658).
%
%   'Title' (default true) false drops the one-panel title, for the manuscript (fig:sst_wind).
%   'Size' ([] = automatic) is the figure size in pixels and 'FontSize' (14) the type size; the
%   manuscript figure is drawn at [1500 520] and 18 so that, printed at the full page width,
%   the labels come out near the 9 pt of the captions (LOG P664). From LOG P665 it sits in the
%   text column instead, drawn at [1150 400] and 18; with more than one panel the wind-speed
%   label is shared and only panel (a) carries SST tick labels.
%
%   Options: 'Generation' ('pcmask5'), 'SSTEdges' (-2:2:32), 'WindEdges' (0:1:20),
%   'MinN' (200), 'Instruments' (1), 'Title' (true), 'CLim' ([0.2 0.5]), 'OutDir', 'Format' ('pdf').
%
%   Used by: ISSUE_ANALYSES/amsre_sigma_sst_vs_wind/.  See also SIGMA_SST_WIND_GRID.

    p = inputParser;
    p.addParameter('Generation', 'pcmask5');
    p.addParameter('SSTEdges', -2:2:32);
    p.addParameter('WindEdges', 0:1:20);
    p.addParameter('MinN', 200);
    p.addParameter('Instruments', 1);
    p.addParameter('Title', true);
    p.addParameter('Size', []);
    p.addParameter('FontSize', 14);
    p.addParameter('CLim', [0.2 0.5]);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_sigma_sst_vs_wind'));
    p.addParameter('Format', 'pdf');
    p.addParameter('Counts', false);   % true with three instruments: 2 x 2, panel (d) the matchup count of every occupied bin (LOG P1209)
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_amsre_wind_speed'});
    is = discretize(double(T.buoy_sst), o.SSTEdges);  iw = discretize(double(T.l2eqa_amsre_wind_speed), o.WindEdges);
    ns = numel(o.SSTEdges) - 1;  nw = numel(o.WindEdges) - 1;
    g = nan(size(is));  k = ~isnan(is) & ~isnan(iw);  g(k) = sub2ind([ns nw], is(k), iw(k));
    [sig, N] = grouped_three_way(T.l2eqa_amsre_sst, T.conv_modis_sst_cs, T.buoy_sst, g, ns * nw);
    sig(N < o.MinN, :) = NaN;
    G = struct('SSTEdges', o.SSTEdges, 'WindEdges', o.WindEdges, 'N', reshape(N, ns, nw), ...
               'sigA', reshape(sig(:, 1), ns, nw), 'sig', reshape(sig, ns, nw, 3));
    fprintf('%s: %d matchups binned, %d bins with N >= %d (%d matchups)\n', o.Generation, ...
        sum(N), nnz(N >= o.MinN), o.MinN, sum(N(N >= o.MinN)));

    ni = numel(o.Instruments);  names = {'AMSR-E', 'MODIS', 'buoy'};
    sc = (o.SSTEdges(1:end - 1) + o.SSTEdges(2:end)) / 2;  wc = (o.WindEdges(1:end - 1) + o.WindEdges(2:end)) / 2;
    if o.Counts && ni == 3
        % 2 x 2 with counts (LOG P1209): every panel has its own colour bar, so the four stay the same size
        sz = o.Size;  if isempty(sz), sz = [1150 950]; end
        f = figure('Visible', 'off', 'Position', [50 50 sz]);
        tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');
        for j = 1:4
            ax = nexttile(tl);
            if j <= 3
                Z = G.sig(:, :, o.Instruments(j));  imagesc(ax, wc, sc, Z, 'AlphaData', ~isnan(Z));  clim(ax, o.CLim);
                cb = colorbar(ax);  cb.Label.String = 'σ̂ (K)';
                title(ax, sprintf('(%c) σ̂_{%s}', 'a' + j - 1, names{o.Instruments(j)}));
            else
                Z = log10(G.N);  Z(G.N == 0) = NaN;  imagesc(ax, wc, sc, Z, 'AlphaData', ~isnan(Z));
                clim(ax, [0 ceil(max(Z(:)))]);  cb = colorbar(ax);  cb.Label.String = 'log_{10} N';
                title(ax, '(d) N matchups');
                fprintf('panel d: %d occupied bins, N from %d to %d; %d below MinN = %d\n', nnz(G.N), ...
                    min(G.N(G.N > 0)), max(G.N(:)), nnz(G.N > 0 & G.N < o.MinN), o.MinN);
            end
            set(ax, 'YDir', 'normal');  colormap(ax, parula);  box(ax, 'on');
            if mod(j, 2) == 1, ylabel(ax, 'Buoy SST (°C)'); else, ax.YTickLabel = {}; end
            if j >= 3, xlabel(ax, 'AMSR-E wind speed (m s^{-1})'); else, ax.XTickLabel = {}; end
        end
        fontsize(f, o.FontSize, 'points');
        save_figure(f, o.OutDir, 'sigma_sst_wind_map_counts', o.Format);
        return
    end
    sz = o.Size;  if isempty(sz), sz = [900 + 700 * (ni - 1) 650]; end
    f = figure('Visible', 'off', 'Position', [50 50 sz]);
    tl = tiledlayout(f, 1, ni, 'TileSpacing', 'compact');
    for j = 1:ni
        q = o.Instruments(j);  Z = G.sig(:, :, q);  ax = nexttile(tl);
        imagesc(ax, wc, sc, Z, 'AlphaData', ~isnan(Z));
        set(ax, 'YDir', 'normal');  clim(ax, o.CLim);  colormap(ax, parula);  box(ax, 'on');
        if ni == 1, xlabel(ax, 'AMSR-E wind speed (m s^{-1})'); end
        if j == 1, ylabel(ax, 'Buoy SST (°C)'); else, ax.YTickLabel = {}; end   % shared axes, LOG P665
        if ni == 1 && o.Title
            title(ax, sprintf('Three-way σ̂_{%s}, %g K \\times %g m s^{-1} bins, N \\geq %d', ...
                names{q}, diff(o.SSTEdges(1:2)), diff(o.WindEdges(1:2)), o.MinN));
        elseif ni > 1
            title(ax, sprintf('(%c) σ̂_{%s}', 'a' + j - 1, names{q}));
        end
    end
    if ni > 1, xlabel(tl, 'AMSR-E wind speed (m s^{-1})'); end
    cb = colorbar(ax);  cb.Layout.Tile = 'east';  cb.Label.String = 'σ̂ (K)';
    if ni == 1, cb.Label.String = sprintf('σ̂_{%s} (K)', names{o.Instruments}); end
    fontsize(f, o.FontSize, 'points');
    if ni == 1 && o.Instruments == 1
        save_figure(f, o.OutDir, 'sigma_amsre_sst_wind_map', o.Format);
    else
        save_figure(f, o.OutDir, ['sigma_sst_wind_map_' strrep(strjoin(lower(names(o.Instruments)), '_'), '-', '')], o.Format);
    end
end
