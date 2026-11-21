function G = sigma_sst_wind_grid(varargin)
% SIGMA_SST_WIND_GRID  Three-way sigma on a buoy-SST x AMSR-E-wind grid.
%
%   G = SIGMA_SST_WIND_GRID() separates the dependence of sigma_AMSR-E on SST from its
%   dependence on wind speed, which co-vary (cold water sits under the westerlies).
%   Each cell of buoy_sst x l2eqa_amsre_wind_speed is solved independently with
%   THREE_WAY_SIGMA; cells with fewer than 'MinN' matchups are NaN.  Done for all
%   matchups and for night only (the diurnal-warming filter removes daytime matchups
%   below 6 m/s, so the day branch is wind-selected).  Prints the tables and the
%   wind-SST correlation, and draws sigma against wind with one line per SST bin.
%
%   'NBoot' (default 0, off) > 0 also bootstraps each cell of the all-matchup grid
%   (G.all.sd, the SD of the three sigmas over NBoot resamples) and draws a second,
%   two-panel figure of sigma_AMSR-E alone, sigma_amsre_sst_wind: (a) against wind,
%   one line per SST bin; (b) against SST, one line per wind bin; bars +/- 2 SD (LOG P656).
%
%   Options: 'Generation' ('pcmask5'), 'SSTEdges' ([-2 5 10 15 20 25 32]),
%   'WindEdges' ([0 3 5 7 9 11 13 20]), 'MinN' (1000), 'NBoot' (0), 'OutDir', 'Format' ('pdf').
%
%   Used by: ISSUE_ANALYSES/amsre_sigma_sst_vs_wind/ (LOG P655, P656).
%   See also THREE_WAY_SIGMA, PLOT_WIND_MATCHED_DAY_NIGHT.

    p = inputParser;
    p.addParameter('Generation', 'pcmask5');
    p.addParameter('SSTEdges', [-2 5 10 15 20 25 32]);
    p.addParameter('WindEdges', [0 3 5 7 9 11 13 20]);
    p.addParameter('MinN', 1000);
    p.addParameter('NBoot', 0);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_sigma_sst_vs_wind'));
    p.addParameter('Format', 'pdf');
    p.parse(varargin{:});  o = p.Results;

    S = matchup_source(o.Generation);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_amsre_wind_speed', 'l2eqa_lat', 'is_day'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    w = double(T.l2eqa_amsre_wind_speed);  lat = double(T.l2eqa_lat);  day = logical(T.is_day);
    ok = isfinite(w);
    fprintf('%s: %d matchups, %d with wind\n', o.Generation, numel(B), nnz(ok));
    fprintf('corr(wind, buoy SST): all %+.2f  night %+.2f\n', ...
        corr(w(ok), B(ok)), corr(w(ok & ~day), B(ok & ~day)));
    fprintf('corr(wind, |lat|):    all %+.2f\n', corr(w(ok), abs(lat(ok))));

    is = discretize(B, o.SSTEdges);  iw = discretize(w, o.WindEdges);
    ns = numel(o.SSTEdges) - 1;  nw = numel(o.WindEdges) - 1;
    sets = {'all', true(size(B)); 'night', ~day};
    G = struct('SSTEdges', o.SSTEdges, 'WindEdges', o.WindEdges, 'MinN', o.MinN, 'gen', o.Generation);
    for k = 1:2
        sel = sets{k, 2};
        N = zeros(ns, nw);  sig = nan(ns, nw, 3);  sd = nan(ns, nw, 3);  wm = nan(ns, nw);  bm = nan(ns, nw);
        for a = 1:ns
            for b = 1:nw
                i = sel & is == a & iw == b;  N(a, b) = nnz(i);
                if N(a, b) >= o.MinN
                    t = three_way_sigma(A(i), M(i), B(i));
                    sig(a, b, :) = [t.A t.M t.B];  wm(a, b) = mean(w(i));  bm(a, b) = mean(B(i));
                    if k == 1 && o.NBoot > 0, sd(a, b, :) = boot_sd(A(i), M(i), B(i), o.NBoot); end
                end
            end
        end
        G.(sets{k, 1}) = struct('N', N, 'sig', sig, 'wind', wm, 'sst', bm, 'sd', sd);
        names = {'sigma_AMSR-E', 'sigma_MODIS', 'sigma_buoy'};
        fprintf('\n==== %s matchups (rows: buoy SST bins; columns: wind bins, m/s) ====\n', sets{k, 1});
        hdr = sprintf('%9s', '');
        for b = 1:nw, hdr = [hdr sprintf('  %4.0f-%-4.0f', o.WindEdges(b), o.WindEdges(b + 1))]; end %#ok<AGROW>
        for q = [0 1 2 3]
            if q == 0, fprintf('-- N\n'); else, fprintf('-- %s (degC)\n', names{q}); end
            fprintf('%s\n', hdr);
            for a = 1:ns
                fprintf('%3.0f to %3.0f', o.SSTEdges(a), o.SSTEdges(a + 1));
                for b = 1:nw
                    if q == 0, fprintf('  %9d', N(a, b)); else, fprintf('  %9.3f', sig(a, b, q)); end
                end
                fprintf('\n');
            end
        end
        if k == 1 && o.NBoot > 0
            fprintf('-- bootstrap SD of sigma_AMSR-E (degC), %d resamples\n%s\n', o.NBoot, hdr);
            for a = 1:ns
                fprintf('%3.0f to %3.0f', o.SSTEdges(a), o.SSTEdges(a + 1));
                fprintf('  %9.4f', sd(a, :, 1));  fprintf('\n');
            end
        end
    end
    if o.NBoot > 0, amsre_figure(G.all, o); end

    f = figure('Visible', 'off', 'Position', [50 50 1300 500]);
    tl = tiledlayout(f, 1, 3, 'TileSpacing', 'compact');
    c = turbo(ns);
    for q = 1:3
        ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
        for k = 1:2
            g = G.(sets{k, 1});
            for a = 1:ns
                plot(ax, g.wind(a, :), g.sig(a, :, q), ternary(k == 1, '-o', '--s'), 'Color', c(a, :), ...
                     'MarkerFaceColor', c(a, :), 'MarkerSize', 4, 'HandleVisibility', ternary(k == 1, 'on', 'off'), ...
                     'DisplayName', sprintf('%g to %g °C', o.SSTEdges(a), o.SSTEdges(a + 1)));
            end
        end
        xlabel(ax, 'AMSR-E wind speed (m s^{-1})');  ylabel(ax, '\sigma (°C)');
        title(ax, sprintf('(%c) %s', 'a' + q - 1, strrep(names{q}, '_', ' ')));
        if q == 1, legend(ax, 'Location', 'northwest', 'FontSize', 8); end
    end
    title(tl, sprintf('Three-way \\sigma by buoy SST and wind; solid all, dashed night; N \\geq %d', o.MinN));
    save_figure(f, o.OutDir, 'sigma_sst_wind_grid', o.Format);
