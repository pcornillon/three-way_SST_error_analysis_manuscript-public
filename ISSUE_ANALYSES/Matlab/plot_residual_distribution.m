function stats = plot_residual_distribution(varargin)
% PLOT_RESIDUAL_DISTRIBUTION  Figure fig:residual_distribution -- the A-M residual.
%
%   STATS = PLOT_RESIDUAL_DISTRIBUTION(Name, Value) draws the distribution of AMSR-E
%   minus cool-skin-corrected convolved MODIS on the pre-clip table (cascade stages
%   1-4), as in Section 6.4: (left) linear histogram with the Gaussian of the sample
%   mean and sd (red) and of the values retained by the iterative 3-sigma clip (black,
%   scaled to their share of the sample), the values the clip removes in green;
%   (centre) the same on a log scale; (right) a Q-Q plot against the Gaussian, removed
%   values green, the final clip bounds dashed (Peter, LOG P611). Prints and returns
%   N, mean, sd, skewness, excess kurtosis, the count beyond +-3 sd against the
%   Gaussian expectation, and the clip's iterations, retained share, mean and sd.
%
%   Options: 'Generation' ('v2' | 'lonfix', default 'lonfix'; D63), 'OutDir'
%   (default ISSUE_ANALYSES/lonfix_regeneration/figures), 'Format' ('pdf').

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures'), @ischar);
    p.addParameter('Format', 'pdf', @ischar);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));

    D = read_matchup_table(G.derived('preclip'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs'});
    x = D.l2eqa_amsre_sst - D.conv_modis_sst_cs;
    x = x(~isnan(x));
    mu = mean(x);  sd = std(x);  n = numel(x);
    nOut = nnz(abs(x - mu) > 3 * sd);  nGauss = n * erfc(3 / sqrt(2));
    stats = struct('N', n, 'mean', mu, 'sd', sd, 'skewness', skewness(x), ...
        'excessKurtosis', kurtosis(x) - 3, 'nBeyond3sd', nOut, ...
        'gaussExpected', nGauss, 'ratio', nOut / nGauss);

    % Q-Q on 20001 evenly spaced probabilities plus the extremes
    pr = [1/(n+1), linspace(0.00005, 0.99995, 20001), n/(n+1)];
    qs = quantile(x, pr);  qt = sqrt(2) * erfinv(2 * pr - 1);
    c = corrcoef(qt, qs);  stats.qqR2 = c(1, 2)^2;
    fprintf(['residual A-M (%s): N %d  mean %.4f  sd %.4f  skew %.3f  excess kurtosis %.2f\n' ...
             '  beyond 3 sd: %d vs Gaussian %.0f (x%.2f)  Q-Q R^2 %.4f\n'], G.name, n, mu, sd, ...
            stats.skewness, stats.excessKurtosis, nOut, nGauss, stats.ratio, stats.qqR2);

    [keep, nIt, muC, sdC] = iterative_clip(x, 3);  fK = nnz(keep) / n;
    stats.clip = struct('nIter', nIt, 'nKept', nnz(keep), 'fracRemoved', 1 - fK, 'mean', muC, 'sd', sdC);
    fprintf('  clip: %d iterations, %d kept, %.2f%% removed, kept mean %.4f sd %.4f, bounds %.3f %.3f\n', ...
            nIt, nnz(keep), 100 * (1 - fK), muC, sdC, muC - 3*sdC, muC + 3*sdC);

    green = [0.20 0.65 0.25];  blue = [0.45 0.6 0.8];
    bw = 0.025;  edges = -4:bw:4;  ctr = edges(1:end-1) + bw/2;
    hk = histcounts(x(keep), edges) / (n * bw);  hr = histcounts(x(~keep), edges) / (n * bw);
    gpdf = exp(-0.5 * ((ctr - mu) / sd).^2) / (sd * sqrt(2*pi));
    cpdf = fK * exp(-0.5 * ((ctr - muC) / sdC).^2) / (sdC * sqrt(2*pi));
    f = figure('Visible', 'off', 'Position', [50 50 1150 380]);   % LOG P669: manuscript size and type, about 8 pt printed (Peter, P35 of session 213efd0e)
    tl = tiledlayout(f, 1, 3, 'TileSpacing', 'compact');
    for k = 1:2
        ax = nexttile(tl);
        b = bar(ax, ctr, [hk; hr]', 1, 'stacked', 'EdgeColor', 'none'); hold(ax, 'on');
        b(1).FaceColor = blue;  b(2).FaceColor = green;
        lr = plot(ax, ctr, gpdf, 'r', 'LineWidth', 1.5);
        lk = plot(ax, ctr, cpdf, 'k', 'LineWidth', 1.2);  hl = [b(1) b(2) lr lk];
        xlim(ax, [-4 4]); xlabel(ax, 'AMSR-E minus conv. MODIS (°C)'); grid(ax, 'on');
        if k == 1
            ylabel(ax, 'Probability density'); title(ax, 'Linear scale');
            lg = legend(ax, hl, 'Retained', 'Removed by clip', 'Gaussian, all', 'Gaussian, retained', ...
                   'NumColumns', 4);   % one legend for both histograms, under the layout (LOG P669)
            lg.Layout.Tile = 'south';
        else
            set(ax, 'YScale', 'log'); ylim(ax, [1e-5 10]);  yticks(ax, 10.^(-4:2:0));   % explicit: at the larger type MATLAB kept only 10^0 (LOG P669)
            ylabel(ax, 'Probability density (log)'); title(ax, 'Log scale');
        end
    end
    ax = nexttile(tl);
    out = abs(qs - muC) >= 3 * sdC;
    % lines first, so the dots are drawn in front of them
    qr = plot(ax, qt([1 end]), mu + sd * qt([1 end]), 'r', 'LineWidth', 1.5); hold(ax, 'on');
    qb = yline(ax, muC + 3*sdC, '--', 'Color', [0.95 0.65 0.3]); yline(ax, muC - 3*sdC, '--', 'Color', [0.95 0.65 0.3]);
    qk = plot(ax, qt(~out), qs(~out), '.', 'Color', blue, 'MarkerSize', 3);
    qo = plot(ax, qt(out), qs(out), '.', 'Color', green, 'MarkerSize', 5);
    qlg = legend(ax, [qk qo qr qb], 'Retained', 'Removed by clip', sprintf('Normal fit (R^2=%.4f)', stats.qqR2), 'Clip bounds', ...
           'Location', 'southeast');   % was northwest; at the larger type it hid the fit (LOG P669)
    xlabel(ax, 'Theoretical quantiles'); ylabel(ax, 'Sample quantiles (°C)'); title(ax, 'Q-Q plot'); grid(ax, 'on');
    fontsize(f, 15, 'points');  qlg.FontSize = 13;   % Q-Q legend a little smaller, clear of the points
    save_figure(f, o.OutDir, 'residual_distribution', o.Format);
end

