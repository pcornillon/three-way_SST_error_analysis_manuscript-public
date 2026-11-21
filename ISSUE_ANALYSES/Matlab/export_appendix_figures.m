function files = export_appendix_figures(varargin)
%EXPORT_APPENDIX_FIGURES  Re-render the Appendix A figures as vector PDF.
%
%   The appendix figures were first produced as screen-resolution PNG. MDPI production
%   prefers vector, and converting raster to PDF adds a container without adding
%   resolution, so the fix is to re-render from the generating functions. This does
%   that for all three in one call, writing PDFs beside the existing PNGs in
%   ISSUE_ANALYSES/geo_temporal_sigma_analysis/ (the PNGs are left in place).
%
%   The three figures, in appendix order:
%
%     figA1  sigma_regions_map.pdf         DEFINE_SIGMA_REGIONS, the six regions
%                                          outlined on the sd(A-B) orbit-position map.
%     figA2  sigma_region_season_maps_all.pdf
%                                          PLOT_REGION_SEASON_SIGMA_MAPS, the three
%                                          2x2 season quads on one 0.1-0.7 degC scale.
%     figA3  sigma_appendix_pair.pdf       PLOT_SIGMA_APPENDIX_PAIR, panel (a) the
%                                          iso-sd(A-M) scatter, panel (b) the
%                                          de-constrained view.
%
%   DEFINE_SIGMA_REGIONS has no figure-save path of its own -- its 'Save' option writes
%   the region .mat -- so its figure is exported here from the handle it leaves open.
%   The other two grew a 'Format' option ('png' default, 'pdf' for vector) rather than
%   having their PNG behaviour changed; nothing that called them before is affected.
%
%   By default it then copies the three PDFs into LATEX/figures/ under the manuscript
%   names sigma_regions_map.pdf, sigma_region_season_maps.pdf and
%   sigma_scatter_pair.pdf. The appendix's \includegraphics calls carry NO file
%   extension, and pdflatex prefers .pdf over .png, so the vector versions take over as
%   soon as they land -- no LaTeX edit, and no need to delete the PNGs. Pass
%   'InstallDir','' to skip the copy and leave the PDFs in the issue folder only.
%
%   Name/Value options:
%     'OutDir'      <repo>/ISSUE_ANALYSES/geo_temporal_sigma_analysis
%     'InstallDir'  <repo>/LATEX/figures   ('' to skip)
%     'Close'       true    Close each figure once written.
%
%   Returns a cellstr of the files written, in the order above.
%
%   Example:
%     files = export_appendix_figures;      % render, install, rebuild main.pdf
%
%   See also DEFINE_SIGMA_REGIONS, PLOT_REGION_SEASON_SIGMA_MAPS,
%            PLOT_SIGMA_APPENDIX_PAIR.

    p = inputParser;
    p.addParameter('OutDir',     default_outdir(), @ischar);
    p.addParameter('InstallDir', default_figdir(), @ischar);
    p.addParameter('Close',      true, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;

    if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
    files = cell(1, 3);

    % --- figA1: the region definition map -------------------------------------------
    fprintf('figA1: define_sigma_regions\n');
    pre = findobj('Type', 'figure');
    define_sigma_regions('Plot', true, 'Save', false);
    fh = setdiff(findobj('Type', 'figure'), pre);
    if isempty(fh)
        error('export_appendix_figures:noFigure', ...
              'define_sigma_regions left no new figure to export.');
    end
    fh = fh(1);
    files{1} = fullfile(opt.OutDir, 'sigma_regions_map.pdf');
    exportgraphics(fh, files{1}, 'ContentType', 'vector');
    fprintf('  wrote %s\n', files{1});
    if opt.Close, close(fh); end

    % --- figA2: the 24 sigmas as filled orbit maps ------------------------------------
    fprintf('figA2: plot_region_season_sigma_maps\n');
    F = plot_region_season_sigma_maps('Format', 'pdf', 'OutDir', opt.OutDir);
    files{2} = fullfile(opt.OutDir, 'sigma_region_season_maps_all.pdf');
    if opt.Close && isstruct(F) && isfield(F, 'fig'), close(F.fig(ishandle(F.fig))); end

    % --- figA3: the two-panel scatter --------------------------------------------------
    fprintf('figA3: plot_sigma_appendix_pair\n');
    S = plot_sigma_appendix_pair('Format', 'pdf', 'OutDir', opt.OutDir);
    files{3} = S.file;
    if opt.Close && isfield(S, 'fig') && ishandle(S.fig), close(S.fig); end

    fprintf('\nWrote %d vector PDFs to %s\n', numel(files), opt.OutDir);

    % --- install into LATEX/figures under the manuscript names ------------------------
    if ~isempty(opt.InstallDir)
        stems = {'sigma_regions_map.pdf', ...
                 'sigma_region_season_maps.pdf', ...
                 'sigma_scatter_pair.pdf'};
        if ~isfolder(opt.InstallDir), mkdir(opt.InstallDir); end
        for k = 1:3
            dest = fullfile(opt.InstallDir, stems{k});
            copyfile(files{k}, dest);
            fprintf('  installed %s\n', dest);
        end
        fprintf(['\nNow rebuild: cd LATEX && pdflatex main && bibtex main && ' ...
                 'pdflatex main && pdflatex main\n']);
    end
end

% ======================================================================
function d = default_outdir()
    here = fileparts(mfilename('fullpath'));            % ISSUE_ANALYSES/Matlab
    d = fullfile(fileparts(here), 'geo_temporal_sigma_analysis');
end

% ======================================================================
function d = default_figdir()
    here = fileparts(mfilename('fullpath'));            % ISSUE_ANALYSES/Matlab
    d = fullfile(fileparts(fileparts(here)), 'LATEX', 'figures');
end