end

function s = boot_sd(A, M, B, nBoot)
% SD over nBoot resamples of the three sigmas (Equations pair_var-tc_solution); a draw with a
% negative variance is NaN and is left out.
    rng(1);  m = numel(A);  v = nan(nBoot, 3);
    for r = 1:nBoot
        q = randi(m, m, 1);
        vam = var(A(q) - M(q));  vab = var(A(q) - B(q));  vmb = var(M(q) - B(q));
        v(r, :) = 0.5 * [vam + vab - vmb, vam + vmb - vab, vab + vmb - vam];
    end
    v(v < 0) = NaN;
    s = std(sqrt(v), 0, 1, 'omitnan');
end

function amsre_figure(g, o)
% sigma_AMSR-E against wind (one line per SST bin) and against SST (one line per wind bin).
    ns = numel(o.SSTEdges) - 1;  nw = numel(o.WindEdges) - 1;
    f = figure('Visible', 'off', 'Position', [50 50 1300 560]);
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
    for panel = 1:2
        ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
        if panel == 1
            c = [linspace(0.10, 0.85, ns)' linspace(0.30, 0.15, ns)' linspace(0.85, 0.10, ns)'];   % cold blue, warm red
            L = ns;  x = g.wind;  y = g.sig(:, :, 1);  e = g.sd(:, :, 1);
            lab = arrayfun(@(a) sprintf('%g to %g °C', o.SSTEdges(a), o.SSTEdges(a + 1)), 1:ns, 'UniformOutput', false);
        else
            c = parula(nw + 1);  c = c(1:nw, :);  L = nw;  x = g.sst';  y = g.sig(:, :, 1)';  e = g.sd(:, :, 1)';
            lab = arrayfun(@(b) sprintf('%g to %g m s^{-1}', o.WindEdges(b), o.WindEdges(b + 1)), 1:nw, 'UniformOutput', false);
        end
        for q = 1:L
            errorbar(ax, x(q, :), y(q, :), 2 * e(q, :), '-o', 'Color', c(q, :), 'MarkerFaceColor', c(q, :), ...
                     'MarkerSize', 5, 'LineWidth', 1.4, 'CapSize', 3, 'DisplayName', lab{q});
        end
        if panel == 1
            xlabel(ax, 'AMSR-E wind speed (m s^{-1})');  title(ax, '(a) By buoy SST');
        else
            xlabel(ax, 'Buoy SST (°C)');  title(ax, '(b) By AMSR-E wind speed');
        end
        ylabel(ax, '\sigma_{AMSR-E} (°C)');  ylim(ax, [0.15 0.55]);
        legend(ax, 'Location', 'northoutside', 'NumColumns', 3 + (panel == 2), 'FontSize', 10);
    end
    fontsize(f, 14, 'points');
    save_figure(f, o.OutDir, 'sigma_amsre_sst_wind', o.Format);
end

function v = ternary(c, a, b)
    if c, v = a; else, v = b; end
end
