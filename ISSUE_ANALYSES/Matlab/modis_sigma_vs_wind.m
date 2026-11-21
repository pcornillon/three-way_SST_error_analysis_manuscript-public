function R = modis_sigma_vs_wind(varargin)
%MODIS_SIGMA_VS_WIND  Why does sigma_MODIS fall with AMSR-E wind speed (Figure 6b)?
%
%   Peter, P128 (2026-10-29). Over 60S-10S, both branches floored at 6 m/s, sigma_MODIS
%   falls from 0.227 to 0.158 degC (night) as wind rises. Two of the candidate reasons
%   are tested here:
%
%     (A) LATITUDE. Higher winds sit at higher latitudes, where sigma_MODIS is lower. The
%         sigma-vs-wind curves are recomputed in 10-degree latitude bands, 60S-60N.
%     (B) HOMOGENEITY. Stronger mixing at high wind may make the SST field more uniform.
%         Homogeneity is measured by the standard deviation of the 81 1 km MODIS pixels of
%         the 9x9 block around each matchup (regridded_sst_9x9; complete blocks only). That
%         is pixel noise plus sub-9 km structure. It is plotted against wind, and sigma_MODIS
%         is computed on a grid of wind bins x 1 km-sd quintiles.
%
%   Same constraints as Figure 6: filtered (post-clip) pcmask matchups, both branches
%   floored at 'WindFloor', bins of 'WindEdges', at least 'MinCount' matchups per cell.
%   Day and night are pooled (in Figure 6b they differ by at most 0.02 degC); the band
%   curves are also printed for night alone.
%
%   Name/Value options:
%     'Generation' 'pcmask5'
%     'WindFloor'  6
%     'WindEdges'  [6 8 10 12 14 20]
%     'BandEdges'  -60:10:60
%     'MinCount'   500
%     'Branch'     'all' | 'night' | 'day'   which matchups enter (P129: night alone)
%     'OutDir'     <repo>/ISSUE_ANALYSES/modis_sigma_vs_wind
%
%   The 1 km block sd is cached in <matDir>/modis_sigma_vs_wind_sd9.mat.
%
%   See also PLOT_WIND_MATCHED_DAY_NIGHT, L2EQA_VS_1KM_MODIS.

    p = inputParser;
    p.addParameter('Generation', 'pcmask5', @(x) ischar(x) || isstring(x));
    p.addParameter('WindFloor', 6, @isscalar);
    p.addParameter('WindEdges', [6 8 10 12 14 20], @isnumeric);
    p.addParameter('BandEdges', -60:10:60, @isnumeric);
    p.addParameter('MinCount', 500, @isscalar);
    p.addParameter('Branch', 'all', @(s) any(strcmpi(s, {'all', 'night', 'day'})));
    p.addParameter('OutDir', fullfile(fileparts(fileparts(mfilename('fullpath'))), 'modis_sigma_vs_wind'), @ischar);
    p.parse(varargin{:});  opt = p.Results;
    G = matchup_source(char(opt.Generation));
    if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end

    T = read_matchup_table(G.derived('filtered'), {'l2eqa_lat', 'is_day', 'l2eqa_amsre_wind_speed', ...
        'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'orbit_number', 'l2eqa_row', 'l2eqa_col', ...
        'buoy_time_unix', 'regridded_sst_center', 'year'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    W = double(T.l2eqa_amsre_wind_speed);  lat = double(T.l2eqa_lat);  day = logical(T.is_day);
    sd9 = block_sd(T, G);
    use = isfinite(W) & W >= opt.WindFloor & isfinite(A) & isfinite(M) & isfinite(B);
    switch lower(opt.Branch)
        case 'night', use = use & ~day;
        case 'day',   use = use & day;
    end
    opt.tag = sprintf('_%ddeg_%s', round(median(diff(opt.BandEdges))), lower(opt.Branch));
    fprintf('\nBranch: %s; bands %s\n', opt.Branch, mat2str(opt.BandEdges));
    fprintf('\n%d filtered matchups; %d at wind >= %g m/s; %d of those with a complete 9x9 block\n', ...
            height(T), nnz(use), opt.WindFloor, nnz(use & isfinite(sd9)));

    we = opt.WindEdges;  nw = numel(we) - 1;  wc = 0.5 * (we(1:end-1) + we(2:end));
    be = opt.BandEdges;  nb = numel(be) - 1;  bc = 0.5 * (be(1:end-1) + be(2:end));
    wbin = discretize(W, we);  bbin = discretize(lat, be);

    % ---- (A) sigma against wind within 10-degree bands ---------------------
    R.wc = wc;  R.bc = bc;
    [R.sigA, R.sigM, R.n, R.sd9med, R.sdAM, R.sdAB, R.sdMB] = deal(nan(nb, nw));
    R.sigMnight = nan(nb, nw);
    for b = 1:nb
        for w = 1:nw
            j = use & bbin == b & wbin == w;
            R.n(b, w) = nnz(j);
            if nnz(j & isfinite(sd9)) >= opt.MinCount, R.sd9med(b, w) = median(sd9(j & isfinite(sd9))); end
            if R.n(b, w) < opt.MinCount, continue; end
            s = tw(A(j), M(j), B(j));  R.sigA(b, w) = s(1);  R.sigM(b, w) = s(2);
            R.sdAM(b, w) = std(A(j) - M(j));  R.sdAB(b, w) = std(A(j) - B(j));  R.sdMB(b, w) = std(M(j) - B(j));
            jn = j & ~day;
            if nnz(jn) >= opt.MinCount, s = tw(A(jn), M(jn), B(jn)); R.sigMnight(b, w) = s(2); end
        end
    end
    fprintf('\n(A) sigma_MODIS by latitude band (rows) and wind bin (columns), branch %s; [N]\n', opt.Branch);
    print_grid(R.sigM, R.n, bc, wc);
    fprintf('\n    sigma_MODIS, night only\n');  print_grid(R.sigMnight, [], bc, wc);
    fprintf('\n    sigma_AMSR-E, branch %s\n', opt.Branch);   print_grid(R.sigA, [], bc, wc);
    fprintf('\n(B) median 1 km 9x9 sd [degC] by band and wind bin\n');  print_grid(R.sd9med, [], bc, wc);
    fprintf('\n(D) sd(A-M)\n');  print_grid(R.sdAM, [], bc, wc);
    fprintf('\n    sd(A-B)\n');  print_grid(R.sdAB, [], bc, wc);
    fprintf('\n    sd(M-B)\n');  print_grid(R.sdMB, [], bc, wc);

    % ---- (B) sigma on wind x 1 km-sd quintiles, all bands pooled -------------
    u9 = use & isfinite(sd9);
    qe = quantile(sd9(u9), 0:0.2:1);  qe(1) = 0;  qe(end) = Inf;
    qbin = discretize(sd9, qe);
    [R.grid.sigM, R.grid.sigA, R.grid.n] = deal(nan(5, nw));
    for q = 1:5
        for w = 1:nw
            j = u9 & qbin == q & wbin == w;  R.grid.n(q, w) = nnz(j);
            if nnz(j) < opt.MinCount, continue; end
            s = tw(A(j), M(j), B(j));  R.grid.sigA(q, w) = s(1);  R.grid.sigM(q, w) = s(2);
        end
    end
    R.grid.qe = qe;
    R.grid.qmed = arrayfun(@(q) median(sd9(u9 & qbin == q)), 1:5);
    fprintf('\n(C) sigma_MODIS by 1 km-sd quintile (rows; median sd shown) and wind bin, all bands pooled\n');
    print_grid(R.grid.sigM, R.grid.n, R.grid.qmed, wc);
    fprintf('\n    sigma_AMSR-E on the same grid\n');  print_grid(R.grid.sigA, [], R.grid.qmed, wc);

    make_figures(R, opt, we);
    save(fullfile(G.matDir, ['modis_sigma_vs_wind' opt.tag '.mat']), 'R', 'opt');
end

% ======================================================================
function sd9 = block_sd(T, G)
% sd of the 81 1 km pixels of each filtered matchup's 9x9 block (NaN unless complete),
% joined from the per-year raw files on the key used by APPENDIX_REGION_SIGMA_PROFILES.
    cache = fullfile(G.matDir, 'modis_sigma_vs_wind_sd9.mat');
    N = height(T);
    if isfile(cache)
        L = load(cache);
        if numel(L.sd9) == N, sd9 = L.sd9; return; end
    end
    key = [double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col) double(T.buoy_time_unix) ...
           round(double(T.buoy_sst) * 1e4) round(double(T.regridded_sst_center) * 1e4)];
    sd9 = nan(N, 1);
    for y = unique(double(T.year))'
        f = fullfile(G.dataDir, sprintf('matchups_%d.parquet', y));
        Rw = parquetread(f, 'SelectedVariableNames', {'orbit_number', 'l2eqa_row', 'l2eqa_col', ...
                         'buoy_time_unix', 'buoy_sst', 'regridded_sst_center'});
        kr = [double(Rw.orbit_number) double(Rw.l2eqa_row) double(Rw.l2eqa_col) double(Rw.buoy_time_unix) ...
              round(double(Rw.buoy_sst) * 1e4) round(double(Rw.regridded_sst_center) * 1e4)];
        [hit, loc] = ismember(kr, key, 'rows');
        ds = parquetDatastore(f, 'SelectedVariableNames', {'regridded_sst_9x9'}, 'ReadSize', 'rowgroup');
        r = 0;
        while hasdata(ds)
            cc = read(ds).regridded_sst_9x9;  m = numel(cc);
            for i = find(hit(r+1:r+m))'
                x = cc{i};
                if numel(x) == 81 && all(isfinite(x(:))), sd9(loc(r+i)) = std(double(x(:))); end
            end
            r = r + m;
        end
        fprintf('%d: joined %d\n', y, nnz(hit));
    end
    save(cache, 'sd9');
end

% ======================================================================
function s = tw(A, M, B)
    V = [var(A - M), var(A - B), var(M - B)];
    v2 = 0.5 * [V(1) + V(2) - V(3), V(1) + V(3) - V(2)];
    v2(v2 < 0) = NaN;  s = sqrt(v2);
end

% ======================================================================
function print_grid(S, N, rc, wc)
    fprintf('%9s', '');  fprintf('%13.0f', wc);  fprintf('   (wind bin centre, m/s)\n');
    for r = 1:size(S, 1)
        fprintf('%9.3g', rc(r));
        for w = 1:size(S, 2)
            if isempty(N), fprintf('%13.3f', S(r, w));
            else, fprintf('%7.3f[%5.0fk]', S(r, w), N(r, w) / 1e3); end
        end
        fprintf('\n');
    end
end

% ======================================================================
function make_figures(R, opt, we)
    nb = numel(R.bc);  cm = lines(nb);
    hw = median(diff(opt.BandEdges)) / 2;
    lab = arrayfun(@(c) sprintf('%d%s-%d%s', abs(c-hw), ns(c-hw), abs(c+hw), ns(c+hw)), R.bc, 'UniformOutput', false);
    ttlB = sprintf('%s, wind \\geq %g m s^{-1}', ternary(strcmpi(opt.Branch, 'all'), 'day and night', opt.Branch), opt.WindFloor);

    banded(R.wc, {R.sigA, R.sigM, R.sd9med}, ...
           {'\sigma_{AMSR-E} [\circC]', '\sigma_{MODIS} [\circC]', 'median sd of 9\times9 1 km MODIS [\circC]'}, ...
           {'(a) AMSR-E', '(b) MODIS', '(c) 1 km homogeneity'}, [1 2], cm, lab, we, ttlB, ...
           fullfile(opt.OutDir, ['sigma_vs_wind_by_band' opt.tag '.pdf']));
    banded(R.wc, {R.sdAM, R.sdAB, R.sdMB}, ...
           {'sd(A-M) [\circC]', 'sd(A-B) [\circC]', 'sd(M-B) [\circC]'}, ...
           {'(a) AMSR-E minus MODIS', '(b) AMSR-E minus buoy', '(c) MODIS minus buoy'}, [1 2 3], cm, lab, we, ttlB, ...
           fullfile(opt.OutDir, ['pair_sd_vs_wind_by_band' opt.tag '.pdf']));

    f = figure('Color', 'w', 'Position', [60 60 1000 420]);
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    G = {R.grid.sigM, R.grid.sigA};  tt = {'(a) \sigma_{MODIS}', '(b) \sigma_{AMSR-E}'};
    for k = 1:2
        ax = nexttile(tl);
        im = imagesc(ax, 1:numel(R.wc), 1:5, G{k});  set(im, 'AlphaData', isfinite(G{k}));
        set(ax, 'YDir', 'normal', 'XTick', 1:numel(R.wc), 'XTickLabel', ...
            arrayfun(@(a, b) sprintf('%g-%g', a, b), we(1:end-1), we(2:end), 'UniformOutput', false), ...
            'YTick', 1:5, 'YTickLabel', arrayfun(@(q) sprintf('%.3f', q), R.grid.qmed, 'UniformOutput', false));
        colorbar(ax);  colormap(ax, parula);
        for q = 1:5
            for w = 1:numel(R.wc)
                if isfinite(G{k}(q, w))
                    text(ax, w, q, sprintf('%.3f\n%.0fk', G{k}(q, w), R.grid.n(q, w) / 1e3), ...
                         'HorizontalAlignment', 'center', 'FontSize', 7, 'Color', 'k');
                end
            end
        end
        xlabel(ax, 'AMSR-E wind speed [m s^{-1}]');
        ylabel(ax, '1 km 9\times9 sd quintile (median, \circC)');
        title(ax, tt{k}, 'FontWeight', 'normal');
    end
    exportgraphics(f, fullfile(opt.OutDir, ['sigma_wind_homogeneity_grid' opt.tag '.pdf']), 'ContentType', 'vector');
end

function s = ns(x)
    if x < 0, s = 'S'; elseif x > 0, s = 'N'; else, s = ''; end
end

% ======================================================================
function banded(wc, Y, yl, tt, link, cm, lab, we, sup, file)
% one panel per Y, a curve per latitude band, the band named at the end of its curve
    f = figure('Color', 'w', 'Position', [60 60 1350 430]);
    tl = tiledlayout(f, 1, numel(Y), 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, sup, 'FontSize', 10);
    ax = gobjects(1, numel(Y));
    for k = 1:numel(Y)
        ax(k) = nexttile(tl);  hold(ax(k), 'on');
        L = nan(size(Y{k}, 1), 3);                       % label x, y, band
        for b = 1:size(Y{k}, 1)
            y = Y{k}(b, :);  plot(ax(k), wc, y, '-o', 'Color', cm(b, :), 'MarkerFaceColor', cm(b, :), ...
                                  'MarkerSize', 3, 'LineWidth', 1.4);
            e = find(isfinite(y), 1, 'last');
            if ~isempty(e), L(b, :) = [wc(e) y(e) b]; end
        end
        L = L(isfinite(L(:, 1)), :);
        yr = diff(ylim(ax(k)));  gap = 0.055 * yr;
        for x = unique(L(:, 1))'                         % labels ending at the same wind bin
            i = find(L(:, 1) == x);  [~, o] = sort(L(i, 2));  i = i(o);
            for m = 2:numel(i), L(i(m), 2) = max(L(i(m), 2), L(i(m-1), 2) + gap); end
        end
        for m = 1:size(L, 1)
            text(ax(k), L(m, 1) + 0.35, L(m, 2), lab{L(m, 3)}, 'Color', cm(L(m, 3), :), 'FontSize', 8, ...
                 'VerticalAlignment', 'middle');
        end
        grid(ax(k), 'on');  box(ax(k), 'on');  xlim(ax(k), [we(1) - 0.5, we(end) + 3.5]);
        xlabel(ax(k), 'AMSR-E wind speed [m s^{-1}]');  ylabel(ax(k), yl{k});
        title(ax(k), tt{k}, 'FontWeight', 'normal');
    end
    if numel(link) > 1, linkaxes(ax(link), 'y'); end
    exportgraphics(f, file, 'ContentType', 'vector');
end

function o = ternary(c, a, b)
    if c, o = a; else, o = b; end
end
