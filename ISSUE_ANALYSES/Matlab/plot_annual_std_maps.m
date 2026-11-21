function ST = plot_annual_std_maps(varargin)
% PLOT_ANNUAL_STD_MAPS  Per-bin standard-deviation maps of the three SST
%                       differences by year, one 3x3 plot per pair.
%
%   Reads the annual orbit-position statistic files
%       ~/Dropbox/Data/MODIS_L2/three-way-analysis/matchups_filtered_orbitpos_all_YYYY_c8_r64.mat
%   for YYYY = 2003 ... 2010 (produced by MATCHUP_ORBIT_POSITION_MAP with 'Years' set
%   to each year). Each file holds a struct S whose binned accumulators over the
%   [across-track x along-track] orbit grid are, per difference pair P in {AM,AB,MB},
%
%       S.sumP    = sum over the matchups in each bin of  d          (P = A-M, A-B, M-B)
%       S.sumsqP  = sum over the matchups in each bin of  d^2
%       S.count   = number of matchups in each bin
%
%   From these the per-bin standard deviation is recovered without re-reading the
%   matchups:
%
%       std = sqrt( (sumsq - sum^2 / count) / (count - 1) ),   count >= 2
%
%   (NaN where count < 2). This is the scatter of the difference WITHIN each
%   across-track x along-track cell -- how noisy A-M / A-B / M-B is at that place in
%   the orbit -- as opposed to the bin MEAN that MATCHUP_ORBIT_POSITION_MAP maps.
%
%   Output: four figures, each a 3x3 grid. The first eight frames are the eight years
%   2003 ... 2010; the ninth (lower-right) frame is the WHOLE eight-year period,
%   obtained by first summing the per-bin sums, sums-of-squares and counts across all
%   eight years and only THEN forming the standard deviation from those pooled sums
%   (not by averaging the eight annual std maps):
%       figure 1: std(A-M) = std(AMSR-E - MODIS)
%       figure 2: std(A-B) = std(AMSR-E - buoy)
%       figure 3: std(M-B) = std(MODIS  - buoy)
%       figure 4: count    = number of matchups contributing to each frame
%   Within each std figure the nine frames share one colour scale so the years are
%   directly comparable. In the count figure the eight annual frames share a scale and
%   the pooled frame (an 8-year total, ~8x larger) is shown on its own scale. Three
%   ADDITIONAL single-panel figures show just the entire-period (pooled) sigma for
%   A-M, A-B and M-B on their own, at full size.
%
%   Presentation matches Task #5/#6: along-track VERTICAL (labelled by near-nadir
%   latitude), across-track horizontal, each panel overlaid with the nadir column
%   (black) and the equator (magenta, the latitude == 0 contour, tilted by the orbit
%   inclination and appearing twice -- ascending and descending). The pooled frame's
%   latitude overlay is reconstructed by count-weighting the annual latitude fields.
%
%   The script also prints, per year and for the pooled period, the pooled (grand)
%   standard deviation over all matchups -- computed from the same sums.
%
%   Name/Value options:
%     'DataDir'  <default>  Folder holding the annual .mat files.
%     'Years'    2003:2010  Years / frame order (first eight frames of each 3x3 grid).
%     'Pattern'  'matchups_filtered_orbitpos_all_%d_c8_r64.mat'  sprintf template; the
%                %d is filled with the year.
%     'MinCount' 10   Bins with fewer matchups are blanked in the std maps (a std from
%                     a handful of points is too noisy to map); still counted in the
%                     printed pooled std and in the count figure.
%     'ClipPct'  2    Colour-range percentile: shared scale spans the
%                     [ClipPct,100-ClipPct] percentiles of the pooled maps.
%     'Colormap' 'jet'  Colormap for EVERY figure (a colormap name, or an Nx3 matrix).
%     'Range'    {}     Per-pair colour limits, {[lo hi]_AM, [lo hi]_AB, [lo hi]_MB};
%                       an empty or missing entry falls back to the ClipPct auto scale,
%                       e.g. {[0.2 0.7], [0 1], []}. A pair's range applies to BOTH its
%                       3x3 by-year figure and its entire-period single plot. (The count
%                       figure is unaffected by Range.)
%     'Save'     false  If true, save each figure as a PDF into DataDir.
%
%   Returns a struct ST with, per pair, the 3-D stack std(:,:,frame) (frame 9 = pooled)
%   and the pooled-per-frame grand std, plus the frame labels and colour limits.
%
%   Examples:
%     plot_annual_std_maps;
%     plot_annual_std_maps('MinCount', 25);
%     ST = plot_annual_std_maps('Save', true);
%
%   See also MATCHUP_ORBIT_POSITION_MAP, PLOT_SEASONAL_STD_MAPS.

    defDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');

    p = inputParser;
    p.addParameter('DataDir',  defDir, @ischar);
    p.addParameter('Years',    2003:2010, @(x) isnumeric(x) && ~isempty(x));
    p.addParameter('Pattern',  'matchups_filtered_orbitpos_all_%d_c8_r64.mat', @ischar);
    p.addParameter('MinCount', 10,    @(x) isscalar(x) && x >= 0);
    p.addParameter('ClipPct',  2,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.addParameter('Colormap', 'jet', @(c) ischar(c) || isstring(c) || (isnumeric(c) && size(c,2) == 3));
    p.addParameter('Range',    {},    @(c) isempty(c) || iscell(c));
    p.addParameter('Save',     false, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;

    yrs   = opt.Years(:)';
    nY    = numel(yrs);
    nF    = nY + 1;                       % + the pooled frame
    pooledLabel = sprintf('%d-%d', yrs(1), yrs(end));
    frameLbl = [arrayfun(@(y) sprintf('%d', y), yrs, 'UniformOutput', false), {pooledLabel}];

    pairs = {'AM', 'AB', 'MB'};
    plab  = {'AMSR-E - MODIS', 'AMSR-E - buoy', 'MODIS - buoy'};

    % ---- Load the annual files -------------------------------------------
    Sall = cell(1, nY);
    for i = 1:nY
        f = fullfile(opt.DataDir, sprintf(opt.Pattern, yrs(i)));
        if ~isfile(f)
            error('plot_annual_std_maps:missing', 'Annual file not found: %s', f);
        end
        L = load(f);
        if ~isfield(L, 'S')
            error('plot_annual_std_maps:noS', 'File %s has no variable S.', f);
        end
        Sall{i} = L.S;
        fprintf('Loaded %d : %s\n', yrs(i), f);
    end

    % ---- Pooled (8-year) accumulators, summed BEFORE forming the std ------
    countAll = zeros(size(Sall{1}.count));
    sumP  = struct(); sumsqP = struct();
    for k = 1:numel(pairs)
        sumP.(pairs{k})   = zeros(size(countAll));
        sumsqP.(pairs{k}) = zeros(size(countAll));
    end
    latW = zeros(size(countAll));         % count-weighted meanLat accumulator
    nadirW = zeros(size(Sall{1}.nadirLat(:)'));   % rowCount-weighted nadirLat accumulator
    rowW   = zeros(size(nadirW));
    for i = 1:nY
        S = Sall{i};
        countAll = countAll + S.count;
        for k = 1:numel(pairs)
            sumP.(pairs{k})   = sumP.(pairs{k})   + S.(['sum'   pairs{k}]);
            sumsqP.(pairs{k}) = sumsqP.(pairs{k}) + S.(['sumsq' pairs{k}]);
        end
        latC = S.meanLat .* S.count;  latC(~isfinite(latC)) = 0;
        latW = latW + latC;
        if isfield(S, 'nadirLat') && isfield(S, 'rowCount')
            nl = S.nadirLat(:)';  rc = S.rowCount(:)';
            good = isfinite(nl) & isfinite(rc);
            nadirW(good) = nadirW(good) + nl(good) .* rc(good);
            rowW(good)   = rowW(good)   + rc(good);
        end
    end

    % Synthetic geometry struct for the pooled frame (overlays + labels).
    Spool = struct();
    Spool.count   = countAll;
    Spool.meanLat = latW ./ countAll;  Spool.meanLat(countAll == 0) = NaN;
    nadirLat = nadirW ./ max(rowW, eps);  nadirLat(rowW == 0) = NaN;
    Spool.nadirLat = nadirLat(:);
    Spool.meta = Sall{1}.meta;            % geometry (colBin, nadirPix) is fixed across years

    % ---- Per-bin std for every pair: 8 annual frames + pooled ------------
    ST = struct('frames', {frameLbl});
    for k = 1:numel(pairs)
        pr  = pairs{k};
        stk = nan([size(countAll), nF]);
        pooled = nan(1, nF);
        for i = 1:nY
            S = Sall{i};
            stk(:, :, i) = bin_std(S.(['sum' pr]), S.(['sumsq' pr]), S.count);
            pooled(i)    = grand_std(S.(['sum' pr]), S.(['sumsq' pr]), S.count);
        end
        stk(:, :, nF) = bin_std(sumP.(pr), sumsqP.(pr), countAll);
        pooled(nF)    = grand_std(sumP.(pr), sumsqP.(pr), countAll);
        ST.(['std' pr])    = stk;
        ST.(['pooled' pr]) = pooled;
    end

    % ---- Print the pooled (grand) std table ------------------------------
    fprintf('\nPooled (grand) standard deviation over all matchups per frame [degC]:\n');
    fprintf('%-10s %10s %10s %10s %10s\n', 'frame', 'N', 'std(A-M)', 'std(A-B)', 'std(M-B)');
    for i = 1:nY
        fprintf('%-10s %10d %10.4f %10.4f %10.4f\n', frameLbl{i}, ...
                round(sum(Sall{i}.count(:))), ST.pooledAM(i), ST.pooledAB(i), ST.pooledMB(i));
    end
    fprintf('%-10s %10d %10.4f %10.4f %10.4f\n', frameLbl{nF}, ...
            round(sum(countAll(:))), ST.pooledAM(nF), ST.pooledAB(nF), ST.pooledMB(nF));
    fprintf('\n');

    % Geometry structs for every frame (annual frames use their own S; pooled uses Spool).
    geoms = [Sall, {Spool}];

    % Resolve the colour map once (name or Nx3 matrix; default jet).
    cmap = resolve_cmap(opt.Colormap);

    % ---- One 3x3 std figure per pair (+ an entire-period single plot) ----
    ST.clim = struct();
    for k = 1:numel(pairs)
        pr  = pairs{k};
        stk = ST.(['std' pr]);

        maps = cell(1, nF);
        for i = 1:nF
            F = stk(:, :, i);
            F(geoms{i}.count < opt.MinCount) = NaN;   % blank sparse bins for display
            maps{i} = F;
        end

        % Shared colour scale across the nine frames ('Range' overrides).
        [lo, hi] = pick_range(opt.Range, k, cat(3, maps{:}), opt.ClipPct);
        ST.clim.(pr) = [lo hi];

        % Two-line titles: bold pair on line 1, frame + N on line 2.
        titles = arrayfun(@(i) {['\bf ' plab{k}], sprintf('%s   (N = %s)', frameLbl{i}, ...
                          addcomma(round(sum(geoms{i}.count(:)))))}, 1:nF, ...
                          'UniformOutput', false);
        superT = sprintf(['Per-bin standard deviation of %s by orbit position   ' ...
                          '\n (shared scale %.3f-%.3f \\circC; bins < %d matchups blanked; ' ...
                          'lower-right = %s pooled). Lines: nadir (black), equator (magenta).'], ...
                         plab{k}, lo, hi, opt.MinCount, pooledLabel);
        fig = grid_figure(sprintf('std(%s) by year', plab{k}), maps, geoms, titles, ...
                          superT, cmap, repmat([lo hi], nF, 1));
        if opt.Save
            outPdf = fullfile(opt.DataDir, sprintf('annual_std_%s.pdf', pr));
            exportgraphics(fig, outPdf, 'ContentType', 'vector');
            fprintf('Saved %s\n', outPdf);
        end

        % Separate single plot of the entire-period (pooled) sigma for this pair.
        ptitle = {['\bf ' plab{k}], sprintf('entire period %s   (N = %s)', ...
                  pooledLabel, addcomma(round(sum(countAll(:)))))};
        superP = sprintf(['Per-bin standard deviation of %s, entire period %s   ' ...
                          '\n (scale %.3f-%.3f \\circC; bins < %d matchups blanked). ' ...
                          'Lines: nadir (black), equator (magenta).'], ...
                         plab{k}, pooledLabel, lo, hi, opt.MinCount);
        figP = grid_figure(sprintf('std(%s) entire period', plab{k}), maps(nF), ...
                           geoms(nF), {ptitle}, superP, cmap, [lo hi]);
        if opt.Save
            outPdf = fullfile(opt.DataDir, sprintf('period_std_%s.pdf', pr));
            exportgraphics(figP, outPdf, 'ContentType', 'vector');
            fprintf('Saved %s\n', outPdf);
        end
    end

    % ---- Count figure: matchups contributing to each frame ---------------
    cmaps = [cellfun(@(S) blank_zero(S.count), Sall, 'UniformOutput', false), ...
             {blank_zero(countAll)}];
    annual = cat(3, cmaps{1:nY});
    aHi = pctl(annual, 100 - opt.ClipPct);   if ~isfinite(aHi) || aHi <= 0, aHi = max(annual(:)); end
    cHi = pctl(cmaps{nF}, 100 - opt.ClipPct); if ~isfinite(cHi) || cHi <= 0, cHi = max(cmaps{nF}(:)); end
    clims = [repmat([0 aHi], nY, 1); 0 cHi];  % annual frames share a scale; pooled its own
    ST.countClim = struct('annual', [0 aHi], 'pooled', [0 cHi]);

    titles = arrayfun(@(i) {'\bf matchups', sprintf('%s   (N = %s)', frameLbl{i}, ...
                      addcomma(round(sum(geoms{i}.count(:)))))}, 1:nF, 'UniformOutput', false);
    superT = sprintf(['Matchups contributing per bin by orbit position   ' ...
                      '(annual frames share scale 0-%s; lower-right = %s total, own scale ' ...
                      '0-%s). Lines: nadir (black), equator (magenta).'], ...
                     addcomma(round(aHi)), pooledLabel, addcomma(round(cHi)));
    figC = grid_figure('matchup count by year', cmaps, geoms, titles, superT, cmap, clims);
    if opt.Save
        outPdf = fullfile(opt.DataDir, 'annual_count.pdf');
        exportgraphics(figC, outPdf, 'ContentType', 'vector');
        fprintf('Saved %s\n', outPdf);
    end
end

% ======================================================================
function fig = grid_figure(name, maps, geoms, titles, superTitle, cmap, clims)
% Draw a near-square grid of maps (along-track vertical), each with its own colorbar
% and per-frame colour limits clims(frame,:). Overlays nadir + equator per frame.
    nF = numel(maps);
    nc = ceil(sqrt(nF));
    nr = ceil(nF / nc);

    fig = figure('Name', name, 'Color', 'w', 'Position', [40 30 1180 1080]);
    tl = tiledlayout(fig, nr, nc, 'Padding', 'compact', 'TileSpacing', 'compact');
    title(tl, superTitle, 'Interpreter', 'tex');

    for i = 1:nF
        ax = nexttile(tl, i);
        F  = maps{i};
        imagesc(ax, F', 'AlphaData', ~isnan(F'));
        set(ax, 'Color', [.85 .85 .85], 'YDir', 'normal');
        clim(ax, clims(i, :)); colormap(ax, cmap); colorbar(ax);
        title(ax, titles{i}, 'Interpreter', 'tex');
        dress_axes(ax, geoms{i});
    end
end

% ======================================================================
function cm = resolve_cmap(c)
% Colour map from a name ('jet','parula',...) or an Nx3 matrix.
    if ischar(c) || (isstring(c) && isscalar(c))
        cm = feval(char(c), 256);
    elseif isnumeric(c) && ~isempty(c) && size(c, 2) == 3
        cm = c;
    else
        error('plot_annual_std_maps:badColormap', ...
              'Colormap must be a colormap name or an Nx3 matrix.');
    end
end

% ======================================================================
function [lo, hi] = pick_range(R, k, data, clipPct)
% Colour range for pair k: use R{k} = [lo hi] if supplied, else the
% [clipPct, 100-clipPct] percentiles of the data.
    r = [];
    if iscell(R) && numel(R) >= k && ~isempty(R{k}), r = R{k}(:)'; end
    if numel(r) == 2 && r(2) > r(1)
        lo = r(1);  hi = r(2);
    else
        lo = pctl(data(:), clipPct);
        hi = pctl(data(:), 100 - clipPct);
        if ~isfinite(lo) || ~isfinite(hi) || hi <= lo, lo = 0; hi = 1; end
    end
end

% ======================================================================
function sd = bin_std(s1, s2, n)
% Per-bin sample standard deviation from sum, sum-of-squares and count.
    v = (s2 - (s1.^2) ./ max(n, 1)) ./ max(n - 1, 1);
    v(n < 2) = NaN;
    v(v < 0) = 0;                     % guard tiny negative round-off
    sd = sqrt(v);
end

% ======================================================================
function g = grand_std(s1, s2, n)
% Pooled std over ALL matchups (all bins combined) from the same sums.
    N  = sum(n(:));
    S1 = sum(s1(:));
    S2 = sum(s2(:));
    if N < 2, g = NaN; return; end
    g = sqrt(max((S2 - (S1.^2) / N) / (N - 1), 0));
end

% ======================================================================
function C = blank_zero(C)
% Show empty bins as background rather than colour-0.
    C(C == 0) = NaN;
end

% ======================================================================
function dress_axes(ax, S)
% Latitude y-axis (along-track vertical), across-track pixel x-axis, nadir + equator.
    colBin   = get_field(S.meta, 'colBin', 8);
    nadirPix = get_field(S.meta, 'nadirPix', (size(S.count, 1) * colBin - 1) / 2);
    nCB      = size(S.count, 1);
    nRB      = size(S.count, 2);

    xlabel(ax, 'across-track pixel');
    xt = unique(round(linspace(1, nCB, 5)));
    set(ax, 'XTick', xt, 'XTickLabel', ...
        arrayfun(@(i) sprintf('%.0f', (i - 0.5) * colBin - 0.5), xt, 'UniformOutput', false));

    lat = [];
    if isfield(S, 'nadirLat'), lat = S.nadirLat(:)'; end
    if ~isempty(lat) && any(isfinite(lat))
        ti = unique(round(linspace(1, nRB, 9)));
        set(ax, 'YTick', ti, 'YTickLabel', ...
            arrayfun(@(k) lat_str(lat(min(k, numel(lat)))), ti, 'UniformOutput', false));
        ylabel(ax, 'near-nadir latitude');
    else
        ylabel(ax, 'along-track bin');
    end

    hold(ax, 'on');
    nadirBin = nadirPix / colBin + 0.5;
    plot(ax, [nadirBin nadirBin], [0.5 nRB + 0.5], 'k-', 'LineWidth', 1.2);
    if isfield(S, 'meanLat') && any(isfinite(S.meanLat(:)))
        contour(ax, S.meanLat', [0 0], 'LineColor', 'm', 'LineWidth', 1.4);
    end
    hold(ax, 'off');
    ylim(ax, [0.5 nRB + 0.5]);
end

% ======================================================================
function v = get_field(s, f, dflt)
    if isstruct(s) && isfield(s, f) && ~isempty(s.(f)), v = s.(f); else, v = dflt; end
end

% ======================================================================
function s = lat_str(x)
    if ~isfinite(x), s = ''; return; end
    if x >= 0, s = sprintf('%.0f\\circN', x); else, s = sprintf('%.0f\\circS', -x); end
end

% ======================================================================
function s = addcomma(n)
    s = regexprep(sprintf('%d', n), '(\d)(?=(\d{3})+$)', '$1,');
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
