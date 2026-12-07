function R = clipped_matchups_distribution(gen, outDir)
%CLIPPED_MATCHUPS_DISTRIBUTION  Where and when are the matchups removed by the iterative
%   3-sigma clip of A-M?
%
%   R = CLIPPED_MATCHUPS_DISTRIBUTION(GEN, OUTDIR) splits the pre-clip table of generation
%   GEN (default 'pcmask1c': 502,719 rows) into the rows kept by the clip (the post-clip
%   table, 495,187) and those removed, matching on the same key as CLIP_TAIL_CLOUD_FRACTION.
%   It prints the share removed by latitude band, 5x5 deg cell, year, calendar month,
%   day/night, across-track position, AMSR-E wind, buoy SST, platform type, and the sign of
%   the A-M departure; tests whether removals cluster in orbits and buoys beyond what the
%   pre-clip counts predict; and draws one summary figure into OUTDIR.
%
%   The removed share in a bin is compared with the global 1.50 %. With n pre-clip rows in a
%   bin its binomial standard error is sqrt(p(1-p)/n); bins are flagged in the printout
%   when they differ from the global share by more than 3 SE.
%
%   Brahim's review (LOG P1107, 2026-11-21). Not for the paper yet (Peter).
%   See also CLIP_TAIL_CLOUD_FRACTION, ITERATIVE_CLIP.

    if nargin < 1 || isempty(gen), gen = 'pcmask1c'; end
    if nargin < 2 || isempty(outDir)
        outDir = fullfile('ISSUE_ANALYSES', 'clipped_matchups');
    end
    if ~isfolder(outDir), mkdir(outDir); end
    S = matchup_source(gen);

    cols = {'orbit_number', 'l2eqa_row', 'l2eqa_col', 'buoy_time_unix', 'buoy_sst', ...
            'buoy_lat', 'buoy_lon', 'buoy_platform_type', 'buoy_id', 'is_day', 'year', ...
            'month', 'l2eqa_amsre_wind_speed', 'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
            'native_amsre_proximity_confidence'};
    P = read_matchup_table(S.derived('preclip'), cols);
    F = read_matchup_table(S.derived('filtered'), cols(1:5));
    key = @(T) [double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col) ...
                double(T.buoy_time_unix) round(double(T.buoy_sst) * 1e4)];
    kept = ismember(key(P), key(F), 'rows');
    rem  = ~kept;
    n = height(P);  p0 = mean(rem);
    fprintf('%s: %d pre-clip, %d kept, %d removed (%.2f %%); post-clip table %d rows\n', ...
            gen, n, sum(kept), sum(rem), 100*p0, height(F));

    A = double(P.l2eqa_amsre_sst);  M = double(P.conv_modis_sst_cs);  B = double(P.buoy_sst);
    d = A - M;
    mu = mean(d(kept));  sd = std(d(kept));
    fprintf('A-M of kept rows: mean %.3f, sd %.3f degC; clip edge mu +- 3 sd = [%.3f, %.3f]\n', ...
            mu, sd, mu - 3*sd, mu + 3*sd);
    pos = rem & d > mu;  neg = rem & d < mu;
    fprintf('removed with A-M above the mean (AMSR-E warm vs MODIS): %d (%.1f %%); below: %d\n', ...
            sum(pos), 100*sum(pos)/sum(rem), sum(neg));
    % which satellite departs from the buoy more, for the removed rows
    aOdd = abs(A - B) > abs(M - B);
    fprintf('removed rows where |A-B| > |M-B| (AMSR-E further from buoy): %.1f %%\n', ...
            100*mean(aOdd(rem)));
    fprintf('  of those above the mean: %.1f %%; below the mean: %.1f %%\n', ...
            100*mean(aOdd(pos)), 100*mean(aOdd(neg)));
    fprintf('  A-B of removed rows, median: above-mean %.2f, below-mean %.2f degC\n', ...
            median(A(pos)-B(pos)), median(A(neg)-B(neg)));
    fprintf('  M-B of removed rows, median: above-mean %.2f, below-mean %.2f degC\n', ...
            median(M(pos)-B(pos)), median(M(neg)-B(neg)));

    R = struct('n', n, 'nRemoved', sum(rem), 'p0', p0);

    lat = double(P.buoy_lat);  lon = double(P.buoy_lon);
    lon(lon > 180) = lon(lon > 180) - 360;
    R.lat = share('latitude band (10 deg)', floor(lat/10)*10, rem, p0, 50);
    R.year = share('year (calendar)', double(P.year), rem, p0, 50);
    R.month = share('calendar month', double(P.month), rem, p0, 50);
    R.day = share('is_day', double(P.is_day), rem, p0, 50);
    R.col = share('across-track L2eqa column (20-col bins; 0 and 231 are the edges)', ...
                  floor(double(P.l2eqa_col)/20)*20, rem, p0, 50);
    R.wind = share('AMSR-E wind (2 m/s)', min(floor(double(P.l2eqa_amsre_wind_speed)/2)*2, 16), ...
                   rem, p0, 50);
    R.sst = share('buoy SST (4 degC)', floor(B/4)*4, rem, p0, 50);
    R.plat = share('buoy platform type (2 drifting, 3 moored)', double(P.buoy_platform_type), ...
                   rem, p0, 50);
    R.prox = share('AMSR-E proximity confidence', double(P.native_amsre_proximity_confidence), ...
                   rem, p0, 50);

    % monthly time series
    ym = double(P.year)*12 + double(P.month) - 1;
    [u, ~, g] = unique(ym);
    nm = accumarray(g, 1);  rm = accumarray(g, double(rem));
    R.monthly = table(floor(u/12), mod(u,12)+1, nm, rm, 100*rm./nm, ...
        'VariableNames', {'year','month','n','removed','pct'});
    z = (rm./nm - p0) ./ sqrt(p0*(1-p0)./nm);
    fprintf('\nmonthly removed share: median %.2f %%, 5-95 %% range %.2f-%.2f %%; %d of %d months beyond 3 SE\n', ...
            100*median(rm./nm), 100*prctile(rm./nm,5), 100*prctile(rm./nm,95), sum(abs(z)>3), numel(u));
    [~, o] = sort(z, 'descend');
    for k = 1:min(8, numel(o))
        i = o(k);
        if abs(z(i)) <= 3, break, end
        fprintf('  %d-%02d  n %5d  removed %4d  %.2f %%  z %+.1f\n', floor(u(i)/12), mod(u(i),12)+1, ...
                nm(i), rm(i), 100*rm(i)/nm(i), z(i));
    end

    % 5x5 deg map
    gi = floor((lat+90)/5) + 1;  gj = floor((lon+180)/5) + 1;
    N5 = accumarray([gi gj], 1, [36 72]);  R5 = accumarray([gi gj], double(rem), [36 72]);
    pct5 = 100 * R5 ./ N5;  pct5(N5 < 200) = NaN;
    z5 = (R5./N5 - p0) ./ sqrt(p0*(1-p0)./N5);  z5(N5 < 200) = NaN;
    fprintf('\n5x5 cells with >= 200 pre-clip rows: %d; removed share median %.2f %%, 95th pct %.2f %%, max %.2f %%\n', ...
            sum(~isnan(pct5(:))), median(pct5(:),'omitnan'), prctile(pct5(:),95), max(pct5(:)));
    fprintf('cells beyond +3 SE: %d, beyond -3 SE: %d\n', sum(z5(:) > 3), sum(z5(:) < -3));
    [~, o] = sort(z5(:), 'descend', 'MissingPlacement', 'last');
    for k = 1:12
        [a, b] = ind2sub([36 72], o(k));
        if ~(z5(o(k)) > 3), break, end
        fprintf('  %4d..%4d lat, %5d..%5d lon: n %5d, removed %4d, %.2f %%, z %+.1f\n', ...
                (a-1)*5-90, a*5-90, (b-1)*5-180, b*5-180, N5(o(k)), R5(o(k)), pct5(o(k)), z5(o(k)));
    end
    R.pct5 = pct5;  R.N5 = N5;

    % clustering by orbit and by buoy: dispersion of the removed count per group
    R.orbit = clustering('orbit', double(P.orbit_number), rem, p0);
    R.buoy  = clustering('buoy (iQuam platform_id)', string(P.buoy_id), rem, p0);

    % ---- figure ----
    fig = figure('Visible', 'off', 'Position', [50 50 1300 900]);
    tl = tiledlayout(fig, 3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    ax = nexttile(tl, [1 2]);
    imagesc(ax, -177.5:5:177.5, -87.5:5:87.5, pct5, 'AlphaData', ~isnan(pct5));
    set(ax, 'YDir', 'normal', 'Color', [0.85 0.85 0.85]);  axis(ax, 'equal', 'tight');
    ylim(ax, [-75 80]);  colormap(ax, parula);  clim(ax, [0 5]);
    cb = colorbar(ax);  cb.Label.String = 'removed (%)';
    title(ax, sprintf('(a) Share removed by the clip, 5^\\circ cells with \\geq 200 pre-clip matchups (global %.2f %%)', 100*p0));
    hold(ax, 'on');  load coastlines coastlat coastlon;  plot(ax, coastlon, coastlat, 'k');
    ax = nexttile(tl, [1 2]);
    t = datetime(R.monthly.year, R.monthly.month, 15);
    plot(ax, t, R.monthly.pct, '.-');  yline(ax, 100*p0, '--');
    ylabel(ax, 'removed (%)');  title(ax, '(b) Share removed, by month');  grid(ax, 'on');
    ax = nexttile(tl);
    plotshare(ax, R.lat, 'latitude band (deg, southern edge)', '(c) By 10^\circ latitude band', p0);
    ax = nexttile(tl);
    plotshare(ax, R.col, 'L2eqa column (bin start)', '(d) Across the swath', p0);
    out = fullfile(outDir, 'clipped_matchups_distribution.png');
    exportgraphics(fig, out, 'Resolution', 150);  close(fig);
    fprintf('\nwrote %s\n', out);
end

function T = share(name, x, rem, p0, nmin)
    ok = ~isnan(x);
    [u, ~, g] = unique(x(ok));
    nb = accumarray(g, 1);  rb = accumarray(g, double(rem(ok)));
    pb = rb ./ nb;  se = sqrt(p0*(1-p0) ./ nb);  z = (pb - p0) ./ se;
    T = table(u, nb, rb, 100*pb, z, 'VariableNames', {'bin','n','removed','pct','z'});
    fprintf('\nby %s:\n', name);
    for k = 1:numel(u)
        if nb(k) < nmin, continue, end
        flag = '';  if abs(z(k)) > 3, flag = '  *'; end
        fprintf('  %8g  n %7d  removed %5d  %5.2f %%  z %+5.1f%s\n', u(k), nb(k), rb(k), 100*pb(k), z(k), flag);
    end
end

function C = clustering(name, id, rem, p0)
    [~, ~, g] = unique(id);
    ng = accumarray(g, 1);  rg = accumarray(g, double(rem));
    % expected variance of the per-group count if removals were independent of group
    ev = sum(ng * p0 * (1 - p0));  ov = sum((rg - ng*p0).^2);
    % share of removals in groups with >= 3 removed, against a binomial simulation
    rng(1);  sim = binornd(repmat(ng, 1, 200), p0);
    obs3 = sum(rg(rg >= 3)) / sum(rg);
    sim3 = sum(sim .* (sim >= 3), 1) ./ sum(sim, 1);
    fprintf('\nclustering by %s: %d groups, %d with any removed (binomial expectation %.0f)\n', ...
            name, numel(ng), sum(rg > 0), sum(1 - (1-p0).^ng));
    fprintf('  dispersion (observed / binomial variance of removed count per group): %.2f\n', ov/ev);
    fprintf('  share of removals in groups with >= 3 removed: %.1f %% (binomial, 200 draws: %.1f-%.1f %%)\n', ...
            100*obs3, 100*min(sim3), 100*max(sim3));
    [~, o] = sort(rg, 'descend');
    fprintf('  top groups: ');
    fprintf('%d/%d  ', [rg(o(1:8)) ng(o(1:8))]');
    fprintf('(removed/pre-clip)\n');
    C = struct('n', numel(ng), 'withRemoved', sum(rg > 0), 'dispersion', ov/ev, ...
               'share3', obs3, 'sim3', [min(sim3) max(sim3)]);
end

function plotshare(ax, T, xl, tt, p0)
    T = T(T.n >= 200, :);
    se = 100 * sqrt(p0*(1-p0) ./ T.n);
    errorbar(ax, T.bin, T.pct, 2*se, 'o-');  yline(ax, 100*p0, '--');
    xlabel(ax, xl);  ylabel(ax, 'removed (%)');  title(ax, tt);  grid(ax, 'on');
end
