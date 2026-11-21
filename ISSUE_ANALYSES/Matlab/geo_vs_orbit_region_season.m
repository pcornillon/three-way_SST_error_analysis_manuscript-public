function R = geo_vs_orbit_region_season(gen, outDir)
% GEO_VS_ORBIT_REGION_SEASON  Do the orbit-position strata of Table 4 buy anything over
%   plain latitude bands?
%
%   R = GEO_VS_ORBIT_REGION_SEASON() uses the post-clip headline table
%   (MATCHUP_SOURCE('pcmask'), 2,484,326 rows) and solves the three-way system,
%   with THREE_WAY_SIGMA and no further clip (as Table 4), in three groupings x four
%   seasons (month of year, DJF/MAM/JJA/SON):
%
%     orbit  the five orbit-position regions of Table 2 (D76): along-track bin
%            floor(l2eqa_row/64)+1 in 1-9 R5, 10-19 R4, 20-41 R3, 42-51 R2, 52+ R1.
%            Every occupied across-track bin is in the region, so the row alone
%            decides it.  This reproduces Table 4 and is the check.
%     geo5   the same five regions defined geographically: matchup latitude
%            (l2eqa_lat) in the bands of Table 2 plus the day/night flag (is_day)
%            for the two branches -- S = lat < -30, T = -30 <= lat < 26.5,
%            N = lat >= 26.5; R1 = S night, R2 = T night, R3 = N (both),
%            R4 = T day, R5 = S day.  The band edges are midway between the
%            band limits Table 2 gives (31S/28-29S and 24-25N/28N).
%     geo3   latitude only, day and night pooled: S, T, N.
%
%   and, all seasons pooled, 5-degree zonal bands of l2eqa_lat (all, day, night),
%   drawn to <outDir>/zonal_sigma_5deg.pdf.
%
%   Used by: ISSUE_ANALYSES/geo_vs_orbit_strata/.
%   See also REGION_SEASON_THREE_WAY, DEFINE_SIGMA_REGIONS, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    if nargin < 2 || isempty(outDir), outDir = fullfile('ISSUE_ANALYSES', 'geo_vs_orbit_strata'); end
    S = matchup_source(gen);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_lat', 'l2eqa_row', 'is_day', 'month'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    lat = double(T.l2eqa_lat);  day = logical(T.is_day);  mo = double(T.month);
    fprintf('Generation %s: %d post-clip rows\n', gen, numel(A));

    rb = floor(double(T.l2eqa_row) / 64) + 1;
    orb = zeros(size(rb));
    orb(rb <= 9) = 5;  orb(rb >= 10 & rb <= 19) = 4;  orb(rb >= 20 & rb <= 41) = 3;
    orb(rb >= 42 & rb <= 51) = 2;  orb(rb >= 52) = 1;

    band = 2 * ones(size(lat));  band(lat < -30) = 1;  band(lat >= 26.5) = 3;   % S T N
    g5 = zeros(size(lat));
    g5(band == 1 & ~day) = 1;  g5(band == 2 & ~day) = 2;  g5(band == 3) = 3;
    g5(band == 2 & day) = 4;   g5(band == 1 & day) = 5;

    seasons = {'DJF', 'MAM', 'JJA', 'SON'};  sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};
    R.orbit = sigma_grid(orb, 1:5, A, M, B, mo, sm);
    R.geo5  = sigma_grid(g5,  1:5, A, M, B, mo, sm);
    R.geo3  = sigma_grid(band, 1:3, A, M, B, mo, sm);
    fprintf('Unassigned rows: orbit %d, geo5 %d\n', nnz(orb == 0), nnz(g5 == 0));
    fprintf('Rows in the same region, orbit vs geo5: %.2f %%\n', 100 * mean(orb == g5));

    fprintf('\n%-4s %-3s | %9s %6s %6s %6s | %9s %6s %6s %6s | %6s %6s %6s\n', 'reg', 'sea', ...
        'N orbit', 'sA', 'sM', 'sB', 'N geo5', 'sA', 'sM', 'sB', 'dA', 'dM', 'dB');
    for r = 1:5
        for s = 1:4
            o = R.orbit(r, s);  g = R.geo5(r, s);
            fprintf('R%-3d %-3s | %9d %6.3f %6.3f %6.3f | %9d %6.3f %6.3f %6.3f | %+6.3f %+6.3f %+6.3f\n', ...
                r, seasons{s}, o.N, o.A, o.M, o.B, g.N, g.A, g.M, g.B, g.A - o.A, g.M - o.M, g.B - o.B);
        end
    end
    bn = {'S (<30S)', 'T (30S-26.5N)', 'N (>26.5N)'};
    fprintf('\nLatitude only, day and night pooled (geo3):\n');
    for r = 1:3
        for s = 1:4
            g = R.geo3(r, s);
            fprintf('%-14s %-3s  N %8d  sA %.3f  sM %.3f  sB %.3f\n', bn{r}, seasons{s}, g.N, g.A, g.M, g.B);
        end
    end

    % 5-degree zonal profile, all seasons pooled
    edges = -70:5:80;  ctr = edges(1:end-1) + 2.5;  nb = numel(ctr);
    Z = struct('ctr', ctr, 'all', nan(nb, 4), 'day', nan(nb, 4), 'night', nan(nb, 4));
    zb = discretize(lat, edges);
    sets = {'all', true(size(day)); 'day', day; 'night', ~day};
    for k = 1:3
        for j = 1:nb
            i = zb == j & sets{k, 2};
            if nnz(i) >= 500
                s3 = three_way_sigma(A(i), M(i), B(i));
                Z.(sets{k, 1})(j, :) = [nnz(i) s3.A s3.M s3.B];
            end
        end
    end
    R.zonal = Z;
    fprintf('\n5-deg zonal bands (all seasons; bands with >= 500 matchups):\n');
    fprintf('%6s | %8s %6s %6s %6s | %6s %6s | %6s %6s\n', 'lat', 'N all', 'sA', 'sM', 'sB', ...
            'sA day', 'sA ngt', 'sM day', 'sM ngt');
    for j = 1:nb
        fprintf('%6.1f | %8d %6.3f %6.3f %6.3f | %6.3f %6.3f | %6.3f %6.3f\n', ctr(j), Z.all(j, 1), ...
                Z.all(j, 2), Z.all(j, 3), Z.all(j, 4), Z.day(j, 2), Z.night(j, 2), Z.day(j, 3), Z.night(j, 3));
    end
    plot_zonal(Z, fullfile(outDir, 'zonal_sigma_5deg.pdf'));
    R.gen = gen;
