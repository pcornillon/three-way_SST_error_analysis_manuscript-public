function C = plot_cell_covariance(varargin)
% PLOT_CELL_COVARIANCE  Map of Cov(A-B, M-B) in the cells of fig:spatial_sigma.
%
%   C = PLOT_CELL_COVARIANCE(Name, Value) computes, in every 'Cell'-degree square (default 5,
%   as fig:spatial_sigma) of the filtered table with at least 'MinN' matchups (default 200),
%   the covariance of A-B and M-B, and maps it on a diverging scale centred on 0 (blue negative,
%   red positive) with the land and coastline of PLOT_SPATIAL_SIGMA. Peter, LOG.md P747.
%
%   Identity: Cov(A-B, M-B) = (V_AB + V_MB - V_AM)/2 = sigma_buoy_hat^2, the recovered buoy
%   variance, and under c_AB = c_MB = 0 it equals c_AM + sigma_buoy^2 + sigma_delta^2. The
%   script checks the identity against GROUPED_THREE_WAY cell by cell. Since the last two terms
%   are non-negative, each cell's value is an upper bound on its c_AM; a negative value requires
%   c_AM < 0 there (or sampling error).
%
%   Prints the cells used, the identity check, quantiles of the covariance and the cells with a
%   negative value, and returns a table of the cells.
%   Options: 'Generation' ('pcmask1c'), 'Cell' (5), 'MinN' (200), 'CLim' ([] = symmetric, from
%   the 99th percentile of |cov|), 'OutDir', 'Format' ('pdf').
%   Issue ISSUE_ANALYSES/sign_of_cAM/.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c', @(x) ischar(x) || isstring(x));
    p.addParameter('Cell', 5, @(x) isscalar(x) && x > 0);
    p.addParameter('MinN', 200, @(x) isscalar(x) && x >= 2);
    p.addParameter('CLim', [], @(x) isempty(x) || numel(x) == 2);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sign_of_cAM', 'figures'), @ischar);
    p.addParameter('Format', 'pdf', @ischar);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));

    D = read_matchup_table(G.derived('filtered'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_lat', 'l2eqa_lon'});
    lon = mod(D.l2eqa_lon + 180, 360) - 180;
    nx = 360 / o.Cell;  ny = 180 / o.Cell;
    ix = min(floor((lon + 180) / o.Cell) + 1, nx);
    iy = min(floor((D.l2eqa_lat + 90) / o.Cell) + 1, ny);
    g = sub2ind([ny nx], iy, ix);
    a = D.l2eqa_amsre_sst - D.buoy_sst;  m = D.conv_modis_sst_cs - D.buoy_sst;
    N = accumarray(g, 1, [ny * nx, 1]);
    ma = accumarray(g, a, [ny * nx, 1]) ./ N;  mm = accumarray(g, m, [ny * nx, 1]) ./ N;
    cv = accumarray(g, (a - ma(g)) .* (m - mm(g)), [ny * nx, 1]) ./ (N - 1);
    keep = N >= o.MinN;
    [S, ~] = grouped_three_way(D.l2eqa_amsre_sst, D.conv_modis_sst_cs, D.buoy_sst, g, ny * nx);
    [cy, cx] = ind2sub([ny nx], find(keep));
    C = table(-180 + (cx - 0.5) * o.Cell, -90 + (cy - 0.5) * o.Cell, N(keep), cv(keep), ...
        'VariableNames', {'lon', 'lat', 'N', 'cov'});
    sb = S(keep, 3);  ok = isfinite(sb);
    fprintf('%s, %g-degree cells with N >= %d: %d, matchups %d\n', o.Generation, o.Cell, o.MinN, height(C), sum(C.N));
    fprintf('identity check: max |cov - sigma_buoy_hat^2| over cells with a real sigma_buoy = %.2e degC^2 (%d cells)\n', ...
        max(abs(C.cov(ok) - sb(ok) .^ 2)), sum(ok));
    q = quantile(C.cov, [0 0.1 0.5 0.9 1]);
    fprintf('cov quantiles (min, 10, 50, 90 %%, max): %s degC^2\n', mat2str(q, 3));
    neg = C.cov < 0;
    fprintf('cells with cov < 0: %d of %d (matchups %d); with cov < 0.01: %d\n', sum(neg), height(C), sum(C.N(neg)), sum(C.cov < 0.01));
    for i = reshape(find(neg), 1, [])
        fprintf('   negative: lon %6.1f lat %5.1f N %5d cov %+.4f\n', C.lon(i), C.lat(i), C.N(i), C.cov(i));
    end

    if isempty(o.CLim), L = quantile(abs(C.cov), 0.99);  o.CLim = [-L L]; end
    K = load('coastlines');  Ls = shaperead('landareas.shp', 'UseGeoCoords', true);
    f = figure('Visible', 'off', 'Position', [50 50 1000 420]);
    ax = axes(f);  h = o.Cell / 2;  e = 1.02 * h;
    patch(ax, C.lon' + e * [-1; 1; 1; -1], C.lat' + e * [-1; -1; 1; 1], C.cov', 'EdgeColor', 'none');
    hold(ax, 'on');
    for k = 1:numel(Ls)
        b = [0, find(isnan(Ls(k).Lon)), numel(Ls(k).Lon) + 1];
        for qq = 1:numel(b) - 1
            r = b(qq) + 1:b(qq + 1) - 1;
            if numel(r) > 2, patch(ax, Ls(k).Lon(r), Ls(k).Lat(r), [0.85 0.85 0.85], 'EdgeColor', 'none'); end
        end
    end
    plot(ax, K.coastlon, K.coastlat, '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 0.4);
    hold(ax, 'off');
    t = linspace(0, 1, 128)';
    cmap = [[t, t, ones(128, 1)]; [ones(128, 1), flipud(t), flipud(t)]];   % blue - white - red
    colormap(ax, cmap);  clim(ax, o.CLim);
    cb = colorbar(ax);  cb.Label.String = 'Cov(A-B, M-B) (°C^2)';
    xlim(ax, [-180 180]);  ylim(ax, [-60 60]);  grid(ax, 'on');  box(ax, 'on');
    xlabel(ax, 'Longitude');  ylabel(ax, 'Latitude');
    title(ax, sprintf('Cov(A-B, M-B) = \\sigma_{buoy}^2 + \\sigma_\\delta^2 + c_{AM}, %g° cells, N \\geq %d', o.Cell, o.MinN));
    fontsize(f, 13, 'points');
    save_figure(f, o.OutDir, 'cell_covariance', o.Format);
end
