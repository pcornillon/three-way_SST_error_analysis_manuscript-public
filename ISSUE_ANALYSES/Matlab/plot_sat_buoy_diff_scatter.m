function S = plot_sat_buoy_diff_scatter(varargin)
% PLOT_SAT_BUOY_DIFF_SCATTER  Joint distribution of the two bias-removed
% satellite-minus-buoy differences, pooled and by 3x3 MODIS NaN count.
%
%   S = PLOT_SAT_BUOY_DIFF_SCATTER() plots
%
%       x = (A - B) - <A - B>        AMSR-E minus buoy, bias removed
%       y = (M - B) - <M - B>        MODIS  minus buoy, bias removed
%
%   against each other, and |x| against |y|, first pooled over the whole table
%   and then in nine panels for n3x3_nan = 0, 1, ... 8. Four figures are drawn:
%
%       1  x   vs y    pooled
%       2  |x| vs |y|  pooled
%       3  x   vs y    by 3x3 NaN count
%       4  |x| vs |y|  by 3x3 NaN count
%
%   WHY THE COVARIANCE IS THE NUMBER TO READ. Both quantities contain -B, so
%   under the standard three-way assumption of mutually uncorrelated errors
%
%       Cov(x, y) = Cov(A-B, M-B) = sigma_buoy^2 + Cov(e_A, e_M)
%
%   with the second term zero by assumption. Each panel therefore reports an
%   independent estimate of sigma_buoy, sqrt(Cov(x,y)), computed without
%   Equation (8) and without either satellite variance -- and any part of it
%   that is really c_AM inflates that estimate rather than cancelling. The
%   panels also report Pearson r for x,y and for |x|,|y|; the latter is a
%   measure of whether LARGE errors co-occur, which a covariance on the signed
%   quantities does not capture.
%
%   RENDERING. At 14 M points a literal scatter is a filled rectangle, so a
%   panel is drawn as a 2-D histogram in log10 counts unless it holds few
%   enough points for individual markers to mean something. 'Style' overrides:
%
%     'Style'     'auto' (default) | 'density' | 'points'
%                 'auto' draws points when a panel has <= MaxPoints rows and a
%                 density image otherwise, so the sparse high-NaN panels come
%                 out as real scatter plots and the dense ones do not lie.
%     'MaxPoints' point/density switch and subsample size      (default 20000)
%     'Lim'       axis half-range for the signed plots, degC   (default 2)
%     'AbsLim'    axis range for the absolute plots, degC      (default 2)
%     'NBin'      bins per axis in a density panel             (default 400)
%     'Bias'      'global' (default) | 'perbin'
%                 Which mean is subtracted. 'global' removes one number per
%                 pair, computed over the whole table, so the panels stay
%                 comparable and any drift of the bias with NaN count remains
%                 visible as a shift of the cloud. 'perbin' re-centres each
%                 panel, which removes that signal deliberately.
%     'Save'      write PDFs into the issue folder             (default true)
%     'Data'      supply a table instead of loading the cache  (default [])
%
%   The table comes from BUILD_CLOUDBIN_MATCHUPS: the Section 6.2 cascade with
%   stage 2 omitted, so that n3x3_nan == 0 is exactly the manuscript's pre-clip
%   table and the other strata are matchups the headline analysis excludes. No
%   iterative-3sigma clip is applied here; these are the unclipped differences.
%
%   See also BUILD_CLOUDBIN_MATCHUPS, OUTLIER_ATTRIBUTION.

    p = inputParser;
    p.addParameter('Style', 'auto', @(s) any(strcmpi(s, {'auto','density','points'})));
    p.addParameter('MaxPoints', 20000, @isscalar);
    p.addParameter('Lim', 2, @isscalar);
    p.addParameter('AbsLim', 2, @isscalar);
    p.addParameter('NBin', 400, @isscalar);
    p.addParameter('Bias', 'global', @(s) any(strcmpi(s, {'global','perbin'})));
    p.addParameter('Save', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Data', [], @(x) isempty(x) || istable(x));
    p.parse(varargin{:});
    opt = p.Results;

    C = opt.Data;
    if isempty(C), C = build_cloudbin_matchups(); end

    A = C.l2eqa_amsre_sst;
    M = C.conv_modis_sst_cs;
    B = C.buoy_sst;
    n = double(C.n3x3_nan);
    ok = isfinite(A) & isfinite(M) & isfinite(B) & isfinite(n);
    A = A(ok); M = M(ok); B = B(ok); n = n(ok);

    dA = A - B;  dM = M - B;
    bA = mean(dA);  bM = mean(dM);
    fprintf('\nplot_sat_buoy_diff_scatter: N = %d\n', numel(A));
    fprintf('  global bias  <A-B> = %+.4f degC   <M-B> = %+.4f degC\n', bA, bM);

    x = dA - bA;  y = dM - bM;

    % ---- statistics, pooled and per NaN bin --------------------------------
    S.bias = [bA bM];
    S.pooled = stats_block(x, y);
    bins = {};
    fprintf('\n  3x3                                                    sqrt(cov)\n');
    fprintf('  NaN        N     <A-B>    <M-B>    sd(x)   sd(y)      r      = sigma_B    r(|x|,|y|)\n');
    fprintf('  pooled %9d  %+7.4f  %+7.4f  %6.4f  %6.4f  %6.4f    %7.4f    %7.4f\n', ...
            S.pooled.N, bA, bM, S.pooled.sx, S.pooled.sy, S.pooled.r, ...
            S.pooled.sigma_buoy, S.pooled.r_abs);
    for k = 0:8
        m = n == k;
        if ~any(m), continue; end
        if strcmpi(opt.Bias, 'perbin')
            xb = dA(m) - mean(dA(m));  yb = dM(m) - mean(dM(m));
        else
            xb = x(m);  yb = y(m);
        end
        s = stats_block(xb, yb);
        s.n = k;  s.biasA = mean(dA(m));  s.biasM = mean(dM(m));
        bins{end+1} = s; %#ok<AGROW>
        fprintf('  %3d    %9d  %+7.4f  %+7.4f  %6.4f  %6.4f  %6.4f    %7.4f    %7.4f\n', ...
                k, s.N, s.biasA, s.biasM, s.sx, s.sy, s.r, s.sigma_buoy, s.r_abs);
    end

    S.bin = [bins{:}];

    % ---- the four figures ---------------------------------------------------
    f1 = pooled_figure(x, y, opt, false, S.pooled, ...
        'AMSR-E and MODIS minus buoy, bias removed');
    f2 = pooled_figure(abs(x), abs(y), opt, true, S.pooled, ...
        '|AMSR-E - buoy| vs |MODIS - buoy|, bias removed');
    f3 = binned_figure(x, y, n, opt, false, S, ...
        'Bias-removed differences by 3\times3 MODIS NaN count');
    f4 = binned_figure(abs(x), abs(y), n, opt, true, S, ...
        'Absolute bias-removed differences by 3\times3 MODIS NaN count');

    if opt.Save
        outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
        if isfolder(outdir)
            names = {'sat_buoy_diff_scatter.pdf', 'sat_buoy_absdiff_scatter.pdf', ...
                     'sat_buoy_diff_by_nan.pdf',  'sat_buoy_absdiff_by_nan.pdf'};
            figs  = [f1 f2 f3 f4];
            for j = 1:4
                exportgraphics(figs(j), fullfile(outdir, names{j}), ...
                               'ContentType', 'image', 'Resolution', 200);
                fprintf('  wrote %s\n', fullfile(outdir, names{j}));
            end
        end
    end
end

% ---------------------------------------------------------------------------
function s = stats_block(x, y)
    s.N   = numel(x);
    s.sx  = std(x);
    s.sy  = std(y);
    c     = cov(x, y);
    s.cov = c(1,2);
    s.r   = s.cov / (s.sx * s.sy);
    % sqrt of the covariance is an estimate of sigma_buoy under the uncorrelated
    % -error assumption; NaN rather than a complex number if the covariance is
    % negative, which would itself be a finding.
    s.sigma_buoy = sqrt(max(s.cov, NaN));
    ra = corrcoef(abs(x), abs(y));
    s.r_abs = ra(1,2);
    s.mean_absx = mean(abs(x));
    s.mean_absy = mean(abs(y));
    s.n = NaN;  s.biasA = NaN;  s.biasM = NaN;
end

function fig = pooled_figure(x, y, opt, isAbs, st, ttl)
    fig = figure('Position', [80 80 720 660], 'Color', 'w');
    ax  = axes(fig);
    draw_panel(ax, x, y, opt, isAbs, false, true);
    title(ax, {ttl, sprintf('N = %s,  r = %.4f,  cov = %.4f  (\\sigma_{buoy} = %.3f \\circC)', ...
               commanum(st.N), st.r, st.cov, st.sigma_buoy)});
    label_axes(ax, isAbs);
end

function fig = binned_figure(x, y, n, opt, isAbs, S, ttl)
    fig = figure('Position', [80 80 1150 1180], 'Color', 'w');
    tl  = tiledlayout(fig, 3, 3, 'Padding', 'compact', 'TileSpacing', 'compact');
    axs = gobjects(0);
    for k = 0:8
        ax = nexttile(tl);
        m  = n == k;
        if ~any(m)
            axis(ax, 'off');
            title(ax, sprintf('%d NaN - empty', k));
            continue
        end
        % Panels are normalised to a FRACTION of that panel's own count, so the
        % nine share one colour scale and can be compared directly; raw counts
        % would only show that the 0-NaN bin has ten times the matchups.
        draw_panel(ax, x(m), y(m), opt, isAbs, true, false);
        axs(end+1) = ax; %#ok<AGROW>
        s = S.bin([S.bin.n] == k);
        if isAbs
            title(ax, {sprintf('%d NaN,  N = %s', k, commanum(s.N)), ...
                       sprintf('r_{|\\cdot|} = %.3f,  mean |x| = %.3f, |y| = %.3f', ...
                               s.r_abs, s.mean_absx, s.mean_absy)});
        else
            title(ax, {sprintf('%d NaN,  N = %s', k, commanum(s.N)), ...
                       sprintf('r = %.3f,  \\sigma_{buoy} = %.3f \\circC', ...
                               s.r, s.sigma_buoy)});
        end
        if k >= 6, xlabel(ax, xlab(isAbs)); end
        if mod(k,3) == 0, ylabel(ax, ylab(isAbs)); end
    end
    if ~isempty(axs) && ~strcmpi(opt.Style, 'points')
        lo = min(arrayfun(@(a) min(clim(a)), axs));
        hi = max(arrayfun(@(a) max(clim(a)), axs));
        arrayfun(@(a) clim(a, [lo hi]), axs);
        cb = colorbar(axs(end));
        cb.Layout.Tile = 'east';
        cb.Label.String = 'log_{10} fraction of panel count';
    end
    title(tl, ttl);
end

function draw_panel(ax, x, y, opt, isAbs, normalize, showCB)
    if nargin < 6, normalize = false; end
    if nargin < 7, showCB = true; end
    if isAbs
        lo = 0;  hi = opt.AbsLim;
    else
        lo = -opt.Lim;  hi = opt.Lim;
    end
    usePoints = strcmpi(opt.Style, 'points') || ...
                (strcmpi(opt.Style, 'auto') && numel(x) <= opt.MaxPoints);
    if usePoints
        if numel(x) > opt.MaxPoints
            idx = randperm(numel(x), opt.MaxPoints);
            x = x(idx);  y = y(idx);
        end
        plot(ax, x, y, '.', 'MarkerSize', 3, 'Color', [0 0.35 0.7]);
    else
        e = linspace(lo, hi, opt.NBin + 1);
        H = histcounts2(x, y, e, e);
        if normalize, H = H / numel(x); end
        Hl = log10(H');
        Hl(~isfinite(Hl)) = NaN;
        imagesc(ax, e(1:end-1), e(1:end-1), Hl, 'AlphaData', ~isnan(Hl));
        set(ax, 'YDir', 'normal', 'Color', 'w');
        colormap(ax, parula);
        if showCB
            cb = colorbar(ax);  cb.Label.String = 'log_{10} count';
        end
    end
    hold(ax, 'on');
    plot(ax, [lo hi], [lo hi], 'r-', 'LineWidth', 0.75);       % 1:1
    if ~isAbs
        plot(ax, [lo hi], [0 0], 'k-', 'LineWidth', 0.4);
        plot(ax, [0 0], [lo hi], 'k-', 'LineWidth', 0.4);
    end
    axis(ax, 'square');
    xlim(ax, [lo hi]);  ylim(ax, [lo hi]);
    grid(ax, 'on');
end

function label_axes(ax, isAbs)
    xlabel(ax, xlab(isAbs));
    ylabel(ax, ylab(isAbs));
end

function s = xlab(isAbs)
    if isAbs, s = '|AMSR-E - buoy - bias|  (\circC)';
    else,     s = 'AMSR-E - buoy - bias  (\circC)'; end
end

function s = ylab(isAbs)
    if isAbs, s = '|MODIS - buoy - bias|  (\circC)';
    else,     s = 'MODIS - buoy - bias  (\circC)'; end
end

function s = commanum(v)
    s = regexprep(sprintf('%d', v), '(\d)(?=(\d{3})+$)', '$1,');
end
