function [meanD, meanAbs, count] = orbit_diff_position_map(varargin)
% ORBIT_DIFF_POSITION_MAP  Does AMSR-E minus MODIS depend on position in the orbit?
%
%   Motivation: while stepping through extract_highvar_cutouts cases, the mean /
%   median / std of (AMSR-E - MODIS) over the 35x35 window around a matchup were
%   consistently MUCH smaller than the same statistics over the whole orbit. That
%   suggests the orbit-wide difference is dominated by particular regions. This
%   script tests whether the difference has a systematic dependence on WHERE in the
%   orbit grid a pixel sits (e.g. across-track scan position, or along-track).
%
%   Method:
%     1. Pick NOrbits (default 100) orbits at random from Year (default 2004).
%     2. For each orbit, form D = AMSR-E - convolved MODIS (per pixel, valid where
%        both are finite).
%     3. Accumulate, BY PIXEL LOCATION (same [across-track x along-track] grid as an
%        orbit), three fields:
%          sumD    = sum over orbits of D
%          sumAbs  = sum over orbits of |D|
%          count   = number of orbits contributing a valid value
%     4. meanD = sumD ./ count,  meanAbs = sumAbs ./ count  (NaN where count == 0).
%        The count field is identical for the straight mean and the abs mean.
%     5. Plot meanD, meanAbs and count as three images with ALONG-TRACK VERTICAL
%        (labelled by nadir latitude) and across-track horizontal, each overlaid with
%        the nadir track (black, centre column) and the equator (magenta, latitude==0
%        contour -- tilted by the orbit inclination, appearing twice: ascending and
%        descending). The across-track mean profiles span underneath. A spatial
%        pattern (banding vs across-track column, or a latitude/along-track gradient)
%        means the difference depends on orbit position.
%
%   Nadir latitude: orbits are essentially phase-aligned (nadir latitude at a given
%   along-track index agrees to <0.1 deg across orbits), so meanNadirLat is the mean
%   nadir-column latitude per along-track line. It is NOT monotonic -- a full orbit
%   ascends to ~+82 deg (~line 1830) then descends -- so the latitude tick labels
%   rise then fall (the ascending vs descending halves of the orbit).
%
%   Orbits vary in along-track length; the accumulators grow to the longest orbit,
%   so count naturally falls off at along-track indices only some orbits reach.
%   Across-track size is expected fixed (232); orbits that differ are skipped.
%
%   Grid convention (matches the rest of this project): the orbit field is
%   [dim1 x dim2] = [across-track (232) x along-track (~4027)]. Here "row" of the
%   imagesc strips is across-track, "column" is along-track.
%
%   Name/Value options:
%     'Year'        2004        Year to sample orbits from.
%     'NOrbits'     100         Number of orbits to draw.
%     'Seed'        0           RNG seed for the random orbit sample (reproducible).
%     'Plot'        true        Draw the summary figure.
%     'ClipPct'     2           Colour-range percentile for the strip maps.
%     'Rebuild'     false       Recompute even if the output .mat exists.
%     'ArchiveRoot' <default>   Root of the AQUA RSS orbit .mat archive.
%     'AmsreField'  'amsreSST_on_modis'
%     'ModisField'  'modis_rss'
%     'LatField'    'modisLat'    Orbit latitude field; its nadir (centre) column
%                                 supplies the along-track latitude labels.
%     'OutFile'     <default>   Output .mat (accumulators + means + provenance). Defaults
%                               into ~/Dropbox/Data/MODIS_L2/three-way-analysis/ (not the repo).
%
%   Returns the meanD, meanAbs and count fields (also saved to OutFile).
%
%   Examples:
%     orbit_diff_position_map;                    % build + save + plot
%     orbit_diff_position_map('NOrbits', 200);
%     orbit_diff_position_map('Plot', true, 'Rebuild', false);   % replot saved run

    matDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');
    if ~isfolder(matDir), mkdir(matDir); end   % .mat outputs live in Dropbox, not the repo

    p = inputParser;
    p.addParameter('Year',       2004,  @(x) isscalar(x));
    p.addParameter('NOrbits',    100,   @(x) isscalar(x) && x >= 1);
    p.addParameter('Seed',       0,     @(x) isscalar(x));
    p.addParameter('Plot',       true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('ClipPct',    2,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.addParameter('Rebuild',    false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('ArchiveRoot', '/Volumes/MODIS_L2_Orbits/AQUA/RSS_Orbits', @ischar);
    p.addParameter('AmsreField', 'amsreSST_on_modis', @ischar);
    p.addParameter('ModisField', 'modis_rss', @ischar);
    p.addParameter('LatField',   'modisLat', @ischar);   % nadir-latitude source
    p.addParameter('OutFile', '', @ischar);
    p.parse(varargin{:});
    opt = p.Results;
    if isempty(opt.OutFile)
        opt.OutFile = fullfile(matDir, sprintf('orbit_diff_position_%d.mat', opt.Year));
    end

    % ---- Fast path: replot an existing run -------------------------------
    if ~opt.Rebuild && isfile(opt.OutFile)
        S = load(opt.OutFile);
        meanD = S.meanD;  meanAbs = S.meanAbs;  count = S.count;
        if isfield(S, 'meanLat'),      mlat = S.meanLat;      else, mlat = []; end
        if isfield(S, 'meanNadirLat'), mnl  = S.meanNadirLat; else, mnl  = []; end
        fprintf('Loaded %s (%d orbits).\n', opt.OutFile, S.meta.nOrbitsUsed);
        if isempty(mlat) && isempty(mnl)
            warning('orbit_diff_position_map:noLat', ...
                    ['Saved run predates latitude support; the along-track axis will be ' ...
                     'labelled by pixel index and the equator omitted (a reference orbit ' ...
                     'is loaded if the archive is mounted). Rebuild for a self-contained run.']);
        end
        if opt.Plot, plot_results(meanD, meanAbs, count, mlat, mnl, S.meta, opt.ClipPct); end
        return
    end

    % ---- Enumerate this year's orbit files -------------------------------
    yrDir = fullfile(opt.ArchiveRoot, sprintf('%d', opt.Year));
    if ~isfolder(yrDir)
        error('orbit_diff_position_map:noYear', ...
              'Year folder not found: %s  (is the orbit archive mounted?)', yrDir);
    end
    L = dir(fullfile(yrDir, '*', '*.mat'));         % <root>/<year>/<month>/*.mat
    if isempty(L)
        L = dir(fullfile(yrDir, '*.mat'));          % flat fallback
    end
    if isempty(L)
        error('orbit_diff_position_map:noOrbits', 'No orbit .mat files under %s', yrDir);
    end
    files = fullfile({L.folder}, {L.name});
    files = sort(files);                             % deterministic before sampling
    nAvail = numel(files);

    nUse = min(opt.NOrbits, nAvail);
    rng(opt.Seed);
    sel = sort(randperm(nAvail, nUse));
    files = files(sel);
    fprintf('Year %d: %d orbit files available; using %d (seed %d).\n', ...
            opt.Year, nAvail, nUse, opt.Seed);

    % ---- Accumulate by pixel location ------------------------------------
    sumD = []; sumAbs = []; count = [];
    sumLatF = []; countLatF = [];             % full latitude field (nadir track + equator)
    nAcross = [];  nadirCol = [];  nProcessed = 0;  nSkipped = 0;

    for i = 1:nUse
        f = files{i};
        try
            O = load(f, opt.AmsreField, opt.ModisField, opt.LatField);
        catch ME
            warning('orbit_diff_position_map:loadFail', 'Skipping %s (%s)', f, ME.message);
            nSkipped = nSkipped + 1;  continue
        end
        if ~isfield(O, opt.AmsreField) || ~isfield(O, opt.ModisField)
            warning('orbit_diff_position_map:missingField', ...
                    'Skipping %s (missing %s/%s)', f, opt.AmsreField, opt.ModisField);
            nSkipped = nSkipped + 1;  continue
        end
        A = O.(opt.AmsreField);  M = O.(opt.ModisField);
        D = A - M;
        [d1, d2] = size(D);

        if isempty(sumD)
            nAcross  = d1;
            nadirCol = round(nAcross / 2);     % centre (sub-satellite) column
            sumD   = zeros(d1, d2);
            sumAbs = zeros(d1, d2);
            count  = zeros(d1, d2);
            sumLatF   = zeros(d1, d2);
            countLatF = zeros(d1, d2);
        elseif d1 ~= nAcross
            warning('orbit_diff_position_map:acrossMismatch', ...
                    'Skipping %s (across-track %d ~= %d)', f, d1, nAcross);
            nSkipped = nSkipped + 1;  continue
        elseif d2 > size(sumD, 2)
            sumD(:,      end+1:d2) = 0;   %#ok<AGROW> grow to longest orbit
            sumAbs(:,    end+1:d2) = 0;   %#ok<AGROW>
            count(:,     end+1:d2) = 0;   %#ok<AGROW>
            sumLatF(:,   end+1:d2) = 0;   %#ok<AGROW>
            countLatF(:, end+1:d2) = 0;   %#ok<AGROW>
        end

        v  = isfinite(D);
        Df = D;  Df(~v) = 0;           % zero the invalid pixels before summing
        sumD(:,   1:d2) = sumD(:,   1:d2) + Df;
        sumAbs(:, 1:d2) = sumAbs(:, 1:d2) + abs(Df);
        count(:,  1:d2) = count(:,  1:d2) + double(v);

        % Full latitude field (orbits are phase-aligned) -> nadir track + equator.
        if isfield(O, opt.LatField)
            Lat = O.(opt.LatField);
            vl = isfinite(Lat);  Latf = Lat;  Latf(~vl) = 0;
            sumLatF(:,   1:d2) = sumLatF(:,   1:d2) + Latf;
            countLatF(:, 1:d2) = countLatF(:, 1:d2) + double(vl);
        end

        nProcessed = nProcessed + 1;
        if mod(nProcessed, 10) == 0
            fprintf('  ...%d/%d orbits accumulated\n', nProcessed, nUse);
        end
    end

    if nProcessed == 0
        error('orbit_diff_position_map:noData', 'No orbits could be processed.');
    end

    meanD   = sumD   ./ count;   meanD(count == 0)   = NaN;
    meanAbs = sumAbs ./ count;   meanAbs(count == 0) = NaN;
    meanLat = sumLatF ./ countLatF;   meanLat(countLatF == 0) = NaN;
    meanNadirLat = meanLat(nadirCol, :);        % nadir-column latitude per line

    meta = struct('year', opt.Year, 'nOrbitsRequested', opt.NOrbits, ...
                  'nOrbitsUsed', nProcessed, 'nSkipped', nSkipped, ...
                  'nAvailable', nAvail, 'seed', opt.Seed, ...
                  'nAcross', nAcross, 'nAlongMax', size(sumD, 2), 'nadirCol', nadirCol, ...
                  'archive', opt.ArchiveRoot, 'amsre_field', opt.AmsreField, ...
                  'modis_field', opt.ModisField, 'lat_field', opt.LatField, ...
                  'note', ['meanD = sum(A-M)/count, meanAbs = sum|A-M|/count by pixel; ' ...
                           'dim1 across-track, dim2 along-track; count identical for both. ' ...
                           'meanNadirLat = mean nadir-column latitude per along-track line.']);
    meta.files = files;   % assign after (cell in struct() would make a struct array)

    save(opt.OutFile, 'sumD', 'sumAbs', 'count', 'meanD', 'meanAbs', ...
                      'meanLat', 'meanNadirLat', 'meta', '-v7.3');
    fprintf(['Processed %d orbits (%d skipped). Grid %d x %d.\n' ...
             'Global omitnan means: mean(A-M)=%.4f, mean|A-M|=%.4f degC.\nSaved: %s\n'], ...
            nProcessed, nSkipped, meta.nAcross, meta.nAlongMax, ...
            mean(meanD(:), 'omitnan'), mean(meanAbs(:), 'omitnan'), opt.OutFile);

    if opt.Plot, plot_results(meanD, meanAbs, count, meanLat, meanNadirLat, meta, opt.ClipPct); end
end

% ======================================================================
function plot_results(meanD, meanAbs, count, meanLat, meanNadirLat, meta, clipPct)
% Top row: three orbit images with along-track VERTICAL (labelled by nadir latitude),
% across-track horizontal, each overlaid with the NADIR TRACK (centre column) and the
% (tilted) EQUATOR (latitude == 0). Bottom (spanning): across-track mean profiles.
    if nargin < 7 || isempty(clipPct), clipPct = 2; end
    phi = 100 - clipPct;
    L = size(meanD, 2);                     % along-track length
    nadirCol = get_meta(meta, 'nadirCol', round(size(meanD, 1) / 2));

    % Latitude sources: full field (nadir track + equator) and nadir profile (labels).
    latF = meanLat;
    if isempty(latF), latF = try_reference_lat(meta); end   % load one orbit if not saved
    if (isempty(meanNadirLat) || all(isnan(meanNadirLat))) && ~isempty(latF)
        meanNadirLat = latF(min(nadirCol, size(latF, 1)), :);
    end

    fig = figure('Name', 'AMSR-E - MODIS vs orbit position', 'Color', 'w', ...
                 'Position', [60 40 1080 1020]);
    % 4x3 grid: images span the top 3 rows (~75%), profile spans the bottom row (~25%).
    tl = tiledlayout(fig, 4, 3, 'Padding', 'compact', 'TileSpacing', 'compact');
    title(tl, sprintf(['AMSR-E - MODIS by orbit position   (year %d, %d orbits, ' ...
                       'grid %d across \\times %d along).  Lines: nadir track (black), ' ...
                       'equator (magenta).'], ...
                      meta.year, meta.nOrbitsUsed, meta.nAcross, meta.nAlongMax), ...
          'Interpreter', 'tex');

    % --- Top row: transposed images (along-track vertical) ---
    % 1) mean difference (diverging, symmetric)
    ax1 = nexttile(tl, 1, [3 1]);
    dm = pctl(abs(meanD(:)), phi);  if ~isfinite(dm) || dm == 0, dm = 1; end
    imagesc(ax1, meanD', 'AlphaData', ~isnan(meanD')); set(ax1, 'Color', [.85 .85 .85]);
    clim(ax1, [-dm dm]); colormap(ax1, diverging_map(256)); colorbar(ax1);
    title(ax1, 'mean (AMSR-E - MODIS)  [\circC]');
    lat_yaxis(ax1, meanNadirLat, L, true);
    add_overlays(ax1, nadirCol, latF, L);

    % 2) mean absolute difference (sequential from 0)
    ax2 = nexttile(tl, 2, [3 1]);
    hi = pctl(meanAbs(:), phi);  if ~isfinite(hi) || hi == 0, hi = 1; end
    imagesc(ax2, meanAbs', 'AlphaData', ~isnan(meanAbs')); set(ax2, 'Color', [.85 .85 .85]);
    clim(ax2, [0 hi]); colormap(ax2, parula); colorbar(ax2);
    title(ax2, 'mean |AMSR-E - MODIS|  [\circC]');
    lat_yaxis(ax2, meanNadirLat, L, false);
    add_overlays(ax2, nadirCol, latF, L);

    % 3) number of orbits contributing (same for both means)
    ax3 = nexttile(tl, 3, [3 1]);
    imagesc(ax3, count', 'AlphaData', count' > 0); set(ax3, 'Color', [.85 .85 .85]);
    clim(ax3, [0 max(count(:))]); colormap(ax3, parula); colorbar(ax3);
    title(ax3, 'number of orbits contributing');
    lat_yaxis(ax3, meanNadirLat, L, false);
    add_overlays(ax3, nadirCol, latF, L);

    % --- Bottom row (spanning all 3 columns): across-track mean profiles ---
    ax4 = nexttile(tl, 10, [1 3]);
    pd = mean(meanD,   2, 'omitnan');
    pa = mean(meanAbs, 2, 'omitnan');
    x  = 1:numel(pd);
    plot(ax4, x, pd, '-', 'LineWidth', 1.3); hold(ax4, 'on');
    plot(ax4, x, pa, '-', 'LineWidth', 1.3);
    yline(ax4, 0, 'k:');
    hold(ax4, 'off'); grid(ax4, 'on');
    xlim(ax4, [1 numel(pd)]);
    xlabel(ax4, 'across-track pixel');
    ylabel(ax4, '\circC', 'Interpreter', 'tex');
    legend(ax4, {'mean (A-M)', 'mean |A-M|'}, 'Location', 'best');
    title(ax4, 'across-track profiles (mean over along-track)');
end

% ======================================================================
function lat_yaxis(ax, meanNadirLat, L, withLabel)
% Label the vertical (along-track) axis by nadir latitude; x is across-track pixel.
    xlabel(ax, 'across-track pixel');
    if isempty(meanNadirLat) || all(isnan(meanNadirLat))
        if withLabel, ylabel(ax, 'along-track pixel'); end
        return
    end
    nt = 11;
    ti = unique(round(linspace(1, L, nt)));
    lbl = arrayfun(@(k) lat_str(meanNadirLat(min(k, numel(meanNadirLat)))), ti, ...
                   'UniformOutput', false);
    set(ax, 'YTick', ti, 'YTickLabel', lbl);
    if withLabel
        ylabel(ax, 'nadir latitude');
    else
        set(ax, 'YTickLabel', lbl);    % keep latitude ticks on every panel
    end
end

% ======================================================================
function s = lat_str(x)
% Format a latitude as e.g. "48\circN" / "17\circS" (tex degree symbol).
    if isnan(x), s = ''; return; end
    if x >= 0, s = sprintf('%.0f\\circN', x); else, s = sprintf('%.0f\\circS', -x); end
end

% ======================================================================
function add_overlays(ax, nadirCol, latF, L)
% Nadir track (vertical line at the centre column) and the equator (latitude == 0).
% latF is [across x along]; transposed to match the imagesc(field') axes (x=across,
% y=along). The equator is drawn as a contour, so its tilt and its two crossings
% (ascending + descending) appear automatically.
    hold(ax, 'on');
    plot(ax, [nadirCol nadirCol], [1 L], '-', 'Color', 'k', 'LineWidth', 1.2);
    if ~isempty(latF) && any(isfinite(latF(:)))
        contour(ax, latF', [0 0], 'LineColor', 'm', 'LineWidth', 1.4);
    end
    hold(ax, 'off');
end

% ======================================================================
function latF = try_reference_lat(meta)
% Load one orbit's latitude field as a reference (orbits are phase-aligned), for
% runs whose .mat predates the saved meanLat. Returns [] if unavailable.
    latF = [];
    if ~isstruct(meta) || ~isfield(meta, 'files') || isempty(meta.files), return; end
    latfield = get_meta(meta, 'lat_field', 'modisLat');
    f = char(meta.files{1});
    if ~isfile(f), return; end
    try
        O = load(f, latfield);
        if isfield(O, latfield), latF = O.(latfield); end
    catch
        latF = [];
    end
end

% ======================================================================
function v = get_meta(meta, field, dflt)
% Fetch meta.field, falling back to dflt when absent (older .mat files).
    if isstruct(meta) && isfield(meta, field) && ~isempty(meta.(field))
        v = meta.(field);
    else
        v = dflt;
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
    top    = [up, up, ones(half,1)];
    bottom = [ones(m-half,1), down, down];
    cmap = [top; bottom];
end
