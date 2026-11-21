function R = plot_jaxa_rss_residual_scatter(outDir, lim, binW, what)
% PLOT_JAXA_RSS_RESIDUAL_SCATTER  Task #60: JAXA AMSR-E - buoy against RSS AMSR-E - buoy,
%                                 matchup by matchup, as a density scatter.
%
%   R = PLOT_JAXA_RSS_RESIDUAL_SCATTER() reads the 'jaxa' pre-clip table (filter stages 1-4,
%   BUILD_PRECLIP_MATCHUPS; JAXA SST finite on every row) and keeps the rows where RSS's SST
%   (rss_L2eqa_AMSR_E_SST, with RSS's own proximity mask) is finite too. No 3-sigma clip.
%   Draws a 2-D histogram of counts (log colour) of JAXA - buoy (y) against RSS - buoy (x),
%   with the 1:1 line and the least-squares line of y on x (dotted), and prints N, the mean
%   and SD of each residual, their correlation, the mean, SD and 1.4826*MAD of JAXA - RSS,
%   overall and by day and night, and the slopes of y on x, x on y and the major axis.
%
%   outDir  default ISSUE_ANALYSES/jaxa_amsre/figures; writes jaxa_vs_rss_minus_buoy.pdf/.png
%   lim     axis range in degC: half-range, or [lo hi]; default 3 ('residual'), [-2 32] ('sst')
%   binW    bin width in degC, default 0.02 ('residual'), 0.1 ('sst')
%   what    'residual' (default), or 'sst': JAXA SST against RSS SST, same rows and lines,
%           written as jaxa_vs_rss_sst.pdf/.png
%
%   See also BUILD_JAXA_MATCHUPS, BUILD_PRECLIP_MATCHUPS, RUN_JAXA_FIGURES.

    if nargin < 1 || isempty(outDir), outDir = fullfile('ISSUE_ANALYSES', 'jaxa_amsre', 'figures'); end
    if nargin < 4 || isempty(what),   what = 'residual'; end
    sst = strcmpi(what, 'sst');
    if nargin < 2 || isempty(lim),    lim = 3;  if sst, lim = [-2 32]; end, end
    if nargin < 3 || isempty(binW),   binW = 0.02;  if sst, binW = 0.1; end, end
    if isscalar(lim), lim = [-lim lim]; end

    S = matchup_source('jaxa');
    T = parquetread(S.derived('preclip'), 'SelectedVariableNames', ...
                    {'buoy_sst', 'L2eqa_AMSR_E_SST', 'rss_L2eqa_AMSR_E_SST', 'is_day'});
    fprintf('jaxa pre-clip rows: %d\n', height(T));
    k = isfinite(T.L2eqa_AMSR_E_SST) & isfinite(T.rss_L2eqa_AMSR_E_SST) & isfinite(T.buoy_sst);
    T = T(k, :);
    x = double(T.rss_L2eqa_AMSR_E_SST) - double(T.buoy_sst);     % RSS - buoy
    y = double(T.L2eqa_AMSR_E_SST)     - double(T.buoy_sst);     % JAXA - buoy
    day = logical(T.is_day);
    if sst
        x = double(T.rss_L2eqa_AMSR_E_SST);  y = double(T.L2eqa_AMSR_E_SST);
        q = {'RSS', 'JAXA'};
    else
        q = {'RSS-buoy', 'JAXA-buoy'};
    end

    names = {'all', 'day', 'night'};  sel = {true(size(x)), day, ~day};
    for i = 1:3
        w = sel{i};  d = y(w) - x(w);  c = corrcoef(x(w), y(w));
        R.(names{i}) = struct('n', nnz(w), 'mean_rss', mean(x(w)), 'sd_rss', std(x(w)), ...
            'mean_jaxa', mean(y(w)), 'sd_jaxa', std(y(w)), 'r', c(1, 2), ...
            'mean_diff', mean(d), 'sd_diff', std(d), 'rsd_diff', 1.4826 * median(abs(d - median(d))));
        s = R.(names{i});
        fprintf(['%-5s N %d  %s %+.3f +/- %.3f  %s %+.3f +/- %.3f  r %.3f  ' ...
                 'JAXA-RSS %+.3f, SD %.3f, robust SD %.3f\n'], names{i}, s.n, q{1}, s.mean_rss, ...
                s.sd_rss, q{2}, s.mean_jaxa, s.sd_jaxa, s.r, s.mean_diff, s.sd_diff, s.rsd_diff);
    end
    % least-squares fits over all points: y on x (drawn), x on y, and the major axis
    pyx = polyfit(x, y, 1);  pxy = polyfit(y, x, 1);
    C = cov(x, y);  [V, L] = eig(C);  [~, j] = max(diag(L));  ma = V(2, j) / V(1, j);
    R.fit = struct('slope_y_on_x', pyx(1), 'icpt_y_on_x', pyx(2), ...
                   'slope_x_on_y_inv', 1 / pxy(1), 'slope_major_axis', ma);
    fprintf(['least squares, %s on %s: slope %.3f, intercept %+.3f\n' ...
             '  %s on %s, as dy/dx: slope %.3f;  major axis: slope %.3f\n'], ...
            q{2}, q{1}, pyx(1), pyx(2), q{1}, q{2}, 1 / pxy(1), ma);
    out = x < lim(1) | x > lim(2) | y < lim(1) | y > lim(2);
    fprintf('outside [%g %g] degC on either axis: %d (%.3f%%)\n', lim, nnz(out), 100 * mean(out));
    R.n_outside = nnz(out);

    e = lim(1):binW:lim(2);
    N = histcounts2(x, y, e, e)';
    N(N == 0) = NaN;
    ctr = e(1:end-1) + binW / 2;
    fig = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 16 14]);
    ax = axes(fig);  hold(ax, 'on');  box(ax, 'on');
    imagesc(ax, ctr, ctr, log10(N), 'AlphaData', isfinite(N));
    set(ax, 'YDir', 'normal');  axis(ax, 'equal');  xlim(ax, lim);  ylim(ax, lim);
    plot(ax, lim, lim, 'k-', 'LineWidth', 0.8);
    plot(ax, lim, polyval(pyx, lim), 'k:', 'LineWidth', 1.8);
    pad = 0.05 * diff(lim);
    text(ax, lim(1) + pad, lim(2) - pad, sprintf('least squares: y = %.3f x %+.3f', pyx(1), pyx(2)), ...
         'FontSize', 9, 'BackgroundColor', 'w');
    if ~sst, xline(ax, 0, ':', 'Color', [0.4 0.4 0.4]);  yline(ax, 0, ':', 'Color', [0.4 0.4 0.4]); end
    colormap(ax, turbo(256));
    cb = colorbar(ax);  cb.Label.String = sprintf('log_{10} count per %.2f°C bin', binW);
    if sst
        xlabel(ax, 'RSS AMSR-E SST (°C)');  ylabel(ax, 'JAXA AMSR-E SST (°C)');
    else
        xlabel(ax, 'RSS AMSR-E - buoy (°C)');  ylabel(ax, 'JAXA AMSR-E - buoy (°C)');
    end
    s = R.all;
    title(ax, sprintf('N = %s, r = %.3f, JAXA - RSS %+.3f \\pm %.3f °C', ...
          num2str(s.n, '%d'), s.r, s.mean_diff, s.sd_diff), 'FontWeight', 'normal');
    if ~isfolder(outDir), mkdir(outDir); end
    f = fullfile(outDir, 'jaxa_vs_rss_minus_buoy');  if sst, f = fullfile(outDir, 'jaxa_vs_rss_sst'); end
    exportgraphics(fig, [f '.pdf'], 'ContentType', 'image', 'Resolution', 300);
    exportgraphics(fig, [f '.png'], 'Resolution', 150);
    close(fig);
    fprintf('Saved %s.pdf and .png\n', f);
end
