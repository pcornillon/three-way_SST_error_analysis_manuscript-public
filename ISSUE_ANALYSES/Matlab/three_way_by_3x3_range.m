function R = three_way_by_3x3_range(varargin)
% THREE_WAY_BY_3X3_RANGE  Three-way sigma stratified by 3x3 MODIS SST range.
%
%   R = THREE_WAY_BY_3X3_RANGE() recomputes the three-way solution in bins of
%
%       dT3x3 = max(l2eqa_modis_3x3) - min(l2eqa_modis_3x3)
%
%   the range of MODIS SST over the 3x3 L2eqa neighbourhood, and prints each bin
%   in the layout of the manuscript's Table 3, first four columns: source by
%   Iterative-3sigma All / Day / Night.
%
%   WHAT THIS IS FOR. The recovered sigma_buoy absorbs the mismatch between a
%   point buoy and an areal satellite retrieval. dT3x3 indexes the local SST
%   gradient over 30 km (the L2eqa grid is 10 km), so if that mismatch is a real
%   part of sigma_buoy it should fall with dT3x3. Note the floor this cannot
%   reach: each L2eqa cell is already an average of native MODIS pixels, so
%   sub-10-km structure -- which the point buoy does see -- is averaged out of
%   dT3x3 before it is formed. dT3x3 is therefore a LOWER BOUND on the
%   point-versus-area mismatch, and sigma_buoy should be expected to flatten at
%   some non-zero value rather than fall to a pure instrument error.
%
%   THE CLIP IS APPLIED GLOBALLY, THEN THE TABLE IS STRATIFIED. The iterative
%   3sigma clip of Equation (11) is run once on A-M over the whole pre-clip
%   table, exactly as for the headline numbers, and the bins partition the
%   surviving 2,892,670 rows. The bins therefore sum to Table 3's sample and
%   every bin shares one clip threshold. 'ReClip' true instead re-runs the clip
%   inside each bin, which lets the threshold follow the bin's own width; that
%   is a different estimator and is offered only as a sensitivity check.
%
%   Name/value arguments:
%     'Edges'    fixed bin edges, degC     (default [0 0.5 1 1.5 2 Inf])
%     'Deciles'  also bin by equal-count deciles          (default true)
%     'ReClip'   re-run the clip within each bin          (default false)
%     'FineWidth'  width of the fixed dT3x3 bins, degC (default 0.05); these
%                cannot carry the aggregation artefact that a wide equal-count
%                bin does. 0 skips them.
%     'FineMinN' smallest fixed bin to report              (default 2000)
%     'SubDeciles'  how many of the lowest deciles to split into bins of two
%                percentiles each -- 1/50ths of the table. Default 0: they
%                crowd the low end of the figure and, once the aggregation
%                correction is applied, say nothing the deciles do not.
%     'Bootstrap'  resamples for the sigma error bars           (default 500)
%     'Fit'      overlay a least-squares line on the sigma-vs-dT3x3 figure
%                and report its slope and intercept        (default true)
%     'XScale'   'linear' (default) | 'log' for the sigma-vs-dT3x3 figure
%     'Show'     which sigma to draw against dT3x3 (default all three);
%                any of 'buoy', 'MODIS', 'AMSR-E'
%     'Plot'     draw the A-B and M-B histograms per fixed bin  (default true)
%     'HistLim'  MINIMUM half-range of the difference histograms, degC
%                (default 2). Each panel is widened to +/- 4 sigma of its own
%                widest distribution, rounded up to 0.5 degC, so the broad
%                high-dT3x3 bins are not cut off at the frame. The consequence
%                is that the panels do NOT share an x axis; the per-panel sigma
%                in each legend is what to compare across them.
%     'HistBin'  bin width at the default half-range, degC (default 0.02);
%                widened panels keep the same number of bins.
%     'Save'     write the PDF and the markdown tables    (default true)
%
%   See also MODIS_3X3_RANGE_HIST, THREE_WAY_SIGMA, ITERATIVE_CLIP.

    p = inputParser;
    p.addParameter('Edges', [0 0.5 1 1.5 2 Inf], @isnumeric);
    p.addParameter('Deciles', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('ReClip', false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('FineWidth', 0.05, @isscalar);
    p.addParameter('FineMinN', 2000, @isscalar);
    p.addParameter('SubDeciles', 0, @isscalar);
    p.addParameter('Bootstrap', 500, @isscalar);
    p.addParameter('Fit', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('XScale', 'linear', @(x) any(strcmpi(x, {'linear','log'})));
    p.addParameter('Show', {'buoy','MODIS','AMSR-E'}, @(c) iscellstr(c) || isstring(c) || ischar(c));
    p.addParameter('Plot', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('HistLim', 2, @isscalar);
    p.addParameter('HistBin', 0.02, @isscalar);
    p.addParameter('Save', true, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;

    P = build_preclip_matchups();
    A = P.l2eqa_amsre_sst;
    M = P.conv_modis_sst_cs;
    B = P.buoy_sst;
    day = logical(P.is_day);
    ok  = isfinite(A) & isfinite(M) & isfinite(B);

    X  = reshape(cell2mat(P.l2eqa_modis_3x3), 9, [])';
    dT = max(X, [], 2) - min(X, [], 2);

    % one global clip on A-M, exactly as for the headline numbers
    idx  = find(ok);
    kk   = iterative_clip(A(ok) - M(ok), 3);
    keep = false(size(ok));  keep(idx(kk)) = true;

    A = A(keep); M = M(keep); B = B(keep); day = day(keep); dT = dT(keep);
    fprintf('\nthree_way_by_3x3_range: N = %d clipped triples (%d day, %d night)\n', ...
            numel(A), sum(day), sum(~day));
    fprintf('  clip applied %s\n', ...
            char("globally, then stratified" + ...
                 string(repmat(' [ReClip overrides this]', 1, double(opt.ReClip)))));

    lines = {};   % markdown accumulator
    lines{end+1} = '# Three-way sigma binned on the 3x3 MODIS SST range';
    lines{end+1} = '';
    lines{end+1} = sprintf(['**Machine-generated by `three_way_by_3x3_range.m`; ' ...
        'regenerated wholesale on every run, so do not hand-edit.** Clip applied %s. ' ...
        'Columns are the first four of Table 3.'], ...
        ternary(opt.ReClip, 'within each bin', 'globally, then stratified'));
    lines{end+1} = '';

    % ---- reference: the whole clipped table --------------------------------
    R.all = block(A, M, B, day, opt);
    show('ALL dT3x3  (reproduces Table 3)', R.all);
    lines = [lines, md_table('All dT3x3 — reproduces Table 3', R.all)];

    % ---- fixed physical edges ----------------------------------------------
    e = opt.Edges;
    R.fixed = struct('lo', {}, 'hi', {}, 'label', {}, 'sig', {});
    fprintf('\n================ fixed bins ================\n');
    lines{end+1} = '## Fixed bins';
    lines{end+1} = '';
    for j = 1:numel(e)-1
        m = dT >= e(j) & dT < e(j+1);
        if ~any(m), continue; end
        lab = bin_label(e(j), e(j+1));
        s = block(A(m), M(m), B(m), day(m), opt);
        R.fixed(end+1) = struct('lo', e(j), 'hi', e(j+1), 'label', lab, 'sig', s); %#ok<AGROW>
        show(lab, s);
        lines = [lines, md_table(lab, s)]; %#ok<AGROW>
    end

    % ---- equal-count deciles ------------------------------------------------
    if opt.Deciles
        de = [0 prctile(dT, 10:10:90) inf];
        % The thin cyan lines mark the same 1/50th boundaries the sub-bins
        % use, over the same deciles, so lines and points agree.
        if opt.SubDeciles > 0
            R.centiles = prctile(dT, 2:2:(10*opt.SubDeciles));
        else
            R.centiles = [];   % prctile of an empty percentile list errors
        end
        R.decile_edges = de;
        R.decile = empty_bin();
        fprintf('\n================ equal-count deciles (robustness) ================\n');
        lines{end+1} = '## Equal-count deciles — robustness check';
        lines{end+1} = '';
        for j = 1:numel(de)-1
            % Each decile is an EXCLUSIVE bin -- [de(j), de(j+1)) -- not the
            % cumulative set below an upper edge, so the sigma reported against
            % it belongs to that slice of the homogeneity range alone.
            m = dT >= de(j) & dT < de(j+1);
            if ~any(m), continue; end
            lab = sprintf('decile %d: %s', j, bin_label(de(j), de(j+1)));
            b = one_bin(A, M, B, day, dT, m, de(j), de(j+1), lab, opt);
            R.decile(end+1) = b; %#ok<AGROW>
            show(lab, b.sig);
            lines = [lines, md_table(lab, b.sig)]; %#ok<AGROW>
        end

        % ---- 1/50th bins over the lowest deciles ----------------------------
        % A decile's single point sits at its median and cannot say how sigma
        % behaves inside it. Split the lowest 'SubDeciles' deciles into bins of
        % two percentiles each -- 1/50ths of the whole table -- which is fine
        % enough to see the shape and still leaves 40,000-75,000 matchups a bin.
        R.subbin = empty_bin();
        if opt.SubDeciles > 0
            pc = 0 : 2 : (10*opt.SubDeciles);
            qs = prctile(dT, pc);
            fprintf('\n---- deciles 1-%d split into %d bins of two percentiles ----\n', ...
                    opt.SubDeciles, numel(qs)-1);
            for j = 1:numel(qs)-1
                if j == 1
                    m = dT <= qs(2);
                else
                    m = dT > qs(j) & dT <= qs(j+1);
                end
                if ~any(m), continue; end
                lab = sprintf('percentiles %d-%d', pc(j), pc(j+1));
                R.subbin(end+1) = one_bin(A, M, B, day, dT, m, qs(j), qs(j+1), ...
                                          lab, opt); %#ok<AGROW>
            end
        end

        % ---- fixed-width bins, which cannot carry an aggregation artefact ----
        % An equal-count bin reports one sigma for a range of dT3x3, and that
        % sigma is an average of sigma^2 over the bin's own dT3x3 distribution.
        % Where the bin is wide and right-skewed, two effects push that average
        % ABOVE the sigma belonging to the bin's median: the mean exceeds the
        % median, and sigma^2 is convex in dT3x3 so Jensen adds more. Plotting
        % the result at the median then places the point too high. Deciles 1-9
        % are immune -- their mean and median differ by at most 0.005 degC -- but
        % decile 10 spans 0.835 to 10.285 degC with mean 1.240 against median
        % 1.075, and is not. Fixed narrow bins remove the effect by construction.
        R.finebin = empty_bin();
        if opt.FineWidth > 0
            fe = [min(dT):opt.FineWidth:(prctile(dT, 99) + opt.FineWidth), inf];
            for j = 1:numel(fe)-1
                m = dT >= fe(j) & dT < fe(j+1);
                if sum(m) < opt.FineMinN, continue; end
                lab = sprintf('%.3f - %.3f degC', fe(j), fe(j+1));
                R.finebin(end+1) = one_bin(A, M, B, day, dT, m, fe(j), fe(j+1), ...
                                           lab, opt); %#ok<AGROW>
            end
            report_bins(sprintf('fixed %.3f degC bins', opt.FineWidth), R.finebin);
            closed = arrayfun(@(d) isfinite(d.hi), R.finebin);
            xf = [R.finebin(closed).dTmed];
            yf = arrayfun(@(d) d.sig.sigma(3,1), R.finebin(closed));
            pf = polyfit(xf, yf, 1);
            rs = yf - polyval(pf, xf);
            r2 = 1 - sum(rs.^2)/sum((yf-mean(yf)).^2);
            pq = polyfit(xf, yf, 2);
            % One line per instrument, since the aggregation correction depends
            % on how steeply that instrument's sigma varies with dT3x3 -- which
            % is why AMSR-E barely needs one and the buoy does.
            ab = nan(3,2);
            for i = 1:3
                yi = arrayfun(@(d) d.sig.sigma(i,1), R.finebin(closed));
                ab(i,:) = polyfit(xf, yi, 1);
            end
            R.finefit = struct('slope', pf(1), 'intercept', pf(2), 'r2', r2, ...
                               'rms_resid', sqrt(mean(rs.^2)), 'quad', pq(1), ...
                               'b', ab(:,1), 'a', ab(:,2));
            fprintf(['\n  on the fixed bins, %d closed bins from %.3f to %.3f degC:\n' ...
                     '    sigma_buoy = %.4f + %.4f * dT3x3,  R^2 = %.5f, rms residual ' ...
                     '%.4f degC,\n    quadratic term %+.4f -- i.e. a straight line. The ' ...
                     'convexity seen on the deciles was\n    the decile-10 aggregation ' ...
                     'artefact described above, not a property of the relation.\n'], ...
                    numel(xf), min(xf), max(xf), pf(2), pf(1), r2, ...
                    sqrt(mean(rs.^2)), pq(1));
            if opt.Plot
                R.figFine = draw_fine(R, opt, pf);
            end
        end

        report_bins('deciles', R.decile);
        if ~isempty(R.subbin), report_bins('first-decile sub-bins', R.subbin); end
        if opt.Plot
            R.figSigmaDT = draw_sigma_vs_dT(R, opt);
        end
    end

    % ---- the difference histograms, one panel per fixed bin -----------------
    if opt.Plot
        R.fig = draw_hists(A, M, B, dT, opt, R);
    end

    if opt.Save
        outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
        if isfolder(outdir)
            f = fullfile(outdir, 'three_way_by_3x3_range.md');
            fid = fopen(f, 'w');
            fprintf(fid, '%s\n', lines{:});
            fclose(fid);
            fprintf('\n  wrote %s\n', f);
            if opt.Plot
                g = fullfile(outdir, 'diff_hists_by_3x3_range.pdf');
                exportgraphics(R.fig, g, 'ContentType', 'vector');
                fprintf('  wrote %s\n', g);
            end
        end
    end

    out = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis');
    if ~isfolder(out), mkdir(out); end
    S = rmfield(R, intersect(fieldnames(R), {'fig', 'figSigmaDT', 'figFine'}));
    save(fullfile(out,'three_way_by_3x3_range.mat'), '-struct', 'S');
    fprintf('  saved to %s\n', fullfile(out,'three_way_by_3x3_range.mat'));
end

% ---------------------------------------------------------------------------
function s = empty_bin()
    s = struct('lo', {}, 'hi', {}, 'label', {}, 'sig', {}, 'dTmed', {}, ...
               'dTmean', {}, 'dTmsq', {}, 'dTp10', {}, 'dTp90', {}, ...
               'N', {}, 'sd', {});
end

function b = one_bin(A, M, B, day, dT, m, lo, hi, lab, opt)
% Three-way solution on one dT3x3 bin, with its position in dT3x3 and, when
% asked for, the bootstrap standard deviation of each sigma. The bootstrap is
% i.i.d. over matchups: at these bin sizes it is the sampling noise of the
% estimator and nothing more, and it understates the true interval for the same
% reason the manuscript's Section 6.5 bootstrap does.
    b.lo = lo;  b.hi = hi;  b.label = lab;
    b.sig = block(A(m), M(m), B(m), day(m), opt);
    b.dTmed  = median(dT(m));
    b.dTmean = mean(dT(m));
    % <t^2> as well as <t>: together they give <(a+bt)^2> for any linear
    % sigma(t), which is what the aggregation correction needs, without
    % keeping the matchups themselves.
    b.dTmsq  = mean(dT(m).^2);
    b.dTp10  = prctile(dT(m), 10);
    b.dTp90  = prctile(dT(m), 90);
    b.N      = sum(m);
    b.sd     = [NaN NaN NaN];
    if opt.Bootstrap > 0
        a = A(m);  mm = M(m);  bb = B(m);  n = numel(a);
        S = nan(opt.Bootstrap, 3);
        for k = 1:opt.Bootstrap
            idx = randi(n, n, 1);
            VAM = var(a(idx)-mm(idx));
            VAB = var(a(idx)-bb(idx));
            VMB = var(mm(idx)-bb(idx));
            v2  = 0.5*[VAM+VAB-VMB, VAM+VMB-VAB, VAB+VMB-VAM];
            S(k,:) = sqrt(max(v2, NaN));
        end
        b.sd = std(S, 0, 1, 'omitnan');
    end
end

function report_bins(what, bins)
    fprintf('\n  %s: sigma against the dT3x3 of the bin it came from\n', what);
    fprintf(['    bin        N     range (degC)     median    sigma_A          ' ...
             'sigma_M          sigma_B\n']);
    for j = 1:numel(bins)
        d = bins(j);
        fprintf(['    %3d  %9d   %5.3f - %5.3f    %6.3f   %6.3f+-%.4f  ' ...
                 '%6.3f+-%.4f  %6.3f+-%.4f\n'], ...
                j, d.N, d.lo, min(d.hi, 99), d.dTmed, ...
                d.sig.sigma(1,1), d.sd(1), d.sig.sigma(2,1), d.sd(2), ...
                d.sig.sigma(3,1), d.sd(3));
    end
    % Consecutive slopes are the direct test of curvature: a straight line has
    % constant slope, and this is what a high R^2 over a wide range can hide.
    x = [bins.dTmed];  y = arrayfun(@(d) d.sig.sigma(3,1), bins);
    if numel(x) > 2
        sl = diff(y) ./ diff(x);
        fprintf('    consecutive d(sigma_buoy)/d(dT3x3):');
        fprintf(' %.3f', sl);
        fprintf('\n');
    end
end

function c = agg_bias(bins, ff)
% sqrt(<(a+bt)^2>) - (a + b*median(t)), per instrument, from the stored <t> and
% <t^2> of each bin. Positive whenever the bin has spread, by Jensen plus the
% mean-minus-median term.
    c = nan(3, numel(bins));
    for i = 1:3
        a = ff.a(i);  b = ff.b(i);
        for j = 1:numel(bins)
            sPred  = sqrt(a^2 + 2*a*b*bins(j).dTmean + b^2*bins(j).dTmsq);
            sMed   = a + b*bins(j).dTmed;
            c(i,j) = sPred - sMed;
        end
    end
end

function draw_density_grid(ax, R)
% Vertical cyan lines at the centile and decile boundaries of dT3x3. They show
% where the matchups actually are: close spacing means a lot of data in a narrow
% range of dT3x3, wide spacing means the opposite, and it is the wide spacing at
% the right-hand end that makes an equal-count bin there average over so much.
    % The decile lines are always wanted; the finer ones only when sub-bins are
    % being drawn, so an empty centile list must not suppress both.
    if ~isfield(R, 'decile_edges'), return; end
    yl = ylim(ax);
    cen = [];
    if isfield(R, 'centiles'), cen = R.centiles; end
    for v = cen
        plot(ax, [v v], yl, '-', 'Color', [0.55 0.85 0.92], 'LineWidth', 0.25, ...
             'HandleVisibility', 'off');
    end
    for v = R.decile_edges(2:end-1)
        plot(ax, [v v], yl, '-', 'Color', [0.10 0.65 0.80], 'LineWidth', 0.7, ...
             'HandleVisibility', 'off');
    end
    ylim(ax, yl);
    % Send the grid behind every series rather than promoting the series, which
    % would also reorder them relative to each other.
    kids = get(ax, 'Children');
    isGrid = arrayfun(@(o) isprop(o,'Color') && ...
                     (isequal(round(o.Color,2), [0.55 0.85 0.92]) || ...
                      isequal(round(o.Color,2), [0.10 0.65 0.80])), kids);
    set(ax, 'Children', [kids(~isGrid); kids(isGrid)]);
end

function fig = draw_fine(R, opt, pf)
% Sigma against dT3x3 on fixed-width bins, with the decile points overlaid so
% the aggregation artefact in the last decile is visible rather than argued.
    icol = [0.84 0.37 0.00; 0.00 0.45 0.70; 0.00 0.62 0.45];
    mk   = {'^', 's', 'o'};
    nm   = {'AMSR-E', 'MODIS', 'buoy'};
    show = lower(string(opt.Show));

    % Closed bins only. The open tail bin runs from 1.8 degC to 10.3 and would
    % carry exactly the aggregation artefact this figure exists to show.
    fb = R.finebin(arrayfun(@(d) isfinite(d.hi), R.finebin));
    x  = [fb.dTmed];
    sg = cell2mat(arrayfun(@(d) d.sig.sigma(:,1), fb, 'UniformOutput', false));
    e  = cell2mat(arrayfun(@(d) d.sd(:),          fb, 'UniformOutput', false));
    xd = [R.decile.dTmed];
    sd_= cell2mat(arrayfun(@(d) d.sig.sigma(:,1), R.decile, 'UniformOutput', false));

    fig = figure('Position', [80 80 860 620], 'Color', 'w');
    ax  = axes(fig);  hold(ax, 'on');
    h = gobjects(0);  lab = {};
    for i = 1:3
        if ~any(show == lower(string(nm{i}))), continue; end
        h(end+1) = errorbar(ax, x, sg(i,:), e(i,:), '-', 'Marker', mk{i}, ...
                            'Color', icol(i,:), 'MarkerFaceColor', icol(i,:), ...
                            'MarkerSize', 3.5, 'LineWidth', 1.0, 'CapSize', 2); %#ok<AGROW>
        lab{end+1} = [nm{i} ', fixed bins']; %#ok<AGROW>
    end
    if any(show == "buoy")
        h(end+1) = plot(ax, xd, sd_(3,:), 'o', 'MarkerSize', 7, ...
                        'MarkerEdgeColor', [0.85 0.05 0.05], 'LineWidth', 1.0, ...
                        'MarkerFaceColor', 'none');
        lab{end+1} = 'buoy, equal-count deciles';
        xl = xlim(ax);
        plot(ax, [xd(end) xd(end)], [polyval(pf, xd(end)) sd_(3,end)], '-', ...
             'Color', [0.85 0.05 0.05], 'LineWidth', 1, 'HandleVisibility', 'off');
        text(ax, xd(end), sd_(3,end), ...
             sprintf('  decile 10: %+.3f \\circC high', ...
                     sd_(3,end) - polyval(pf, xd(end))), ...
             'Color', [0.85 0.05 0.05], 'FontSize', 9, 'VerticalAlignment', 'bottom', ...
             'HorizontalAlignment', 'right');
    end
    xf = linspace(0, max(x)*1.05, 50);
    plot(ax, xf, polyval(pf, xf), '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.9, ...
         'HandleVisibility', 'off');
    xlim(ax, [0 max(x)*1.08]);
    grid(ax, 'on');  box(ax, 'on');
    xlabel(ax, 'median \DeltaT_{3\times3} of the bin  (\circC)');
    ylabel(ax, 'three-way \sigma  (\circC)');
    title(ax, {sprintf('Three-way \\sigma on fixed %.2f \\circC bins of \\DeltaT_{3\\times3}', ...
                       opt.FineWidth), ...
               sprintf(['\\sigma_{buoy} = %.3f + %.3f\\cdot\\DeltaT_{3\\times3}, ' ...
                        'R^2 = %.4f -- straight, once the bins cannot average over ' ...
                        'a wide range'], pf(2), pf(1), R.finefit.r2)});
    draw_density_grid(ax, R);
    legend(ax, h, lab, 'Location', 'northwest', 'Box', 'on');
    outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
    if opt.Save && isfolder(outdir)
        f = fullfile(outdir, 'sigma_vs_dT3x3_fixedbins.pdf');
        exportgraphics(fig, f, 'ContentType', 'vector');
        fprintf('\n  wrote %s\n', f);
    end
end

function fig = draw_sigma_vs_dT(R, opt)
% Recovered sigma against the dT3x3 of the bin it was computed on.
%
% The abscissa is the MEDIAN dT3x3 within each bin, not the midpoint of its
% edges: the deciles are very unequal in width -- the first spans 0.015 to 0.155
% degC and the tenth 0.835 to 10.285 -- so a midpoint is undefined for the last
% and misleading for the rest. The grey bars under the buoy series show each
% decile's 10th-to-90th percentile of dT3x3, which is what the point summarises.
%
% The first decile is additionally split into equal-count sub-bins, drawn with a
% RED marker edge so they are visibly a different sampling of the same data
% rather than more deciles. Red is the edge and not the fill because the fill
% still has to say which instrument the point belongs to.
    icol = [0.84 0.37 0.00;      % AMSR-E vermillion
            0.00 0.45 0.70;      % MODIS  blue
            0.00 0.62 0.45];     % buoy   bluish green
    mk   = {'^', 's', 'o'};
    nm   = {'AMSR-E', 'MODIS', 'buoy'};
    show = lower(string(opt.Show));

    xd  = [R.decile.dTmed];
    sd_ = cell2mat(arrayfun(@(d) d.sig.sigma(:,1), R.decile, 'UniformOutput', false));
    ed  = cell2mat(arrayfun(@(d) d.sd(:),          R.decile, 'UniformOutput', false));
    hasSub = ~isempty(R.subbin);
    if hasSub
        xs  = [R.subbin.dTmed];
        ss_ = cell2mat(arrayfun(@(d) d.sig.sigma(:,1), R.subbin, 'UniformOutput', false));
        es  = cell2mat(arrayfun(@(d) d.sd(:),          R.subbin, 'UniformOutput', false));
    end

    % ---- aggregation correction -------------------------------------------
    % Each bin reports <sigma(t)^2>^(1/2) over its own dT3x3 distribution while
    % the point is drawn at sigma(median). Subtract the difference, using the
    % per-instrument line measured on fixed-width bins, which are narrow enough
    % not to need the correction themselves. Note the circularity this carries:
    % the correction is computed FROM a linear sigma(t), so it pulls the points
    % toward that line by construction. Its justification is external -- the
    % fixed-bin analysis, which needs no correction at all, gives the same line.
    corrected = isfield(R, 'finefit') && isfield(R.finefit, 'a');
    if corrected
        cd_ = agg_bias(R.decile, R.finefit);
        sd_ = sd_ - cd_;
        if hasSub, ss_ = ss_ - agg_bias(R.subbin, R.finefit); end
        fprintf('\n  aggregation correction applied to the plotted deciles (degC)\n');
        fprintf('    dec ');  fprintf('%8d', 1:size(cd_,2));  fprintf('\n');
        fprintf('    buoy');  fprintf('%8.4f', cd_(3,:));     fprintf('\n');
    end

    fig = figure('Position', [80 80 820 600], 'Color', 'w');
    ax  = axes(fig);
    hold(ax, 'on');

    if any(show == "buoy")
        for j = 1:numel(R.decile)
            plot(ax, [R.decile(j).dTp10, R.decile(j).dTp90], ...
                 [sd_(3,j) sd_(3,j)], '-', 'Color', [0.78 0.78 0.78], ...
                 'LineWidth', 0.5, 'HandleVisibility', 'off');
        end
    end

    h = gobjects(0);  lab = {};
    for i = 1:3
        if ~any(show == lower(string(nm{i}))), continue; end
        h(end+1) = errorbar(ax, xd, sd_(i,:), ed(i,:), '-', 'Marker', mk{i}, ...
                            'Color', icol(i,:), 'MarkerFaceColor', icol(i,:), ...
                            'MarkerSize', 4, 'LineWidth', 1.2, 'CapSize', 3); %#ok<AGROW>
        lab{end+1} = nm{i}; %#ok<AGROW>
        if hasSub
            errorbar(ax, xs, ss_(i,:), es(i,:), ':', 'Marker', mk{i}, ...
                     'Color', icol(i,:), 'MarkerFaceColor', icol(i,:), ...
                     'MarkerEdgeColor', [0.85 0.05 0.05], 'MarkerSize', 4.5, ...
                     'LineWidth', 1.2, 'CapSize', 4, 'HandleVisibility', 'off');
        end
    end
    if hasSub
        h(end+1) = plot(ax, nan, nan, ':o', 'Color', [0.4 0.4 0.4], ...
                        'MarkerFaceColor', 'w', 'MarkerEdgeColor', [0.85 0.05 0.05], ...
                        'MarkerSize', 4.5, 'LineWidth', 1.2);
        lab{end+1} = sprintf('1/50th bins, deciles 1-%d', opt.SubDeciles);
    end

    set(ax, 'XScale', lower(opt.XScale));
    if strcmpi(opt.XScale, 'log')
        set(ax, 'XTick', [0.05 0.1 0.15 0.2 0.3 0.5 0.75 1 1.5 2], ...
                'XTickLabel', {'0.05','0.1','0.15','0.2','0.3','0.5','0.75','1','1.5','2'});
    end
    % The p10-p90 bar of the last decile runs to 1.78 degC and would stretch the
    % axis by half again for one whisker, so the axis is set from the medians.
    xlim(ax, [0 max(xd)*1.12]);
    grid(ax, 'on');  box(ax, 'on');
    xlabel(ax, 'median \DeltaT_{3\times3} of the bin  (\circC)');
    ylabel(ax, 'three-way \sigma  (\circC)');
    if corrected
        sub = [['corrected for within-bin aggregation; cyan lines are the decile ' ...
                'boundaries']];
    else
        sub = 'each point is one bin solved on its own, not cumulatively';
    end
    title(ax, {sprintf(['Three-way \\sigma per \\DeltaT_{3\\times3} bin, ' ...
                        'N = %s'], commanum(sum([R.decile.N]))), sub});
    draw_density_grid(ax, R);
    % Below the axes, not inside: with three instruments the only free corner is
    % the top left, and that is exactly where the AMSR-E points for the smallest
    % deciles sit -- an inside legend hid four of them.
    lg = legend(ax, h, lab, 'Box', 'on', 'Orientation', 'horizontal');
    lg.Location = 'southoutside';

    % A straight line through the deciles is worth reporting because its
    % INTERCEPT is sigma_buoy extrapolated to no gradient across the 3x3, an
    % UPPER bound on the buoy instrument error and a tighter one than the
    % headline value. But a high R^2 over a wide abscissa hides curvature, so
    % the consecutive slopes printed by REPORT_BINS are the thing to read, and
    % the line is drawn as a reference rather than as a model.
    if opt.Fit && any(show == "buoy")
        k  = 1:numel(xd)-1;                       % drop the leveraged last decile
        pf = polyfit(xd(k), sd_(3,k), 1);
        yh = polyval(pf, xd(k));
        ss = 1 - sum((sd_(3,k)-yh).^2) / sum((sd_(3,k)-mean(sd_(3,k))).^2);
        R.fit_no_last = struct('slope', pf(1), 'intercept', pf(2), 'r2', ss);
        xf = linspace(0, max(xd)*1.05, 50);
        plot(ax, xf, polyval(pf, xf), '--', 'Color', [0.55 0.55 0.55], ...
             'LineWidth', 0.9, 'HandleVisibility', 'off');
        yl = ylim(ax);
        text(ax, max(xd)*0.98, yl(1) + 0.03*diff(yl), ...
             sprintf(['reference line, deciles 1-%d:  \\sigma_{buoy} = %.3f + ' ...
                      '%.3f\\cdot\\DeltaT_{3\\times3}'], numel(k), pf(2), pf(1)), ...
             'FontSize', 9, 'Color', [0.4 0.4 0.4], 'VerticalAlignment', 'bottom', ...
             'HorizontalAlignment', 'right');
        fprintf(['\n  reference line over deciles 1-%d: sigma_buoy = %.4f + %.4f ' ...
                 '* dT3x3, R^2 = %.4f\n'], numel(k), pf(2), pf(1), ss);
        fprintf(['    Read the consecutive slopes above, not this R^2: the ' ...
                 'relation is convex, so a line fitted over\n    a wide range ' ...
                 'scores well while systematically missing both ends.\n']);
    end

    outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
    if opt.Save && isfolder(outdir)
        f = fullfile(outdir, 'sigma_vs_dT3x3_decile.pdf');
        exportgraphics(fig, f, 'ContentType', 'vector');
        fprintf('\n  wrote %s\n', f);
    end
end


function s = block(A, M, B, day, opt)
% Table-3 columns: All / Day / Night, each a three-way solution.
    if opt.ReClip
        args = {'Clip', 3};
    else
        args = {};
    end
    [sa, oa] = three_way_sigma(A,       M,       B,       args{:});
    [sd, od] = three_way_sigma(A(day),  M(day),  B(day),  args{:});
    [sn, on] = three_way_sigma(A(~day), M(~day), B(~day), args{:});
    s.sigma = [sa.A sa.M sa.B; sd.A sd.M sd.B; sn.A sn.M sn.B]';   % 3 src x 3 col
    s.N     = [oa.N od.N on.N];
end

function show(label, s)
    nm = ["AMSR-E" "MODIS " "Buoy  "];
    fprintf('\n%s\n', label);
    fprintf('             Iterative 3sigma\n');
    fprintf('  Source      All      Day     Night\n');
    for i = 1:3
        fprintf('  %s   %6.3f   %6.3f   %6.3f\n', nm(i), s.sigma(i,:));
    end
    fprintf('  (N)      %8d %8d %8d\n', s.N);
end

function c = md_table(label, s)
    nm = {'AMSR-E','MODIS','Buoy'};
    c = {sprintf('### %s', label), ''};
    c{end+1} = sprintf('| Source | Iterative 3σ All | Iterative 3σ Day | Iterative 3σ Night |');
    c{end+1} = '|---|---:|---:|---:|';
    for i = 1:3
        c{end+1} = sprintf('| %s | %.3f | %.3f | %.3f |', nm{i}, s.sigma(i,:)); %#ok<AGROW>
    end
    c{end+1} = sprintf('| *(N)* | %s | %s | %s |', ...
                       commanum(s.N(1)), commanum(s.N(2)), commanum(s.N(3)));
    c{end+1} = '';
end

function lab = bin_label(lo, hi)
    if isinf(hi)
        lab = sprintf('dT3x3 > %.4g degC', lo);
    elseif lo == 0
        lab = sprintf('dT3x3 < %.4g degC', hi);
    else
        lab = sprintf('%.4g <= dT3x3 < %.4g degC', lo, hi);
    end
end

function fig = draw_hists(A, M, B, dT, opt, R)
% One panel per fixed bin, A-B and M-B overlaid as normalised histograms.
    nb  = numel(R.fixed);
    nc  = 2;  nr = ceil(nb / nc);
    fig = figure('Position', [60 60 1080 300*nr], 'Color', 'w');
    tl  = tiledlayout(fig, nr, nc, 'Padding', 'compact', 'TileSpacing', 'compact');
    nbin = round(2 * opt.HistLim / opt.HistBin);
    for j = 1:nb
        m  = dT >= R.fixed(j).lo & dT < R.fixed(j).hi;
        dAB = A(m) - B(m);
        dMB = M(m) - B(m);
        lim = max(opt.HistLim, ceil(4 * max(std(dAB), std(dMB)) * 2) / 2);
        e   = linspace(-lim, lim, nbin + 1);
        ctr = (e(1:end-1) + e(2:end)) / 2;
        hA = histcounts(dAB, e, 'Normalization', 'pdf');
        hM = histcounts(dMB, e, 'Normalization', 'pdf');
        ax = nexttile(tl);
        stairs(ax, ctr, hA, 'LineWidth', 1.2); hold(ax, 'on');
        stairs(ax, ctr, hM, 'LineWidth', 1.2);
        xline(ax, 0, 'k-', 'LineWidth', 0.4);
        grid(ax, 'on');
        xlim(ax, [-lim lim]);
        legend(ax, {sprintf('A-B:  \\mu %+.3f, \\sigma %.3f', mean(dAB), std(dAB)), ...
                    sprintf('M-B:  \\mu %+.3f, \\sigma %.3f', mean(dMB), std(dMB))}, ...
               'Location', 'northeast', 'Box', 'off');
        title(ax, sprintf('%s   (N = %s)', R.fixed(j).label, commanum(sum(m))));
        xlabel(ax, 'satellite - buoy  (\circC)');
        ylabel(ax, 'probability density');
    end
    title(tl, {'Satellite-minus-buoy differences by 3\times3 MODIS SST range, clipped table', ...
               'note: each panel is scaled to its own spread, so the x axes differ'});
end

function s = commanum(v)
    s = regexprep(sprintf('%d', v), '(\d)(?=(\d{3})+$)', '$1,');
end

function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
