function R = plot_sigma_vapor_lat_image(varargin)
%PLOT_SIGMA_VAPOR_LAT_IMAGE  Three-way sigma per instrument on an AMSR-E vapour x latitude grid (Task #79).
%
%   R = PLOT_SIGMA_VAPOR_LAT_IMAGE() reads the headline set (cascade_stage == 8) of the ten source files
%   of the current version (matchup_source('pcmask1c')), with A, M and B as PLOT_SIGMA_BY_VAPOR_CLW, and
%   solves the three-way system in every cell of 'VapEdges' (default 0:3:72 mm) x 'LatEdges'
%   (default -60:5:60) with at least 'MinN' (200) matchups. Four images: sigma AMSR-E, MODIS, buoy on
%   one colour scale ('CLim', [0.1 0.5] K), and the count per cell. No bootstrap.
%   Output ISSUE_ANALYSES/amsre_water_vapour/sigma_vapor_lat_image.pdf.

    p = inputParser;
    p.addParameter('VapEdges', 0:3:72);
    p.addParameter('LatEdges', -60:5:60);
    p.addParameter('MinN', 200);
    p.addParameter('CLim', [0.1 0.5]);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_water_vapour'));
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    cols = {'L2eqa_AMSR_E_SST', 'l2eqa_conv_modis_sst', 'l2eqa_amsre_wind_speed', 'buoy_sst', ...
            'l2eqa_lat', 'cascade_stage', 'l2eqa_amsre_water_vapor'};
    A = [];  M = [];  B = [];  lat = [];  x = [];
    for y = 2002:2011
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        T = T(T.cascade_stage == 8, :);
        dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
        A = [A; double(T.L2eqa_AMSR_E_SST)];              %#ok<AGROW>
        M = [M; double(T.l2eqa_conv_modis_sst) - dT];     %#ok<AGROW>
        B = [B; double(T.buoy_sst)];                      %#ok<AGROW>
        lat = [lat; double(T.l2eqa_lat)];                 %#ok<AGROW>
        x = [x; double(T.l2eqa_amsre_water_vapor)];       %#ok<AGROW>
    end
    kv = discretize(x, o.VapEdges);  kl = discretize(lat, o.LatEdges);
    ok = ~isnan(kv) & ~isnan(kl);
    fprintf('headline set: %d matchups; %d inside the grid\n', numel(A), nnz(ok));
    nv = numel(o.VapEdges) - 1;  nl = numel(o.LatEdges) - 1;
    n = accumarray([kl(ok) kv(ok)], 1, [nl nv]);
    sig = nan(nl, nv, 3);
    idx = accumarray([kl(ok) kv(ok)], find(ok), [nl nv], @(i) {i});
    for l = 1:nl
        for v = 1:nv
            if n(l, v) < o.MinN, continue, end
            j = idx{l, v};
            sig(l, v, :) = tw(A(j), M(j), B(j));
        end
    end
    fprintf('cells solved (N >= %d): %d, holding %d matchups\n', o.MinN, nnz(n >= o.MinN), sum(n(n >= o.MinN)));
    nm = {'AMSR-E', 'MODIS', 'buoy'};
    for c = 1:3
        s = sig(:, :, c);
        fprintf('sigma %s over solved cells: min %.3f, max %.3f\n', nm{c}, min(s(:)), max(s(:)));
    end

    vc = (o.VapEdges(1:end-1) + o.VapEdges(2:end)) / 2;  lc = (o.LatEdges(1:end-1) + o.LatEdges(2:end)) / 2;
    fh = figure('Color', 'w', 'Position', [80 80 1000 760], 'Visible', 'off');
    tl = tiledlayout(fh, 2, 2, 'TileSpacing', 'compact');
    lab = {'(a) σ AMSR-E', '(b) σ MODIS', '(c) σ buoy'};
    for c = 1:4
        ax = nexttile(tl);
        if c <= 3
            imagesc(ax, vc, lc, sig(:, :, c), 'AlphaData', isfinite(sig(:, :, c)));
            clim(ax, o.CLim);  colormap(ax, parula);  cb = colorbar(ax);  cb.Label.String = 'σ̂  [K]';
            title(ax, lab{c}, 'FontWeight', 'normal');
        else
            nn = n;  nn(nn == 0) = NaN;
            imagesc(ax, vc, lc, log10(nn), 'AlphaData', isfinite(nn));
            colormap(ax, gray(256) * 0.85);  cb = colorbar(ax);
            cb.Ticks = 1:5;  cb.TickLabels = {'10', '100', '1000', '10^4', '10^5'};  cb.Label.String = 'matchups';
            hold(ax, 'on');
            contour(ax, vc, lc, double(n >= o.MinN), [0.5 0.5], 'r', 'LineWidth', 1);
            title(ax, sprintf('(d) matchups per cell (red: N = %d)', o.MinN), 'FontWeight', 'normal');
        end
        set(ax, 'YDir', 'normal', 'FontSize', 10, 'Color', [0.92 0.92 0.92]);  box(ax, 'on');
        xlim(ax, o.VapEdges([1 end]));  ylim(ax, o.LatEdges([1 end]));
        xlabel(ax, 'AMSR-E water vapour  [mm]');  ylabel(ax, 'latitude  [°]');
    end
    title(tl, sprintf('headline set, %g mm × %g° cells, σ where N ≥ %d (grey: fewer)', ...
        diff(o.VapEdges(1:2)), diff(o.LatEdges(1:2)), o.MinN), 'FontSize', 11);
    file = fullfile(o.OutDir, 'sigma_vapor_lat_image.pdf');
    exportgraphics(fh, file, 'ContentType', 'vector');  fprintf('wrote %s\n', file);
    R = struct('vapEdges', o.VapEdges, 'latEdges', o.LatEdges, 'N', n, 'sigma', sig, 'file', file);
end

function sg = tw(A, M, B)
% Three-way sigma from the pairwise difference variances (uncorrelated errors).
    ok = isfinite(A) & isfinite(M) & isfinite(B);
    vAM = var(A(ok) - M(ok));  vAB = var(A(ok) - B(ok));  vMB = var(M(ok) - B(ok));
    sg = sqrt(max([vAM + vAB - vMB, vAM + vMB - vAB, vAB + vMB - vAM] / 2, 0));
end
