function R = modis_3x3_range_hist(varargin)
% MODIS_3X3_RANGE_HIST  Distribution of max-min MODIS SST over the 3x3 neighbourhood.
%
%   R = MODIS_3X3_RANGE_HIST() computes, for every matchup in the clipped
%   (headline) table, the range
%
%       dT3x3 = max(l2eqa_modis_3x3) - min(l2eqa_modis_3x3)
%
%   over the nine cells of the MODIS neighbourhood, and plots its distribution.
%
%   WHY THIS QUANTITY. The recovered sigma_buoy absorbs the mismatch between a
%   point in-situ measurement and a footprint-averaged satellite retrieval; the
%   manuscript's Section 7.1 calls this the representativeness contribution and
%   argues it should shrink as the SST field becomes locally homogeneous. The
%   3x3 NaN count of Figure 5 indexes cloud proximity, not homogeneity -- a
%   cloud-free 3x3 can still straddle a front. dT3x3 indexes the second thing
%   directly, and is defined on exactly the matchups the headline analysis
%   uses, since stage 2 of the cascade already guarantees all nine cells valid.
%
%   The clip is the Equation-(11) iterative 3sigma on A-M, so the sample is the
%   2,892,670-row headline table. dT3x3 is computed from the raw 3x3 MODIS
%   values; the cool-skin correction is a per-matchup constant and cancels out
%   of a range.
%
%   Name/value arguments:
%     'Clip'   apply the iterative-3sigma clip on A-M        (default true)
%     'BinWidth'  histogram bin width, degC                  (default 0.005)
%                 MODIS SST here is quantized at exactly 0.005 degC, so dT3x3 is
%                 always an integer multiple of it and ANY bin width that is not
%                 also a multiple aliases into a comb of spurious peaks. The
%                 default is the quantum itself; anything else must be a multiple
%                 of it, and the edges are offset by half a quantum so no value
%                 ever lands on a boundary.
%     'Top'    upper edge of the plotted histogram, degC     (default 3)
%     'Panels' 1 (default) | 2
%          One panel is the linear-count histogram. The second, log counts
%          with the cumulative fraction, restates in a picture what the
%          percentiles in the text already give as numbers, so it is off by
%          default; pass 2 to restore it.
%     'Marks'  'deciles' (default) | 'quartiles' | 'none'
%              Which percentiles the dashed vertical lines mark. Deciles are the
%              default because the stratified analyses bin on them, and the
%              lowest-decile edge is drawn heavier and labelled because that is
%              the cut used by REGION_SEASON_LOW_DT3X3.
%     'Plot'   draw the figure                               (default true)
%     'Save'   write the PDF into the issue folder           (default true)
%
%   Returns R with fields dT (the range, one per retained matchup), keep (the
%   clip mask into the pre-clip table), percentiles, and equal-count bin edges
%   for the stratified three-way analysis that follows. Cached to
%   ~/Dropbox/Data/MODIS_L2/three-way-analysis/modis_3x3_range.mat so the
%   binned analysis does not have to recompute it.
%
%   See also BUILD_PRECLIP_MATCHUPS, ITERATIVE_CLIP, THREE_WAY_SIGMA.

    p = inputParser;
    p.addParameter('Clip', true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('BinWidth', 0.005, @isscalar);
    p.addParameter('Top',  3,     @isscalar);
    p.addParameter('Panels', 1, @(x) any(x == [1 2]));
    p.addParameter('Marks', 'deciles', @(s) any(strcmpi(s, {'deciles','quartiles','none'})));
    p.addParameter('Plot', true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Save', true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Generation', 'v2', @(x) ischar(x) || isstring(x));   % D63
    p.addParameter('OutDir', '', @ischar);   % PDF folder; '' = the script's default
    p.parse(varargin{:});
    opt = p.Results;
    G = matchup_source(char(opt.Generation));

    P = build_preclip_matchups('Generation', G.name);
    A = P.l2eqa_amsre_sst;
    M = P.conv_modis_sst_cs;
    B = P.buoy_sst;
    ok = isfinite(A) & isfinite(M) & isfinite(B);

    X  = reshape(cell2mat(P.l2eqa_modis_3x3), 9, [])';
    dT = max(X, [], 2) - min(X, [], 2);

    keep = ok;
    if opt.Clip
        k = iterative_clip(A(ok) - M(ok), 3);
        idx = find(ok);
        keep = false(size(ok));
        keep(idx(k)) = true;
    end
    dT = dT(keep);

    R.keep = keep;
    R.dT   = dT;
    R.N    = numel(dT);
    R.clipped = logical(opt.Clip);

    fprintf('\nmodis_3x3_range_hist: N = %d (%s table)\n', R.N, ...
            string(missing_if(opt.Clip, 'post-clip', 'pre-clip')));
    fprintf('  mean %.4f   median %.4f   sd %.4f   min %.3f   max %.3f degC\n', ...
            mean(dT), median(dT), std(dT), min(dT), max(dT));
    R.quantum = 0.005;
    fprintf('  dT3x3 is quantized at %.3f degC (all values are exact multiples)\n', ...
            R.quantum);

    q = [1 5 10 25 50 75 90 95 99 99.9];
    R.pct_levels = q;
    R.pct = prctile(dT, q);
    fprintf('\n  percentiles of max-min over the 3x3 (degC)\n');
    fprintf('   ');  fprintf('%8.4g', q);  fprintf('\n   ');
    fprintf('%8.3f', R.pct);  fprintf('\n');

    % fraction below a few round thresholds -- the practical question is how much
    % of the headline sample survives a homogeneity cut
    thr = [0.1 0.15 0.2 0.25 0.3 0.4 0.5 0.75 1.0];
    R.thresholds = thr;
    R.frac_below = arrayfun(@(t) mean(dT < t), thr);
    fprintf('\n  fraction of the table below a homogeneity cut\n');
    fprintf('    dT3x3 <');  fprintf('%8.2f', thr);  fprintf('\n');
    fprintf('    frac   ');  fprintf('%8.3f', R.frac_below);  fprintf('\n');
    fprintf('    N      ');  fprintf('%8d', round(R.frac_below * R.N));  fprintf('\n');

    % equal-count edges for the stratified three-way analysis that follows
    R.decile_edges = [0 prctile(dT, 10:10:90) inf];
    fprintf('\n  equal-count decile edges for the binned three-way analysis:\n   ');
    fprintf(' %.4f', R.decile_edges(1:end-1));  fprintf(' Inf\n');

    if opt.Plot
        R.fig = draw(dT, opt, R);
        if opt.Save
            outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
            if ~isempty(opt.OutDir), outdir = opt.OutDir; end
            if isfolder(outdir)
                f = fullfile(outdir, 'modis_3x3_range_hist.pdf');
                exportgraphics(R.fig, f, 'ContentType', 'vector');
                fprintf('\n  wrote %s\n', f);
            end
        end
    end

    out = G.matDir;
    if ~isfolder(out), mkdir(out); end
    S = rmfield(R, intersect(fieldnames(R), {'fig'}));
    save(fullfile(out,'modis_3x3_range.mat'), '-struct', 'S', '-v7.3');
    fprintf('  saved to %s\n', fullfile(out,'modis_3x3_range.mat'));
end

% ---------------------------------------------------------------------------
function s = missing_if(tf, a, b)
    if tf, s = a; else, s = b; end
end

function fig = draw(dT, opt, R)
    fig = figure('Position', [80 80 1000 380*opt.Panels], 'Color', 'w');
    tl  = tiledlayout(fig, opt.Panels, 1, 'Padding', 'compact', 'TileSpacing', 'compact');
    q = 0.005;                       % the SST quantum; see the help
    w = max(round(opt.BinWidth / q), 1) * q;
    e   = (-q/2) : w : (opt.Top + w);
    ctr = (e(1:end-1) + e(2:end)) / 2;
    h   = histcounts(dT, e);

    % --- linear-y, the bulk of the distribution
    ax1 = nexttile(tl);
    bar(ax1, ctr, h, 1, 'FaceColor', [0.25 0.45 0.75], 'EdgeColor', 'none');
    hold(ax1, 'on');
    yl = ylim(ax1);
    switch lower(opt.Marks)
        case 'deciles',   marks = R.decile_edges(2:end-1);
        case 'quartiles', marks = R.pct(ismember(R.pct_levels, [25 50 75]));
        otherwise,        marks = [];
    end
    for v = marks
        plot(ax1, [v v], yl, '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 0.6);
    end
    if strcmpi(opt.Marks, 'deciles') && ~isempty(marks)
        plot(ax1, [marks(1) marks(1)], yl, 'r-', 'LineWidth', 1.4);
        text(ax1, marks(1), yl(2), sprintf('  lowest decile: %.3f \\circC  ', marks(1)), ...
             'Color', 'r', 'VerticalAlignment', 'top', 'FontWeight', 'bold');
    end
    ylim(ax1, yl);
    xlim(ax1, [0 min(opt.Top, R.pct(end))]);
    grid(ax1, 'on');
    ylabel(ax1, 'matchups per bin');
    switch lower(opt.Marks)
        case 'deciles'
            sub = sprintf(['dashed: the nine decile boundaries, %.3f to %.3f \\circC;  ' ...
                           'red: the lowest-decile edge'], marks(1), marks(end));
        case 'quartiles'
            sub = sprintf('dashed: 25th, 50th, 75th percentiles at %.3f, %.3f, %.3f \\circC', ...
                          marks(1), marks(2), marks(3));
        otherwise
            sub = '';
    end
    title(ax1, {sprintf(['max - min MODIS SST over the 3\\times3 L2eqa neighbourhood, ' ...
                         'clipped table (N = %s)'], commanum(R.N)), sub});

    if opt.Panels < 2
        xlabel(ax1, 'max - min MODIS SST over the 3\times3  (\circC)');
        return
    end

    % --- log-y with the cumulative fraction on the right
    ax2 = nexttile(tl);
    yyaxis(ax2, 'left');
    bar(ax2, ctr, h, 1, 'FaceColor', [0.25 0.45 0.75], 'EdgeColor', 'none');
    set(ax2, 'YScale', 'log');
    ylabel(ax2, 'matchups per bin (log)');
    yyaxis(ax2, 'right');
    plot(ax2, ctr, cumsum(h) / numel(dT), 'LineWidth', 1.5);
    ylim(ax2, [0 1]);
    ylabel(ax2, 'cumulative fraction');
    xlim(ax2, [0 opt.Top]);
    grid(ax2, 'on');
    xlabel(ax2, 'max - min MODIS SST over the 3\times3  (\circC)');
    title(ax2, sprintf(['same, log counts; %.1f%% of the table lies above %.1f ' ...
                        '\\circC.  Bin width %.3f \\circC = the SST quantum'], ...
                       100*mean(dT > opt.Top), opt.Top, w));
end

function s = commanum(v)
    s = regexprep(sprintf('%d', v), '(\d)(?=(\d{3})+$)', '$1,');
end
