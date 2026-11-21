function R = define_sigma_regions(varargin)
%DEFINE_SIGMA_REGIONS  Six sigma-homogeneous regions of the orbit-position grid.
%
%   Task #12, step 1. Partitions the [across-track x along-track] orbit grid used by
%   MATCHUP_ORBIT_POSITION_MAP (29 across-track bins of 8 L2eqa pixels x 63 along-track
%   bins of 64 L2eqa rows) into six regions that are internally homogeneous in
%   sigma(AMSR-E - buoy), following the bands visible in the pooled 2003-2010
%   sigma(A-B) map (PLOT_ANNUAL_STD_MAPS figure 2, lower-right / entire-period panel).
%
%   IMPORTANT -- WHAT THESE REGIONS ARE NOT. The axes of that map are ORBIT POSITION,
%   not geography: dim 1 is the across-track (scan) position and dim 2 is the
%   along-track position within the orbit. They are therefore NOT 2x2 degree lat/lon
%   cells and the regions are NOT lat/lon polygons:
%
%     * Every bin pools matchups from ALL LONGITUDES and all orbits of the record, so
%       no region carries any longitude constraint at all.
%     * The along-track index maps to latitude, but TWICE per orbit: rows 3-29 are the
%       ascending (northbound) branch and rows 32-59 the descending (southbound) one,
%       which is why the latitude tick labels on that figure run 34S, 12N, 52N, 78N,
%       35N, 10S, 49S -- they are correct, but non-monotonic. For Aqua (ascending node
%       ~13:30 local) ascending = DAY, descending = NIGHT, so an along-track row range
%       fixes a latitude band AND a day/night branch.
%     * The across-track index is scan position, not longitude. Splitting regions 5 and
%       6 at across-track bin 14/15 is a left/right-half-swath split at the SAME
%       latitudes and times -- the scan-position discriminant of Tasks #5/#6.
%
%   So each region is exactly (across-track pixel range) x (along-track row range),
%   which is what SELECT_REGION_SEASON / REGION_SEASON_THREE_WAY use to select matchups
%   (columns l2eqa_col, l2eqa_row). The latitude range and day/night branch returned per
%   region are descriptive consequences of the along-track range, not the selector.
%
%   Region definition (1-based bin indices; row = along-track, col = across-track):
%     R1  cols  1-29, rows 52-63          high-sigma southern band, descending / night
%     R2  cols  1-29, rows 42-51          low-sigma  tropical band, descending / night
%     R3  cols  1-29, rows 20-41          high-sigma northern band, BOTH branches
%     R4  cols  1-29, rows line(col)-19   low-sigma  tropical band, ascending / day
%     R5  cols  1-14, rows 1-(line-1)     high-sigma southern band, day, LEFT  half
%     R6  cols 15-29, rows 1-(line-1)     high-sigma southern band, day, RIGHT half
%
%   FIVE-REGION SCHEME (D76, Task #49). If the fixed-line file below carries
%   scheme = 'five', R5 and R6 become one region, R5 = cols 1-29, rows 1-(line-1): the
%   high-sigma southern band, day, full swath. The line saved with it is flat (row 10 in
%   every column), so R4 is rows 10-19 throughout.
%
%   line(col) is the column-dependent boundary Peter identified visually as the "very
%   dark blue line around row 10": in each across-track column, the HIGHEST along-track
%   row within 'LineRows' whose sigma(A-B) is at or above 'SigmaThresh'. It sits at row
%   10 on the swath flanks and arches up to row 14 near across-track bins 18-19, i.e.
%   just above the lump of large sigmas centred on (col 19, row 8) that regions 5/6
%   isolate. The line row belongs to region 4 (its lower bound); regions 5/6 start on
%   the row immediately below it, so the six regions tile the grid with no gap and no
%   overlap (verified: every occupied bin is claimed exactly once).
%
%   Name/Value options:
%     'DataDir'     <Dropbox three-way-analysis>  Folder holding the annual .mat files.
%     'Years'       2003:2010   Annual files pooled to build the reference sigma map.
%     'Pattern'     'matchups_filtered_orbitpos_all_%d_c8_r64.mat'
%     'IncludeSparse' false  If true, each region's N and sigma(A-B) count every matchup in
%                            its mask, including bins below MinCount, so N equals the
%                            region totals of REGION_SEASON_THREE_WAY (Table 4). The
%                            region shapes are unchanged either way.
%     'MinCount'    10     Bins with fewer matchups are treated as unsampled (matches
%                          the blanking of the figure the regions were drawn on).
%     'Bounds'      [52 42 20]  Along-track lower bounds of regions 1, 2 and 3.
%     'LineRows'    9:15   Rows searched for the region-4/5/6 boundary line.
%     'SigmaThresh' 0.405  degC threshold defining that line.
%     'ColSplit'    14     Last across-track bin of region 5 (region 6 starts at 15).
%     'Plot'        true   Draw the sigma map with the six regions outlined.
%     'Save'        true   Save the definition to <DataDir>/sigma_regions_c8_r64.mat.
%
%   Returns a 1x6 struct array R with, per region,
%     name       'R1' ... 'R6'
%     mask       29x63 logical over the orbit grid (dim1 across, dim2 along)
%     cols,rows  the occupied bin indices
%     colPix     [min max] l2eqa_col   (0-based pixel range the mask spans)
%     rowPix     [min max] l2eqa_row
%     line       29x1 boundary row per column (NaN where unused), for R4/R5/R6
%     latRange   [min max] of the binned mean latitude over the region's bins
%     branch     'ascending/day' | 'descending/night' | 'both'
%     nCells     number of sampled bins claimed
%     sigmaAB    pooled sigma(A-B) over the region (2003-2010, from the same sums)
%     N          matchups in the region (2003-2010 annual files)
%   plus a scalar struct R(1).grid with the shared grid metadata.
%
%   Example:
%     R = define_sigma_regions;                       % build, print, plot, save
%     T = region_season_three_way('Regions', R);      % step 2/3
%
%   See also REGION_SEASON_THREE_WAY, MATCHUP_ORBIT_POSITION_MAP, PLOT_ANNUAL_STD_MAPS.

    defDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');

    p = inputParser;
    p.addParameter('DataDir',     defDir, @ischar);
    p.addParameter('Years',       2003:2010, @(x) isnumeric(x) && ~isempty(x));
    p.addParameter('Pattern',     'matchups_filtered_orbitpos_all_%d_c8_r64.mat', @ischar);
    p.addParameter('IncludeSparse', false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('MinCount',    10,    @(x) isscalar(x) && x >= 0);
    p.addParameter('Bounds',      [52 42 20], @(x) isnumeric(x) && numel(x) == 3);
    p.addParameter('LineRows',    9:15,  @(x) isnumeric(x) && ~isempty(x));
    p.addParameter('SigmaThresh', 0.405, @(x) isscalar(x) && x > 0);
    p.addParameter('ColSplit',    14,    @(x) isscalar(x) && x >= 1);
    p.addParameter('Plot',        true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Save',        true,  @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;

    % ---- Pool the annual accumulators (sum BEFORE forming sigma) ----------
    yrs = opt.Years(:)';
    cnt = []; s1 = []; s2 = []; latW = []; nadW = []; rowW = []; meta = [];
    for y = yrs
        f = fullfile(opt.DataDir, sprintf(opt.Pattern, y));
        if ~isfile(f)
            error('define_sigma_regions:missing', 'Annual file not found: %s', f);
        end
        L = load(f, 'S');   S = L.S;
        if isempty(cnt)
            cnt  = zeros(size(S.count));  s1 = cnt;  s2 = cnt;  latW = cnt;
            nadW = zeros(1, size(S.count, 2));  rowW = nadW;    meta = S.meta;
        end
        cnt = cnt + S.count;
        s1  = s1  + S.sumAB;
        s2  = s2  + S.sumsqAB;
        lc  = S.meanLat .* S.count;  lc(~isfinite(lc)) = 0;  latW = latW + lc;
        nl  = S.nadirLat(:)';  rc = S.rowCount(:)';
        bad = ~isfinite(nl) | ~isfinite(rc);
        nl(bad) = 0;  rc(bad) = 0;              % count-weighted, so zeros drop out
        nadW = nadW + nl .* rc;
        rowW = rowW + rc;
    end
    [nCB, nRB] = size(cnt);

    v = (s2 - (s1.^2) ./ max(cnt, 1)) ./ max(cnt - 1, 1);
    v(cnt < 2) = NaN;  v(v < 0) = 0;
    sdAB = sqrt(v);
    sdAB(cnt < opt.MinCount) = NaN;              % as blanked on the figure

    meanLat  = latW ./ max(cnt, 1);   meanLat(cnt == 0) = NaN;
    nadirLat = nadW ./ max(rowW, eps);  nadirLat(rowW == 0) = NaN;

    % ---- The column-dependent region-4/5/6 boundary line ------------------
    % D64: if DataDir holds sigma_regions_fixed_line.mat, the line is taken from it
    % rather than derived from this data. The _lonfix cache folder carries the line
    % drawn on the nearest-neighbour map, so the six regions stay exactly as published
    % while N, sigma(A-B) and latitude are recomputed on the new matchups.
    fixedFile = fullfile(opt.DataDir, 'sigma_regions_fixed_line.mat');
    scheme = 'six';
    if isfile(fixedFile)
        L = load(fixedFile);  line = L.line(:);
        if isfield(L, 'scheme'), scheme = L.scheme; end            % D76
        fprintf('define_sigma_regions: boundary line fixed from %s (D64), %s regions\n', ...
                fixedFile, scheme);
    else
        line = nan(nCB, 1);
        for i = 1:nCB
            cand = opt.LineRows(isfinite(sdAB(i, opt.LineRows)) & ...
                                sdAB(i, opt.LineRows) >= opt.SigmaThresh);
            if ~isempty(cand), line(i) = max(cand); end
        end
    end

    % ---- Masks -----------------------------------------------------------
    b = opt.Bounds;
    five = strcmp(scheme, 'five');
    nReg = 6 - five;
    M = cell(1, 6);
    M{1} = band_mask(nCB, nRB, 1:nCB, b(1):nRB);
    M{2} = band_mask(nCB, nRB, 1:nCB, b(2):b(1)-1);
    M{3} = band_mask(nCB, nRB, 1:nCB, b(3):b(2)-1);
    M{4} = false(nCB, nRB);  M{5} = false(nCB, nRB);  M{6} = false(nCB, nRB);
    for i = 1:nCB
        if ~isfinite(line(i)), continue; end
        M{4}(i, line(i):b(3)-1) = true;                    % line row .. 19
        if five || i <= opt.ColSplit
            M{5}(i, 1:line(i)-1) = true;                   % left  half (or all), below the line
        else
            M{6}(i, 1:line(i)-1) = true;                   % right half, below the line
        end
    end

    M = M(1:nReg);

    % Tiling check over the SAMPLED bins.
    tot = zeros(nCB, nRB);
    for k = 1:nReg, tot = tot + double(M{k}); end
    sampled = isfinite(sdAB);
    if any(tot(sampled) ~= 1)
        warning('define_sigma_regions:tiling', ...
                '%d sampled bins are claimed %s once by the %d regions.', ...
                nnz(tot(sampled) ~= 1), 'other than', nReg);
    end

    % ---- Assemble the output ---------------------------------------------
    names = {'R1', 'R2', 'R3', 'R4', 'R5', 'R6'};
    desc  = {'high-sigma southern band, descending/night', ...
             'low-sigma tropical band, descending/night', ...
             'high-sigma northern band, both branches', ...
             'low-sigma tropical band, ascending/day', ...
             'high-sigma southern band, ascending/day, LEFT half-swath', ...
             'high-sigma southern band, ascending/day, RIGHT half-swath'};
    if five
        names = names(1:5);
        desc  = [desc(1:4), {'high-sigma southern band, ascending/day, full swath'}];
    end
    R = repmat(struct('name', '', 'desc', '', 'mask', [], 'cols', [], 'rows', [], ...
                      'colPix', [], 'rowPix', [], 'line', [], 'latRange', [], ...
                      'branch', '', 'nCells', 0, 'sigmaAB', NaN, 'N', 0), 1, nReg);
    for k = 1:nReg
        m  = M{k} & sampled;
        ci = find(any(m, 2))';   ri = find(any(m, 1));
        mN = m;  if opt.IncludeSparse, mN = M{k}; end     % bins counted in N and sigma(A-B)
        n  = sum(cnt(mN));
        R(k).name   = names{k};
        R(k).desc   = desc{k};
        R(k).mask   = M{k};
        R(k).cols   = ci;
        R(k).rows   = ri;
        R(k).colPix = [(min(ci) - 1) * meta.colBin,  max(ci) * meta.colBin - 1];
        R(k).rowPix = [(min(ri) - 1) * meta.rowBin,  max(ri) * meta.rowBin - 1];
        R(k).line   = line;
        lat = meanLat(m);
        R(k).latRange = [min(lat, [], 'omitnan'), max(lat, [], 'omitnan')];
        asc  = any(ri <= 29);   dsc = any(ri >= 32);
        if asc && dsc,      R(k).branch = 'both';
        elseif asc,         R(k).branch = 'ascending/day';
        else,               R(k).branch = 'descending/night';
        end
        R(k).nCells  = nnz(m);
        R(k).N       = n;
        R(k).sigmaAB = sqrt(max((sum(s2(mN)) - sum(s1(mN))^2 / max(n, 1)) / max(n - 1, 1), 0));
    end
    R(1).grid = struct('nColBins', nCB, 'nRowBins', nRB, 'colBin', meta.colBin, ...
                       'rowBin', meta.rowBin, 'nAcross', meta.nAcross, ...
                       'nAlong', meta.nAlong, 'nadirPix', meta.nadirPix, ...
                       'years', yrs, 'minCount', opt.MinCount, ...
                       'sigmaThresh', opt.SigmaThresh, 'lineRows', opt.LineRows, ...
                       'colSplit', opt.ColSplit, 'scheme', scheme, 'bounds', b, ...
                       'sdAB', sdAB, 'count', cnt, 'meanLat', meanLat, ...
                       'nadirLat', nadirLat, 'line', line);

    report(R, line, nadirLat);

    if opt.Save
        outFile = fullfile(opt.DataDir, 'sigma_regions_c8_r64.mat');
        save(outFile, 'R', '-v7.3');
        fprintf('Saved region definition: %s\n', outFile);
    end
    if opt.Plot, plot_regions(R, sdAB, nadirLat); end
end

% ======================================================================
function m = band_mask(nCB, nRB, ci, ri)
    m = false(nCB, nRB);
    ri = ri(ri >= 1 & ri <= nRB);
    m(ci, ri) = true;
end

% ======================================================================
function report(R, line, nadirLat)
    g = R(1).grid;
    fprintf('\n=== %d sigma-homogeneous regions of the orbit-position grid ===\n', numel(R));
    fprintf('grid: %d across-track bins (%d px) x %d along-track bins (%d rows); ', ...
            g.nColBins, g.colBin, g.nRowBins, g.rowBin);
    fprintf('reference map: sigma(A-B) pooled %d-%d, bins < %d blanked\n\n', ...
            g.years(1), g.years(end), g.minCount);

    fprintf('boundary line for regions 4/5/6 (highest row in %d-%d with sigma >= %.3f):\n', ...
            g.lineRows(1), g.lineRows(end), g.sigmaThresh);
    ok = find(isfinite(line))';
    fprintf('  across-track bin: ');  fprintf('%4d', ok);      fprintf('\n');
    fprintf('  boundary row    : ');  fprintf('%4d', line(ok)); fprintf('\n\n');

    fprintf('%-4s %-9s %-9s %-13s %-15s %7s %9s %8s  %s\n', 'reg', 'col bins', ...
            'row bins', 'l2eqa_col', 'l2eqa_row', 'cells', 'N', 'sig(A-B)', ...
            'latitude / branch');
    for k = 1:numel(R)
        fprintf('%-4s %2d-%-6d %2d-%-6d %4d-%-8d %5d-%-9d %7d %9d %8.3f  %.0f to %.0f, %s\n', ...
                R(k).name, min(R(k).cols), max(R(k).cols), min(R(k).rows), max(R(k).rows), ...
                R(k).colPix(1), R(k).colPix(2), R(k).rowPix(1), R(k).rowPix(2), ...
                R(k).nCells, round(R(k).N), R(k).sigmaAB, ...
                R(k).latRange(1), R(k).latRange(2), R(k).branch);
    end
    fprintf(['\nNOTE: regions are orbit-position boxes, not lat/lon polygons -- every bin\n' ...
             'pools all longitudes, and the latitude range above follows from the\n' ...
             'along-track row range (ascending rows 3-29 = day, descending 32-59 = night).\n']);
    fprintf('near-nadir latitude of the along-track rows used as region bounds:\n');
    for r = unique([g.bounds, g.lineRows(1), g.lineRows(end), 19])
        if r >= 1 && r <= numel(nadirLat) && isfinite(nadirLat(r))
            fprintf('  row %2d -> %+6.1f deg\n', r, nadirLat(r));
        end
    end
    fprintf('\n');
end

% ======================================================================
function plot_regions(R, sdAB, nadirLat)
% sigma(A-B) map with the six regions outlined, along-track VERTICAL (as in
% PLOT_ANNUAL_STD_MAPS) so the outlines can be checked against the figure the regions
% were drawn on.
    g = R(1).grid;
    figure('Name', 'sigma regions', 'Color', 'w', 'Position', [60 40 760 1000]);
    ax = axes;
    imagesc(ax, sdAB', 'AlphaData', ~isnan(sdAB'));
    set(ax, 'Color', [1 1 1], 'YDir', 'normal');
    clim(ax, [0.25 0.70]);  colormap(ax, jet(256));
    cb = colorbar(ax);  cb.Label.String = '\sigma(AMSR-E - buoy)  [\circC]';
    hold(ax, 'on');
    for k = 1:numel(R)
        outline(ax, R(k).mask & isfinite(sdAB));
        text(ax, mean(R(k).cols), mean(R(k).rows), R(k).name, ...
             'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold', ...
             'BackgroundColor', [1 1 1 ], 'Margin', 2, 'EdgeColor', 'k');
    end
    hold(ax, 'off');
    xlabel(ax, sprintf('across-track bin  (1-%d, %d px each)', g.nColBins, g.colBin));
    ti = unique(round(linspace(3, g.nRowBins - 4, 9)));
    set(ax, 'YTick', ti, 'YTickLabel', ...
        arrayfun(@(j) sprintf('%d (%+.0f)', j, nadirLat(j)), ti, 'UniformOutput', false));
    ylabel(ax, 'along-track bin  (near-nadir latitude)');
    title(ax, {sprintf('\\bf %d \\sigma-homogeneous regions in orbit-position space', numel(R)), ...
               sprintf('\\sigma(A-B) pooled %d-%d; bins < %d matchups blank', ...
                       g.years(1), g.years(end), g.minCount)}, 'Interpreter', 'tex');
end

% ======================================================================
function outline(ax, m)
% Draw the cell-edge boundary of a logical mask (dim1 -> x, dim2 -> y).
    [nC, nR] = size(m);
    for i = 1:nC
        for j = 1:nR
            if ~m(i, j), continue; end
            x0 = i - 0.5;  x1 = i + 0.5;  y0 = j - 0.5;  y1 = j + 0.5;
            if i == 1   || ~m(i-1, j), plot(ax, [x0 x0], [y0 y1], 'k-', 'LineWidth', 2); end
            if i == nC  || ~m(i+1, j), plot(ax, [x1 x1], [y0 y1], 'k-', 'LineWidth', 2); end
            if j == 1   || ~m(i, j-1), plot(ax, [x0 x1], [y0 y0], 'k-', 'LineWidth', 2); end
            if j == nR  || ~m(i, j+1), plot(ax, [x0 x1], [y1 y1], 'k-', 'LineWidth', 2); end
        end
    end
end