end

function G = sigma_grid(lab, labs, A, M, B, mo, sm)
    G = repmat(struct('N', 0, 'A', NaN, 'M', NaN, 'B', NaN), numel(labs), numel(sm));
    for r = 1:numel(labs)
        for s = 1:numel(sm)
            i = lab == labs(r) & ismember(mo, sm{s});
            s3 = three_way_sigma(A(i), M(i), B(i));
            G(r, s) = struct('N', nnz(i), 'A', s3.A, 'M', s3.M, 'B', s3.B);
        end
    end
end

function plot_zonal(Z, f)
    fig = figure('Visible', 'off', 'Position', [100 100 1100 420]);
    names = {'\sigma_{AMSR-E}', '\sigma_{MODIS}', '\sigma_{buoy}'};
    for k = 1:3
        ax = subplot(1, 3, k);  hold(ax, 'on');
        plot(ax, Z.all(:, k + 1),   Z.ctr, 'k-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        plot(ax, Z.day(:, k + 1),   Z.ctr, 'Color', [0.85 0.33 0.10], 'LineWidth', 1);
        plot(ax, Z.night(:, k + 1), Z.ctr, 'Color', [0 0.45 0.74], 'LineWidth', 1);
        grid(ax, 'on');  xlim(ax, [0.1 0.6]);  ylim(ax, [-70 80]);
        xlabel(ax, [names{k} ' (°C)']);
        if k == 1, ylabel(ax, 'Latitude (°)'); legend(ax, {'all', 'day', 'night'}, 'Location', 'southeast'); end
        title(ax, names{k});
    end
    exportgraphics(fig, f, 'ContentType', 'vector');
    close(fig);
    fprintf('Saved %s\n', f);
end
