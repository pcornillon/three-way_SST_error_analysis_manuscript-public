function Z = zonal_sigma_by_season(gen, outDir, minN, edges, tag, minNSeason, nBoot)
% ZONAL_SIGMA_BY_SEASON  Three-way sigma in latitude bands, by season and branch.
%
%   Z = ZONAL_SIGMA_BY_SEASON() uses the post-clip headline table
%   (MATCHUP_SOURCE('pcmask'), 2,484,326 rows) and solves the three-way system with
%   THREE_WAY_SIGMA, no further clip, in each band of l2eqa_lat x season
%   (month of year: DJF/MAM/JJA/SON, and all months pooled) x branch (all, day,
%   night by is_day).  Bands with fewer than minN matchups (default 500) are left
%   empty.  edges: band edges in degrees, default -70:5:80; tag names the output
%   files, default '5deg'.  Each cell also carries the SDs of the three pairwise
%   differences and the AMSR-E share f_A = sigma_A^2 / (sigma_A^2 + sigma_M^2).
%
%   Figures, in outDir:
%     zonal_sigma_<tag>.pdf             all months; lines all / day / night
%     zonal_sigma_<tag>_season.pdf      rows all / day / night, one line per season
%     zonal_sigma_<tag>_season_all.pdf  day and night pooled, one line per season,
%                                       bands with >= minNSeason (default 200; 2000 until LOG P648)
%                                       matchups in that season
%   Z is also saved to <S.matDir>/zonal_sigma_<tag>.mat.
%
%   nBoot > 0 (default 0) adds the bootstrap SD of sigma_A, sigma_M, sigma_B (each
%   stratum's orbits resampled with replacement nBoot times, CLUSTER_BOOTSTRAP_SIGMA, since
%   2026-11-04, Task #63; single matchups before) for the
%   cells the two paper figures draw -- all months x all/day/night, and season x day
%   and night pooled -- in Z.sd(band, season, branch, 1:3), drawn as +-2 SD bars
%   (LOG P570).
%
%   Used by: ISSUE_ANALYSES/geo_vs_orbit_strata/ (Task #53); the paper's
%   fig:zonal_sigma and fig:zonal_sigma_season (tag 'var').
%   See also GEO_VS_ORBIT_REGION_SEASON, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    if nargin < 2 || isempty(outDir), outDir = fullfile('ISSUE_ANALYSES', 'geo_vs_orbit_strata'); end
    if nargin < 3 || isempty(minN), minN = 500; end
    if nargin < 4 || isempty(edges), edges = -70:5:80; end
    if nargin < 5 || isempty(tag), tag = '5deg'; end
    if nargin < 6 || isempty(minNSeason), minNSeason = 200; end
    if nargin < 7 || isempty(nBoot), nBoot = 0; end
    S = matchup_source(gen);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_lat', 'is_day', 'month', 'orbit_number'});
    orb = T.orbit_number;
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    lat = double(T.l2eqa_lat);  day = logical(T.is_day);  mo = double(T.month);

    ctr = (edges(1:end-1) + edges(2:end)) / 2;  nb = numel(ctr);
    seasons = {'DJF', 'MAM', 'JJA', 'SON', 'all'};  sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11], 1:12};
    branches = {'all', 'day', 'night'};  bsel = {true(size(day)), day, ~day};
    zb = discretize(lat, edges);
    % sig(band, season, branch, k): k = 1 N, 2 sigma_A, 3 sigma_M, 4 sigma_B,
    %                                   5 sd(A-M), 6 sd(A-B), 7 sd(M-B), 8 f_A
    sig = nan(nb, 5, 3, 8);  sd = nan(nb, 5, 3, 3);  rng(1);
    for b = 1:3
        for s = 1:5
            in = bsel{b} & ismember(mo, sm{s});
            for j = 1:nb
                i = in & zb == j;
                if nnz(i) >= minN
                    t = three_way_sigma(A(i), M(i), B(i));
                    sig(j, s, b, :) = [nnz(i) t.A t.M t.B std(A(i) - M(i)) std(A(i) - B(i)) ...
                                       std(M(i) - B(i)) t.A^2 / (t.A^2 + t.M^2)];
                    if nBoot > 0 && (s == 5 || b == 1)
                        sd(j, s, b, :) = cluster_bootstrap_sigma(A(i), M(i), B(i), orb(i), nBoot);   % whole orbits, Task #63
                    end
                end
            end
        end
    end
    Z = struct('edges', edges, 'ctr', ctr, 'seasons', {seasons}, 'branches', {branches}, 'sig', sig, ...
               'sd', sd, 'nBoot', nBoot, 'minN', minN, 'minNSeason', minNSeason, 'gen', gen);
    matOut = fullfile(S.matDir, sprintf('zonal_sigma_%s.mat', tag));
    save(matOut, '-struct', 'Z');
    fprintf('Saved %s\n', matOut);

    for b = 1:3
        for s = 1:5
            fprintf('\n=== %s, %s: %s bands (N >= %d) ===\n', branches{b}, seasons{s}, tag, minN);
            fprintf('%14s %8s | %6s %6s %6s | %6s %6s %6s | %5s\n', 'band', 'N', 'sA', 'sM', 'sB', ...
                    'sdAM', 'sdAB', 'sdMB', 'fA');
            for j = 1:nb
                v = squeeze(sig(j, s, b, :));
                fprintf('%6.1f to %5.1f %8d | %6.3f %6.3f %6.3f | %6.3f %6.3f %6.3f | %5.2f\n', ...
                        edges(j), edges(j+1), v(1), v(2:end));
            end
        end
    end

    col = [0.00 0.45 0.74; 0.47 0.67 0.19; 0.85 0.33 0.10; 0.49 0.18 0.56];
    names = {'\sigma_{AMSR-E}', '\sigma_{MODIS}', '\sigma_{buoy}'};

    % diagnostic: rows all / day / night, one line per season
    fig = figure('Visible', 'off', 'Position', [100 100 1100 1150]);
    tl = tiledlayout(fig, 3, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    for b = 1:3
        for k = 1:3
            ax = nexttile(tl);  hold(ax, 'on');
            for s = 1:4
                plot(ax, sig(:, s, b, k + 1), ctr, '-o', 'Color', col(s, :), 'LineWidth', 1.2, ...
                     'MarkerSize', 3, 'MarkerFaceColor', col(s, :));
            end
            axis_style(ax);
            if b == 3, xlabel(ax, [names{k} ' (°C)']); end
            if k == 1, ylabel(ax, sprintf('%s — latitude (°)', branches{b})); end
            if b == 1, title(ax, names{k}); end
            if b == 1 && k == 1, legend(ax, seasons(1:4), 'Location', 'southeast'); end
        end
    end
    save_fig(fig, fullfile(outDir, sprintf('zonal_sigma_%s_season.pdf', tag)));

    % paper: day and night pooled, one line per season, well-populated bands only
    fig = figure('Visible', 'off', 'Position', [100 100 1100 420]);
    tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    for k = 1:3
        ax = nexttile(tl);  hold(ax, 'on');
        for s = 1:4
            x = sig(:, s, 1, k + 1);  x(sig(:, s, 1, 1) < minNSeason) = NaN;
            plot(ax, x, ctr, '-o', 'Color', col(s, :), 'LineWidth', 1.2, 'MarkerSize', 1.5, ...
                 'MarkerFaceColor', col(s, :));
            bars(ax, x, ctr, sd(:, s, 1, k), col(s, :));
        end
        axis_style(ax);  xlabel(ax, [names{k} ' (°C)']);  title(ax, names{k});
        if k == 1, ylabel(ax, 'Latitude (°)'); legend(ax, seasons(1:4), 'Location', 'east'); end
    end
    save_fig(fig, fullfile(outDir, sprintf('zonal_sigma_%s_season_all.pdf', tag)));

    % paper: all months; lines all / day / night
    bc = [0 0 0; 0.85 0.33 0.10; 0 0.45 0.74];
    fig = figure('Visible', 'off', 'Position', [100 100 1100 420]);
    tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    for k = 1:3
        ax = nexttile(tl);  hold(ax, 'on');
        for b = 1:3
            plot(ax, sig(:, 5, b, k + 1), ctr, '-o', 'Color', bc(b, :), 'LineWidth', 1.5 - 0.5 * (b > 1), ...
                 'MarkerSize', 2, 'MarkerFaceColor', bc(b, :));
            bars(ax, sig(:, 5, b, k + 1), ctr, sd(:, 5, b, k), bc(b, :));
        end
        axis_style(ax);  xlabel(ax, [names{k} ' (°C)']);  title(ax, names{k});
        if k == 1, ylabel(ax, 'Latitude (°)'); legend(ax, branches, 'Location', 'east'); end
    end
    save_fig(fig, fullfile(outDir, sprintf('zonal_sigma_%s.pdf', tag)));
end

function v = boot_sd(A, M, B, nBoot)
    n = numel(A);  r = nan(nBoot, 3);
    for q = 1:nBoot
        w = randi(n, n, 1);  t = three_way_sigma(A(w), M(w), B(w));  r(q, :) = [t.A t.M t.B];
    end
    v = std(r);
end

function bars(ax, x, y, e, c)
% +-2 bootstrap SD, horizontal; nothing drawn where e is NaN
    k = isfinite(x(:)) & isfinite(e(:));
    if any(k)
        errorbar(ax, x(k), y(k), 2 * e(k), 'horizontal', 'LineStyle', 'none', 'Color', c, ...
                 'CapSize', 3, 'LineWidth', 0.8, 'HandleVisibility', 'off');
    end
end

function axis_style(ax)
    grid(ax, 'on');  xlim(ax, [0.1 0.6]);  ylim(ax, [-70 80]);
end

function save_fig(fig, f)
    exportgraphics(fig, f, 'ContentType', 'vector');
    close(fig);
    fprintf('Saved %s\n', f);
end
