function plot_rss_sses_vs_three_way(inMat, outDir)
% PLOT_RSS_SSES_VS_THREE_WAY  Figures comparing RSS's SSES s.d. with the three-way sigma_AMSR-E.
%
%   PLOT_RSS_SSES_VS_THREE_WAY() reads the .mat written by RSS_SSES_VS_THREE_WAY and writes four
%   PDFs to ISSUE_ANALYSES/rss_sses_evaluation/figures/:
%     sses_vs_sigmaA_scatter_natural.pdf, sses_vs_sigmaA_scatter_nearest.pdf
%         one point per map cell (N >= minN): x = rms RSS SSES s.d. over the cell's matchups,
%         y = three-way sigma_AMSR-E in the cell; 1:1 line; the pooled values as a cross.
%     sses_sigmaA_hist_natural.pdf, sses_sigmaA_hist_nearest.pdf
%         probability density of the per-matchup RSS SSES s.d. (grey), of the per-cell rms SSES
%         s.d. (dashed outline) and of the per-cell sigma_AMSR-E (blue, on top); pooled values as
%         vertical lines.
%   See also RSS_SSES_VS_THREE_WAY.

    if nargin < 1 || isempty(inMat)
        inMat = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', ...
                         'pcmask1c', 'rss_sses_vs_three_way.mat');
    end
    if nargin < 2 || isempty(outDir)
        outDir = fullfile('ISSUE_ANALYSES', 'rss_sses_evaluation', 'figures');
    end
    if ~isfolder(outDir), mkdir(outDir); end
    R = load(inMat);
    blue = [0.16 0.42 0.71];  grey = [0.62 0.62 0.62];  ink = [0.2 0.2 0.2];
    lim = [0 1.4];
    names = struct('natural', 'natural-neighbour', 'nearest', 'nearest-neighbour');

    for arm = {'natural', 'nearest'}
        a = arm{1};  X = R.(a);  T = X.cells;  ok = isfinite(T.sigA);

        % --- the main figure (Peter, 2026-11-08): per-matchup SSES s.d. with the sigma_A bounds.
        % From the recovered variances a, m, b: V_AM = a + m, V_AB = a + b (Eq. tc_solution).
        % Upper limit sqrt(V_AB) = sd(A-B) needs c_AB = c_MB = 0 only; lower limit a/sqrt(V_AM)
        % holds for either sign of c_AM given |r_AM| <= 1 (sign_of_cAM, LOG P751; on origin/main).
        va = X.sig.A^2;  VAM = va + X.sig.M^2;  VAB = va + X.sig.B^2;
        lo = va / sqrt(VAM);  hi = sqrt(VAB);
        f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [2 2 14 9]);
        ax = axes(f);  hold(ax, 'on');  box(ax, 'on');
        edges = -0.005:0.01:1.405;                 % centred on RSS's 0.01 K storage step
        histogram(ax, double(X.sd), edges, 'Normalization', 'probability', 'FaceColor', grey, 'EdgeColor', 'none');
        yl = [0 max(ylim(ax)) * 1.45];
        xs = [lo X.sig.A hi];  st = {'--', '-', '--'};
        lab = {sprintf('lower limit %.2f', lo), sprintf('\\sigma_A %.2f', X.sig.A), sprintf('upper limit = sd(A-B) %.2f', hi)};
        for j = 1:3
            plot(ax, xs(j) * [1 1], yl, st{j}, 'Color', blue, 'LineWidth', 1.5);
            text(ax, xs(j), 0.97 * yl(2), lab{j}, 'Rotation', 90, 'HorizontalAlignment', 'right', ...
                 'VerticalAlignment', 'bottom', 'Color', ink, 'FontSize', 8);
        end
        ylim(ax, yl);  xlim(ax, [0 1.4]);
        xlabel(ax, 'RSS SSES standard deviation (K)');  ylabel(ax, 'fraction of matchups per 0.01 K');
        title(ax, sprintf('%s: %d headline matchups', names.(a), numel(X.sd)), 'FontWeight', 'normal');
        text(ax, 0.98, 0.80, sprintf('SSES s.d.: median %.2f, rms %.2f K\nbelow upper limit: %.1f %%', ...
             X.median_sd, X.rms_sd, 100 * mean(X.sd <= hi)), 'Units', 'normalized', ...
             'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'Color', ink, 'FontSize', 8);
        set(ax, 'FontSize', 9, 'TickDir', 'out', 'Layer', 'top');
        exportgraphics(f, fullfile(outDir, sprintf('sses_hist_sigmaA_bounds_%s.pdf', a)), 'ContentType', 'vector');
        close(f);
        fprintf('%s: sigA %.4f, limits [%.4f, %.4f]; SSES sd median %.3f, rms %.3f, min %.2f, max %.2f; fraction <= upper %.4f, <= sigA %.4f\n', ...
            a, X.sig.A, lo, hi, X.median_sd, X.rms_sd, min(X.sd), max(X.sd), mean(X.sd <= hi), mean(X.sd <= X.sig.A));

        % --- scatter: per-cell rms SSES s.d. vs per-cell sigma_A
        f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [2 2 12 11]);
        ax = axes(f);  hold(ax, 'on');  box(ax, 'on');
        plot(ax, lim, lim, '-', 'Color', grey, 'LineWidth', 1);
        scatter(ax, T.rms_sd(ok), T.sigA(ok), 14, blue, 'filled', 'MarkerFaceAlpha', 0.45, 'MarkerEdgeColor', 'none');
        plot(ax, X.rms_sd, X.sig.A, 'k+', 'MarkerSize', 12, 'LineWidth', 1.5);
        axis(ax, 'square');  xlim(ax, lim);  ylim(ax, [0 0.8]);
        xlabel(ax, 'RSS SSES s.d., rms over the cell (K)');
        ylabel(ax, '\sigma_{AMSR-E}, three-way (K)');
        title(ax, sprintf('%s, %g\\circ cells with N \\geq %d', names.(a), R.cellDeg, R.minN), 'FontWeight', 'normal');
        text(ax, 0.03, 0.97, sprintf(['%d cells (%d matchups)\nr = %.2f, Spearman %.2f\n' ...
             'pooled (+): SSES %.2f K, \\sigma_A %.3f K'], nnz(ok), sum(T.N(ok)), X.r_cells, X.spearman_cells, ...
             X.rms_sd, X.sig.A), 'Units', 'normalized', 'VerticalAlignment', 'top', 'Color', ink, 'FontSize', 9);
        text(ax, 0.62, 0.66, '1:1', 'Color', grey, 'FontSize', 9);
        set(ax, 'FontSize', 9, 'TickDir', 'out', 'Layer', 'top');
        exportgraphics(f, fullfile(outDir, sprintf('sses_vs_sigmaA_scatter_%s.pdf', a)), 'ContentType', 'vector');
        close(f);

        % --- histograms
        f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [2 2 14 9]);
        ax = axes(f);  hold(ax, 'on');  box(ax, 'on');
        edges = 0:0.02:1.4;
        h1 = histogram(ax, double(X.sd), edges, 'Normalization', 'pdf', 'FaceColor', grey, 'EdgeColor', 'none', 'FaceAlpha', 0.6);
        h2 = histogram(ax, T.rms_sd(ok), edges, 'Normalization', 'pdf', 'DisplayStyle', 'stairs', 'EdgeColor', ink, 'LineStyle', '--', 'LineWidth', 1);
        h3 = histogram(ax, T.sigA(ok), edges, 'Normalization', 'pdf', 'FaceColor', blue, 'EdgeColor', 'none', 'FaceAlpha', 0.6);
        yl = ylim(ax);
        plot(ax, X.rms_sd * [1 1], yl, '-', 'Color', ink, 'LineWidth', 1);
        plot(ax, X.sig.A * [1 1], yl, '-', 'Color', blue, 'LineWidth', 1);
        ylim(ax, yl);  xlim(ax, lim);
        xlabel(ax, 'K');  ylabel(ax, 'probability density');
        title(ax, names.(a), 'FontWeight', 'normal');
        legend(ax, [h1 h2 h3], {sprintf('RSS SSES s.d., per matchup (N = %d)', numel(X.sd)), ...
               sprintf('RSS SSES s.d., rms per cell (%d cells)', nnz(ok)), ...
               sprintf('\\sigma_{AMSR-E} three-way, per cell (%d cells)', nnz(ok))}, ...
               'Location', 'southoutside', 'Box', 'off', 'FontSize', 8);
        text(ax, 0.98, 0.55, sprintf('pooled: SSES rms %.2f K, \\sigma_A %.3f K', X.rms_sd, X.sig.A), ...
             'Units', 'normalized', 'HorizontalAlignment', 'right', 'Color', ink, 'FontSize', 8);
        set(ax, 'FontSize', 9, 'TickDir', 'out', 'Layer', 'top');
        exportgraphics(f, fullfile(outDir, sprintf('sses_sigmaA_hist_%s.pdf', a)), 'ContentType', 'vector');
        close(f);
    end
    fprintf('Figures written to %s\n', outDir);
end
