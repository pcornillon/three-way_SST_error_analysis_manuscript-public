function ST = plot_seasonal_std_maps(varargin)
% PLOT_SEASONAL_STD_MAPS  Per-bin standard-deviation maps of the three SST
%                         differences, one quad plot (four seasons) per pair.
%
%   Reads the four seasonal orbit-position statistic files
%       ~/Dropbox/Data/MODIS_L2/three-way-analysis/matchups_filtered_orbitpos_all_XXX_c8_r64.mat
%   for XXX = DJF, MAM, JJA, SON (produced by MATCHUP_ORBIT_POSITION_MAP with
%   'Months' set to each meteorological season). Each file holds a struct S whose
%   binned accumulators over the [across-track x along-track] orbit grid are, per
%   difference pair P in {AM, AB, MB},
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
%   across-track x along-track cell, i.e. how noisy A-M / A-B / M-B is at that place
%   in the orbit, as opposed to the bin MEAN that MATCHUP_ORBIT_POSITION_MAP maps.
%
%   Output: three figures, each a 2x2 "quad" of seasonal maps (DJF, MAM, JJA, SON):
%       figure 1: std(A-M) = std(AMSR-E - MODIS)
%       figure 2: std(A-B) = std(AMSR-E - buoy)
%       figure 3: std(M-B) = std(MODIS  - buoy)
%   Within a figure the four seasons share one colour scale so they are directly
%   comparable. Three ADDITIONAL single-panel figures show the entire-period standard
%   deviation for each pair -- all four seasons combined by summing the per-bin sums,
%   sums-of-squares and counts and only THEN forming the std (the exact whole-record
%   std, not an average of the four seasonal maps). Presentation matches Task #5/#6:
%   along-track VERTICAL (labelled by
%   near-nadir latitude), across-track horizontal, each panel overlaid with the nadir
%   column (black) and the equator (magenta, the latitude == 0 contour, which appears
%   twice -- ascending and descending -- and is tilted by the orbit inclination).
%
%   The script also prints, per season and pair, the pooled (grand) standard
%   deviation over all matchups in that season -- computed from the same sums -- as a
%   single-number summary.
%
%   Name/Value options:
%     'DataDir'  <default>  Folder holding the seasonal .mat files.
%     'Seasons'  {'DJF','MAM','JJA','SON'}  Season tags / order (also the panel order).
%     'SeasonNames' {}  Panel names for those tags, e.g. {'Winter','Spring','Summer',
%                     'Autumn'} -> a panel titled "Winter (DJF)". [] uses those four
%                     NORTHERN-hemisphere names. Note every panel pools both hemispheres,
%                     so DJF is equally the southern summer; override if that misleads.
%     'Pattern'  'matchups_filtered_orbitpos_all_%s_c8_r64.mat'  sprintf template; the
%                %s is filled with the season tag.
%     'MinCount' 10   Bins with fewer matchups are blanked in the maps (a std from a
%                     handful of points is too noisy to map); they are still included
%                     in the printed pooled std.
%     'ClipPct'  2    Colour-range percentile (per figure): the shared scale spans the
%                     [ClipPct, 100-ClipPct] percentiles of the pooled seasonal std.
%     'Colormap' 'parula'  Colormap for EVERY figure (a colormap name, or an Nx3 matrix).
%     'Range'    {[0 1],[0 1],[0 1]}  Per-pair colour limits, {AM, AB, MB}. The 0-1
%                       default deliberately under-uses the colour map: it mutes the maps
%                       so the black region annotations read against them. Pass 'Range',
%                       {} for the ClipPct auto scale, or per-pair limits with an empty
%                       entry falling back to it, e.g. {[0.2 0.7], [0 1], []}. A pair's
%                       range applies to BOTH its seasonal quad and its entire-period map.
%     'Save'     false  If true, save each figure as a PDF into DataDir.
%
%   REGION OVERLAY (Task #12). Every panel -- the four seasonal maps of each quad and
%   the entire-period map -- is overlaid with the six sigma-homogeneous regions of
%   DEFINE_SIGMA_REGIONS, drawn as thick black outlines. Each region carries its name in
%   its lower-right corner, and, placed separately, the statistics of the matchups it
%   holds IN THAT PANEL's season (entire-period panels use all seasons):
%
%       N = <matchups>   mu = <mean of the plotted difference, degC>
%       sigma = <the three-way triple, degC>
%
%   The annotation font size tracks the panel title's (offset by 'LabelFontDelta'). All
%   of it is computed from the same per-bin sum / sumsq / count accumulators the maps are
%   drawn from, so nothing is re-read and the numbers match REGION_SEASON_THREE_WAY
%   exactly. Note the regions are ORBIT-POSITION boxes, not lat/lon polygons -- see the
%   header of DEFINE_SIGMA_REGIONS.
%
%   Outline shape: each region is clipped to the BOUNDING BOX of its sampled cells, so
%   its top, bottom and side edges run straight and unsampled cells are never traced --
%   no crenellation along the sparse first/last along-track rows, and no notch where the
%   polar rows near the orbit apex are sparse. The stepped R4/R5/R6 boundary and the
%   R5/R6 half-swath split are region geometry, not sampling artefacts, and are drawn as
%   they are.
%
%     'ShowRegions'     true   Draw the outlines + annotations.
%     'Regions'         []     Region struct array from DEFINE_SIGMA_REGIONS; [] loads
%                              <DataDir>/sigma_regions_c8_r64.mat if present, else calls
%                              DEFINE_SIGMA_REGIONS to build it.
%     'RegionLineWidth' 2.5    Outline thickness.
%     'SigmaShow'       'all'  'all'  -> sigma_A/M/B (the whole triple)
%                              'pair' -> only the two instruments of the plotted pair
%                              'none' -> N and bias only.
%     'LabelBackground' false  Set true for a white backdrop behind the annotation. Off
%                              by default: with the parula default and the muted 0-1
%                              colour range the plain black text reads, and the backdrop
%                              hid map cells.
%     'LabelFontDelta'  -1     Points added to the title font size for the annotation.
%
%   The three following options are PER REGION: pass a 1x6 cell array (region 1 ... 6, an
%   empty entry taking the default), or a single value to apply to every region.
%
%     'LabelFontSize'   {}     Font size in points; [] uses the title size plus
%                              'LabelFontDelta'. E.g. {8, [], [], [], 7, 7}.
%     'LabelColor'      {}     Text colour; [] uses black. E.g. {'w', [], [], 'k', [], []}.
%     'LabelPlace'  {'left','left','left','auto','auto','auto'}
%                              Where the statistics sit across-track:
%                                'left' | 'centre' | 'right' -- centred in that half;
%                                'auto' -- the widest run of across-track bins deep
%                                          enough to hold the label, which is what shifts
%                                          region 4's numbers left of the region-6 lump
%                                          arching up into it.
%                              Vertically the statistics are always at the middle of the
%                              region's along-track extent. The region NAME is not
%                              affected: it always sits in the lower-right corner.
%     'LabelNudge'  {[],[],[],[],[],[3 -1]}
%                              Final offset of the statistics from wherever 'LabelPlace'
%                              put them, as [dx dy] in CHARACTERS and TEXT LINES (dy > 0
%                              is up). The default nudges region 6 three characters right
%                              and one line down, clear of the region-5 divider.
%
%   Returns a struct ST with, per pair, the 3-D stack std(:,:,season) and the pooled
%   std vector, plus the season tags, the shared colour limits used, and (when the
%   overlay is on) ST.regionStats, a table of the per-region per-season N / mean
%   differences / three-way sigmas that the annotations report.
%
%   Examples:
%     plot_seasonal_std_maps;
%     plot_seasonal_std_maps('MinCount', 25);
%     plot_seasonal_std_maps('SigmaShow', 'pair');       % less clutter in small regions
%     plot_seasonal_std_maps('ShowRegions', false);      % the pre-Task-#12 figures
%     ST = plot_seasonal_std_maps('Save', true);
%
%   See also MATCHUP_ORBIT_POSITION_MAP, DEFINE_SIGMA_REGIONS, REGION_SEASON_THREE_WAY.

    defDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');

    p = inputParser;
    p.addParameter('DataDir',  defDir, @ischar);
    p.addParameter('Seasons',  {'DJF', 'MAM', 'JJA', 'SON'}, @iscellstr);
    p.addParameter('SeasonNames', {}, @(c) isempty(c) || iscellstr(c) || isstring(c));
    p.addParameter('Pattern',  'matchups_filtered_orbitpos_all_%s_c8_r64.mat', @ischar);
    p.addParameter('MinCount', 10,    @(x) isscalar(x) && x >= 0);
    p.addParameter('ClipPct',  2,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.addParameter('Colormap', 'parula', @(c) ischar(c) || isstring(c) || (isnumeric(c) && size(c,2) == 3));
    p.addParameter('Range',    {[0 1], [0 1], [0 1]}, @(c) isempty(c) || iscell(c));
    p.addParameter('Save',     false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('ShowRegions',     true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Regions',         [],    @(x) isempty(x) || isstruct(x));
    p.addParameter('RegionLineWidth', 2.5,   @(x) isscalar(x) && x > 0);
    p.addParameter('SigmaShow',       'all', @(s) any(strcmpi(s, {'all','pair','none'})));
    p.addParameter('LabelBackground', false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('LabelFontDelta',  -1,    @(x) isscalar(x));
    p.addParameter('LabelFontSize',   {},    @(x) isempty(x) || iscell(x) || isscalar(x));
    p.addParameter('LabelColor',      {},    @(x) isempty(x) || iscell(x) || ischar(x) || ...
                                                  isstring(x) || isnumeric(x));
    p.addParameter('LabelPlace', {'left','left','left','auto','auto','auto'}, ...
                                             @(x) isempty(x) || iscell(x) || ischar(x) || isstring(x));
    p.addParameter('LabelNudge', {[], [], [], [], [], [3 -1]}, ...
                                             @(x) isempty(x) || iscell(x) || (isnumeric(x) && numel(x) == 2));
    p.parse(varargin{:});
    opt = p.Results;
    opt.SigmaShow = lower(opt.SigmaShow);

    nS    = numel(opt.Seasons);
    pairs = {'AM', 'AB', 'MB'};
    plab  = {'AMSR-E - MODIS', 'AMSR-E - buoy', 'MODIS - buoy'};

    % ---- Load the seasonal files -----------------------------------------
    Sall = cell(1, nS);
    for s = 1:nS
        f = resolve_file(opt.DataDir, opt.Pattern, opt.Seasons{s});
        L = load(f);
        if ~isfield(L, 'S')
            error('plot_seasonal_std_maps:noS', 'File %s has no variable S.', f);
        end
        Sall{s} = L.S;
        fprintf('Loaded %-3s : %s\n', opt.Seasons{s}, f);
    end

    % ---- Regions for the overlay (Task #12) -------------------------------
    REG = [];
    if opt.ShowRegions
        REG = resolve_regions(opt);
        if isempty(REG)
            warning('plot_seasonal_std_maps:noRegions', ...
                    'Region definition unavailable; drawing the maps without the overlay.');
            opt.ShowRegions = false;
        elseif ~isequal(size(REG(1).mask), size(Sall{1}.count))
            warning('plot_seasonal_std_maps:gridMismatch', ...
                    ['Region grid is %dx%d but the seasonal maps are %dx%d; ' ...
                     'skipping the overlay.'], size(REG(1).mask, 1), size(REG(1).mask, 2), ...
                    size(Sall{1}.count, 1), size(Sall{1}.count, 2));
            opt.ShowRegions = false;
        end
    end

    % ---- Per-bin std for every pair and season ---------------------------
    ST = struct('seasons', {opt.Seasons});
    for k = 1:numel(pairs)
        pr = pairs{k};
        stk = [];
        pooled = nan(1, nS);
        for s = 1:nS
            S  = Sall{s};
            sd = bin_std(S.(['sum' pr]), S.(['sumsq' pr]), S.count);   % per-bin std
            if isempty(stk), stk = nan([size(sd), nS]); end
            stk(:, :, s)  = sd;                                        %#ok<AGROW>
            pooled(s)     = grand_std(S.(['sum' pr]), S.(['sumsq' pr]), S.count);
        end
        ST.(['std' pr])    = stk;
        ST.(['pooled' pr]) = pooled;
    end

    % ---- Print the pooled (grand) std table ------------------------------
    fprintf('\nPooled (grand) standard deviation over all matchups in each season [degC]:\n');
    fprintf('%-6s %10s %10s %10s %10s\n', 'season', 'N', 'std(A-M)', 'std(A-B)', 'std(M-B)');
    for s = 1:nS
        fprintf('%-6s %10d %10.4f %10.4f %10.4f\n', opt.Seasons{s}, ...
                round(sum(Sall{s}.count(:))), ST.pooledAM(s), ST.pooledAB(s), ST.pooledMB(s));
    end
    fprintf('\n');

    % Resolve the colour map once (name or Nx3 matrix; default jet).
    cmap = resolve_cmap(opt.Colormap);

    % ---- One quad figure per pair ----------------------------------------
    ST.clim = struct();
    for k = 1:numel(pairs)
        pr  = pairs{k};
        stk = ST.(['std' pr]);

        % Blank sparse bins for display only.
        for s = 1:nS
            m = Sall{s}.count < opt.MinCount;
            tmp = stk(:, :, s);  tmp(m) = NaN;  stk(:, :, s) = tmp;
        end

        % Shared colour scale across the four seasons ('Range' overrides).
        [lo, hi] = pick_range(opt.Range, k, stk, opt.ClipPct);
        ST.clim.(pr) = [lo hi];

        fig = figure('Name', sprintf('std(%s) by season', plab{k}), 'Color', 'w', ...
                     'Position', fig_pos(980, 940, opt.ShowRegions));
        tl = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');
        title(tl, sprintf(['Per-bin standard deviation of %s by orbit position   ' ...
                           '\n (shared scale %.3f-%.3f \\circC; bins < %d matchups blanked). ' ...
                           'Lines: nadir (black), equator (magenta).%s'], ...
                          plab{k}, lo, hi, opt.MinCount, region_note(opt)), 'Interpreter', 'tex');

        for s = 1:nS
            ax = nexttile(tl, s);
            S  = Sall{s};
            draw_map(ax, stk(:, :, s), [lo hi], cmap, S);
            title(ax, {['\bf ' plab{k}], sprintf('%s   (N = %s)', season_label(opt, s), ...
                       addcomma(round(sum(S.count(:)))))}, 'Interpreter', 'tex');
            if opt.ShowRegions, overlay_regions(ax, REG, S, pr, opt); end
        end

        if opt.Save
            outPdf = fullfile(opt.DataDir, sprintf('seasonal_std_%s.pdf', pr));
            exportgraphics(fig, outPdf, 'ContentType', 'vector');
            fprintf('Saved %s\n', outPdf);
        end
    end

    % ---- Entire-period std (all four seasons combined), one plot per pair -
    % The four seasons together ARE the whole record, so summing their per-bin sums /
    % sums-of-squares / counts and only THEN forming the std gives the exact
    % entire-period std (not an average of the four seasonal maps).
    [countAll, sumP, sumsqP, Spool] = pool_frames(Sall, pairs);
    ST.periodClim   = struct();
    ST.pooledPeriod = struct();
    for k = 1:numel(pairs)
        pr    = pairs{k};
        F     = bin_std(sumP.(pr), sumsqP.(pr), countAll);
        Fdisp = F;  Fdisp(countAll < opt.MinCount) = NaN;
        ST.(['std' pr 'All']) = F;
        ST.pooledPeriod.(pr)  = grand_std(sumP.(pr), sumsqP.(pr), countAll);

        [lo, hi] = pick_range(opt.Range, k, Fdisp, opt.ClipPct);
        ST.periodClim.(pr) = [lo hi];

        fig = figure('Name', sprintf('std(%s) entire period', plab{k}), 'Color', 'w', ...
                     'Position', fig_pos(640, 900, opt.ShowRegions));
        tl = tiledlayout(fig, 1, 1, 'Padding', 'compact', 'TileSpacing', 'compact');
        % Kept to short lines: this figure is narrow and a tiledlayout title does not wrap.
        title(tl, sprintf(['Entire-period (all seasons combined) per-bin standard ' ...
                           'deviation of %s \\newline (scale %.3f-%.3f \\circC; bins < %d ' ...
                           'matchups blanked) \\newline Lines: nadir (black), ' ...
                           'equator (magenta)%s'], ...
                          plab{k}, lo, hi, opt.MinCount, region_note(opt)), 'Interpreter', 'tex');
        ax = nexttile(tl, 1);
        draw_map(ax, Fdisp, [lo hi], cmap, Spool);
        title(ax, {['\bf ' plab{k}], sprintf('entire period, all seasons   (N = %s)', ...
                   addcomma(round(sum(countAll(:)))))}, 'Interpreter', 'tex');
        if opt.ShowRegions, overlay_regions(ax, REG, Spool, pr, opt); end

        if opt.Save
            outPdf = fullfile(opt.DataDir, sprintf('period_std_%s.pdf', pr));
            exportgraphics(fig, outPdf, 'ContentType', 'vector');
            fprintf('Saved %s\n', outPdf);
        end
    end

    fprintf('Entire period (all seasons combined) pooled std [degC]:\n');
    fprintf('%-6s %10d %10.4f %10.4f %10.4f\n', 'ALL', round(sum(countAll(:))), ...
            ST.pooledPeriod.AM, ST.pooledPeriod.AB, ST.pooledPeriod.MB);
    fprintf('\n');

    % ---- The numbers annotated on the panels, as a table ------------------
    if opt.ShowRegions
        ST.regionStats = region_stats_table(REG, [Sall, {Spool}], ...
                                            [opt.Seasons, {'ALL'}]);
        print_region_stats(ST.regionStats, REG);
    end
end

% ======================================================================
function s = season_label(opt, k)
% Panel label for season k: the season's name followed by its month letters, e.g.
% "Winter (DJF)". The names are NORTHERN-hemisphere: these maps are global and every
% panel pools both hemispheres, so DJF is equally the southern summer. Override with
% 'SeasonNames' (aligned with 'Seasons') if that is misleading for a given audience.
    tag = opt.Seasons{k};
    if ~isempty(opt.SeasonNames)
        nm = cellstr(opt.SeasonNames);
        if k <= numel(nm) && ~isempty(nm{k})
            s = sprintf('%s (%s)', nm{k}, tag);
            return
        end
    end
    known = struct('DJF', 'Winter', 'MAM', 'Spring', 'JJA', 'Summer', 'SON', 'Autumn');
    key = upper(tag);
    if isvarname(key) && isfield(known, key)
        s = sprintf('%s (%s)', known.(key), tag);
    else
        s = tag;
    end
end

% ======================================================================
function pos = fig_pos(w, h, bigger)
% Figure position. With the region overlay on, the panels are enlarged ~25 % so the
% annotations -- which are drawn at the panel title's font size, as asked -- fit inside
% the thinner regions. Clamped to the screen so nothing lands off-display.
    if bigger, w = round(1.20 * w);  h = round(1.30 * h); end
    ss = get(0, 'ScreenSize');
    w  = min(w, ss(3) - 80);
    h  = min(h, ss(4) - 140);
    pos = [40, max(40, ss(4) - h - 90), w, h];
end

% ======================================================================
function REG = resolve_regions(opt)
% The six sigma-homogeneous regions: as supplied, else from the saved definition, else
% built from the annual orbit-position files by DEFINE_SIGMA_REGIONS (which lives in the
% sibling geo_temporal_sigma_analysis issue folder).
    REG = opt.Regions;
    if ~isempty(REG), return; end

    f = fullfile(opt.DataDir, 'sigma_regions_c8_r64.mat');
    if isfile(f)
        L = load(f, 'R');
        if isfield(L, 'R'), REG = L.R;  fprintf('Loaded regions : %s\n', f);  return; end
    end

    here = fileparts(mfilename('fullpath'));
    sib  = fullfile(here, '..', '..', 'geo_temporal_sigma_analysis', 'Matlab');
    if isfolder(sib), addpath(sib); end
    if exist('define_sigma_regions', 'file')
        REG = define_sigma_regions('DataDir', opt.DataDir, 'Plot', false, 'Save', false);
    else
        REG = [];
    end
end

% ======================================================================
function st = region_stats(S, m)
% N, the three mean differences and the three-way sigma triple over the bins of mask m,
% from the additive per-bin accumulators (identical to REGION_SEASON_THREE_WAY).
    prs = {'AM', 'AB', 'MB'};
    n   = sum(S.count(m));
    st  = struct('N', n);
    V   = struct();
    for q = 1:numel(prs)
        pr = prs{q};
        s1 = sum(S.(['sum'   pr])(m));
        s2 = sum(S.(['sumsq' pr])(m));
        st.(['mean' pr]) = s1 / max(n, 1);
        V.(pr) = (s2 - s1^2 / max(n, 1)) / max(n - 1, 1);
    end
    if n < 3
        [st.sigA, st.sigM, st.sigB] = deal(NaN);
        return
    end
    st.sigA = pos_sqrt(0.5 * (V.AM + V.AB - V.MB));
    st.sigM = pos_sqrt(0.5 * (V.AM + V.MB - V.AB));
    st.sigB = pos_sqrt(0.5 * (V.AB + V.MB - V.AM));
end

% ======================================================================
function s = pos_sqrt(v)
% sqrt of a recovered variance; NaN if it came out negative (which the uncorrelated-error
% assumption cannot produce, so it must be visible rather than clamped to zero).
    if v >= 0, s = sqrt(v); else, s = NaN; end
end

% ======================================================================
function overlay_regions(ax, REG, S, pr, opt)
% Outline each region in thick black and annotate its centre with N, the mean of the
% plotted difference, and the three-way sigmas, at the panel title's font size.
    ref   = reference_occupancy(REG);
    fsDef = max(4, get(get(ax, 'Title'), 'FontSize') + opt.LabelFontDelta);
    hold(ax, 'on');
    for k = 1:numel(REG)
        m = tidy_mask(REG(k).mask, ref);
        if ~any(m(:)), continue; end
        outline_mask(ax, m, opt.RegionLineWidth);

        fs  = per_region(opt.LabelFontSize, k, fsDef);
        col = per_region(opt.LabelColor,    k, 'k');

        st  = region_stats(S, REG(k).mask);
        % Two short lines: at the title's font size a wordier label does not fit inside
        % the thinner regions (R5/R6 are 7-11 along-track bins tall and share a row), and
        % the sigma ordering is spelled out in the figure's super-title. The region's own
        % name is drawn separately, in the corner, so it never crowds the numbers.
        mu = st.(['mean' pr]);
        if abs(mu) < 0.005, mu = 0; end                % do not print a signed "-0.00"
        txt = {sprintf('N = %s  \\mu = %+.2f', addcomma(round(st.N)), mu)};
        switch opt.SigmaShow
            case 'all'
                txt{end+1} = sprintf('\\sigma = %.2f / %.2f / %.2f', ...
                                     st.sigA, st.sigM, st.sigB);      %#ok<AGROW>
            case 'pair'
                s1 = pr(1);  s2 = pr(2);
                txt{end+1} = sprintf('\\sigma_%s = %.2f  \\sigma_%s = %.2f', ...
                                     s1, st.(['sig' s1]), s2, st.(['sig' s2])); %#ok<AGROW>
        end

        [cx, cy] = label_anchor(m, numel(txt), per_region(opt.LabelPlace, k, 'auto'));
        nud = per_region(opt.LabelNudge, k, [0 0]);
        if any(nud ~= 0)
            [dxChar, dyLine] = text_step(ax, fs);
            cx = cx + nud(1) * dxChar;
            cy = cy + nud(2) * dyLine;
        end
        h = text(ax, cx, cy, txt, 'Color', col, 'FontSize', fs, ...
                 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                 'Interpreter', 'tex', 'Clipping', 'on');
        if opt.LabelBackground
            set(h, 'BackgroundColor', [1 1 1 ], 'EdgeColor', 'k', 'Margin', 1.5);
        end

        % Region name, tucked into the region's lower-right corner.
        [nx, ny] = lower_right_corner(m);
        text(ax, nx, ny, REG(k).name, 'Color', col, 'FontSize', fs, 'FontWeight', 'bold', ...
             'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', ...
             'Interpreter', 'tex', 'Clipping', 'on');
    end
    hold(ax, 'off');
end

% ======================================================================
function v = per_region(spec, k, dflt)
% Resolve a per-region presentation option. SPEC may be empty (use the default), a cell
% array with one entry per region (an empty entry falls back to the default), or a single
% value applied to every region.
    v = dflt;
    if isempty(spec), return; end
    if iscell(spec)
        if k <= numel(spec) && ~isempty(spec{k}), v = spec{k}; end
    else
        v = spec;
    end
end

% ======================================================================
function [dxChar, dyLine] = text_step(ax, fs)
% One character of width and one line of height, converted from points into the axes'
% data units (across-track bins, along-track bins), so a label nudge can be specified in
% characters and lines rather than in bins.
    old = get(ax, 'Units');
    set(ax, 'Units', 'points');
    pos = get(ax, 'Position');
    set(ax, 'Units', old);
    dxChar = 0.55 * fs * diff(xlim(ax)) / max(pos(3), eps);   % mean glyph width ~ 0.55 em
    dyLine = 1.20 * fs * diff(ylim(ax)) / max(pos(4), eps);   % single-spaced line height
end

% ======================================================================
function [x, y] = lower_right_corner(m2)
% Just inside the lower-right corner of the region -- the bottom of its rightmost
% across-track bin, which for R4 is where the region actually starts on that side (its
% lower boundary is the stepped sigma line, not a straight edge).
    c = find(any(m2, 2));
    r = find(m2(c(end), :));
    x = c(end) + 0.42;
    y = r(1) - 0.42;
end

% ======================================================================
function m2 = tidy_mask(mask, ref)
% The shape actually outlined: the region clipped to the BOUNDING BOX of its sampled
% cells, not to the sampled cells themselves. Tracing the cells crenellates the top and
% bottom edges (the sparse first/last along-track rows) and cuts a notch into the side
% where the polar rows near the orbit apex are sparse. Clipping to the box instead gives
% straight top, bottom and side edges and no notch, while leaving the region's own
% geometry inside the box untouched -- so the stepped R4/R5/R6 boundary line and the
% R5/R6 half-swath split are drawn exactly as defined.
    m2 = false(size(mask));
    m  = mask & ref;
    if ~any(m(:)), return; end

    c = find(any(m, 2));  r = find(any(m, 1));       % dim1 across-track, dim2 along-track
    m2(c(1):c(end), r(1):r(end)) = mask(c(1):c(end), r(1):r(end));
end

% ======================================================================
function ref = reference_occupancy(REG)
% Bins that carried matchups in the map the regions were cut from. Used so the outlines
% are IDENTICAL on every panel instead of following each season's own ragged edge.
    ref = [];
    if isfield(REG(1), 'grid') && isfield(REG(1).grid, 'sdAB')
        ref = isfinite(REG(1).grid.sdAB);
    end
    if isempty(ref)
        ref = false(size(REG(1).mask));
        for k = 1:numel(REG), ref = ref | REG(k).mask; end
    end
end

% ======================================================================
function outline_mask(ax, m, lw)
% Draw the cell-edge boundary of a logical mask (dim1 -> x, dim2 -> y).
    [nC, nR] = size(m);
    for i = 1:nC
        for j = 1:nR
            if ~m(i, j), continue; end
            x0 = i - 0.5;  x1 = i + 0.5;  y0 = j - 0.5;  y1 = j + 0.5;
            if i == 1  || ~m(i-1, j), plot(ax, [x0 x0], [y0 y1], 'k-', 'LineWidth', lw); end
            if i == nC || ~m(i+1, j), plot(ax, [x1 x1], [y0 y1], 'k-', 'LineWidth', lw); end
            if j == 1  || ~m(i, j-1), plot(ax, [x0 x1], [y0 y0], 'k-', 'LineWidth', lw); end
            if j == nR || ~m(i, j+1), plot(ax, [x0 x1], [y1 y1], 'k-', 'LineWidth', lw); end
        end
    end
end

% ======================================================================
function [cx, cy] = label_anchor(m2, nLines, place)
% Where to put a region's statistics. Vertically: always the middle of the region's
% along-track extent. Horizontally, per PLACE:
%   'left' / 'centre' / 'right'  the middle of that half (or of the whole width);
%   'auto'                       the centre of the WIDEST run of across-track bins over
%                                which the region is deep enough to hold the label -- what
%                                keeps region 4's numbers off the lump of region 6 arching
%                                up into it. For a plain band that is the full width.
    cx = NaN;  cy = NaN;
    rows = find(any(m2, 1));
    cols = find(any(m2, 2));
    if isempty(rows), return; end
    cy = (rows(1) + rows(end)) / 2;
    c1 = cols(1);  c2 = cols(end);  cm = (c1 + c2) / 2;

    switch lower(char(place))
        case 'left',              cx = (c1 + cm) / 2;  return
        case 'right',             cx = (cm + c2) / 2;  return
        case {'centre', 'center'}, cx = cm;            return
    end

    cx = cm;
    half = max(1, ceil((nLines + 1) / 2));         % conservative vertical footprint
    band = max(rows(1), round(cy) - half) : min(rows(end), round(cy) + half);
    ok   = all(m2(:, band), 2);
    if ~any(ok), return; end

    d  = diff([false; ok(:); false]);
    b1 = find(d ==  1);
    b2 = find(d == -1) - 1;
    [~, w] = max(b2 - b1);
    cx = (b1(w) + b2(w)) / 2;
end

% ======================================================================
function T = region_stats_table(REG, frames, labels)
% Region x frame table of exactly what the annotations report.
    rows = cell(1, numel(REG) * numel(frames));
    n = 0;
    for k = 1:numel(REG)
        for s = 1:numel(frames)
            st = region_stats(frames{s}, REG(k).mask);
            n = n + 1;
            rows{n} = table(string(REG(k).name), string(labels{s}), st.N, ...
                            st.meanAM, st.meanAB, st.meanMB, st.sigA, st.sigM, st.sigB, ...
                            'VariableNames', {'region','season','N','meanAM','meanAB', ...
                                              'meanMB','sigA','sigM','sigB'});
        end
    end
    T = vertcat(rows{1:n});
end

% ======================================================================
function print_region_stats(T, REG)
    fprintf(['Region statistics annotated on every panel (regions are orbit-position\n' ...
             'boxes, not lat/lon polygons -- see DEFINE_SIGMA_REGIONS):\n']);
    fprintf('%-4s %-6s %10s  %9s %9s %9s   %7s %7s %7s\n', 'reg', 'season', 'N', ...
            'mean A-M', 'mean A-B', 'mean M-B', 'sigma_A', 'sigma_M', 'sigma_B');
    for k = 1:numel(REG)
        idx = find(T.region == REG(k).name)';
        for i = idx
            fprintf('%-4s %-6s %10s  %+9.4f %+9.4f %+9.4f   %7.4f %7.4f %7.4f\n', ...
                    T.region(i), T.season(i), addcomma(round(T.N(i))), ...
                    T.meanAM(i), T.meanAB(i), T.meanMB(i), ...
                    T.sigA(i), T.sigM(i), T.sigB(i));
        end
    end
    fprintf('\n');
end

% ======================================================================
function s = region_note(opt)
% Sentence appended to a figure's super-title when the region overlay is on.
    if ~opt.ShowRegions
        s = '';
    elseif strcmp(opt.SigmaShow, 'all')
        s = ['\newline Thick black: the 6 \sigma-regions; label: N, \mu, ' ...
             '\sigma_{AMSR-E}/\sigma_{MODIS}/\sigma_{buoy}'];
    else
        s = '\newline Thick black: the 6 \sigma-regions; label: N, \mu, three-way \sigma';
    end
end

% ======================================================================
function draw_map(ax, F, lims, cmap, S)
% imagesc a binned map (along-track vertical), fixed clim/colormap, nadir+equator dressed.
    imagesc(ax, F', 'AlphaData', ~isnan(F'));
    set(ax, 'Color', [.85 .85 .85], 'YDir', 'normal');
    clim(ax, lims);  colormap(ax, cmap);  colorbar(ax);
    dress_axes(ax, S);
end

% ======================================================================
function cm = resolve_cmap(c)
% Colour map from a name ('jet','parula',...) or an Nx3 matrix.
    if ischar(c) || (isstring(c) && isscalar(c))
        cm = feval(char(c), 256);
    elseif isnumeric(c) && ~isempty(c) && size(c, 2) == 3
        cm = c;
    else
        error('plot_seasonal_std_maps:badColormap', ...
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
function [countAll, sumP, sumsqP, Spool] = pool_frames(Sall, pairs)
% Sum the additive per-bin accumulators over all supplied frames (seasons), and build a
% synthetic geometry struct (count-weighted meanLat, rowCount-weighted nadirLat) for the
% nadir/equator overlays and latitude labels of the pooled map.
    nS = numel(Sall);
    countAll = zeros(size(Sall{1}.count));
    sumP = struct();  sumsqP = struct();
    for k = 1:numel(pairs)
        sumP.(pairs{k})   = zeros(size(countAll));
        sumsqP.(pairs{k}) = zeros(size(countAll));
    end
    latW = zeros(size(countAll));
    haveNadir = isfield(Sall{1}, 'nadirLat');
    if haveNadir
        nadirW = zeros(size(Sall{1}.nadirLat(:)'));
        rowW   = zeros(size(nadirW));
    end
    for s = 1:nS
        S = Sall{s};
        countAll = countAll + S.count;
        for k = 1:numel(pairs)
            sumP.(pairs{k})   = sumP.(pairs{k})   + S.(['sum'   pairs{k}]);
            sumsqP.(pairs{k}) = sumsqP.(pairs{k}) + S.(['sumsq' pairs{k}]);
        end
        if isfield(S, 'meanLat')
            latC = S.meanLat .* S.count;  latC(~isfinite(latC)) = 0;
            latW = latW + latC;
        end
        if haveNadir && isfield(S, 'rowCount')
            nl = S.nadirLat(:)';  rc = S.rowCount(:)';
            good = isfinite(nl) & isfinite(rc);
            nadirW(good) = nadirW(good) + nl(good) .* rc(good);
            rowW(good)   = rowW(good)   + rc(good);
        end
    end
    Spool = struct();
    Spool.count   = countAll;
    for k = 1:numel(pairs)                 % keep the pooled accumulators: the region
        Spool.(['sum'   pairs{k}]) = sumP.(pairs{k});    % overlay needs them to form the
        Spool.(['sumsq' pairs{k}]) = sumsqP.(pairs{k});  % entire-period region statistics
    end
    Spool.meanLat = latW ./ countAll;  Spool.meanLat(countAll == 0) = NaN;
    if haveNadir
        nadirLat = nadirW ./ max(rowW, eps);  nadirLat(rowW == 0) = NaN;
        Spool.nadirLat = nadirLat(:);
    end
    Spool.meta = Sall{1}.meta;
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
% Pooled std over ALL matchups (all bins combined): the exact std of the full
% difference sample for the season, from the same sums.
    N  = sum(n(:));
    S1 = sum(s1(:));
    S2 = sum(s2(:));
    if N < 2, g = NaN; return; end
    v = (S2 - (S1.^2) / N) / (N - 1);
    g = sqrt(max(v, 0));
end

% ======================================================================
function dress_axes(ax, S)
% Latitude y-axis (along-track vertical), across-track pixel x-axis, nadir + equator.
    colBin   = get_field(S.meta, 'colBin', 8);
    nadirPix = get_field(S.meta, 'nadirPix', (size(S.count, 1) * colBin - 1) / 2);
    nCB      = size(S.count, 1);
    nRB      = size(S.count, 2);

    xlabel(ax, 'across-track pixel');
    nx = 5;
    xt = unique(round(linspace(1, nCB, nx)));
    set(ax, 'XTick', xt, 'XTickLabel', ...
        arrayfun(@(i) sprintf('%.0f', (i - 0.5) * colBin - 0.5), xt, 'UniformOutput', false));

    lat = [];
    if isfield(S, 'nadirLat'), lat = S.nadirLat(:)'; end
    if ~isempty(lat) && any(isfinite(lat))
        nt = 9;
        ti = unique(round(linspace(1, nRB, nt)));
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
        contour(ax, S.meanLat', [0 0], 'LineColor', 'm', 'LineWidth', 0.75);
    end
    hold(ax, 'off');
    ylim(ax, [0.5 nRB + 0.5]);
end

% ======================================================================
function f = resolve_file(dataDir, pattern, tag)
% Build the file path for a season tag; fall back to upper/lower case if needed.
    cands = unique({tag, upper(tag), lower(tag)}, 'stable');
    for i = 1:numel(cands)
        f = fullfile(dataDir, sprintf(pattern, cands{i}));
        if isfile(f), return; end
    end
    error('plot_seasonal_std_maps:missing', ...
          'No file for season "%s" in %s (tried: %s)', tag, dataDir, ...
          strjoin(cellfun(@(c) sprintf(pattern, c), cands, 'UniformOutput', false), ', '));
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
