function S = plot_sigma_amsre_vs_sst_by_wind(varargin)
%PLOT_SIGMA_AMSRE_VS_SST_BY_WIND  Three-way sigma_AMSR-E on a buoy-SST x AMSR-E-wind grid, drawn both ways.
%
%   S = PLOT_SIGMA_AMSRE_VS_SST_BY_WIND() reads the headline set (cascade_stage == 8) of
%   matchup_source('pcmask1c') and solves the three-way sigma of AMSR-E (A = L2eqa_AMSR_E_SST,
%   M = conv_modis_sst_cs, B = buoy_sst) in bins of buoy SST ('SSTEdges', -1:2:31 degC) and
%   AMSR-E wind ('WindEdges', 0:2:16 m/s), bins with N >= 'MinN' (200), and draws the same grid two
%   ways: (a) against wind, one line per SST bin; (b) against SST, one line per wind bin. SST is the
%   buoy's: binning on AMSR-E's own SST would sort by AMSR-E's error and bias sigma_AMSR-E. Error bars:
%   whole-orbit bootstrap SD ('Bootstrap', 200 resamples; CLUSTER_BOOTSTRAP_SIGMA). Answers "at fixed wind, does sigma_AMSR-E rise as the water gets colder?"
%   (Gentemann's comment on the abstract, LOG.md P1191-P1193).
%
%   Output <OutDir>/sigma_amsre_vs_sst_by_wind.pdf (the line plots) and sigma_amsre_sst_wind_image.pdf
%   (the grid as an image, wind across, SST up, values printed), OutDir default ISSUE_ANALYSES/amsre_sigma_sst_vs_wind.

    p = inputParser;
    p.addParameter('SSTEdges', -1:2:31);
    p.addParameter('WindEdges', 0:2:16);
    p.addParameter('MinN', 200);
    p.addParameter('Bootstrap', 200);
    p.addParameter('OutDir', fullfile(fileparts(fileparts(mfilename('fullpath'))), 'amsre_sigma_sst_vs_wind'));
    p.parse(varargin{:});  o = p.Results;

    G = matchup_source('pcmask1c');
    cols = {'cascade_stage', 'L2eqa_AMSR_E_SST', 'conv_modis_sst_cs', 'buoy_sst', ...
            'l2eqa_amsre_wind_speed', 'orbit_number'};
    D = [];
    for y = 2002:2011
        T = parquetread(fullfile(G.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        D = [D; T(T.cascade_stage == 8, :)];   %#ok<AGROW>
    end
    A = double(D.L2eqa_AMSR_E_SST);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    W = double(D.l2eqa_amsre_wind_speed);  orb = double(D.orbit_number);
    se = o.SSTEdges;  we = o.WindEdges;  sc = 0.5 * (se(1:end-1) + se(2:end));  wc = 0.5 * (we(1:end-1) + we(2:end));
    ns = numel(sc);  nw = numel(wc);
    sig = nan(ns, nw);  err = nan(ns, nw);  cnt = zeros(ns, nw);
    for a = 1:ns
        for k = 1:nw
            j = B >= se(a) & B < se(a+1) & W >= we(k) & W < we(k+1);
            cnt(a, k) = nnz(j);
            if cnt(a, k) < o.MinN, continue, end
            sig(a, k) = tw(A(j), M(j), B(j));
            if o.Bootstrap > 0
                sd = cluster_bootstrap_sigma(A(j), M(j), B(j), orb(j), o.Bootstrap, a * 100 + k);
                err(a, k) = sd(1);
            end
        end
    end
    S = struct('sigma', sig, 'err', err, 'n', cnt, 'sstCentres', sc, 'windCentres', wc);

    fh = figure('Color', 'w', 'Position', [80 80 1150 470], 'Visible', 'off');
    tl = tiledlayout(fh, 1, 2, 'TileSpacing', 'compact');
    % (a) sigma against AMSR-E wind, one line per SST bin
    ax = nexttile(tl);  hold(ax, 'on');  cs = turbo(ns);
    for a = 1:ns
        errorbar(ax, wc + (a - (ns + 1) / 2) * 0.03, sig(a, :), err(a, :), '-o', 'CapSize', 2, 'Color', cs(a, :), 'MarkerFaceColor', cs(a, :), 'LineWidth', 1.3, 'MarkerSize', 4);
    end
    colormap(ax, cs);  clim(ax, [se(1) se(end)]);
    cb = colorbar(ax, 'Ticks', se(1:2:end));  cb.Label.String = 'buoy SST bin  [°C]';
    pretty(ax, [we(1) we(end)], 'AMSR-E wind speed  [m s^{-1}]', '(a) one line per 2 °C buoy-SST bin');
    ylabel(ax, 'σ̂_{AMSR-E}  [K]', 'FontSize', 11);
    % (b) sigma against buoy SST, one line per AMSR-E wind bin
    ax = nexttile(tl);  hold(ax, 'on');  cw = turbo(nw + 2);  cw = cw(2:end-1, :);
    for k = 1:nw
        errorbar(ax, sc + (k - (nw + 1) / 2) * 0.06, sig(:, k), err(:, k), '-o', 'CapSize', 2, 'Color', cw(k, :), 'MarkerFaceColor', cw(k, :), 'LineWidth', 1.3, 'MarkerSize', 4);
    end
    colormap(ax, cw);  clim(ax, [we(1) we(end)]);
    cb = colorbar(ax, 'Ticks', we);  cb.Label.String = 'AMSR-E wind bin  [m s^{-1}]';
    pretty(ax, [se(1) se(end)], 'buoy SST  [°C]', '(b) one line per 2 m s^{-1} AMSR-E wind bin');
    title(tl, sprintf('three-way σ̂_{AMSR-E}, %d headline matchups, 2 °C × 2 m s^{-1} bins, N ≥ %d, ±1 orbit-bootstrap SD', height(D), o.MinN), 'FontSize', 11);
    if ~isfolder(o.OutDir), mkdir(o.OutDir); end
    S.file = fullfile(o.OutDir, 'sigma_amsre_vs_sst_by_wind.pdf');
    exportgraphics(fh, S.file, 'ContentType', 'vector');  fprintf('wrote %s\n', S.file);

    % the same grid as an image: wind across, SST up, sigma in each cell
    fi = figure('Color', 'w', 'Position', [80 80 720 640], 'Visible', 'off');
    ax = axes(fi);
    im = imagesc(ax, wc, sc, sig);  set(im, 'AlphaData', isfinite(sig));  set(ax, 'YDir', 'normal', 'Color', [0.92 0.92 0.92]);
    colormap(ax, turbo);  clim(ax, [0.2 0.5]);
    cb = colorbar(ax);  cb.Label.String = 'σ̂_{AMSR-E}  [K]';  cb.Label.FontSize = 11;
    for a = 1:ns
        for k = 1:nw
            if isfinite(sig(a, k))
                tc = 'k';  if sig(a, k) > 0.465 || sig(a, k) < 0.235, tc = 'w'; end
                text(ax, wc(k), sc(a), sprintf('%.2f', sig(a, k)), 'HorizontalAlignment', 'center', ...
                    'FontSize', 7.5, 'Color', tc);
            end
        end
    end
    set(ax, 'XTick', we, 'YTick', se, 'FontSize', 10, 'TickDir', 'out');  box(ax, 'on');
    xlim(ax, [we(1) we(end)]);  ylim(ax, [se(1) se(end)]);
    xlabel(ax, 'AMSR-E wind speed  [m s^{-1}]', 'FontSize', 11);  ylabel(ax, 'buoy SST  [°C]', 'FontSize', 11);
    title(ax, sprintf('three-way σ̂_{AMSR-E}, 2 °C × 2 m s^{-1} bins, N ≥ %d (grey: fewer)', o.MinN), ...
        'FontWeight', 'normal', 'FontSize', 10);
    S.imageFile = fullfile(o.OutDir, 'sigma_amsre_sst_wind_image.pdf');
    exportgraphics(fi, S.imageFile, 'ContentType', 'vector');  fprintf('wrote %s\n', S.imageFile);
end

function pretty(ax, xl, xlab, ttl)
    grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
    xlim(ax, xl);  ylim(ax, [0.15 0.55]);
    xlabel(ax, xlab, 'FontSize', 11);  title(ax, ttl, 'FontWeight', 'normal', 'FontSize', 10);
end

function s = tw(A, M, B)
    s = sqrt(max(0.5 * (var(A - M) + var(A - B) - var(M - B)), 0));
end
