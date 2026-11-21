function F = plot_region_season_sigma_maps(varargin)
%PLOT_REGION_SEASON_SIGMA_MAPS  The 24 region x season sigmas as filled orbit maps.
%
%   Draws the six sigma-homogeneous regions of DEFINE_SIGMA_REGIONS on the
%   orbit-position grid of SIGMA_REGIONS_MAP.PNG (dim 1 across-track scan position,
%   dim 2 along-track position within the orbit), each region a SOLID BLOCK of colour
%   set by its three-way sigma. One small panel per season, and by default all three
%   instruments in ONE figure of twelve panels: THREE ROWS -- buoy, MODIS, AMSR-E --
%   of FOUR seasons each ('Layout','stacked'). The older arrangement, three 2x2 quads
%   side by side, is kept as 'Layout','quads'. It is the section-2 table of
%   ISSUE_ANALYSES/geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md drawn
%   where the numbers actually come from.
%
%   TWO QUANTITIES ('Quantity'). 'threeway' (default) draws the three three-way sigmas,
%   the twelve-panel figure described above. 'pairwise' draws TWO rows instead --
%   sd(MODIS - buoy) on top and sd(AMSR-E - buoy) below (Peter's order, 2026-08-07) --
%   straight from the sdMB and sdAB columns, eight panels in all.
%
%   WHY THE PAIRWISE FIGURE EXISTS. The three-way sigmas are not measured, they are
%   inverted, and the inversion moves variance between the three: sigma_A^2 + sigma_M^2
%   is identically Var(A-M), so whatever the difference variance does not account for
%   lands on the buoy. That shows: across the 24 strata,
%   corr(sigma_buoy, sigma_AMSR-E) = +0.785, and sigma_buoy carries a seasonal swing at
%   high latitude (0.029-0.050 degC in R1/R3/R5/R6) alongside AMSR-E's much larger one.
%   Drifting buoys have no obvious reason to get seasonally worse in the way AMSR-E
%   does, so the suspicion -- Peter's, 2026-08-07 -- is that part of that signal is
%   AMSR-E leaking through the inversion. The pairwise differences are measured
%   directly and invert nothing, so they cannot redistribute anything.
%
%   BUT THEY ARE NOT PER-INSTRUMENT EITHER. sd(X - buoy)^2 = sigma_X^2 + sigma_buoy^2:
%   the buoy term is still in there, it is simply added rather than solved for. In
%   practice sd(A-B) tracks sigma_AMSR-E closely (corr +0.982 over the 24 strata)
%   because sigma_AMSR-E dominates that sum, while sd(M-B) tracks sigma_MODIS only
%   loosely (+0.272) because sigma_MODIS and sigma_buoy are comparable in size. Read the
%   BOTTOM row as close to AMSR-E; read the TOP row as MODIS-plus-buoy.
%
%   COLOUR SCALE. By default every panel uses the SAME fixed range, 'CLim' =
%   [0.1 0.6] degC, so a colour means the same sigma everywhere in the figure and the
%   three instruments are directly comparable.
%
%   THAT RANGE DELIBERATELY CLIPS ONE STRATUM. The 72 values span 0.147 to 0.628 degC
%   -- the three sigmas occupy roughly 0.30-0.63 (AMSR-E), 0.15-0.31 (MODIS) and
%   0.18-0.32 (buoy) -- so [0.1 0.6] saturates exactly one of them, R6 in JJA, whose
%   sigma_AMSR-E is 0.628. Peter's call, and the reason is that the single outlier was
%   stretching the scale for the other 71: giving up that one value renders the
%   remaining 23 strata far more legible, particularly MODIS and the buoys, which
%   otherwise sit squashed into the bottom third of the colormap. Use [0.1 0.7] to
%   restore a scale that encloses everything.
%
%   FOR 'Quantity','pairwise' the default is [0.3 0.7] instead, which encloses all 48
%   values (they span 0.328 to 0.696) with nothing saturating. [0.3 0.65] gives up the
%   same R6/JJA outlier -- sd(A-B) = 0.696 there -- for a little more contrast. Note
%   that sd(M-B) spans only 0.328-0.415 against sd(A-B)'s 0.348-0.696, so on any shared
%   scale the MODIS-minus-buoy row looks nearly uniform. That is the result, not a
%   plotting fault; 'CLim',[] gives each row its own auto range if you want to see the
%   structure within it.
%
%   The function PRINTS how many strata saturate, per instrument, on every call: do
%   not read a flat block of one colour without checking that line.
%
%   Pass 'CLim',[] to drop the fixed range: each quad then gets its own auto scale,
%   shared by its four seasons (seasons comparable within an instrument but NOT between
%   instruments), or one auto scale over all three if 'CommonScale' is also true.
%
%   DAY / NIGHT LABELS ('BranchLabels', default true) run up the right-hand edge of the
%   last season panel of each instrument, EACH CENTRED ON ITS MAGENTA EQUATOR LINE --
%   'day' on the ascending crossing in the lower half, 'night' on the descending
%   crossing in the upper half. That is the branch split, not a solar-elevation claim:
%   the lower half of the along-track axis is the ascending pass and the upper half the
%   descending one, which for Aqua's ~13:30 ascending node is day and night
%   respectively. Which side of the terminator an individual matchup falls on still
%   varies with latitude and time of year, and at high latitude the naming breaks down
%   altogether. Peter's call, 2026-08-07: the simplification earns its place. Anchoring
%   each label on its Equator line is deliberate -- that row is where the label is
%   exactly right, so the word sits on the mark that justifies it.
%
%   MAGENTA LINES mark the Equator at nadir. There are two per panel, because the
%   along-track axis traverses latitude twice: the lower crossing is on the ascending
%   (northbound, daytime) branch and the upper one on the descending (southbound,
%   night-time) branch. Their rows are interpolated from the count-weighted near-nadir
%   latitude of each along-track bin (R(1).grid.nadirLat), not assumed.
%
%   EACH REGION CARRIES ITS OWN NUMBERS ('Annotate', default true): matchup count N, a
%   mean difference mu, and the sigma being plotted, set in black or white -- whichever
%   stands out against that region's fill colour. R1-R4 span the full swath and get one
%   right-justified row; R5 and R6 are half-swath and keep the three-line stack. The
%   text sits at the region's bottom-right corner, EXCEPT in R4, whose bottom-right
%   corner is the arched boundary line above the R6 lump; R4's row sits just above the
%   ascending Equator line instead.
%
%   Three-way analysis gives no absolute bias, so mu is quoted against the buoy for the
%   satellites and against the satellite mean for the buoy:
%       AMSR-E  mean(A-B)      MODIS  mean(M-B)      buoy  mean(B - (A+M)/2)
%
%   REMEMBER WHAT THE AXES ARE. This is orbit position, not geography. Every bin pools
%   all longitudes and all orbits of the record, the latitude labels are non-monotonic
%   because of the two branches, and the across-track axis is scan position. See the
%   header of DEFINE_SIGMA_REGIONS.
%
%   Name/Value options:
%     'DataDir'      <Dropbox three-way-analysis>  Where the cached .mat files live.
%     'Table'        []      24-row table from REGION_SEASON_THREE_WAY; [] loads
%                            <DataDir>/region_season_three_way.mat, and recomputes it
%                            (Source 'cache', seconds) if that file is absent.
%     'Regions'      []      Struct array from DEFINE_SIGMA_REGIONS; [] takes the copy
%                            saved beside the table, else <DataDir>/sigma_regions_c8_r64.mat,
%                            else rebuilds it.
%     'Seasons'      {'DJF','MAM','JJA','SON'}   Panel order: across, then down.
%     'Quantity' 'threeway'  'threeway' = three rows of three-way sigma; 'pairwise' =
%                            two rows, sd(MODIS - buoy) then sd(AMSR-E - buoy). See the
%                            two paragraphs near the top. Changes the default 'CLim'
%                            and the output filename.
%     'Combined'     true    All three instruments in one figure. false gives three
%                            figures, one per instrument, each a single quad.
%     'Layout'    'stacked'  How the combined figure is arranged (ignored when
%                            'Combined' is false):
%                              'stacked' THREE ROWS -- buoy, MODIS, AMSR-E, top to
%                                        bottom -- of FOUR season panels each, in the
%                                        'Seasons' order. Seasons are spaced apart
%                                        ('loose') so each row reads as four separate
%                                        maps rather than one wide image; season names
%                                        run along the top only and across-track ticks
%                                        along the bottom only. This is the form to
%                                        read down a column: within a panel R1-R4 stack
%                                        into a nearly continuous band, so the eye can
%                                        follow how flat the tropics stay and how
%                                        strongly the high-latitude regions swing with
%                                        season, for one instrument at a time.
%                              'quads'   the older arrangement -- three 2x2 (or 1x4,
%                                        see 'Tile') quads side by side, one per
%                                        instrument, AMSR-E first.
%     'Tile'         'quad'  '2x2 per instrument'; 'row' puts the seasons in one row.
%                            Only consulted for 'Layout','quads' and for the
%                            single-instrument figures; the stacked layout is 1x4 by
%                            construction.
%     'CommonScale'  false   One auto colour range across all three quads; only
%                            consulted when 'CLim' is [].
%     'CLim'    [0.1 0.6]    Fixed colour range in degC for every panel; clips R6/JJA
%                            AMSR-E (0.628) on purpose -- see above. [0.1 0.7] encloses
%                            everything; [] restores the auto per-quad ranges.
%     'Colormap'     'jet'   Any colormap name; 'jet' matches sigma_regions_map.png and
%                            the annual/seasonal sigma maps, which is what makes these
%                            panels readable beside them.
%     'Outline'      true    Thin black region boundaries, so neighbouring regions of
%                            similar sigma stay distinguishable.
%     'Labels'       true    Print R1..R5 at the top-left of each region, every panel.
%     'Annotate'     true    Print N, bias and sigma inside every region of every panel
%                            (see the paragraph above).
%     'BranchLabels' true    Write 'day' and 'night' rotated up the right-hand edge of
%                            the LAST season panel of each instrument -- the SON column
%                            in the stacked layout -- each centred on its magenta
%                            Equator line. See the note below.
%     'EWLabels'     true    West/East at the swath edges, with flight-direction
%                            arrows, on the FIRST season panel of each row (Peter,
%                            2026-10-20). See EW_LABELS.
%     'AnnotFontSize' []     Point size for that text; [] auto-sizes (6 combined, 8 for
%                            a single-instrument figure).
%     'Save'         true    Write a PNG per figure to 'OutDir'.
%     'OutDir'       <repo>/ISSUE_ANALYSES/geo_temporal_sigma_analysis
%     'Resolution'   200     dpi for the saved PNGs.
%
%   Returns a 1x3 struct array with fields 'instrument', 'fig', 'clim', 'file'. In
%   combined mode all three entries share one figure handle and one file.
%
%   FILENAMES. Quantity and layout both appear in the stem, so no two of these figures
%   can overwrite each other:
%       threeway + stacked   SIGMA_REGION_SEASON_MAPS_ALL     <- the appendix's Fig. A2
%       threeway + quads     SIGMA_REGION_SEASON_MAPS_QUADS
%       pairwise + stacked   SD_PAIRWISE_REGION_SEASON_MAPS_ALL
%       pairwise + quads     SD_PAIRWISE_REGION_SEASON_MAPS_QUADS
%   'Combined',false writes one file per row, SIGMA_REGION_SEASON_MAP_<tag> or
%   SD_PAIRWISE_REGION_SEASON_MAP_<tag>.
%
%   Examples:
%     F = plot_region_season_sigma_maps;                       % 3 rows x 4 seasons
%     plot_region_season_sigma_maps('Quantity', 'pairwise');   % 2 rows, sd(M-B), sd(A-B)
%     plot_region_season_sigma_maps('Layout', 'quads');        % the older three quads
%     plot_region_season_sigma_maps('Combined', false);        % three separate figures
%     plot_region_season_sigma_maps('CommonScale', true);      % one scale for all three
%     plot_region_season_sigma_maps('Tile', 'row', 'Combined', false);   % the 1x4 form
%
%   See also PLOT_REGION_SEASON_SIGMA_SCATTER, DEFINE_SIGMA_REGIONS,
%   REGION_SEASON_THREE_WAY, MATCHUP_ORBIT_POSITION_MAP.

    defDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');

    p = inputParser;
    p.addParameter('DataDir',     defDir, @ischar);
    p.addParameter('Table',       [],     @(x) isempty(x) || istable(x));
    p.addParameter('Regions',     [],     @(x) isempty(x) || isstruct(x));
    p.addParameter('Seasons',     {'DJF','MAM','JJA','SON'}, @(c) iscellstr(c) || isstring(c));
    p.addParameter('Combined',    true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('Quantity','threeway', @(s) any(strcmpi(s, {'threeway','pairwise'})));
    p.addParameter('Layout',   'stacked', @(s) any(strcmpi(s, {'stacked','quads'})));
    p.addParameter('Tile',        'quad', @(s) any(strcmpi(s, {'quad','row'})));
    p.addParameter('CommonScale', false,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('CLim',    [0.1 0.6],  @(x) isempty(x) || (isnumeric(x) && numel(x) == 2));
    p.addParameter('Colormap',    'jet',  @(x) ischar(x) || isstring(x));
    p.addParameter('Outline',     true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('Labels',      true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Annotate',    true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('BranchLabels', true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('EWLabels',     true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('AnnotFontSize', [],   @(x) isempty(x) || (isscalar(x) && x > 0));
    p.addParameter('Save',        true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',      default_outdir(), @ischar);
    p.addParameter('Resolution',  200,    @(x) isscalar(x) && x > 0);
    p.addParameter('Format',      'png',  @(s) any(strcmpi(s, {'png','pdf'})));
    p.parse(varargin{:});
    opt = p.Results;
    opt.Seasons = cellstr(opt.Seasons(:)');
    opt.Tile     = lower(opt.Tile);
    opt.Layout   = lower(opt.Layout);
    opt.Quantity = lower(opt.Quantity);

    % The pairwise differences live on a different scale from the three-way sigmas
    % (0.328-0.696 against 0.147-0.628), so the fixed range has to follow the quantity.
    % Only when the caller did not name one: an explicit 'CLim' always wins.
    if strcmp(opt.Quantity, 'pairwise') && any(strcmp('CLim', p.UsingDefaults))
        opt.CLim = [0.3 0.7];
    end

    [T, R] = load_inputs(opt);

    % ---- Grid, occupied extent, Equator crossings -------------------------
    g   = R(1).grid;
    ctx = struct('grid', g, 'sampled', isfinite(g.sdAB));
    ctx.cOcc   = find(any(ctx.sampled, 2))';
    ctx.rOcc   = find(any(ctx.sampled, 1));
    ctx.eqRows = equator_rows(g.nadirLat);
    ctx.cmap   = feval(char(opt.Colormap), 256);   % for the black/white text choice

    fprintf('\n=== Region x season sigma maps ===\n');
    fprintf('grid %dx%d bins, occupied across-track %d-%d, along-track %d-%d\n', ...
            g.nColBins, g.nRowBins, min(ctx.cOcc), max(ctx.cOcc), ...
            min(ctx.rOcc), max(ctx.rOcc));
    if isempty(ctx.eqRows)
        warning('plot_region_season_sigma_maps:noEquator', ...
                'No sign change found in nadirLat; the Equator lines are omitted.');
    else
        for e = 1:numel(ctx.eqRows)
            if ctx.eqRows(e) <= g.nRowBins / 2, br = 'ascending / day';
            else,                               br = 'descending / night';
            end
            fprintf('Equator at nadir: along-track row %.2f  (%s)\n', ctx.eqRows(e), br);
        end
    end

    % ---- The rows, and their colour scales --------------------------------
    % ORD is the top-to-bottom order STACKED_FIGURE draws them in, which is not the
    % order INST is built in: the three-way rows run buoy, MODIS, AMSR-E (increasing
    % sigma downward), while the pairwise rows run in the order Peter named them.
    if strcmp(opt.Quantity, 'pairwise')
        inst = struct( ...
            'field', {'sdAB', 'sdMB'}, ...
            'name',  {'AMSR-E - buoy', 'MODIS - buoy'}, ...
            'tex',   {'\sigma(AMSR-E - buoy)', '\sigma(MODIS - buoy)'}, ...
            'tag',   {'AB', 'MB'});
        ord = [2 1];                    % MODIS - buoy on top, AMSR-E - buoy below
    else
        inst = struct( ...
            'field', {'sigA', 'sigM', 'sigB'}, ...
            'name',  {'AMSR-E', 'MODIS', 'buoy'}, ...
            'tex',   {'\sigma_{AMSR-E}', '\sigma_{MODIS}', '\sigma_{buoy}'}, ...
            'tag',   {'AMSRE', 'MODIS', 'buoy'});
        ord = [3 2 1];
    end
    nI = numel(inst);

    if ~isempty(opt.CLim)
        common = sort([opt.CLim(1), opt.CLim(2)]);
    elseif opt.CommonScale
        allv = [];
        for k = 1:numel(inst), allv = [allv; T.(inst(k).field)]; end %#ok<AGROW>
        common = nice_range(allv);
    else
        common = [];
    end

    cl = zeros(nI, 2);
    for k = 1:nI
        if isempty(common), cl(k, :) = nice_range(T.(inst(k).field));
        else,               cl(k, :) = common;
        end
    end

    % ---- Draw --------------------------------------------------------------
    F = repmat(struct('instrument', '', 'fig', [], 'clim', [], 'file', ''), 1, nI);
    if opt.Combined
        if strcmp(opt.Layout, 'stacked')
            [fh, file] = stacked_figure(T, R, opt, inst, cl, ctx, ord);
        else
            [fh, file] = combined_figure(T, R, opt, inst, cl, ctx);
        end
        for k = 1:nI
            F(k) = struct('instrument', inst(k).name, 'fig', fh, ...
                          'clim', cl(k, :), 'file', file);
        end
    else
        for k = 1:nI
            [fh, file] = single_figure(T, R, opt, inst(k), cl(k, :), ctx);
            F(k) = struct('instrument', inst(k).name, 'fig', fh, ...
                          'clim', cl(k, :), 'file', file);
        end
    end

    for k = 1:nI
        v   = T.(inst(k).field);
        out = nnz(v < cl(k, 1)) + nnz(v > cl(k, 2));
        fprintf('%-7s sigma range %.3f-%.3f, colour scale [%.2f %.2f]%s%s\n', ...
                inst(k).name, min(v), max(v), cl(k, 1), cl(k, 2), ...
                ternary(isempty(common), '', '  (common)'), ...
                ternary(out > 0, sprintf('  <-- %d of %d strata SATURATE', out, numel(v)), ''));
    end
    fprintf('\n');
end

% ======================================================================
function [fh, file] = stacked_figure(T, R, opt, inst, cl, ctx, ord)
% Three instrument rows of four season panels -- the default.
%
% ROW ORDER IS buoy, MODIS, AMSR-E, top to bottom, which is the reverse of the INST
% array (AMSR-E, MODIS, buoy). It is deliberate and it is Peter's: it puts the two
% satellites adjacent at the bottom with the independent in-situ reference above them,
% and it runs the rows in increasing order of sigma.
%
% Seasons are spaced 'loose' rather than 'compact' so the four maps in a row stay
% visually separate; abutting them would read as one wide image and invite the eye to
% follow a region straight across a seam that is a change of season, not of position.
% Season names appear on the top row only and across-track ticks on the bottom row
% only; every row keeps its own latitude axis on the left, so a row can be read alone.
    nI  = numel(inst);
    nS  = numel(opt.Seasons);

    % Portrait, 1000x1200 at the default 4 seasons x 3 instruments, against the quads
    % layout's landscape 1200x780. Panels stretch to fill their tiles, so these numbers
    % set the panel shape directly: ~250 wide by ~400 tall keeps each map taller than it
    % is wide, which is what lets R1-R4 read as a stacked band. Adjust here, not by
    % resizing the window, so the saved file matches what is on screen.
    fh = figure('Name', 'region x season sigma maps (stacked)', 'Color', 'w', ...
                'Position', [40 20, 250 * nS, 400 * nI]);
    tlo = tiledlayout(fh, nI, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

    oneScale = all(cl(:, 1) == cl(1, 1)) && all(cl(:, 2) == cl(1, 2));

    for t = 1:nI
        k   = ord(t);
        lay = struct('nr', 1, 'nc', nS, 'spacing', 'loose', ...
                     'titles', t == 1, ...            % season names once, along the top
                     'xrow',   t == nI);              % across-track ticks once, at the foot
        tl  = quad(tlo, t, T, R, opt, inst(k), cl(k, :), ctx, true, ~oneScale, lay);
        title(tl, inst(k).tex, 'Interpreter', 'tex', 'FontSize', 12, 'FontWeight', 'bold');
    end

    if oneScale
        % Same reasoning as COMBINED_FIGURE: a colorbar borrowed from one panel belongs
        % to that panel's nested layout, so it gets its own full-width invisible axes.
        % The reserve is smaller than the quads layout's because this figure is taller.
        % The two-row pairwise figure is shorter, so the same reserve is fewer pixels and
        % the colorbar label collided with the across-track axis label.
        res = ternary(nI == 2, 0.11, 0.075);
        tlo.OuterPosition = [0 res 1 1 - res];
        axCB = axes(fh, 'Position', [0.30 0.032 0.40 0.014], 'Visible', 'off');
        colormap(axCB, opt.Colormap);
        clim(axCB, cl(1, :));
        cb = colorbar(axCB, 'Location', 'south');
        cb.Position          = [0.30 0.032 0.40 0.014];
        cb.AxisLocation      = 'out';
        cb.Label.String      = colorbar_label(opt);
        cb.Label.Interpreter = 'tex';
        cb.FontSize          = 9;
        scaleTxt = sprintf(['%d regions filled by their \\sigma; ONE colour scale ' ...
                            '[%.2f %.2f] \\circC for all twelve panels'], numel(R), cl(1, 1), cl(1, 2));
    else
        scaleTxt = [num2str(numel(R)) ' regions filled by their \sigma; one colour scale per ' ...
                    'instrument, shared by its four seasons'];
    end

    [head, stem] = quantity_titles(opt, 'all');
    title(tlo, {head, ...
                ['\rm\fontsize{9}' scaleTxt '; magenta = Equator at nadir; white dots = nadir'], ...
                '\rm\fontsize{8}orbit position, not geography - each bin pools all longitudes'}, ...
          'Interpreter', 'tex', 'FontSize', 12);
    xlabel(tlo, sprintf('across-track bin  (%d px each)', ctx.grid.colBin), 'FontSize', 9);

    file = save_figure(fh, opt, stem);
end

% ======================================================================
function [fh, file] = combined_figure(T, R, opt, inst, cl, ctx)
% 'Layout','quads' -- the arrangement that was the default until 2026-08-07. All three
% instruments in one figure: three quads side by side, sharing nothing but the grid.
% Latitude labels appear once, on the leftmost column of the leftmost quad. Kept because
% it is the compact landscape form and it puts an instrument's four seasons in a block;
% STACKED_FIGURE is the default now because it reads better down a column and fits a
% portrait page.
    nI = numel(inst);
    % Tall enough for the stacked R5/R6 annotation blocks and to keep R2's row clear of
    % the descending Equator line.
    fh = figure('Name', 'region x season sigma maps', 'Color', 'w', ...
                'Position', [40 40, 400 * nI, 780]);
    tlo = tiledlayout(fh, 1, nI, 'TileSpacing', 'compact', 'Padding', 'compact');

    % One scale everywhere -> one colorbar for the figure, not three identical ones.
    oneScale = all(cl(:, 1) == cl(1, 1)) && all(cl(:, 2) == cl(1, 2));
    for k = 1:nI
        tl = quad(tlo, k, T, R, opt, inst(k), cl(k, :), ctx, k == 1, ~oneScale);
        title(tl, inst(k).tex, 'Interpreter', 'tex', 'FontSize', 13, 'FontWeight', 'bold');
    end
    if oneScale
        % A colorbar taken from one of the panels belongs to that panel's nested
        % layout and would sit under a single quad. Hang it on its own invisible
        % full-width axes instead, and give the tiled layout room for it.
        tlo.OuterPosition = [0 0.13 1 0.87];
        axCB = axes(fh, 'Position', [0.30 0.06 0.40 0.02], 'Visible', 'off');
        colormap(axCB, opt.Colormap);
        clim(axCB, cl(1, :));
        cb = colorbar(axCB, 'Location', 'south');
        cb.Position          = [0.30 0.060 0.40 0.020];
        cb.AxisLocation      = 'out';
        cb.Label.String      = colorbar_label(opt);
        cb.Label.Interpreter = 'tex';
        cb.FontSize          = 9;
    end

    if oneScale
        scaleTxt = sprintf(['%d regions filled by their \\sigma; ONE colour scale ' ...
                            '[%.2f %.2f] \\circC for all twelve panels'], numel(R), cl(1, 1), cl(1, 2));
    else
        scaleTxt = [num2str(numel(R)) ' regions filled by their \sigma; one colour scale per ' ...
                    'instrument, shared by its four seasons'];
    end
    [head, stem] = quantity_titles(opt, 'quads');
    title(tlo, {head, ...
                ['\rm\fontsize{9}' scaleTxt '; magenta = Equator at nadir; white dots = nadir'], ...
                '\rm\fontsize{8}orbit position, not geography - each bin pools all longitudes'}, ...
          'Interpreter', 'tex', 'FontSize', 12);
    xlabel(tlo, sprintf('across-track bin  (%d px each)', ctx.grid.colBin), 'FontSize', 9);

    file = save_figure(fh, opt, stem);
end

% ======================================================================
function [fh, file] = single_figure(T, R, opt, ins, cl, ctx)
% One instrument, one quad.
    fh = figure('Name', sprintf('region x season %s', ins.name), 'Color', 'w', ...
                'Position', [60 40 560 900]);
    tlo = tiledlayout(fh, 1, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    quad(tlo, 1, T, R, opt, ins, cl, ctx, true, true);

    if strcmp(opt.Quantity, 'pairwise')
        what = 'the pairwise difference \sigma';
        stem = sprintf('sd_pairwise_region_season_map_%s', ins.tag);
    else
        what = 'their three-way \sigma';
        stem = sprintf('sigma_region_season_map_%s', ins.tag);
    end
    title(tlo, {sprintf('\\bf %s by orbit-position region and season', ins.tex), ...
                ['\rm\fontsize{9}' num2str(numel(R)) ' regions filled by ' what '; magenta = Equator at nadir; white dots = nadir'], ...
                '\rm\fontsize{8}orbit position, not geography - each bin pools all longitudes'}, ...
          'Interpreter', 'tex', 'FontSize', 11);
    xlabel(tlo, sprintf('across-track bin  (%d px each)', ctx.grid.colBin), 'FontSize', 9);

    file = save_figure(fh, opt, stem);
end

% ======================================================================
function [tl, ax] = quad(parent, tileIdx, T, R, opt, ins, cl, ctx, withY, withCB, lay)
% One instrument's season panels, with its own colorbar underneath when withCB --
% suppressed when the whole figure shares one scale and one colorbar.
%
% LAY describes the arrangement and defaults to the 'Tile' setting, which is what the
% quads and single-instrument figures want. STACKED_FIGURE passes its own so it can
% force 1xnS, widen the gaps, and suppress the repeated season titles and x labels on
% all but the outermost rows.
    nS = numel(opt.Seasons);
    if nargin < 11 || isempty(lay), lay = tile_layout(opt); end

    % Never 'tight': adjacent panels need a visible gap, or the season blocks merge
    % into one image and the x-tick labels collide across the seam.
    tl = tiledlayout(parent, lay.nr, lay.nc, 'TileSpacing', lay.spacing, 'Padding', 'tight');
    tl.Layout.Tile = tileIdx;

    ax = gobjects(1, nS);
    for s = 1:nS
        row = ceil(s / lay.nc);
        col = s - (row - 1) * lay.nc;
        ax(s) = panel(tl, T, R, opt, opt.Seasons{s}, ins, cl, ctx, ...
                      withY && col == 1, lay.xrow && row == lay.nr, ...
                      opt.Labels, lay.titles);
    end

    if withCB
        cb = colorbar(ax(end));
        cb.Layout.Tile       = 'south';
        cb.Label.String      = sprintf('%s  [\\circC]', ins.tex);
        cb.Label.Interpreter = 'tex';
        cb.FontSize          = 8;
    end
end

% ======================================================================
function branch_labels(ax, ctx)
% 'day' and 'night' down the right-hand edge of the last season panel in a row.
%
% EACH LABEL IS CENTRED ON ITS MAGENTA EQUATOR LINE (Peter, 2026-08-07), not on the
% half of the axes it belongs to. The line is the one along-track row where the branch
% label is exactly right, so anchoring there says what is being claimed and where it
% holds, and it ties the word to the mark a reader is already looking at.
%
% The along-track axis traverses latitude twice: the lower crossing is the ascending
% branch and the upper the descending one, which for Aqua's ~13:30 ascending node is day
% and night. Only the last panel of each instrument is labelled -- once per row is
% enough, and the rightmost panel is the one with clear space beside it.
%
% This is a branch label, not a solar-elevation claim. Which side of the terminator a
% given matchup falls on varies with latitude and time of year, and near the poles the
% naming breaks down entirely; Peter's call was that the simplification is worth it.
%
% A label is drawn only where its line is. If EQUATOR_ROWS found no sign change in
% nadirLat the caller has already warned and omitted the lines, and the labels go with
% them rather than floating at a position nothing marks.
    xr   = xlim(ax);
    x    = xr(2) + 0.06 * diff(xr);                % just outside the right edge
    half = ctx.grid.nRowBins / 2;

    rows  = {ctx.eqRows(ctx.eqRows <= half), ...   % ascending  / day
             ctx.eqRows(ctx.eqRows >  half)};      % descending / night
    label = {'day', 'night'};

    for k = 1:numel(rows)
        if isempty(rows{k}), continue; end
        text(ax, x, rows{k}(1), label{k}, ...
             'Rotation', 90, ...                    % counter-clockwise, reads upward
             'HorizontalAlignment', 'center', ...   % centres along the rotated baseline
             'VerticalAlignment',   'middle', ...   % ... so it straddles the line
             'FontSize', 8, 'FontWeight', 'bold', ...
             'Clipping', 'off');                    % it sits outside the axes box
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
function [head, stem] = quantity_titles(opt, layoutTag)
% Heading and filename stem for a combined figure, per 'Quantity'.
%
% The pairwise heading says what the figure is FOR, because that is the whole reason it
% exists: sd(A-B) and sd(M-B) are measured directly, whereas the three-way sigmas come
% out of an inversion that redistributes variance between the three -- which is why a
% seasonal signal can show up in sigma_buoy. See Task #18.
    if strcmp(opt.Quantity, 'pairwise')
        head = '\bf Pairwise difference \sigma by orbit-position region and season';
        stem = ['sd_pairwise_region_season_maps_' layoutTag];
    else
        head = '\bf Three-way \sigma by orbit-position region and season';
        stem = ['sigma_region_season_maps_' layoutTag];
    end
end

% ======================================================================
function lay = tile_layout(opt)
% The arrangement QUAD uses when the caller does not impose one: 2x2 or 1xnS from
% 'Tile', with every panel titled and the bottom row carrying the x labels.
    nS = numel(opt.Seasons);
    if strcmp(opt.Tile, 'quad'), nc = 2;  nr = ceil(nS / nc);
    else,                        nc = nS; nr = 1;
    end
    lay = struct('nr', nr, 'nc', nc, 'spacing', 'compact', 'titles', true, 'xrow', true);
end

% ======================================================================
function ax = panel(tl, T, R, opt, season, ins, cl, ctx, showY, showX, showLabels, showTitle)
% A single season panel: regions filled by sigma, outlined, with the Equator marked.
    ax = nexttile(tl);
    Z  = fill_grid(T, R, season, ins.field, ctx.sampled);

    imagesc(ax, Z', 'AlphaData', ~isnan(Z'));
    set(ax, 'YDir', 'normal', 'Color', [1 1 1], 'Layer', 'top', 'FontSize', 7);
    clim(ax, cl);
    colormap(ax, opt.Colormap);
    xlim(ax, [min(ctx.cOcc) - 0.5, max(ctx.cOcc) + 0.5]);
    ylim(ax, [min(ctx.rOcc) - 0.5, max(ctx.rOcc) + 0.5]);
    hold(ax, 'on');

    if opt.Outline
        for r = 1:numel(R), outline(ax, R(r).mask & ctx.sampled); end
    end
    for e = 1:numel(ctx.eqRows)                     % Equator at nadir, both branches
        plot(ax, xlim(ax), [ctx.eqRows(e) ctx.eqRows(e)], 'm-', 'LineWidth', 1.25);
    end
    if showLabels                                   % top-left of each region (P39)
        for r = 1:numel(R)
            [xl, yl] = region_corner(R(r).mask & ctx.sampled, ylim(ax));
            text(ax, xl, yl, R(r).name, 'HorizontalAlignment', 'left', ...
                 'VerticalAlignment', 'top', 'FontSize', 6, 'FontWeight', 'bold', ...
                 'Color', contrast_color(region_value(T, R(r), season, ins), cl, ctx.cmap));
        end
    end
    if opt.Annotate
        annotate_regions(ax, T, R, opt, season, ins, cl, ctx);
    end
    if opt.BranchLabels && strcmp(season, opt.Seasons{end})
        branch_labels(ax, ctx);
    end
    if opt.EWLabels, ew_labels(ax, ctx.grid.nadirLat, 6); end      % every panel (P39)
    xNadir = ctx.grid.nadirPix / ctx.grid.colBin + 0.5;
    aqua_arrow(ax, xNadir, 6);
    nadir_line(ax, xNadir);
    hold(ax, 'off');

    if nargin < 12 || showTitle, title(ax, season, 'FontSize', 10); end

    if showY
        ti = ctx.rOcc(unique(round(linspace(1, numel(ctx.rOcc), 7))));
        set(ax, 'YTick', ti, 'YTickLabel', ...
            arrayfun(@(j) sprintf('%+.0f', ctx.grid.nadirLat(j)), ti, ...
                     'UniformOutput', false));
        ylabel(ax, 'near-nadir lat', 'FontSize', 8);
    else
        set(ax, 'YTickLabel', []);
    end
    set(ax, 'XTick', [min(ctx.cOcc), max(ctx.cOcc)]);
    if ~showX, set(ax, 'XTickLabel', []); end
end

% ======================================================================
function annotate_regions(ax, T, R, opt, season, ins, cl, ctx)
% N, bias and sigma inside each region, TOP-right, in black or white -- whichever
% stands out against the fill colour that region carries in this panel. Moved from the
% bottom to the top on 2026-10-20 (Peter, P39), level with the region label at the
% top-left, which leaves the foot of the panel for the direction-of-flight arrow.
    fs = opt.AnnotFontSize;
    if isempty(fs), fs = ternary(opt.Combined, 6, 8); end

    for k = 1:numel(R)
        j = find(strcmp(string(T.region), R(k).name) & strcmp(string(T.season), season), 1);
        if isempty(j), continue; end

        m       = R(k).mask & ctx.sampled;
        colLast = find(any(m, 2), 1, 'last');               % right edge of the region
        if isempty(colLast), continue; end

        sig  = T.(ins.field)(j);
        bias = bias_value(T, j, ins.tag);

        x = colLast + 0.2;                                  % right edge, small inset
        [~, y] = region_corner(m, ylim(ax));                % top of the region (P39)

        % R1-R4 span the full swath, so their three numbers fit on one right-justified
        % row. R5 and R6 are half-swath and keep the stacked form.
        if ismember(R(k).name, {'R1', 'R2', 'R3', 'R4'}) || numel(R) == 5   % D76: R5 full swath
            str = sprintf('N %s   \\mu %+.3f   \\sigma %.3f', ...
                          compact_n(T.N(j)), bias, sig);
        else
            str = {sprintf('N %s', compact_n(T.N(j))), ...
                   sprintf('\\mu %+.3f', bias), ...
                   sprintf('\\sigma %.3f', sig)};
        end

        text(ax, x, y, str, ...
             'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', ...
             'FontSize', fs, 'Color', contrast_color(sig, cl, ctx.cmap), ...
             'Interpreter', 'tex', 'Margin', 0.5);
    end
end

% ======================================================================
function v = region_value(T, Rk, season, ins)
% The value region Rk is filled with in this panel, for the label colour.
    j = find(strcmp(string(T.region), Rk.name) & strcmp(string(T.season), season), 1);
    if isempty(j), v = NaN; else, v = T.(ins.field)(j); end
end

% ======================================================================
function b = bias_value(T, j, tag)
% The bias printed for each instrument. Three-way analysis gives no absolute bias, so
% each satellite is quoted against the buoy, and the buoy against the satellite mean:
%   AMSR-E  mean(A-B)      MODIS  mean(M-B)      buoy  mean(B - (A+M)/2)
    switch tag
        case 'AMSRE', b =  T.meanAB(j);
        case 'MODIS', b =  T.meanMB(j);
        case 'buoy',  b = -0.5 * (T.meanAB(j) + T.meanMB(j));
        case 'AB',    b =  T.meanAB(j);     % pairwise rows quote their own mean
        case 'MB',    b =  T.meanMB(j);
        otherwise,    b = NaN;
    end
end

% ======================================================================
function s = compact_n(n)
% Matchup counts short enough to sit in a small panel.
    if     n >= 1e6, s = sprintf('%.2fM', n / 1e6);
    elseif n >= 1e3, s = sprintf('%.0fk', n / 1e3);
    else,            s = sprintf('%d', round(n));
    end
end

% ======================================================================
function c = contrast_color(v, cl, cmap)
% Black or white, whichever has more contrast against the fill colour for value v.
    t   = min(max((v - cl(1)) / max(cl(2) - cl(1), eps), 0), 1);
    rgb = cmap(1 + round(t * (size(cmap, 1) - 1)), :);
    lum = 0.2126 * rgb(1) + 0.7152 * rgb(2) + 0.0722 * rgb(3);   % relative luminance
    if lum < 0.5, c = [1 1 1]; else, c = [0 0 0]; end
end

% ======================================================================
function Z = fill_grid(T, R, season, field, sampled)
% Paint each region's sampled bins with its sigma for this season.
    Z = nan(size(sampled));
    for k = 1:numel(R)
        j = find(strcmp(string(T.region), R(k).name) & strcmp(string(T.season), season), 1);
        if isempty(j)
            warning('plot_region_season_sigma_maps:missingRow', ...
                    'No table row for %s / %s; that region is left blank.', R(k).name, season);
            continue
        end
        Z(R(k).mask & sampled) = T.(field)(j);
    end
end

% ======================================================================
function y = equator_rows(nadirLat)
% Along-track rows (fractional) where the near-nadir latitude crosses zero.
    v = nadirLat(:)';
    y = nan(1, numel(v));
    n = 0;
    for j = 1:numel(v) - 1
        a = v(j);  b = v(j + 1);
        if ~isfinite(a) || ~isfinite(b), continue; end
        if a == 0
            n = n + 1;  y(n) = j;
        elseif a * b < 0
            n = n + 1;  y(n) = j + a / (a - b);      % linear interpolation to lat = 0
        end
    end
    y = y(1:n);
end

% ======================================================================
function r = nice_range(v)
% Data range widened to the enclosing 0.01 degC, never degenerate.
    lo = floor(min(v) * 100) / 100;
    hi = ceil(max(v) * 100) / 100;
    if hi <= lo, hi = lo + 0.01; end
    r = [lo hi];
end

% ======================================================================
function outline(ax, m)
% Cell-edge boundary of a logical mask (dim1 -> x, dim2 -> y). Same geometry as
% DEFINE_SIGMA_REGIONS/OUTLINE, drawn thinner because these panels are small.
    [nC, nR] = size(m);
    for i = 1:nC
        for j = 1:nR
            if ~m(i, j), continue; end
            x0 = i - 0.5;  x1 = i + 0.5;  y0 = j - 0.5;  y1 = j + 0.5;
            if i == 1  || ~m(i-1, j), plot(ax, [x0 x0], [y0 y1], 'k-', 'LineWidth', 0.5); end
            if i == nC || ~m(i+1, j), plot(ax, [x1 x1], [y0 y1], 'k-', 'LineWidth', 0.5); end
            if j == 1  || ~m(i, j-1), plot(ax, [x0 x1], [y0 y0], 'k-', 'LineWidth', 0.5); end
            if j == nR || ~m(i, j+1), plot(ax, [x0 x1], [y1 y1], 'k-', 'LineWidth', 0.5); end
        end
    end
end

% ======================================================================
function file = save_figure(fh, opt, stem)
    file = '';
    if ~opt.Save, return; end
    if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
    file = fullfile(opt.OutDir, [stem '.' lower(opt.Format)]);
    % An exported axes toolbar covered the JJA heading of the pairwise figure (Task #18).
    for ax = findall(fh, 'Type', 'axes')'
        if isprop(ax, 'Toolbar') && ~isempty(ax.Toolbar), ax.Toolbar.Visible = 'off'; end
    end
    if strcmpi(opt.Format, 'pdf')
        exportgraphics(fh, file, 'ContentType', 'vector');
    else
        exportgraphics(fh, file, 'Resolution', opt.Resolution);
    end
    fprintf('  wrote %s\n', file);
end

% ======================================================================
function [T, R] = load_inputs(opt)
% Table and region definition, from the caller, the cache, or a rebuild.
    T = opt.Table;  R = opt.Regions;
    tabFile = fullfile(opt.DataDir, 'region_season_three_way.mat');
    regFile = fullfile(opt.DataDir, 'sigma_regions_c8_r64.mat');

    if isempty(T)
        if isfile(tabFile)
            L = load(tabFile, 'T', 'R');
            T = L.T;
            if isempty(R) && isfield(L, 'R'), R = L.R; end
            fprintf('Loaded %s\n', tabFile);
        else
            fprintf('%s not found; recomputing from the seasonal caches.\n', tabFile);
            if isempty(R)
                R = define_sigma_regions('DataDir', opt.DataDir, 'Plot', false, 'Save', false);
            end
            T = region_season_three_way('Regions', R, 'DataDir', opt.DataDir, 'Save', false);
        end
    end
    if isempty(R)
        if isfile(regFile)
            L = load(regFile, 'R');  R = L.R;
            fprintf('Loaded %s\n', regFile);
        else
            R = define_sigma_regions('DataDir', opt.DataDir, 'Plot', false, 'Save', false);
        end
    end

    need = {'region', 'season', 'sigA', 'sigM', 'sigB'};
    miss = need(~ismember(need, T.Properties.VariableNames));
    if ~isempty(miss)
        error('plot_region_season_sigma_maps:columns', ...
              'Table is missing column(s): %s', strjoin(miss, ', '));
    end
    if ~isfield(R(1), 'grid') || isempty(R(1).grid)
        error('plot_region_season_sigma_maps:noGrid', ...
              'R(1).grid is missing; rebuild the regions with DEFINE_SIGMA_REGIONS.');
    end
end

% ======================================================================
function d = default_outdir()
% <repo>/ISSUE_ANALYSES/geo_temporal_sigma_analysis, relative to this file.
    d = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'geo_temporal_sigma_analysis');
end

% ======================================================================
function s = colorbar_label(opt)
% The pairwise figure shows sd(X - buoy), not a three-way sigma.
    if strcmpi(opt.Quantity, 'pairwise'), s = 'sd of the pairwise difference  [\circC]';
    else,                                 s = 'three-way \sigma  [\circC]'; end
end

% ======================================================================
function s = ternary(c, a, b)
    if c, s = a; else, s = b; end
end
