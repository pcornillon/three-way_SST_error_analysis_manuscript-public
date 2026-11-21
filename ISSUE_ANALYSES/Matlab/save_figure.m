function out = save_figure(f, outDir, name, fmt)
% SAVE_FIGURE  Export a figure as vector graphics with the axes toolbars hidden.
%
%   OUT = SAVE_FIGURE(F, OUTDIR, NAME, FMT) writes OUTDIR/NAME.FMT and closes F.
%   The toolbars are switched off first because an exported axes toolbar showed up
%   in a regenerated Figure 12 (Task #38).

    if nargin < 4 || isempty(fmt), fmt = 'pdf'; end
    if ~isfolder(outDir), mkdir(outDir); end
    for ax = findall(f, 'Type', 'axes')'
        if isprop(ax, 'Toolbar') && ~isempty(ax.Toolbar), ax.Toolbar.Visible = 'off'; end
    end
    out = fullfile(outDir, [name '.' fmt]);
    exportgraphics(f, out, 'ContentType', 'vector');
    close(f);
    fprintf('wrote %s\n', out);
end
