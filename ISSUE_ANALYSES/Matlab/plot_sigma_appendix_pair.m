function S = plot_sigma_appendix_pair(varargin)
%PLOT_SIGMA_APPENDIX_PAIR  The two-panel sigma scatter figure for the appendix.
%
%   Peter's ruling, 2026-08-06: the appendix uses the DE-CONSTRAINED scatter, and it has
%   to sit beside the iso-sd(A-M) one, "since to really understand the de-constrained
%   one you need the isoVAM one". This draws them as a single two-panel figure so they
%   share styling, carry the legends once, and can be dropped into the appendix as one
%   \includegraphics.
%
%     (a) sigma_MODIS against sigma_AMSR-E, with dotted contours of constant sd(A-M).
%         The contours are the point of the panel: sigma_A^2 + sigma_M^2 = Var(A-M)
%         EXACTLY -- add the two three-way solutions and the buoy terms cancel -- so
%         every stratum lies on the circle of radius sd(A-M) through it. The apparent
%         anti-correlation (r = -0.849) is mostly that constraint, not a finding.
%
%     (b) The same 24 strata in the two coordinates the constraint leaves free: the
%         radius sd(A-M) on x, and the split -- the AMSR-E share sigma_A^2/Var(A-M) --
%         on y. Nothing about these axes is forced, so a pattern here is a result.
%
%   Panel (a) explains what panel (b) removed; panel (b) is where the numbers come from.
%
%   Both panels are drawn by PLOT_REGION_SEASON_SIGMA_SCATTER through its 'Axes' option,
%   so there is one implementation of the colour/marker coding, the region annual-mean
%   lines and the statistics. The individual PNGs remain available from that function.
%
%   Name/Value options are passed through to PLOT_REGION_SEASON_SIGMA_SCATTER, plus:
%     'Save'        true    Write the PNG to 'OutDir'.
%     'OutDir'      <repo>/ISSUE_ANALYSES/geo_temporal_sigma_analysis
%     'Resolution'  200     dpi.
%
%   Returns a struct with the figure handle, the two per-panel result structs and the
%   output filename.
%
%   Example:
%     S = plot_sigma_appendix_pair;
%
%   See also PLOT_REGION_SEASON_SIGMA_SCATTER, PLOT_REGION_SEASON_SIGMA_MAPS.

    p = inputParser;
    p.KeepUnmatched = true;
    p.addParameter('Save',       true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',     default_outdir(), @ischar);
    p.addParameter('Resolution', 200,   @(x) isscalar(x) && x > 0);
    p.addParameter('Format',     'png', @(s) any(strcmpi(s, {'png','pdf'})));
    p.parse(varargin{:});
    opt  = p.Results;
    pass = namedargs(p.Unmatched);

    fh = figure('Name', 'appendix sigma pair', 'Color', 'w', ...
                'Position', [60 100 1240 560]);
    tl = tiledlayout(fh, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    axA = nexttile(tl);
    Sa  = plot_region_season_sigma_scatter(pass{:}, 'Axes', axA, 'IsoVAM', true, ...
                                           'Compact', true, 'Legend', true, 'Save', false);

    axB = nexttile(tl);
    Sb  = plot_region_season_sigma_scatter(pass{:}, 'Axes', axB, 'Decompose', true, ...
                                           'Compact', true, 'Legend', false, 'Save', false);

    panel_tag(axA, '(a)');
    panel_tag(axB, '(b)');

    title(tl, {sprintf('\\bf Three-way \\sigma over the %d region \\times season strata', numel(Sa.x)), ...
               ['\rm\fontsize{9}(a) the constraint \sigma_A^2 + \sigma_M^2 = Var(A-M), ' ...
                'drawn as contours of sd(A-M);  (b) the same strata in the two ' ...
                'coordinates it leaves free'], ...
               ['\rm\fontsize{8}colour = orbit-position region, marker = season; ' ...
                'horizontal lines are each region''s annual mean']}, ...
          'Interpreter', 'tex', 'FontSize', 12);

    file = '';
    if opt.Save
        if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
        file = fullfile(opt.OutDir, ['sigma_appendix_pair.' lower(opt.Format)]);
        if strcmpi(opt.Format, 'pdf')
            exportgraphics(fh, file, 'ContentType', 'vector');
        else
            exportgraphics(fh, file, 'Resolution', opt.Resolution);
        end
        fprintf('  wrote %s\n', file);
    end

    S = struct('fig', fh, 'isoVAM', Sa, 'decomposed', Sb, 'file', file);
end

% ======================================================================
function panel_tag(ax, tag)
% (a) / (b) in the top-left corner, outside the data.
    xl = xlim(ax);   yl = ylim(ax);
    text(ax, xl(1) - 0.10 * diff(xl), yl(2) + 0.06 * diff(yl), tag, ...
         'FontSize', 13, 'FontWeight', 'bold', 'Clipping', 'off', ...
         'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
end

% ======================================================================
function c = namedargs(s)
% Struct of unmatched name/value pairs back into a cell array.
    f = fieldnames(s);
    c = cell(1, 2 * numel(f));
    for i = 1:numel(f)
        c{2*i - 1} = f{i};
        c{2*i}     = s.(f{i});
    end
end

% ======================================================================
function d = default_outdir()
    d = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'geo_temporal_sigma_analysis');
end
