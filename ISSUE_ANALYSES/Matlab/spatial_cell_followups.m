function R = spatial_cell_followups(varargin)
% SPATIAL_CELL_FOLLOWUPS  Two checks on Figure fig:spatial_sigma (3 deg, N >= 200).
%
%   R = SPATIAL_CELL_FOLLOWUPS(Name, Value)
%   (1) Bootstrap: in each of three groups of 'NCells' 3-degree cells -- those with N
%       closest to 200, to 500 and to 2000 (N >= 200) -- resamples each cell's matchups
%       with replacement 'NBoot' times, solves THREE_WAY_SIGMA, and prints per cell N,
%       sigma and the bootstrap SD and 95 % percentile half-width of sigma_A, _M, _B.
%   (2) Latitude profile: per 10-degree band, N, sigma_buoy, sd(M-B), and the median
%       DeltaT_3x3 (max - min of the 3x3 L2eqa MODIS neighbourhood).
%
%   Options: 'Generation' (default 'pcmask5'), 'Cell' (3), 'NCells' (24), 'NBoot' (1000).
%   Used by: ISSUE_ANALYSES/spatial_sigma_min500/ (LOG P632).

    p = inputParser;
    p.addParameter('Generation', 'pcmask5', @(x) ischar(x) || isstring(x));
    p.addParameter('Cell', 3, @isscalar);
    p.addParameter('NCells', 24, @isscalar);
    p.addParameter('NBoot', 1000, @isscalar);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));
    D = read_matchup_table(G.derived('filtered'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_lat', 'l2eqa_lon', 'l2eqa_modis_3x3'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    lat = double(D.l2eqa_lat);  lon = mod(double(D.l2eqa_lon) + 180, 360) - 180;

    nx = 360 / o.Cell;  ny = 180 / o.Cell;
    g = sub2ind([ny nx], min(floor((lat + 90) / o.Cell) + 1, ny), min(floor((lon + 180) / o.Cell) + 1, nx));
    N = accumarray(g, 1, [ny * nx 1]);
    rng(1);
    targets = [200 500 2000];
    for t = targets
        cand = find(N >= 200);
        [~, k] = sort(abs(N(cand) - t));  cells = cand(k(1:o.NCells));
        fprintf('\n=== %d cells with N closest to %d (N %d-%d) ===\n', o.NCells, t, min(N(cells)), max(N(cells)));
        fprintf('%7s %7s %5s | %6s %6s %6s | %6s %6s %6s | %6s %6s %6s\n', 'lat', 'lon', 'N', ...
            'sA', 'sM', 'sB', 'bsdA', 'bsdM', 'bsdB', 'hwA', 'hwM', 'hwB');
        rows = zeros(numel(cells), 10);
        for i = 1:numel(cells)
            r = find(g == cells(i));  n = numel(r);
            s0 = three_way_sigma(A(r), M(r), B(r));
            bs = NaN(o.NBoot, 3);
            for b = 1:o.NBoot
                q = r(randi(n, n, 1));  s = three_way_sigma(A(q), M(q), B(q));
                bs(b, :) = [s.A s.M s.B];
            end
            bsd = std(bs, 0, 1, 'omitnan');  hw = (prctile(bs, 97.5) - prctile(bs, 2.5)) / 2;
            [cy, cx] = ind2sub([ny nx], cells(i));
            rows(i, :) = [n s0.A s0.M s0.B bsd hw];
            fprintf('%7.1f %7.1f %5d | %6.3f %6.3f %6.3f | %6.3f %6.3f %6.3f | %6.3f %6.3f %6.3f  (NaN draws %d)\n', ...
                -90 + (cy - 0.5) * o.Cell, -180 + (cx - 0.5) * o.Cell, rows(i, :), sum(any(isnan(bs), 2)));
        end
        fprintf('bootstrap SD   median (min-max): A %.3f (%.3f-%.3f)  M %.3f (%.3f-%.3f)  B %.3f (%.3f-%.3f)\n', ...
            [median(rows(:, 5:7), 'omitnan'); min(rows(:, 5:7)); max(rows(:, 5:7))]);
        fprintf('95%% half-width median (min-max): A %.3f (%.3f-%.3f)  M %.3f (%.3f-%.3f)  B %.3f (%.3f-%.3f)\n', ...
            [median(rows(:, 8:10), 'omitnan'); min(rows(:, 8:10)); max(rows(:, 8:10))]);
        R.(sprintf('N%d', t)) = rows;
    end

    X = reshape(cell2mat(D.l2eqa_modis_3x3), 9, [])';
    dT = max(X, [], 2) - min(X, [], 2);
    edges = -60:10:60;  zb = discretize(lat, edges);
    fprintf('\n=== 10-degree bands ===\n%9s %8s %7s %7s %9s %9s\n', 'band', 'N', 'sB', 'sd(M-B)', 'med dT3x3', 'p90 dT3x3');
    for k = 1:numel(edges) - 1
        r = zb == k;  if nnz(r) < 500, continue; end
        s = three_way_sigma(A(r), M(r), B(r));
        fprintf('%4d..%3d %8d %7.3f %7.3f %9.3f %9.3f\n', edges(k), edges(k + 1), nnz(r), s.B, ...
            std(M(r) - B(r)), median(dT(r)), prctile(dT(r), 90));
    end
end
