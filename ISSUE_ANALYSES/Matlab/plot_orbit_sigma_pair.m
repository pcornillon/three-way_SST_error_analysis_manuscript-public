function S = plot_orbit_sigma_pair(varargin)
%PLOT_ORBIT_SIGMA_PAIR  Two-panel sd(MODIS-buoy) / sd(AMSR-E-buoy) map for Section 6.7.
%
%   The manuscript figure Peter asked for on 2026-08-07 (Task #20): a cleaned-up
%   descendant of ISSUE_ANALYSES/orbit_position_dependence/Figure1.png and Figure3.png,
%   cut down to the two panels that carry the point --
%
%       (a) sd(MODIS - buoy)      (b) sd(AMSR-E - buoy)
%
%   -- on the orbit-position grid, on one shared colour scale, with the six
%   sigma-homogeneous regions of DEFINE_SIGMA_REGIONS outlined on top.
%
%   WHAT IT IS FOR. Section 6.7 introduces the geo-temporal stratification, and this
%   figure is the argument for doing it at all: on a common scale, sd(MODIS - buoy) is
%   close to featureless while sd(AMSR-E - buoy) is strongly structured -- bright at
%   high latitude and over the lump right of nadir near 45 S that region R6 isolates.
%   The variation the stratification goes after is almost entirely AMSR-E's. Outlining
%   the regions in the same frame is what makes the 24-stratum results of Section 7.4
%   legible later: it shows where the numbers come from before any number is quoted.
%
%   Panels (a) and (b) are drawn from the SAME running sums as Figure 3 -- there is no
%   new computation here and no new data -- so this cannot disagree with it. It differs
%   in leaving out sd(A-M), the count map and the across-track profiles, all of which
%   are diagnostics rather than parts of this argument.
%
%   THE THIRD PAIR IS OMITTED DELIBERATELY. sd(A-M) is the one Figure 3 shows first, and
%   it is the constrained one: sigma_A^2 + sigma_M^2 is identically Var(A-M). Including
%   it here would invite the reader to compare three panels of which two are not
%   independent of the third. Pass 'Pairs' to override.
%
%   REMEMBER WHAT THE AXES ARE. Orbit position, not geography: the horizontal axis is
%   across-track scan position and the vertical is position within the orbit, so every
%   bin pools all longitudes and the latitude labels are non-monotonic (each latitude is
%   traversed twice, once ascending/day and once descending/night). See the header of
%   DEFINE_SIGMA_REGIONS.
%
%   Name/Value options:
%     'DataDir'   <Dropbox three-way-analysis>  Where the cached .mat files live.
%     'Cache'  'matchups_filtered_orbitpos_all_allyr_c8_r64.mat'
%                          The whole-record accumulator built by
%                          MATCHUP_ORBIT_POSITION_MAP. Any of the per-year or
%                          per-season caches works too.
%     'S'         []       An already-loaded accumulator struct; skips the load.
%     'Regions'   []       DEFINE_SIGMA_REGIONS output; [] loads or rebuilds it.
%     'Pairs'  {'MB','AB'} Which differences, in panel order. MODIS first is Peter's
%                          order, matching the pairwise figure of Task #18.
%     'CLim'  [0.25 0.70]  Shared colour range, degC -- never per panel, which would
%                          destroy the comparison the figure exists to make. This is the
%                          1st-to-99th percentile of the pooled two-panel distribution
%                          rounded outward, and it saturates 14 of 1960 bins. Figure 3
%                          used [0.3 0.7] with a per-panel percentile stretch, which is
%                          fine when each panel has its own scale but clips about a
%                          hundred genuinely low MODIS bins once the scale is shared.
%                          [] auto-scales over both panels together.
%     'Colormap'  'jet'    Matches Figure 3 and the region maps.
%     'MinCount'  300      Blank bins holding fewer matchups than this. The relative
%                          precision of a standard deviation from n samples is about
%                          1/sqrt(2n), so 300 gives 4.1 per cent per bin against 13 per
%                          cent at 30.
%     'Outline'   true     Draw the six region boundaries.
%     'Labels'    true     Print R1..R5 at the top-left of each region of the FIRST panel.
%     'BranchLabels' true  Write 'day' and 'night' up the right-hand edge of the LAST
%                          panel, each centred on its Equator crossing, as in
%                          PLOT_REGION_SEASON_SIGMA_MAPS (Peter, 2026-10-19).
%     'EWLabels'  true     West/East at the swath edges with flight-direction arrows,
%                          on every panel (Peter, 2026-10-20). See EW_LABELS.
%     'Save'      true     Write to 'OutDir'.
%     'OutDir'    <repo>/ISSUE_ANALYSES/orbit_position_dependence
%     'Format'    'png'    'png' or 'pdf' (vector).
%     'Resolution' 200     dpi, PNG only.
%
%   Returns the accumulator struct it used, so a caller can re-plot without reloading.
%
%   THIS FUNCTION PRODUCES THE COMMITTED FIGURE 3 (since 2026-08-09, D32). Run it as
%       arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch \
%           "addpath('ISSUE_ANALYSES/Matlab'); plot_orbit_sigma_pair('Format','pdf')"
%   -- the plain matlab on PATH is an expired R2023a and R2025b needs the arm64 prefix.
%
%   A Python twin exists at ISSUE_ANALYSES/Python/plot_orbit_sigma_pair.py, written when
%   MATLAB appeared unusable. It is the FALLBACK, not the source of the figure, and it
%   reproduces this function exactly: MODIS-buoy 0.221-0.531 pooled 0.363, AMSR-E-buoy
%   0.260-0.783 pooled 0.446, 7 of 980 bins saturating in each panel. Keep the defaults
%   above in step with it; if the two ever disagree, this one is authoritative.
%
%   Example:
%     S = plot_orbit_sigma_pair;                      % the Section 6.7 figure
%     plot_orbit_sigma_pair('S', S, 'Format', 'pdf'); % vector, no reload
%
%   See also MATCHUP_ORBIT_POSITION_MAP, DEFINE_SIGMA_REGIONS,
%            PLOT_REGION_SEASON_SIGMA_MAPS.

    defDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');

    p = inputParser;
    p.addParameter('DataDir',    defDir, @ischar);
    p.addParameter('Cache',      'matchups_filtered_orbitpos_all_allyr_c8_r64.mat', @ischar);
    p.addParameter('S',          [],     @(x) isempty(x) || isstruct(x));
    p.addParameter('Regions',    [],     @(x) isempty(x) || isstruct(x));
    p.addParameter('Pairs',      {'MB','AB'}, @(c) iscellstr(c) || isstring(c));
    p.addParameter('CLim',      [0.25 0.70], @(x) isempty(x) || (isnumeric(x) && numel(x) == 2));
    p.addParameter('Colormap',   'jet',  @(x) ischar(x) || isstring(x));
    p.addParameter('MinCount',   300,    @(x) isscalar(x) && x >= 0);
    p.addParameter('Outline',    true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('Labels',     true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('BranchLabels', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('EWLabels',     true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Save',       true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',     default_outdir(), @ischar);
    p.addParameter('Format',     'png',  @(s) any(strcmpi(s, {'png','pdf'})));
    p.addParameter('Resolution', 200,    @(x) isscalar(x) && x > 0);
    p.parse(varargin{:});
    opt = p.Results;
    opt.Pairs = cellstr(opt.Pairs(:)');

    S = load_accumulator(opt);
    R = load_regions(opt, S);

    m   = S.meta;
    nRB = m.nRowBins;
    shown = S.count >= opt.MinCount;

    % ---- The maps, from the same running sums Figure 3 uses --------------
    nP = numel(opt.Pairs);
    F  = cell(1, nP);
    for k = 1:nP
        F{k} = std_map(S, opt.Pairs{k});
        F{k}(~shown) = NaN;
    end

    if isempty(opt.CLim)
        allv = cat(1, F{:});                       % ONE range over both panels
        cl = [min(allv(:), [], 'omitnan'), max(allv(:), [], 'omitnan')];
    else
        cl = sort(opt.CLim(:)');
    end

    fprintf('\n=== Orbit-position sigma pair ===\n');
    fprintf('cache %s  (N = %d, %dx%d bins)\n', m.file, m.nMatchups, m.nColBins, nRB);
    for k = 1:nP
        v   = F{k}(isfinite(F{k}));
        out = nnz(v < cl(1)) + nnz(v > cl(2));
        fprintf('%-14s range %.3f-%.3f  pooled %.3f  colour [%.2f %.2f]%s\n', ...
                pair_label(opt.Pairs{k}), min(v), max(v), pooled_std(S, opt.Pairs{k}), ...
                cl(1), cl(2), ...
                ternary(out > 0, sprintf('  <-- %d of %d bins SATURATE', out, numel(v)), ''));
    end

    % ---- Draw -------------------------------------------------------------
    fh = figure('Name', 'orbit-position sigma pair', 'Color', 'w', ...
                'Position', [60 60, 430 * nP, 760]);
    tl = tiledlayout(fh, 1, nP, 'TileSpacing', 'compact', 'Padding', 'compact');

    panelTag = 'abcdefg';
    for k = 1:nP
        ax = nexttile(tl);
        imagesc(ax, F{k}', 'AlphaData', isfinite(F{k}'));
        set(ax, 'YDir', 'normal', 'Color', 0.85 * [1 1 1], 'Layer', 'top', 'FontSize', 9);
        clim(ax, cl);
        colormap(ax, opt.Colormap);
        hold(ax, 'on');

        if opt.Outline
            for r = 1:numel(R), outline(ax, R(r).mask & shown); end
        end
        dress_axes(ax, S, nRB, k == 1);
        if opt.Labels && k == 1                     % top-left of each region (P39)
            for r = 1:numel(R)
                [xl, yl] = region_corner(R(r).mask & shown, ylim(ax));
                text(ax, xl, yl, R(r).name, ...
                     'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
                     'FontSize', 9, 'FontWeight', 'bold', 'Color', 'k', ...
                     'BackgroundColor', 'w', 'Margin', 0.5);
            end
        end
        if opt.BranchLabels && k == nP, branch_labels(ax, S.nadirLat, nRB); end
        if opt.EWLabels, ew_labels(ax, S.nadirLat, 8); end
        xNadir = S.meta.nadirPix / S.meta.colBin + 0.5;
        aqua_arrow(ax, xNadir, 8);
        nadir_line(ax, xNadir);
        hold(ax, 'off');
        title(ax, sprintf('(%s)  \\sigma(%s)', panelTag(k), pair_label(opt.Pairs{k})), ...
              'Interpreter', 'tex', 'FontSize', 11);
    end

    cb = colorbar(ax);
    cb.Layout.Tile       = 'east';
    cb.Label.String      = 'difference standard deviation  [\circC]';
    cb.Label.Interpreter = 'tex';
    cb.FontSize          = 9;

    title(tl, {sprintf('\\bf Pairwise difference \\sigma by orbit position, with the %d strata outlined', numel(R)), ...
               '\rm\fontsize{9}one colour scale for both panels; white dots = nadir, magenta = Equator', ...
               '\rm\fontsize{8}orbit position, not geography - each bin pools all longitudes'}, ...
          'Interpreter', 'tex', 'FontSize', 12);

    if opt.Save
        if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
        file = fullfile(opt.OutDir, ['orbit_sigma_pair.' lower(opt.Format)]);
        if strcmpi(opt.Format, 'pdf')
            exportgraphics(fh, file, 'ContentType', 'vector');
        else
            exportgraphics(fh, file, 'Resolution', opt.Resolution);
        end
        fprintf('  wrote %s\n\n', file);
    end
end

% ======================================================================
function F = std_map(S, f)
% Per-bin standard deviation of pairwise difference f, from the cached running sums.
% Identical arithmetic to MATCHUP_ORBIT_POSITION_MAP's private STD_MAP, deliberately:
% this figure must not be able to disagree with Figure 3.
    n = S.count;
    v = (S.(['sumsq' f]) - S.(['sum' f]).^2 ./ max(n, 1)) ./ max(n - 1, 1);
    v(n < 2) = NaN;
    F = sqrt(max(v, 0));
end

% ======================================================================
function sig = pooled_std(S, f)
% Difference f pooled over every matchup, for the console report.
    n  = sum(S.count(:));
    s1 = sum(S.(['sum'   f])(:));
    s2 = sum(S.(['sumsq' f])(:));
    sig = sqrt(max((s2 - s1.^2 / max(n, 1)) / max(n - 1, 1), 0));
end

% ======================================================================
function dress_axes(ax, S, nRB, withY)
% Near-nadir latitude on y, across-track pixel on x, nadir and Equator overlaid --
% the presentation of Figures 1 and 3, so the three read as one family.
    m = S.meta;
    xlabel(ax, 'across-track pixel', 'FontSize', 9);

    xt = unique(round(linspace(1, m.nColBins, 5)));
    set(ax, 'XTick', xt, 'XTickLabel', ...
        arrayfun(@(i) sprintf('%.0f', (i - 0.5) * m.colBin - 0.5), xt, 'UniformOutput', false));

    lat = S.nadirLat;
    if withY && any(isfinite(lat))
        ti = unique(round(linspace(1, nRB, 11)));
        set(ax, 'YTick', ti, 'YTickLabel', ...
            arrayfun(@(k) lat_str(lat(min(k, numel(lat)))), ti, 'UniformOutput', false));
        ylabel(ax, 'near-nadir latitude', 'FontSize', 9);
    else
        set(ax, 'YTickLabel', []);
    end

    % Nadir is drawn by NADIR_LINE after the labels, so it can break around them.
    if isfield(S, 'meanLat') && any(isfinite(S.meanLat(:)))
        contour(ax, S.meanLat', [0 0], 'LineColor', 'm', 'LineWidth', 1.4);
    end
    ylim(ax, [0.5 nRB + 0.5]);
end

% ======================================================================
function branch_labels(ax, nadirLat, nRB)
% 'day' and 'night' up the right-hand edge of the panel, each centred on the row where
% the near-nadir latitude crosses zero: the lower crossing is the ascending (day) branch,
% the upper the descending (night) one. Same convention and placement as the region x
% season maps (PLOT_REGION_SEASON_SIGMA_MAPS), so the figures read as one family.
    v = nadirLat(:)';  y = [];
    for j = 1:numel(v) - 1
        a = v(j);  b = v(j + 1);
        if ~isfinite(a) || ~isfinite(b), continue; end
        if a == 0, y(end + 1) = j;                          %#ok<AGROW>
        elseif a * b < 0, y(end + 1) = j + a / (a - b);     %#ok<AGROW>
        end
    end
    xr = xlim(ax);  x = xr(2) - 0.05 * diff(xr);       % in the grey margin, clear of the colour bar
    rows  = {y(y <= nRB / 2), y(y > nRB / 2)};
    label = {'day', 'night'};
    for k = 1:2
        if isempty(rows{k}), continue; end
        text(ax, x, rows{k}(1), label{k}, 'Rotation', 90, ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
             'FontSize', 9, 'FontWeight', 'bold', 'Clipping', 'off');
    end
end

% ======================================================================
function ew_labels(ax, nadirLat, fs)
% West/East at the two edges of the swath (Peter, 2026-10-20, P38-P39). Measured on the
% 2005 matchups: row index increases with time and is drawn bottom to top; on the
% ascending (day, lower) branch low across-track pixels are EAST of nadir (longitude
% falls with pixel in 99.6% of orbits), on the descending (night, upper) branch they are
% WEST. So the lower half reads E | W and the upper half W | E. Two pairs per half: one
% at the outer end of the axis and one either side of the northern turnaround (the row
% of greatest near-nadir latitude), with a gap across the turn.
%
% THE ARROWS POINT AT THE PART OF THE PANEL THE LABEL APPLIES TO (Peter, P39), not in
% the direction of flight: the top pair points down, the pair above the turn points up,
% the pair below the turn points down, and the bottom pair points up. The direction of
% flight is AQUA_ARROW's job.
    xr = xlim(ax);  yr = ylim(ax);  H = diff(yr);  W = diff(xr);
    [~, iTurn] = max(nadirLat(:));
    yTurn = min(max(iTurn, yr(1) + 0.2 * H), yr(2) - 0.2 * H);
    ys   = [yr(2) - 0.035 * H, yTurn + 0.06 * H, yTurn - 0.06 * H, yr(1) + 0.035 * H];
    ptUp = [false true false true];
    west = [true  true false false];            % left-hand edge is west in the upper half
    for k = 1:numel(ys)
        if ptUp(k), a = '\uparrow'; else, a = '\downarrow'; end
        if west(k), L = 'W';  Rt = 'E'; else, L = 'E';  Rt = 'W'; end
        text(ax, xr(1) + 0.03 * W, ys(k), [L ' ' a], 'HorizontalAlignment', 'left', ...
             'VerticalAlignment', 'middle', 'FontSize', fs, 'FontWeight', 'bold', ...
             'Interpreter', 'tex', 'BackgroundColor', 'w', 'Margin', 0.5);
        text(ax, xr(2) - 0.03 * W, ys(k), [a ' ' Rt], 'HorizontalAlignment', 'right', ...
             'VerticalAlignment', 'middle', 'FontSize', fs, 'FontWeight', 'bold', ...
             'Interpreter', 'tex', 'BackgroundColor', 'w', 'Margin', 0.5);
    end
end

% ======================================================================
function aqua_arrow(ax, xNadir, fs)
% Direction of flight, at the foot of the panel on the nadir line (Peter, P39). Row index
% increases with time over the whole orbit, so on these axes Aqua always moves UP the
% page -- northward in the lower (ascending) half, southward in the upper (descending)
% half, where the swath is drawn with west on the left.
    yr = ylim(ax);  H = diff(yr);
    text(ax, xNadir, yr(1) + 0.035 * H, ...
         ['\fontsize{' num2str(fs + 4) '}\uparrow\fontsize{' num2str(fs) '} Aqua'], ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
         'FontWeight', 'bold', 'Interpreter', 'tex', 'BackgroundColor', 'w', 'Margin', 0.5);
end

% ======================================================================
function nadir_line(ax, xNadir)
% Nadir as a dotted white line (Peter, P39), broken wherever a text label crosses it so
% it never runs through a number. Call it LAST, after every text in the panel is drawn.
    yr = ylim(ax);  H = diff(yr);  pad = 0.006 * H;
    gaps = zeros(0, 2);
    for t = findobj(ax, 'Type', 'text')'
        e = t.Extent;
        if e(1) <= xNadir && e(1) + e(3) >= xNadir
            gaps(end + 1, :) = [e(2) - pad, e(2) + e(4) + pad];   %#ok<AGROW>
        end
    end
    gaps = sortrows(gaps);
    y0 = yr(1);
    for k = 1:size(gaps, 1)
        if gaps(k, 1) > y0
            plot(ax, [xNadir xNadir], [y0 gaps(k, 1)], ':', 'Color', 'w', 'LineWidth', 1.4);
        end
        y0 = max(y0, gaps(k, 2));
    end
    if y0 < yr(2)
        plot(ax, [xNadir xNadir], [y0 yr(2)], ':', 'Color', 'w', 'LineWidth', 1.4);
    end
end

% ======================================================================
function [x, y] = region_corner(m, yr)
% Top-left of region mask M (dim1 -> x, dim2 -> y): the row just inside its top edge,
% held below the top W/E pair, and the first occupied column near that row. The region
% label goes here and the annotation line (region maps) at the same height on the right.
    H = diff(yr);
    rowLast = find(any(m, 1), 1, 'last');
    y = min(rowLast + 0.5, yr(2) - 0.05 * H) - 0.02 * H;   % inset clear of the edge
    near = max(1, floor(y - 1.5)):min(size(m, 2), ceil(y));
    c = find(any(m(:, near), 2), 1, 'first');
    if isempty(c), c = find(any(m, 2), 1, 'first'); end
    x = c - 0.2;
end

% ======================================================================
function outline(ax, m)
% Boundary of a logical region mask, drawn as segments on cell edges. Same approach as
% PLOT_REGION_SEASON_SIGMA_MAPS so the two figures outline identically.
    if ~any(m(:)), return; end
    [nc, nr] = size(m);
    x = []; y = [];
    for i = 1:nc
        for j = 1:nr
            if ~m(i, j), continue; end
            if i == 1  || ~m(i-1, j), x = [x, i-0.5, i-0.5, NaN]; y = [y, j-0.5, j+0.5, NaN]; end %#ok<AGROW>
            if i == nc || ~m(i+1, j), x = [x, i+0.5, i+0.5, NaN]; y = [y, j-0.5, j+0.5, NaN]; end %#ok<AGROW>
            if j == 1  || ~m(i, j-1), x = [x, i-0.5, i+0.5, NaN]; y = [y, j-0.5, j-0.5, NaN]; end %#ok<AGROW>
            if j == nr || ~m(i, j+1), x = [x, i-0.5, i+0.5, NaN]; y = [y, j+0.5, j+0.5, NaN]; end %#ok<AGROW>
        end
    end
    plot(ax, x, y, 'k-', 'LineWidth', 0.9);
end

% ======================================================================
function s = pair_label(f)
    switch upper(f)
        case 'AM', s = 'AMSR-E - MODIS';
        case 'AB', s = 'AMSR-E - buoy';
        case 'MB', s = 'MODIS - buoy';
        otherwise, s = f;
    end
end

% ======================================================================
function s = lat_str(x)
    if ~isfinite(x), s = ''; return; end
    if x >= 0, s = sprintf('%.0f\\circN', x); else, s = sprintf('%.0f\\circS', -x); end
end

% ======================================================================
function S = load_accumulator(opt)
    if ~isempty(opt.S), S = opt.S; return; end
    f = opt.Cache;
    if ~isfile(f), f = fullfile(opt.DataDir, opt.Cache); end
    if ~isfile(f)
        error('plot_orbit_sigma_pair:noCache', ...
              ['Accumulator not found: %s\nBuild it with ' ...
               'matchup_orbit_position_map, or pass ''Cache''.'], f);
    end
    L = load(f);
    S = L.S;
end

% ======================================================================
function R = load_regions(opt, S)
    if ~isempty(opt.Regions), R = opt.Regions; return; end
    f = fullfile(opt.DataDir, 'sigma_regions_c8_r64.mat');
    if isfile(f)
        L = load(f);
        R = L.R;
    else
        R = define_sigma_regions('Plot', false);
    end
    if size(R(1).mask, 1) ~= S.meta.nColBins || size(R(1).mask, 2) ~= S.meta.nRowBins
        error('plot_orbit_sigma_pair:gridMismatch', ...
              ['Region masks are %dx%d but the accumulator grid is %dx%d. ' ...
               'They must be built on the same binning.'], ...
              size(R(1).mask, 1), size(R(1).mask, 2), S.meta.nColBins, S.meta.nRowBins);
    end
end

% ======================================================================
function d = default_outdir()
    here = fileparts(mfilename('fullpath'));            % ISSUE_ANALYSES/Matlab
    d = fullfile(fileparts(here), 'orbit_position_dependence');
end

% ======================================================================
function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
