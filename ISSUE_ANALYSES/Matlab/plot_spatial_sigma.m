function C = plot_spatial_sigma(varargin)
% PLOT_SPATIAL_SIGMA  Figure fig:spatial_sigma -- 2 x 2 degree maps of three-way sigma.
%
%   C = PLOT_SPATIAL_SIGMA(Name, Value) solves the three-way sigmas in every
%   'Cell'-degree square (default 3) of the filtered table with GROUPED_THREE_WAY,
%   masks cells with fewer than 'MinN' matchups (default 200, as in the caption),
%   and maps sigma_AMSR-E, sigma_MODIS and sigma_buoy on a 0-0.6 degC scale, with a
%   light-grey land (Mapping Toolbox landareas.shp, drawn over the cells) and a thin dark-grey
%   coastline when 'Coast' is true (default; until 2026-11-01 a black outline only).
%   The defaults were 2 degrees and 100 until 2026-10-30.
%   A cell whose bootstrap 95 % half-width of sigma (GROUP_BOOTSTRAP_HALFWIDTH, 'NBoot'
%   draws, default 1000) exceeds 'FlagHW' degC (default 0.05, half a colour-bar division;
%   0 turns it off), or is undefined, carries a red triangle in its upper-right corner,
%   separately in each panel, with legs 'FlagSize' cell sides long (default 0.7; legs 1,
%   half the cell, on 2026-11-01; a black triangle with legs 0.45 before). Until 2026-10-30 (P11) the flag was N < 500. Cells are drawn as exact
%   Cell x Cell patches (until 2026-10-30, scatter squares).
%   Returns a table of the unmasked cells and prints summary counts.
%
%   Options: 'Generation' (default 'lonfix'), 'Cell', 'MinN', 'CLim', 'Coast', 'FlagHW', 'FlagSize', 'NBoot', 'OutDir', 'Format'.

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('Cell', 3, @(x) isscalar(x) && x > 0);
    p.addParameter('MinN', 200, @(x) isscalar(x) && x >= 2);
    p.addParameter('CLim', [0 0.6], @(x) numel(x) == 2);
    p.addParameter('Coast', true, @islogical);
    p.addParameter('FlagHW', 0.05, @(x) isscalar(x) && x >= 0);
    p.addParameter('FlagSize', 0.7, @(x) isscalar(x) && x > 0 && x <= 1);
    p.addParameter('NBoot', 1000, @(x) isscalar(x) && x >= 100);
    p.addParameter('Cluster', true, @islogical);   % resample whole orbits (Task #63)
    p.addParameter('FlagN', 0, @(x) isscalar(x) && x >= 0);   % >0: flag cells with N < FlagN instead (P709 test)
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures'), @ischar);
    p.addParameter('Format', 'pdf', @ischar);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));

    D = read_matchup_table(G.derived('filtered'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_lat', 'l2eqa_lon', 'orbit_number'});
    lon = mod(D.l2eqa_lon + 180, 360) - 180;
    nx = 360 / o.Cell;  ny = 180 / o.Cell;
    ix = min(floor((lon + 180) / o.Cell) + 1, nx);
    iy = min(floor((D.l2eqa_lat + 90) / o.Cell) + 1, ny);
    g = sub2ind([ny nx], iy, ix);
    [S, N] = grouped_three_way(D.l2eqa_amsre_sst, D.conv_modis_sst_cs, D.buoy_sst, g, ny * nx);
    keep = N >= o.MinN;
    [cy, cx] = ind2sub([ny nx], find(keep));
    C = table(-180 + (cx - 0.5) * o.Cell, -90 + (cy - 0.5) * o.Cell, N(keep), S(keep, :), ...
        'VariableNames', {'lon', 'lat', 'N', 'sigma'});
    fprintf('cells with N >= %d: %d (of %d occupied); matchups in them %d of %d\n', ...
        o.MinN, height(C), nnz(N), sum(C.N), sum(N));
    fprintf('cells with a NaN (negative-variance) sigma: A %d  M %d  B %d\n', sum(isnan(C.sigma)));
    fprintf('median cell sigma: A %.3f  M %.3f  B %.3f\n', median(C.sigma, 'omitnan'));
    if o.FlagHW > 0
        cl = [];  if o.Cluster, cl = D.orbit_number; end
        HW = group_bootstrap_halfwidth(D.l2eqa_amsre_sst, D.conv_modis_sst_cs, D.buoy_sst, g, find(keep), o.NBoot, cl);
        flag = isfinite(C.sigma) & HW > o.FlagHW;
        fprintf('cells flagged (95%% half-width > %.3f or undefined): A %d  M %d  B %d\n', o.FlagHW, sum(flag));
    else
        flag = false(size(C.sigma));
    end
    if o.FlagN > 0
        fprintf('half-width rule vs N < %d: flagged by both %d / %d / %d, HW only %d / %d / %d, N only %d / %d / %d\n', o.FlagN, ...
            sum(flag & C.N < o.FlagN), sum(flag & ~(C.N < o.FlagN)), sum(~flag & C.N < o.FlagN));
        flag = repmat(C.N < o.FlagN, 1, 3);
        fprintf('cells flagged (N < %d): %d of %d\n', o.FlagN, nnz(flag(:, 1)), height(C));
    end
    C.flag = flag;

    if o.Coast
        K = load('coastlines');
        L = shaperead('landareas.shp', 'UseGeoCoords', true);
    end
    f = figure('Visible', 'off', 'Position', [50 50 1000 1100]);
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');
    names = {'(a) σ̂ AMSR-E', '(b) σ̂ MODIS', '(c) σ̂ Buoy'};   % panel letters, LOG P652
    for j = 1:3
        ax = nexttile(tl);
        h = o.Cell / 2;  ok = ~isnan(C.sigma(:, j));
        e = 1.02 * h;   % 2% overlap hides the anti-aliasing seams between neighbours
        patch(ax, C.lon(ok)' + e * [-1; 1; 1; -1], C.lat(ok)' + e * [-1; -1; 1; 1], C.sigma(ok, j)', ...
            'EdgeColor', 'none');
        if o.Coast
            hold(ax, 'on');
            for k = 1:numel(L)
                b = [0, find(isnan(L(k).Lon)), numel(L(k).Lon) + 1];
                for q = 1:numel(b) - 1
                    r = b(q) + 1:b(q + 1) - 1;
                    if numel(r) > 2
                        patch(ax, L(k).Lon(r), L(k).Lat(r), [0.85 0.85 0.85], 'EdgeColor', 'none');
                    end
                end
            end
            plot(ax, K.coastlon, K.coastlat, '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 0.4);
            hold(ax, 'off');
        end
        fl = ok & flag(:, j);  d = o.FlagSize * o.Cell;
        if any(fl)
            patch(ax, C.lon(fl)' + [h; h - d; h], C.lat(fl)' + [h; h; h - d], 'r', 'EdgeColor', 'none');
        end
        clim(ax, o.CLim); colormap(ax, parula); cb = colorbar(ax); cb.Label.String = 'σ̂ (°C)';
        xlim(ax, [-180 180]); ylim(ax, [-60 60]); grid(ax, 'on'); box(ax, 'on');
        xlabel(ax, 'Longitude'); ylabel(ax, 'Latitude'); title(ax, names{j});
    end
    fontsize(f, 13, 'points');   % LOG P669: manuscript size and type, about 8 pt printed (Peter, P35 of session 213efd0e)
    save_figure(f, o.OutDir, 'spatial_sigma', o.Format);
end
