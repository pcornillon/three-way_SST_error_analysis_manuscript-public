function T = plot_cloud_proximity_clip_compare(varargin)
% PLOT_CLOUD_PROXIMITY_CLIP_COMPARE  Diagnostic, not a manuscript figure (D70, ASK of
% 2026-10-09): Figure 8's three-way sigmas with the iterative 3-sigma clip applied
% within each 3x3 invalid-cell bin (solid, the manuscript's version, D67) against the
% same clip applied once to all bins together (dashed).
%
%   T = PLOT_CLOUD_PROXIMITY_CLIP_COMPARE(Name, Value) runs PLOT_CLOUD_PROXIMITY with
%   'ClipMode','both' (its own figure goes to a temporary folder, so the manuscript
%   figure is not touched), then draws the comparison and the bin counts after each
%   clip. The pooled clip pools bins 0-9, as PLOT_CLOUD_PROXIMITY does; bin 9 is not drawn.
%
%   Options: 'Generation' (default 'lonfix'), 'OutDir' (default
%   ISSUE_ANALYSES/Figure_8), 'Format' (default 'pdf').

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'Figure_8'), @ischar);
    p.addParameter('Format', 'pdf', @ischar);
    p.parse(varargin{:});
    o = p.Results;

    T = plot_cloud_proximity('Generation', o.Generation, 'ClipMode', 'both', 'OutDir', tempdir);

    Sp = T.sigma_perbin(1:9, :);  Sq = T.sigma_pooled(1:9, :);
    Np = T.N_perbin(1:9);         Nq = T.N_pooled(1:9);
    fprintf('\n bin   per-bin A / M / B          pooled A / M / B          pooled - per-bin\n');
    for b = 0:8
        fprintf('  %d    %.3f %.3f %.3f    %.3f %.3f %.3f    %+.3f %+.3f %+.3f\n', b, ...
            Sp(b+1, :), Sq(b+1, :), Sq(b+1, :) - Sp(b+1, :));
    end

    f = figure('Visible', 'off', 'Position', [50 50 1500 600]);
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
    ax = nexttile(tl); hold(ax, 'on'); grid(ax, 'on');
    c = [0.29 0.59 0.89; 0.95 0.6 0.2; 0.4 0.68 0.33];  mk = 'os^';
    names = {'AMSR-E', 'MODIS', 'Buoy'};  h = gobjects(6, 1);
    for j = 1:3
        h(j)   = plot(ax, 0:8, Sp(:, j), ['-' mk(j)], 'Color', c(j,:), ...
                      'MarkerFaceColor', c(j,:), 'LineWidth', 1.5);
        h(j+3) = plot(ax, 0:8, Sq(:, j), ['--' mk(j)], 'Color', c(j,:), ...
                      'MarkerFaceColor', 'w', 'LineWidth', 1.5);
    end
    legend(ax, h, [strcat('\sigma', {' '}, names, ', clip within each bin'), ...
                   strcat('\sigma', {' '}, names, ', clip on all bins together')], ...
           'Location', 'southoutside', 'NumColumns', 2, 'FontSize', 8);   % inside, it hid bins 1-3
    xlabel(ax, 'NaN count in 3x3 MODIS neighbourhood (0 = fully clear, 8 = only centre valid)');
    ylabel(ax, 'Three-way error \sigma (°C)');  xticks(ax, 0:8);
    title(ax, sprintf('Iterative 3\\sigma clip: within each bin (solid) vs all bins together (dashed) — %s', ...
                      o.Generation), 'Interpreter', 'tex');

    ax = nexttile(tl);
    bar(ax, 0:8, [Np Nq], 'BaseValue', 1);  set(ax, 'YScale', 'log');  grid(ax, 'on');
    ylim(ax, [10^floor(log10(min([Np; Nq]))) 10^ceil(log10(max([Np; Nq])))]);  xticks(ax, 0:8);
    legend(ax, 'clip within each bin', 'clip on all bins together', 'Location', 'northeast');
    xlabel(ax, 'NaN count in 3x3 MODIS neighbourhood');  ylabel(ax, 'Number of matchups after the clip');
    title(ax, 'Sample size by 3x3 NaN count');
    save_figure(f, o.OutDir, sprintf('cloud_proximity_clip_compare_%s', o.Generation), o.Format);
end
