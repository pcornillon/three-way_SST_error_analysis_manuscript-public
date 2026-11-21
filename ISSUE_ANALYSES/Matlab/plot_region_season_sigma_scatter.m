function S = plot_region_season_sigma_scatter(varargin)
%PLOT_REGION_SEASON_SIGMA_SCATTER  sigma_AMSR-E against sigma_MODIS, 24 strata.
%
%   Scatters the 24 region x season pairs of the section-2 table of
%   ISSUE_ANALYSES/geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md --
%   by default sigma_AMSR-E on x against sigma_MODIS on y, one point per stratum.
%   COLOUR identifies the orbit-position region (R1..R6), MARKER SHAPE the season, so
%   the two ways the 24 strata were cut are separable by eye.
%
%   The point of the plot is observation 1 of that note: sigma_MODIS is largest in
%   exactly the strata where sigma_AMSR-E is smallest. If that holds, these 24 points
%   fall on a downward trend, and the printed correlation says how tight it is.
%   BE CAREFUL WITH THE READING. An anti-correlation is what a real physical trade-off
%   looks like AND what a violation of the uncorrelated-error assumption looks like,
%   because the three-way algebra moves variance between sigma_A and sigma_M whenever
%   A and B share error: sigma_A^2 = 1/2(V_AM + V_AB - V_MB) and
%   sigma_M^2 = 1/2(V_AM + V_MB - V_AB) differ only in the sign of V_AB - V_MB, so any
%   error in that difference pushes the two sigmas in OPPOSITE directions. Some
%   anti-correlation is therefore built into the estimator and is not evidence of
%   anything on its own.
%
%   A least-squares line is drawn only as a visual aid; it is not a model of anything.
%
%   Name/Value options:
%     'DataDir'   <Dropbox three-way-analysis>  Where the cached .mat files live.
%     'Table'     []       24-row table from REGION_SEASON_THREE_WAY; [] loads
%                          <DataDir>/region_season_three_way.mat, recomputing it from
%                          the seasonal caches (seconds) if the file is absent.
%     'XVar'      'sigA'   Any numeric column: sigA | sigM | sigB | sdAM | ...
%     'YVar'      'sigM'
%     'SizeByN'   false    Scale the markers by sqrt(N), so the thinly populated
%                          strata stop looking as important as the crowded ones.
%     'Fit'       true     Draw the least-squares line.
%     'IsoVAM'    false    Overlay arcs of constant sd(A-M). Since sigma_A^2 +
%                          sigma_M^2 = Var(A-M) EXACTLY (the buoy terms cancel when the
%                          two three-way solutions are added -- verified on these 24
%                          strata to 8.6e-16 degC^2), every point lies on the circle of
%                          radius sd(A-M) through it. The arcs show that most of the
%                          apparent anti-correlation is that constraint rather than a
%                          finding. sigA-vs-sigM only. Writes a separate PNG.
%     'Decompose' false    Plot the DE-CONSTRAINED pair instead: sd(A-M) on x against
%                          the AMSR-E share sigma_A^2/(sigma_A^2+sigma_M^2) on y. Since
%                          the two sigmas carry only two independent numbers -- how big
%                          the A-M difference is, and how it splits -- these axes hold
%                          the same information with the identity divided out, and
%                          nothing about them is forced. Preferable to measuring the
%                          vertical distance from a fixed sd(A-M) contour, which has no
%                          non-arbitrary reference and, for a contour at 0.40, does not
%                          exist at all for the 13 strata whose sigma_A exceeds 0.40.
%     'RegionMeans' true   Draw one horizontal line per region at that region's annual
%                          mean of the y variable, in the region's own colour.
%     'Annual'    'mean'   How that annual mean is formed: 'mean' is the plain mean of
%                          the region's four seasonal values, 'weighted' weights them by
%                          matchup count (the two differ by at most 0.007 degC here),
%                          'none' suppresses the lines. NEITHER is the sigma that
%                          pooling the region's whole year of matchups would give --
%                          sigma is a square root of a variance and does not average.
%     'Axes'      []       Draw into an existing axes (e.g. a tile of a caller's
%                          layout) instead of creating a figure. Saving is skipped when
%                          this is given -- the caller owns the figure. Used by
%                          PLOT_SIGMA_APPENDIX_PAIR.
%     'Legend'    true     Draw the region and season legends. Turn off on the second
%                          panel of a pair, where they would repeat.
%     'Compact'   false    Two-line title instead of three, for a panel in a multi-panel
%                          figure.
%     'Save'      true     Write a PNG to 'OutDir'.
%     'OutDir'    <repo>/ISSUE_ANALYSES/geo_temporal_sigma_analysis
%     'Resolution' 200     dpi for the saved PNG.
%
%   Returns a struct with the figure handle, the two vectors plotted, Pearson r with
%   its p-value, the Spearman rank correlation, the least-squares coefficients and the
%   output filename.
%
%   Examples:
%     S = plot_region_season_sigma_scatter;                       % sigma_A vs sigma_M
%     plot_region_season_sigma_scatter('SizeByN', true);
%     plot_region_season_sigma_scatter('XVar','sigA', 'YVar','sigB');
%
%   See also PLOT_REGION_SEASON_SIGMA_MAPS, REGION_SEASON_THREE_WAY.

    defDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');

    p = inputParser;
    p.addParameter('DataDir',    defDir, @ischar);
    p.addParameter('Table',      [],     @(x) isempty(x) || istable(x));
    p.addParameter('XVar',       'sigA', @(s) ischar(s) || isstring(s));
    p.addParameter('YVar',       'sigM', @(s) ischar(s) || isstring(s));
    p.addParameter('SizeByN',    false,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Fit',        true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('RegionMeans', true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('IsoVAM',     false,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Decompose',  false,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Axes',       [],     @(x) isempty(x) || isa(x, 'matlab.graphics.axis.Axes'));
    p.addParameter('Legend',     true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('Compact',    false,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Annual',     'mean', @(s) any(strcmpi(s, {'mean','weighted','none'})));
    p.addParameter('Save',       true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',     default_outdir(), @ischar);
    p.addParameter('Resolution', 200,    @(x) isscalar(x) && x > 0);
    p.parse(varargin{:});
    opt = p.Results;
    opt.XVar = char(opt.XVar);  opt.YVar = char(opt.YVar);

    T = load_table(opt);

    % The de-constrained view. sigma_A^2 + sigma_M^2 = Var(A-M) exactly, so the pair
    % (sigma_A, sigma_M) carries only two independent numbers: how big the A-M
    % difference is, and how it splits between the two instruments. Plotting those two
    % against each other removes the constraint that manufactures the anti-correlation
    % in the raw scatter, with no arbitrary reference contour to choose.
    if opt.Decompose
        T.sdAMr  = sqrt(T.sigA.^2 + T.sigM.^2);          % = sd(A-M), the arc radius
        T.shareA = T.sigA.^2 ./ (T.sigA.^2 + T.sigM.^2); % AMSR-E share of that variance
        opt.XVar = 'sdAMr';   opt.YVar = 'shareA';
    end

    for f = {opt.XVar, opt.YVar}
        if ~ismember(f{1}, T.Properties.VariableNames)
            error('plot_region_season_sigma_scatter:column', ...
                  'Table has no column ''%s''.', f{1});
        end
    end

    x = T.(opt.XVar);   y = T.(opt.YVar);
    reg = string(T.region);   sea = string(T.season);
    regs = unique(reg, 'stable');   seas = unique(sea, 'stable');

    % ---- Statistics --------------------------------------------------------
    [Rp, Pp] = corrcoef(x, y);
    r  = Rp(1, 2);   pval = Pp(1, 2);
    rs = corrcoef(rank_of(x), rank_of(y));   rho = rs(1, 2);
    cf = polyfit(x, y, 1);

    fprintf('\n=== %s vs %s over the %d region x season strata ===\n', opt.XVar, opt.YVar, numel(x));
    fprintf('Pearson  r = %+.3f (p = %.2g)\n', r, pval);
    fprintf('Spearman rho = %+.3f\n', rho);
    fprintf('least squares: %s = %+.3f * %s %+.3f\n', opt.YVar, cf(1), opt.XVar, cf(2));

    % ---- Draw --------------------------------------------------------------
    colr = lines(numel(regs));
    mk   = {'o', 's', '^', 'd', 'v', 'p'};
    mk   = mk(1:min(numel(seas), numel(mk)));

    if isempty(opt.Axes)
        fh = figure('Name', sprintf('%s vs %s', opt.XVar, opt.YVar), 'Color', 'w', ...
                    'Position', [80 100 700 620]);
        ax = axes(fh);
    else
        ax = opt.Axes;                       % drawing into a caller's tiled layout
        fh = ancestor(ax, 'figure');
    end
    hold(ax, 'on');   grid(ax, 'on');   box(ax, 'on');
    set(ax, 'Layer', 'top', 'FontSize', 10);

    % Pin the limits to the data before anything else is drawn. The fit line and the
    % iso-sd(A-M) arcs both extend well beyond the points, and on auto limits the arcs
    % drag the view down to the origin and squash the 24 strata into a corner.
    xlim(ax, [min(x) max(x)] + [-1 1] * 0.06 * range(x));
    ylim(ax, [min(y) max(y)] + [-1 1] * 0.08 * range(y));

    % Arcs of constant sd(A-M). Because sigma_A^2 + sigma_M^2 = Var(A-M) exactly, every
    % stratum lies on the circle of radius sd(A-M) through it: the two satellite sigmas
    % cannot both be large unless the A-M difference variance is. Drawing the arcs turns
    % the scatter's anti-correlation from a "result" into the visible constraint it is,
    % and leaves the real information -- which arc a stratum sits on, and where along it.
    isoOK = opt.IsoVAM && strcmp(opt.XVar, 'sigA') && strcmp(opt.YVar, 'sigM');
    if opt.IsoVAM && ~isoOK
        warning('plot_region_season_sigma_scatter:isoAxes', ...
                'IsoVAM only applies to sigA vs sigM; ignored.');
    end
    if isoOK
        th = linspace(0, pi/2, 800);
        yl = ylim(ax);   xl = xlim(ax);
        for v = 0.40:0.05:0.70
            plot(ax, v * cos(th), v * sin(th), ':', 'Color', [0.7 0.7 0.7], ...
                 'LineWidth', 1);
            yLab = yl(2) - 0.03 * diff(yl);           % label where the arc meets the top
            if v > yLab
                xLab = sqrt(v^2 - yLab^2);
                if xLab > xl(1) && xLab < xl(2)
                    text(ax, xLab, yLab, sprintf('%.2f', v), 'Color', [0.45 0.45 0.45], ...
                         'FontSize', 8, 'HorizontalAlignment', 'center', ...
                         'VerticalAlignment', 'top', 'BackgroundColor', 'w', 'Margin', 0.5);
                end
            end
        end
        text(ax, xl(1) + 0.02 * diff(xl), yl(1) + 0.02 * diff(yl), ...
             'dotted: contours of sd(A-M)', 'Color', [0.45 0.45 0.45], 'FontSize', 8, ...
             'VerticalAlignment', 'bottom', 'Interpreter', 'none');
    end

    if opt.Fit
        xf = [min(x) max(x)] + [-1 1] * 0.02 * range(x);
        plot(ax, xf, polyval(cf, xf), '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.25);
    end

    % Region annual means of the y variable, drawn before the points so the points
    % sit on top. 'mean' is the plain mean of the four seasonal values; 'weighted'
    % weights them by the stratum's matchup count. Neither is the sigma that pooling
    % the region's whole year of matchups would give -- sigma does not average.
    yBar = nan(1, numel(regs));
    if opt.RegionMeans && ~strcmpi(opt.Annual, 'none')
        fprintf('region annual mean of %s (%s):\n', opt.YVar, lower(opt.Annual));
        for i = 1:numel(regs)
            m = reg == regs(i);
            if strcmpi(opt.Annual, 'weighted')
                yBar(i) = sum(y(m) .* T.N(m)) / sum(T.N(m));
            else
                yBar(i) = mean(y(m));
            end
            yline(ax, yBar(i), '-', char(regs(i)), 'Color', colr(i, :), ...
                  'LineWidth', 1.5, 'Alpha', 0.85, 'FontSize', 8, ...
                  'LabelHorizontalAlignment', 'left', 'LabelVerticalAlignment', 'bottom');
            fprintf('  %-3s %.4f\n', regs(i), yBar(i));
        end
    end

    if opt.SizeByN, sz = 30 + 220 * sqrt(T.N) / sqrt(max(T.N));
    else,           sz = 90 * ones(height(T), 1);
    end
    for k = 1:height(T)
        ir = find(regs == reg(k), 1);
        is = find(seas == sea(k), 1);
        scatter(ax, x(k), y(k), sz(k), colr(ir, :), mk{min(is, numel(mk))}, ...
                'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
    end

    % Two legends: colour = region, shape = season. Proxy handles, drawn off-axis.
    hR = gobjects(1, numel(regs));
    for i = 1:numel(regs)
        hR(i) = scatter(ax, nan, nan, 90, colr(i, :), 'o', 'filled', ...
                        'MarkerEdgeColor', 'k', 'DisplayName', char(regs(i)));
    end
    hS = gobjects(1, numel(seas));
    for i = 1:numel(seas)
        hS(i) = scatter(ax, nan, nan, 90, [0.35 0.35 0.35], mk{min(i, numel(mk))}, ...
                        'filled', 'MarkerEdgeColor', 'k', 'DisplayName', char(seas(i)));
    end
    if opt.Legend
        lg1 = legend(ax, hR, 'Location', 'northeast', 'FontSize', 9);
        title(lg1, 'region');
        ax2 = axes(fh, 'Position', get(ax, 'Position'), 'Visible', 'off');
        hS2 = copyobj(hS, ax2);
        lg2 = legend(ax2, hS2, 'Location', 'east', 'FontSize', 9);
        title(lg2, 'season');
        linkprop([ax ax2], 'Position');
    end

    xlabel(ax, axis_label(opt.XVar), 'Interpreter', 'tex');
    ylabel(ax, axis_label(opt.YVar), 'Interpreter', 'tex');
    if opt.Compact
        title(ax, sprintf(['\\bf %s against %s\\rm\\fontsize{9}\nPearson r = %+.3f, ' ...
                           'Spearman \\rho = %+.3f'], ...
                          short_label(opt.YVar), short_label(opt.XVar), r, rho), ...
              'Interpreter', 'tex', 'FontSize', 10);
    else
        title(ax, {sprintf('\\bf %s against %s, %d region \\times season strata', ...
                           short_label(opt.YVar), short_label(opt.XVar), numel(x)), ...
                   sprintf(['\\rm\\fontsize{9}Pearson r = %+.3f (p = %.1g),  ' ...
                            'Spearman \\rho = %+.3f%s'], r, pval, rho, ...
                           ternary(opt.Fit, sprintf(';  fit slope %+.2f', cf(1)), '')), ...
                   ternary(opt.Decompose, ...
                       ['\rm\fontsize{8}the two axes are unconstrained: ' ...
                        '\sigma_A^2 + \sigma_M^2 = Var(A-M) is already divided out'], ...
                       ['\rm\fontsize{8}some anti-correlation is intrinsic to the ' ...
                        'three-way estimator - see the header of this function'])}, ...
              'Interpreter', 'tex');
    end

    hold(ax, 'off');

    file = '';
    if opt.Save && isempty(opt.Axes)
        if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
        file = fullfile(opt.OutDir, sprintf('sigma_scatter_%s_vs_%s%s.png', ...
                        opt.XVar, opt.YVar, ternary(isoOK, '_isoVAM', '')));
        exportgraphics(fh, file, 'Resolution', opt.Resolution);
        fprintf('  wrote %s\n\n', file);
    end

    S = struct('fig', fh, 'x', x, 'y', y, 'xvar', opt.XVar, 'yvar', opt.YVar, ...
               'r', r, 'p', pval, 'rho', rho, 'fit', cf, 'file', file, ...
               'regions', regs, 'regionMean', yBar);
end

% ======================================================================
function s = axis_label(v)
% TeX label for a table column.
    switch v
        case 'sigA', s = '\sigma_{AMSR-E}  [\circC]';
        case 'sigM', s = '\sigma_{MODIS}  [\circC]';
        case 'sigB', s = '\sigma_{buoy}  [\circC]';
        case 'sdAM', s = 'sd(A-M)  [\circC]';
        case 'sdAB', s = 'sd(A-B)  [\circC]';
        case 'sdMB', s = 'sd(M-B)  [\circC]';
        case 'sdAMr', s = 'sd(A-M) = (\sigma_A^2 + \sigma_M^2)^{1/2}  [\circC]';
        case 'shareA', s = 'AMSR-E share of Var(A-M):  \sigma_A^2 / (\sigma_A^2 + \sigma_M^2)';
        otherwise,   s = strrep(v, '_', '\_');
    end
end

% ======================================================================
function s = short_label(v)
% The same label without the unit, for running text in a title. The two derived
% columns get their own short forms; their axis labels are far too long for one.
    switch v
        case 'sdAMr',  s = 'sd(A-M)';
        case 'shareA', s = 'the AMSR-E share of Var(A-M)';
        otherwise,     s = strtrim(erase(axis_label(v), '[\circC]'));
    end
end

% ======================================================================
function r = rank_of(v)
% Ascending ranks, ties given their average rank.
    [s, i] = sort(v(:));
    r = zeros(size(s));
    r(i) = 1:numel(s);
    j = 1;
    while j <= numel(s)
        k = j;
        while k < numel(s) && s(k + 1) == s(j), k = k + 1; end
        if k > j, r(i(j:k)) = mean(j:k); end
        j = k + 1;
    end
end

% ======================================================================
function T = load_table(opt)
    T = opt.Table;
    if ~isempty(T), return; end
    f = fullfile(opt.DataDir, 'region_season_three_way.mat');
    if isfile(f)
        L = load(f, 'T');   T = L.T;
        fprintf('Loaded %s\n', f);
    else
        fprintf('%s not found; recomputing from the seasonal caches.\n', f);
        T = region_season_three_way('DataDir', opt.DataDir, 'Save', false);
    end
end

% ======================================================================
function d = default_outdir()
    d = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'geo_temporal_sigma_analysis');
end

% ======================================================================
function s = ternary(c, a, b)
    if c, s = a; else, s = b; end
end
