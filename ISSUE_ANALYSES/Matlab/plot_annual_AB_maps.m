function plot_annual_AB_maps(years, varargin)
%PLOT_ANNUAL_AB_MAPS  Side-by-side per-year maps of the AMSR-E - buoy statistics.
%
%   Plots, one image per year, the [across-track x along-track] binned map of an
%   AMSR-E - buoy (A - B) statistic from the per-year orbit-position datasets
%   (matchup_orbit_position_map, filtered matchups). ALL panels share one colour range,
%   so the years are directly comparable.
%
%   The four requested views are the Stat x Anomaly combinations:
%     1) sigma per year ....................... 'Stat','std'                (default)
%     2) sigma - entire-period sigma .......... 'Stat','std',  'Anomaly',true
%     3) mean  per year ....................... 'Stat','mean'
%     4) mean  - entire-period mean ........... 'Stat','mean', 'Anomaly',true
%
%   YEARS is a vector: 2003:2010 draws 8 panels, 2004:2007 draws 4.
%
%   Data source: each year is obtained via matchup_orbit_position_map('Years', y), i.e.
%   its cached dataset in ~/Dropbox/Data/MODIS_L2/three-way-analysis/ is reloaded if
%   present (built otherwise). The "entire period" reference for the anomaly views is
%   matchup_orbit_position_map('Years', RefYears) with RefYears = [] -> ALL years pooled
%   (the *_allyr_* cache): the per-bin std / mean over the whole record, not an average
%   of the annual maps. Pass 'RefYears' to reference a different span.
%
%   Name/Value options:
%     'Stat'     'std'    'std' (per-bin standard deviation of A-B) or 'mean'.
%     'Anomaly'  false    Subtract the entire-period (RefYears) map from each year.
%     'Pair'     'AB'     'AB' | 'AM' | 'MB'  (default AMSR-E - buoy, as requested).
%     'RefYears' []       Reference period for 'Anomaly' ([] = all years / entire period).
%     'MinCount' 20       Blank bins with fewer matchups (in each year and the reference).
%     'ClipPct'  2        Colour-range percentile, shared across all panels.
%     ... 'ColBin','RowBin','File','Subset','NAcross','NAlong','Rebuild' ... are passed
%         through to matchup_orbit_position_map (must match how the caches were built).
%
%   Examples:
%     plot_annual_AB_maps(2003:2010);                                 % (1) sigmas
%     plot_annual_AB_maps(2003:2010, 'Anomaly', true);               % (2) sigma anomalies
%     plot_annual_AB_maps(2003:2010, 'Stat', 'mean');                % (3) means
%     plot_annual_AB_maps(2003:2010, 'Stat', 'mean', 'Anomaly', true);% (4) mean anomalies
%
%   See also MATCHUP_ORBIT_POSITION_MAP, ANNUAL_ORBIT_POSITION_DATASETS.

    p = inputParser;
    p.KeepUnmatched = true;                       % forward extra opts to the mapper
    p.addRequired('years', @(v) isnumeric(v) && ~isempty(v));
    p.addParameter('Stat',     'std', @(s) any(strcmpi(s, {'std', 'mean'})));
    p.addParameter('Anomaly',  false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Pair',     'AB',  @(s) any(strcmpi(s, {'AB', 'AM', 'MB'})));
    p.addParameter('RefYears', [],    @isnumeric);
    p.addParameter('MinCount', 20,    @(x) isscalar(x) && x >= 0);
    p.addParameter('ClipPct',  2,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.parse(years, varargin{:});
    o     = p.Results;
    years = o.years(:)';
    stat  = lower(o.Stat);
    pair  = upper(o.Pair);
    anom  = logical(o.Anomaly);
    pass  = unmatched2args(p.Unmatched);

    pairLabel = struct('AB', 'AMSR-E - buoy', 'AM', 'AMSR-E - MODIS', 'MB', 'MODIS - buoy');
    plab = pairLabel.(pair);

    % ---- Load each year's dataset (reuse cache / build if missing) --------
    ny   = numel(years);
    Ys   = cell(1, ny);
    maps = cell(1, ny);
    for i = 1:ny
        fprintf('Loading year %d ...\n', years(i));
        Ys{i}   = matchup_orbit_position_map('Years', years(i), 'Plot', false, pass{:});
        maps{i} = stat_map(Ys{i}, pair, stat, o.MinCount);
    end

    % ---- Entire-period reference for the anomaly views -------------------
    refLabel = '';
    if anom
        if isempty(o.RefYears), refLabel = 'all years'; else, refLabel = mat2str(o.RefYears(:)'); end
        fprintf('Loading reference (entire period: %s) ...\n', refLabel);
        Sref   = matchup_orbit_position_map('Years', o.RefYears, 'Plot', false, pass{:});
        refMap = stat_map(Sref, pair, stat, o.MinCount);
        for i = 1:ny
            if ~isequal(size(maps{i}), size(refMap))
                error('plot_annual_AB_maps:sizeMismatch', ...
                      'Year %d grid differs from the reference grid (check ColBin/RowBin).', ...
                      years(i));
            end
            maps{i} = maps{i} - refMap;
        end
    end

    % ---- Shared colour range across all panels ---------------------------
    allv = cell2mat(cellfun(@(m) m(:), maps, 'UniformOutput', false));
    allv = allv(isfinite(allv(:)));
    if isempty(allv)
        error('plot_annual_AB_maps:noData', 'No finite values to plot (raise MinCount?).');
    end
    phi = 100 - o.ClipPct;
    if strcmp(stat, 'std') && ~anom
        lo = pctl(allv, o.ClipPct);  hi = pctl(allv, phi);
        if ~(hi > lo), lo = min(allv); hi = max(allv); end
        if ~(hi > lo), hi = lo + 1; end
        lims = [lo hi];  cmap = parula(256);  diverging = false;
    else
        dm = pctl(abs(allv), phi);
        if ~isfinite(dm) || dm == 0, dm = max(abs(allv)); end
        if ~isfinite(dm) || dm == 0, dm = 1; end
        lims = [-dm dm];  cmap = diverging_map(256);  diverging = true;
    end

    % ---- Draw -------------------------------------------------------------
    Sax     = Ys{1};                     % geometry/labels from year 1 (all years identical)
    statTex = ternary(strcmp(stat, 'std'), '\sigma', 'mean');
    statWrd = ternary(strcmp(stat, 'std'), 'sigma', 'mean');
    figName = sprintf('%s %s per year%s', plab, statWrd, ternary(anom, ' (anomaly)', ''));

    fig = figure('Name', figName, 'Color', 'w', ...
                 'Position', [40 60 min(2400, max(360, 210*ny + 120)) 760]);
    tl = tiledlayout(fig, 1, ny, 'Padding', 'compact', 'TileSpacing', 'compact');
    if anom
        ttl = sprintf('%s: per-year %s minus the entire-period %s (%s)   [shared range \\pm%.3f \\circC]', ...
                      plab, statTex, statTex, refLabel, lims(2));
    elseif diverging
        ttl = sprintf('%s: per-year %s   [shared range \\pm%.3f \\circC]', plab, statTex, lims(2));
    else
        ttl = sprintf('%s: per-year %s   [shared range %.3f-%.3f \\circC]', ...
                      plab, statTex, lims(1), lims(2));
    end
    title(tl, ttl, 'Interpreter', 'tex');

    ax = gobjects(1, ny);
    for i = 1:ny
        ax(i) = nexttile(tl);
        F = maps{i};
        imagesc(ax(i), F', 'AlphaData', ~isnan(F'));
        set(ax(i), 'Color', [.85 .85 .85]);
        clim(ax(i), lims);  colormap(ax(i), cmap);
        title(ax(i), sprintf('%d', years(i)));
        dress_axes(ax(i), Sax, i == 1);
    end
    cb = colorbar(ax(end));
    cb.Layout.Tile = 'east';
    cb.Label.String = sprintf('%s%s  [\\circC]', ternary(anom, '\Delta', ''), statTex);
    cb.Label.Interpreter = 'tex';
end

% ======================================================================
function F = stat_map(S, pair, stat, minCount)
% Per-bin A-B statistic map: 'mean' reads S.mean<pair>; 'std' is the within-bin std
% from the cached running sums (works for any cache built by matchup_orbit_position_map).
% Bins with fewer than minCount matchups are blanked.
    c = S.count;
    if strcmp(stat, 'mean')
        F = S.(['mean' pair]);
    else
        s1 = S.(['sum'   pair]);
        s2 = S.(['sumsq' pair]);
        v  = (s2 - s1.^2 ./ max(c, 1)) ./ max(c - 1, 1);
        v(c < 2) = NaN;
        F = sqrt(max(v, 0));
    end
    F(c < minCount) = NaN;
end

% ======================================================================
function dress_axes(ax, S, withY)
% Latitude y-axis (along-track), across-track pixel x-axis, nadir + equator overlays.
% Only the leftmost panel carries the latitude tick labels and y-label.
    m   = S.meta;
    nRB = m.nRowBins;
    xlabel(ax, 'across-track pixel');

    xt = unique(round(linspace(1, m.nColBins, 3)));
    set(ax, 'XTick', xt, 'XTickLabel', ...
        arrayfun(@(i) sprintf('%.0f', (i - 0.5) * m.colBin - 0.5), xt, 'UniformOutput', false));

    lat = S.nadirLat;
    if any(isfinite(lat))
        ti = unique(round(linspace(1, nRB, 7)));
        set(ax, 'YTick', ti);
        if withY
            set(ax, 'YTickLabel', ...
                arrayfun(@(k) lat_str(lat(min(k, numel(lat)))), ti, 'UniformOutput', false));
            ylabel(ax, 'near-nadir latitude');
        else
            set(ax, 'YTickLabel', []);
        end
    end

    hold(ax, 'on');
    nadirBin = m.nadirPix / m.colBin + 0.5;
    plot(ax, [nadirBin nadirBin], [0.5 nRB + 0.5], 'k-', 'LineWidth', 1.0);
    if any(isfinite(S.meanLat(:)))
        contour(ax, S.meanLat', [0 0], 'LineColor', 'm', 'LineWidth', 1.0);
    end
    hold(ax, 'off');
    ylim(ax, [0.5 nRB + 0.5]);
end

% ======================================================================
function s = lat_str(x)
    if ~isfinite(x), s = ''; return; end
    if x >= 0, s = sprintf('%.0f\\circN', x); else, s = sprintf('%.0f\\circS', -x); end
end

% ======================================================================
function args = unmatched2args(u)
% Convert an inputParser Unmatched struct into a {name, value, ...} cell for forwarding.
    f = fieldnames(u);
    args = cell(1, 2 * numel(f));
    for i = 1:numel(f)
        args{2*i - 1} = f{i};
        args{2*i}     = u.(f{i});
    end
end

% ======================================================================
function v = pctl(x, p)
% Percentile p of x (NaNs ignored), no toolbox dependency.
    x = sort(x(~isnan(x(:))));
    n = numel(x);
    if n == 0, v = NaN; return; end
    if n == 1, v = x; return; end
    pos = ((1:n) - 0.5) / n * 100;
    v = interp1(pos, x, p, 'linear');
    if p <= pos(1),   v = x(1);   end
    if p >= pos(end), v = x(end); end
end

% ======================================================================
function cmap = diverging_map(m)
% Simple blue-white-red diverging colormap (no toolbox dependency).
    if nargin < 1, m = 256; end
    half = floor(m/2);
    up   = linspace(0, 1, half)';
    down = linspace(1, 0, m - half)';
    cmap = [[up, up, ones(half,1)]; [ones(m-half,1), down, down]];
end

% ======================================================================
function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
