function R = plot_sigma_annual_by_latitude(varargin)
%PLOT_SIGMA_ANNUAL_BY_LATITUDE  Annual three-way sigma in 10-degree latitude bands, with trends.
%
%   R = PLOT_SIGMA_ANNUAL_BY_LATITUDE(...) reads the post-clip table of MATCHUP_SOURCE(Generation),
%   bins the matchups by latitude (l2eqa_lat, 'LatEdges', default -60:10:60) and by year starting
%   in August ('StartYear' 2002, 'StartMonth' 8; year 1 = Aug 2002 - Jul 2003), solves the
%   three-way system in each bin (GROUPED_THREE_WAY) and draws one figure per instrument:
%
%     right  one line per latitude band of sigma against time (bin centres), each band drawn as
%            its departure from its own mean plus an offset k*Step, so the bands stack south to
%            north without overlapping much. The band's mean sigma is printed beside its line;
%            a scale bar gives the vertical scale.
%     left   the least-squares slope of each line (degC per decade) against latitude, at the same
%            heights as the lines, with +-2 standard errors of the slope (annual values treated
%            as independent).
%
%   Only full years are used: the record ends in October 2011, so the Aug-Oct 2011 stub is
%   dropped, as are the July 2002 matchups. Bins with N < 'MinN' (200) are left out of the line
%   and of the fit.
%
%   Options: 'Generation' ('pcmask1c'), 'LatEdges', 'StartYear', 'StartMonth', 'NYears' (9),
%   'MinN' (200), 'OutDir' (ISSUE_ANALYSES/sigma_annual_by_latitude), 'Save' (true).
%   LOG P822 (Peter, 2026-11-09).  See also GROUPED_THREE_WAY, PLOT_HOVMOLLER.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('LatEdges', -60:10:60);
    p.addParameter('StartYear', 2002);
    p.addParameter('StartMonth', 8);
    p.addParameter('NYears', 9);
    p.addParameter('MinN', 200);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sigma_annual_by_latitude'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    D = read_matchup_table(S.derived('filtered'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_lat', 'year', 'month'});
    lat = double(D.l2eqa_lat);
    it = floor((double(D.year) * 12 + double(D.month) - (o.StartYear * 12 + o.StartMonth)) / 12) + 1;
    il = discretize(lat, o.LatEdges);
    nl = numel(o.LatEdges) - 1;  nt = o.NYears;
    g = nan(size(it));  k = it >= 1 & it <= nt & ~isnan(il);
    g(k) = sub2ind([nl nt], il(k), it(k));
    [sig, N] = grouped_three_way(double(D.l2eqa_amsre_sst), double(D.conv_modis_sst_cs), ...
        double(D.buoy_sst), g, nl * nt);
    sig(N < o.MinN, :) = NaN;
    N = reshape(N, nl, nt);
    fprintf('%s: %d matchups, %d in %d bands x %d years\n', o.Generation, height(D), nnz(k), nl, nt);

    t = o.StartYear + (o.StartMonth - 1) / 12 + (0:nt - 1) + 0.5;       % bin centres, decimal years
    latc = (o.LatEdges(1:end - 1) + o.LatEdges(2:end)) / 2;
    names = {'AMSR-E', 'MODIS', 'buoy'};  file = {'amsre', 'modis', 'buoy'};
    R = struct('t', t, 'latc', latc, 'N', N, 'generation', o.Generation);

    fprintf('N per band (rows, south to north) and year (columns):\n');
    for b = 1:nl, fprintf('%5.0f %s\n', latc(b), sprintf('%7d', N(b, :))); end

    for c = 1:3
        s = reshape(sig(:, c), nl, nt);
        slope = nan(nl, 1);  se = nan(nl, 1);  mu = nan(nl, 1);
        for b = 1:nl
            j = isfinite(s(b, :));  mu(b) = mean(s(b, j));
            if nnz(j) >= 3
                x = t(j) - mean(t(j));  y = s(b, j);
                slope(b) = sum(x .* (y - mean(y))) / sum(x .^ 2);
                r = y - mean(y) - slope(b) * x;
                se(b) = sqrt(sum(r .^ 2) / (nnz(j) - 2) / sum(x .^ 2));
            end
        end
        a = s - mu;                                               % departures from band mean
        step = ceil(100 * max(max(a, [], 2) - min(a, [], 2))) / 100;   % largest within-band range
        step = max(step, 0.02);

        fprintf('\n%s: offset step %.2f degC\n', names{c}, step);
        fprintf('%6s %8s %8s %8s %5s\n', 'lat', 'mean', 'slope', '2SE', 'nyrs');
        for b = 1:nl
            fprintf('%6.0f %8.3f %8.4f %8.4f %5d\n', latc(b), mu(b), 10 * slope(b), 20 * se(b), ...
                nnz(isfinite(s(b, :))));
        end

        fh = figure('Color', 'w', 'Position', [60 60 1100 720]);
        tl = tiledlayout(fh, 1, 4, 'TileSpacing', 'compact', 'Padding', 'compact');
        yk = (1:nl)' * step;                                      % height of each band
        cl = turbo(nl + 2);  cl = cl(2:end - 1, :);

        ax1 = nexttile(tl, 1);  hold(ax1, 'on');
        plot(ax1, [0 0], [0 (nl + 1) * step], '-', 'Color', [0.6 0.6 0.6]);
        for b = 1:nl
            errorbar(ax1, 10 * slope(b), yk(b), 20 * se(b), 'horizontal', 'o', 'Color', cl(b, :), ...
                'MarkerFaceColor', cl(b, :), 'MarkerSize', 5, 'LineWidth', 1.2);
        end
        ylim(ax1, [0 (nl + 1) * step]);  set(ax1, 'YTick', yk, 'YTickLabel', latlab(latc), 'FontSize', 10);
        xlabel(ax1, 'Slope (\circC per decade), \pm2 SE');  ylabel(ax1, 'Latitude band centre');
        grid(ax1, 'on');  box(ax1, 'on');  hold(ax1, 'off');

        ax2 = nexttile(tl, 2, [1 3]);  hold(ax2, 'on');
        for b = 1:nl
            j = isfinite(s(b, :));
            plot(ax2, t(j), a(b, j) + yk(b), '-o', 'Color', cl(b, :), 'MarkerFaceColor', cl(b, :), ...
                'MarkerSize', 4, 'LineWidth', 1.4);
            if isfinite(slope(b))
                plot(ax2, t([1 end]), slope(b) * (t([1 end]) - mean(t(j))) + mean(a(b, j)) + yk(b), ...
                    '--', 'Color', cl(b, :), 'LineWidth', 0.8);
            end
            text(ax2, t(end) + 0.35, yk(b), sprintf('%s  %.3f', latlab(latc(b)), mu(b)), ...
                'FontSize', 9, 'Color', cl(b, :) * 0.8, 'VerticalAlignment', 'middle');
        end
        % vertical scale bar
        xs = t(1) - 0.3;  y0 = 0.15 * step;
        plot(ax2, [xs xs], [y0 y0 + 0.05], '-k', 'LineWidth', 2);
        text(ax2, xs + 0.1, y0 + 0.025, '0.05 \circC', 'FontSize', 9, 'VerticalAlignment', 'middle');
        xlim(ax2, [t(1) - 0.6, t(end) + 1.6]);  ylim(ax2, [0 (nl + 1) * step]);
        set(ax2, 'YTick', [], 'FontSize', 10, 'XTick', floor(t(1)):ceil(t(end)));
        xlabel(ax2, 'Year (one-year bins from August 2002, at bin centre)');
        title(ax2, sprintf('\\sigma_{%s}: departure from band mean, bands offset by %.2f \\circC; label = band mean \\sigma (\\circC)', ...
            names{c}, step), 'FontWeight', 'normal', 'FontSize', 10);
        grid(ax2, 'on');  box(ax2, 'on');  hold(ax2, 'off');

        R.(file{c}) = struct('sigma', s, 'mean', mu, 'slope_per_decade', 10 * slope, ...
            'se_per_decade', 10 * se, 'step', step);
        if o.Save
            if ~isfolder(o.OutDir), mkdir(o.OutDir); end
            f = fullfile(o.OutDir, sprintf('sigma_annual_by_latitude_%s.png', file{c}));
            exportgraphics(fh, f, 'Resolution', 200);  fprintf('wrote %s\n', f);
        end
    end
end

function s = latlab(v)
    s = arrayfun(@(x) sprintf('%d\\circ%s', abs(x), char('S' * (x < 0) + 'N' * (x >= 0))), v, ...
        'UniformOutput', false);
    if isscalar(v), s = s{1}; end
end
