function H = plot_hovmoller(varargin)
% PLOT_HOVMOLLER  Figure fig:hovmoller -- monthly zonal-mean three-way sigma.
%
%   H = PLOT_HOVMOLLER(Name, Value) solves the three-way sigmas in every calendar
%   'MonthBin'-month (default 2; 1 until 2026-10-30) x 'LatBin'-degree latitude band (default 3) of the filtered table with
%   GROUPED_THREE_WAY, and draws Hovmoller panels of sigma_AMSR-E, sigma_MODIS,
%   sigma_buoy (0-0.6 degC) and the matchup count (log), July 2002 - October 2011.
%   Bins with fewer than 'MinN' matchups (default 200, as Figure fig:spatial_sigma) are
%   blank, and sigma bins whose bootstrap 95 % half-width exceeds 'FlagHW' degC (default 0.05;
%   0 turns it off), or is undefined, carry a red triangle in their upper-right corner, legs 'FlagSize' bins long
%   (default 0.7; legs 1 on 2026-11-01, black with legs 0.45 before). The flag was N < 500
%   until 2026-10-30 (P11). The defaults were 2 degrees and 10 until 2026-10-30.
%   Returns a struct with the month axis, latitude centres, N and sigma arrays.
%   'Zonal' (default '', off) names a ZONAL_SIGMA_BY_SEASON .mat cache; the panels are
%   then stacked 4 x 1 and each sigma row carries, to its right, that instrument's
%   latitude-band profiles (all / day / night, then one line per season), and the
%   figure is written as hovmoller_zonal; that layout is fig:hovmoller from 2026-11-02 (P16).
%
%   Options: 'Generation' (default 'lonfix'), 'LatBin', 'MonthBin', 'MinN', 'FlagHW', 'FlagSize', 'NBoot', 'StartMonth' (7), 'Cluster' (true: orbit-clustered bootstrap, Task #63), 'CLim', 'Zonal', 'OutDir', 'Format'.

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('LatBin', 3, @(x) isscalar(x) && x > 0);
    p.addParameter('MonthBin', 2, @(x) isscalar(x) && x >= 1 && x == round(x));
    p.addParameter('MinN', 200, @(x) isscalar(x) && x >= 2);
    p.addParameter('FlagHW', 0.05, @(x) isscalar(x) && x >= 0);
    p.addParameter('FlagSize', 0.7, @(x) isscalar(x) && x > 0 && x <= 1);
    p.addParameter('NBoot', 1000, @(x) isscalar(x) && x >= 100);
    p.addParameter('Cluster', true, @islogical);   % resample whole orbits (Task #63)
    p.addParameter('StartMonth', 7, @(x) isscalar(x) && x >= 1 && x <= 12);   % first bin starts in this month of 2002; 9 aligns 3-month bins with SON/DJF/MAM/JJA
    p.addParameter('CLim', [0 0.6], @(x) numel(x) == 2);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures'), @ischar);
    p.addParameter('Zonal', '', @(x) ischar(x) || isstring(x));
    p.addParameter('Format', 'pdf', @ischar);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));

    D = read_matchup_table(G.derived('filtered'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_lat', 'year', 'month', 'orbit_number'});
    t0 = 2002 * 12 + o.StartMonth;  t1 = 2011 * 12 + 10;  nt = t1 - t0 + 1;
    it = floor((double(D.year) * 12 + double(D.month) - t0) / o.MonthBin) + 1;
    nt = ceil(nt / o.MonthBin);
    ny = 180 / o.LatBin;
    iy = min(floor((D.l2eqa_lat + 90) / o.LatBin) + 1, ny);
    g = sub2ind([ny nt], iy, it);
    [S, N] = grouped_three_way(D.l2eqa_amsre_sst, D.conv_modis_sst_cs, D.buoy_sst, g, ny * nt);
    S(N < o.MinN, :) = NaN;
    H.time = datetime(2002, o.StartMonth + (0:nt - 1) * o.MonthBin, 1) + days(15.2 * o.MonthBin);   % bin centres
    H.lat  = -90 + ((1:ny)' - 0.5) * o.LatBin;
    H.N    = reshape(N, ny, nt);
    H.sigma = reshape(S, ny, nt, 3);
    fprintf('month x lat bins: %d occupied, %d with N >= %d (%d matchups of %d)\n', ...
        nnz(N), nnz(N >= o.MinN), o.MinN, sum(N(N >= o.MinN)), sum(N));
    H.flag = false(ny, nt, 3);
    if o.FlagHW > 0
        cl = [];  if o.Cluster, cl = D.orbit_number; end
        ids = find(N >= o.MinN);
        HW = group_bootstrap_halfwidth(D.l2eqa_amsre_sst, D.conv_modis_sst_cs, D.buoy_sst, g, ids, o.NBoot, cl);
        F = false(ny * nt, 3);  F(ids, :) = isfinite(S(ids, :)) & HW > o.FlagHW;
        H.flag = reshape(F, ny, nt, 3);
        fprintf('bins flagged (95%% half-width > %.3f or undefined): A %d  M %d  B %d\n', o.FlagHW, sum(F));
    end

    zonal = strlength(string(o.Zonal)) > 0;
    if zonal
        ZS = load(char(o.Zonal));
        f = figure('Visible', 'off', 'Position', [50 50 1400 1500]);
        tl = tiledlayout(f, 4, 10, 'TileSpacing', 'compact');  % Hovmoller 5/10, profile pair 5/10 (was 5/9, 4/9 until P737)
    else
        f = figure('Visible', 'off', 'Position', [50 50 1300 800]);
        tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');   % 4 x 1 until 2026-11-02
    end
    names = {'σ̂ AMSR-E', 'σ̂ MODIS', 'σ̂ Buoy', 'N matchups'};
    if zonal   % panel letters row by row: Hovmoller, all/day/night, by season (LOG P652)
        names = strcat({'(a) ', '(d) ', '(g) ', '(j) '}, names);
    else
        names = strcat({'(a) ', '(b) ', '(c) ', '(d) '}, names);
    end
    hax = gobjects(4, 1);  hcb = gobjects(4, 1);
    for j = 1:4
        if zonal
            ax = nexttile(tl, 10 * (j - 1) + 1, [1 5]);
        else
            ax = nexttile(tl);
        end
        if j < 4
            Z = H.sigma(:, :, j);  lim = o.CLim;  lab = 'σ̂ (K)';
        else
            Z = log10(H.N);  Z(H.N == 0) = NaN;  lim = [0 ceil(max(Z(:)))];  lab = 'log_{10} N';
        end
        imagesc(ax, datenum(H.time), H.lat, Z, 'AlphaData', ~isnan(Z));
        set(ax, 'YDir', 'normal'); clim(ax, lim); colormap(ax, parula);
        cb = colorbar(ax); cb.Label.String = lab;  hax(j) = ax;  hcb(j) = cb;
        ylim(ax, [-70 80]);
        if zonal || mod(j, 2) == 1, ylabel(ax, 'Latitude'); end
        title(ax, names{j}); box(ax, 'on');
        if j < 4
            [r, c] = find(H.flag(:, :, j));
            if ~isempty(r)
                t = datenum(H.time);  x1 = t(c) + 15.2 * o.MonthBin;  w = o.FlagSize * 30.4 * o.MonthBin;
                y1 = H.lat(r) + o.LatBin / 2;  d = o.FlagSize * o.LatBin;
                hold(ax, 'on');
                patch(ax, [x1(:)'; x1(:)' - w; x1(:)'], [y1(:)'; y1(:)'; y1(:)' - d], 'r', 'EdgeColor', 'none');
                hold(ax, 'off');
            end
        end
        datetick(ax, 'x', 'yyyy', 'keeplimits');
        if j < 3 || (zonal && j < 4), ax.XTickLabel = {}; else, xlabel(ax, 'Date'); end
    end
    if zonal
        % Profiles placed by hand just right of each colorbar (P738), after the font size is set so
        % that the Hovmoller layout no longer moves.
        fontsize(f, 17, 'points');   % 14 until LOG P669 (about 6 pt printed; now about 7.5)
        drawnow;
        for j = 1:3, zonal_profiles(f, j, ZS, hax(j), hcb(j)); end
        profile_legends(f, ZS, hax(4), hcb(4));
        fontsize(f, 17, 'points');
    end
    save_figure(f, o.OutDir, ternary(zonal, 'hovmoller_zonal', 'hovmoller'), o.Format);
end

function P = profile_positions(hax, hcb)
% Positions [x y w h] (figure-normalised) of the two profile panels of a Hovmoller row: starting
% just right of the colorbar label, with a narrow gap between them for the latitude labels of the
% second panel (P738).
    a = hax.Position;  c = hcb.Position;
    x0 = c(1) + c(3) + 0.065;  gap = 0.048;  w = (0.985 - x0 - gap) / 2;
    P = [x0, a(2), w, a(4); x0 + w + gap, a(2), w, a(4)];
end

function zonal_profiles(f, k, Z, hax, hcb)
% The latitude-band profiles of fig:zonal_sigma and fig:zonal_sigma_season for instrument k,
% to the right of its Hovmoller row.
    bc = [0 0 0; 0.85 0.33 0.10; 0 0.45 0.74];
    sc = [0.00 0.45 0.74; 0.47 0.67 0.19; 0.85 0.33 0.10; 0.49 0.18 0.56];
    P = profile_positions(hax, hcb);
    for panel = 1:2
        ax = axes(f, 'Position', P(panel, :));  hold(ax, 'on');
        if panel == 1
            for b = 1:3
                x = Z.sig(:, 5, b, k + 1);
                plot(ax, x, Z.ctr, '-o', 'Color', bc(b, :), 'LineWidth', 1.5 - 0.5 * (b > 1), ...
                     'MarkerSize', 2, 'MarkerFaceColor', bc(b, :));
                hbars(ax, x, Z.ctr, Z.sd(:, 5, b, k), bc(b, :));
            end
        else
            for s = 1:4
                x = Z.sig(:, s, 1, k + 1);  x(Z.sig(:, s, 1, 1) < Z.minNSeason) = NaN;
                plot(ax, x, Z.ctr, '-o', 'Color', sc(s, :), 'LineWidth', 1.2, 'MarkerSize', 1.5, ...
                     'MarkerFaceColor', sc(s, :));
                hbars(ax, x, Z.ctr, Z.sd(:, s, 1, k), sc(s, :));
            end
        end
        grid(ax, 'on');  box(ax, 'on');  xlim(ax, [0.1 0.6]);  ylim(ax, [-70 80]);
        ax.XTick = 0.2:0.1:0.5;
        ax.YTick = -60:20:60;   % as the Hovmoller panels (LOG P1208); was [-50 -25 0 25 50] (P738)
        if panel == 2
            ax.YTickLabel = compose('%d', -60:20:60);   % labelled on the seasonal panel only (P739); was 50°S ... 50°N
        else
            ax.YTickLabel = {};
        end
        if k == 3, xlabel(ax, 'σ̂ (K)'); else, ax.XTickLabel = {}; end
        letter = sprintf('(%c)', 'a' + 3 * (k - 1) + panel);
        if k == 1
            title(ax, [letter ' ' ternary(panel == 1, 'All / day / night', 'By season')]);
        else
            title(ax, letter);
        end
    end
end

function profile_legends(f, Z, hax, hcb)
% The two legends, in the empty space beside the N row, under the two profile columns.
    P = profile_positions(hax, hcb);
    C = {[0 0 0; 0.85 0.33 0.10; 0 0.45 0.74], [0.00 0.45 0.74; 0.47 0.67 0.19; 0.85 0.33 0.10; 0.49 0.18 0.56]};
    L = {Z.branches, Z.seasons(1:4)};
    for panel = 1:2
        ax = axes(f, 'Position', P(panel, :));  hold(ax, 'on');
        for q = 1:numel(L{panel})
            plot(ax, NaN, NaN, '-o', 'Color', C{panel}(q, :), 'MarkerFaceColor', C{panel}(q, :), 'MarkerSize', 3);
        end
        legend(ax, L{panel}, 'Location', 'south');  axis(ax, 'off');
    end
end

function hbars(ax, x, y, e, c)
    k = isfinite(x(:)) & isfinite(e(:));
    if any(k)
        errorbar(ax, x(k), y(k), 2 * e(k), 'horizontal', 'LineStyle', 'none', 'Color', c, ...
                 'CapSize', 2, 'LineWidth', 0.6, 'HandleVisibility', 'off');
    end
end

function v = ternary(c, a, b)
    if c, v = a; else, v = b; end
end
