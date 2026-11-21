function plot_grouped_AB_maps(groups, varargin)
%PLOT_GROUPED_AB_MAPS  Side-by-side maps of AMSR-E - buoy stats, years COMBINED per group.
%
%   Like PLOT_ANNUAL_AB_MAPS, but each panel pools SEVERAL years to beat down the noise.
%   The per-year datasets store, per [across-track x along-track] bin, the running sums
%   sum<pair>, sumsq<pair> and count -- which are ADDITIVE across years -- so a group is
%   combined by summing them and recomputing:
%       mean = Ssum / Scount,   sigma = sqrt((Ssumsq - Ssum^2/Scount)/(Scount-1)).
%   This is the exact pooled statistic for the group's years (identical to binning all
%   their matchups together), not an average of annual maps. All panels share one colour
%   range so groups are directly comparable.
%
%   GROUPS is a CELL array of year vectors -- one cell per panel. For example
%       plot_grouped_AB_maps({2003:2005, 2008:2010})
%   draws two panels: 2003-2005 pooled, and 2008-2010 pooled. (A plain numeric vector is
%   treated as a single group.) NOTE: {2003:2005, 2008:2010} -- braces -- is required to
%   encode two groups; [2003:2005, 2008:2010] is just one 6-year vector.
%
%   Two display modes (per the request):
%     'Normalize' false  ...... plot the combined statistic AS IS.
%     'Normalize' true  ....... DIVIDE by the entire-period sigma (a ratio):
%                                 Stat 'std'  -> sigma_group / sigma_allyears  (~1)
%                                 Stat 'mean' -> mean_group  / sigma_allyears  (bias in
%                                                units of the overall noise).
%   Combined with 'Stat' this gives the four views. (Division, not subtraction -- the
%   previous script, PLOT_ANNUAL_AB_MAPS, does the subtraction/anomaly version.)
%
%   Data source: each year via matchup_orbit_position_map('Years', y) (cached in
%   ~/Dropbox/Data/MODIS_L2/three-way-analysis/). The entire-period sigma is
%   matchup_orbit_position_map('Years', RefYears) with RefYears = [] -> all years pooled.
%
%   Name/Value options:
%     'Stat'      'std'   'std' (per-bin standard deviation of A-B) or 'mean'.
%     'Normalize' false   Divide by the entire-period sigma (see above).
%     'Pair'      'AB'    'AB' | 'AM' | 'MB'  (default AMSR-E - buoy).
%     'RefYears'  []      Entire-period reference for 'Normalize' ([] = all years).
%     'MinCount'  20      Blank bins with fewer than this many matchups in the COMBINED
%                         group (combining raises counts, so more bins survive).
%     'ClipPct'   2       Colour-range percentile, shared across all panels.
%     ... 'ColBin','RowBin','File','Subset','NAcross','NAlong','Rebuild' ... -> forwarded
%         to matchup_orbit_position_map (must match how the caches were built).
%
%   Examples:
%     plot_grouped_AB_maps({2003:2005, 2008:2010});                       % pooled sigmas
%     plot_grouped_AB_maps({2003:2005, 2008:2010}, 'Normalize', true);    % sigma / sigma_all
%     plot_grouped_AB_maps({2003:2005, 2008:2010}, 'Stat', 'mean');       % pooled means
%     plot_grouped_AB_maps({2003:2005, 2008:2010}, 'Stat','mean','Normalize',true);
%
%   See also PLOT_ANNUAL_AB_MAPS, MATCHUP_ORBIT_POSITION_MAP, ANNUAL_ORBIT_POSITION_DATASETS.

    if isnumeric(groups), groups = {groups}; end
    if ~iscell(groups) || isempty(groups)
        error('plot_grouped_AB_maps:badGroups', ...
              'GROUPS must be a non-empty cell of year vectors, e.g. {2003:2005, 2008:2010}.');
    end

    p = inputParser;
    p.KeepUnmatched = true;
    p.addParameter('Stat',      'std', @(s) any(strcmpi(s, {'std', 'mean'})));
    p.addParameter('Normalize', false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Pair',      'AB',  @(s) any(strcmpi(s, {'AB', 'AM', 'MB'})));
    p.addParameter('RefYears',  [],    @isnumeric);
    p.addParameter('MinCount',  20,    @(x) isscalar(x) && x >= 0);
    p.addParameter('ClipPct',   2,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.parse(varargin{:});
    o    = p.Results;
    stat = lower(o.Stat);
    pair = upper(o.Pair);
    norm = logical(o.Normalize);
    pass = unmatched2args(p.Unmatched);

    pairLabel = struct('AB', 'AMSR-E - buoy', 'AM', 'AMSR-E - MODIS', 'MB', 'MODIS - buoy');
    plab = pairLabel.(pair);
    ng   = numel(groups);

    % ---- Load every unique year once (reuse cache / build if missing) ----
    uYears = unique([groups{:}]);
    cache  = containers.Map('KeyType', 'double', 'ValueType', 'any');
    for y = uYears(:)'
        fprintf('Loading year %d ...\n', y);
        cache(y) = matchup_orbit_position_map('Years', y, 'Plot', false, pass{:});
    end

    % ---- Combine each group, then form the map ---------------------------
    Cs   = cell(1, ng);
    maps = cell(1, ng);
    for g = 1:ng
        yrs  = groups{g}(:)';
        Slist = arrayfun(@(y) cache(y), yrs, 'UniformOutput', false);
        Cs{g}   = combine_group(Slist, pair);
        maps{g} = stat_map(Cs{g}, pair, stat, o.MinCount);
    end

    % ---- Entire-period sigma for normalization ---------------------------
    if norm
        if isempty(o.RefYears), refLabel = 'all years'; else, refLabel = mat2str(o.RefYears(:)'); end
        fprintf('Loading reference sigma (entire period: %s) ...\n', refLabel);
        Sref     = matchup_orbit_position_map('Years', o.RefYears, 'Plot', false, pass{:});
        refSigma = stat_map(Sref, pair, 'std', o.MinCount);   % always the sigma
        for g = 1:ng
            if ~isequal(size(maps{g}), size(refSigma))
                error('plot_grouped_AB_maps:sizeMismatch', ...
                      'Group %d grid differs from the reference grid (check ColBin/RowBin).', g);
            end
            r = maps{g} ./ refSigma;
            r(~(refSigma > 0)) = NaN;
            maps{g} = r;
        end
    end

    % ---- Shared colour range across all panels ---------------------------
    allv = cell2mat(cellfun(@(m) m(:), maps, 'UniformOutput', false));
    allv = allv(isfinite(allv(:)));
    if isempty(allv)
        error('plot_grouped_AB_maps:noData', 'No finite values to plot (raise MinCount?).');
    end
    phi = 100 - o.ClipPct;
    if strcmp(stat, 'std') && ~norm
        lo = pctl(allv, o.ClipPct);  hi = pctl(allv, phi);
        if ~(hi > lo), lo = min(allv);  hi = max(allv); end
        if ~(hi > lo), hi = lo + 1;    end
        lims = [lo hi];  cmap = parula(256);  sequential = true;
    else
        if norm && strcmp(stat, 'std'), center = 1; else, center = 0; end
        dm = pctl(abs(allv - center), phi);
        if ~isfinite(dm) || dm == 0, dm = max(abs(allv - center)); end
        if ~isfinite(dm) || dm == 0, dm = 1; end
        lims = center + [-dm dm];  cmap = diverging_map(256);  sequential = false;
    end

    % ---- Draw -------------------------------------------------------------
    Sax     = Cs{1};                     % geometry/labels (year-invariant)
    statTex = ternary(strcmp(stat, 'std'), '\sigma', 'mean');
    statWrd = ternary(strcmp(stat, 'std'), 'sigma', 'mean');
    figName = sprintf('%s %s, years combined%s', plab, statWrd, ternary(norm, ' (normalized)', ''));

    fig = figure('Name', figName, 'Color', 'w', ...
                 'Position', [40 60 min(2400, max(420, 250*ng + 140)) 760]);
    tl = tiledlayout(fig, 1, ng, 'Padding', 'compact', 'TileSpacing', 'compact');
    if norm && strcmp(stat, 'std')
        ttl = sprintf('%s: pooled %s / entire-period %s (%s)   [shared range %.2f-%.2f]', ...
                      plab, statTex, statTex, refLabel, lims(1), lims(2));
    elseif norm
        ttl = sprintf('%s: pooled %s / entire-period %s (%s)   [shared range \\pm%.3f]', ...
                      plab, statTex, '\sigma', refLabel, lims(2));
    elseif sequential
        ttl = sprintf('%s: pooled %s   [shared range %.3f-%.3f \\circC]', ...
                      plab, statTex, lims(1), lims(2));
    else
        ttl = sprintf('%s: pooled %s   [shared range \\pm%.3f \\circC]', plab, statTex, lims(2));
    end
    title(tl, ttl, 'Interpreter', 'tex');

    ax = gobjects(1, ng);
    for g = 1:ng
        ax(g) = nexttile(tl);
        F = maps{g};
        imagesc(ax(g), F', 'AlphaData', ~isnan(F'));
        set(ax(g), 'Color', [.85 .85 .85]);
        clim(ax(g), lims);  colormap(ax(g), cmap);
        title(ax(g), {group_label(groups{g}), sprintf('N = %s', commas(sum(Cs{g}.count(:))))});
        dress_axes(ax(g), Sax, g == 1);
    end
    cb = colorbar(ax(end));
    cb.Layout.Tile = 'east';
    if norm && strcmp(stat, 'std')
        cb.Label.String = '\sigma_{group} / \sigma_{all}';
    elseif norm
        cb.Label.String = 'mean / \sigma_{all}';
    else
        cb.Label.String = sprintf('%s  [\\circC]', statTex);
    end
    cb.Label.Interpreter = 'tex';
end

% ======================================================================
function C = combine_group(Slist, pair)
% Pool a group's years by summing the additive per-bin running sums, then recompute the
% mean. Geometry/latitude labels are taken from the first year (year-invariant, orbits
% are phase-aligned); only count/sum/sumsq/mean are combined.
    C   = Slist{1};
    sz  = size(Slist{1}.count);
    cnt = zeros(sz);  s1 = zeros(sz);  s2 = zeros(sz);
    for k = 1:numel(Slist)
        S = Slist{k};
        if ~isequal(size(S.count), sz)
            error('plot_grouped_AB_maps:gridMismatch', ...
                  'Years in a group have different grids (check ColBin/RowBin).');
        end
        cnt = cnt + S.count;
        s1  = s1  + S.(['sum'   pair]);
        s2  = s2  + S.(['sumsq' pair]);
    end
    C.count            = cnt;
    C.(['sum'   pair]) = s1;
    C.(['sumsq' pair]) = s2;
    m = s1 ./ cnt;  m(cnt == 0) = NaN;
    C.(['mean' pair]) = m;
end

% ======================================================================
function F = stat_map(S, pair, stat, minCount)
% Per-bin A-B statistic: 'mean' reads S.mean<pair>; 'std' is the within-bin std from the
% running sums. Bins with fewer than minCount matchups are blanked.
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
function s = group_label(years)
% Compact label for a group: contiguous runs as "a-b", singletons as "a", joined by ", ".
    y = sort(unique(years(:)'));
    parts = {};  i = 1;
    while i <= numel(y)
        j = i;
        while j < numel(y) && y(j+1) == y(j) + 1, j = j + 1; end
        if j > i, parts{end+1} = sprintf('%d-%d', y(i), y(j)); %#ok<AGROW>
        else,     parts{end+1} = sprintf('%d', y(i));          %#ok<AGROW>
        end
        i = j + 1;
    end
    s = strjoin(parts, ', ');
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
    f = fieldnames(u);
    args = cell(1, 2 * numel(f));
    for i = 1:numel(f)
        args{2*i - 1} = f{i};
        args{2*i}     = u.(f{i});
    end
end

% ======================================================================
function s = commas(n)
    s = regexprep(sprintf('%d', n), '(\d)(?=(\d{3})+$)', '$1,');
end

% ======================================================================
function v = pctl(x, p)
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
