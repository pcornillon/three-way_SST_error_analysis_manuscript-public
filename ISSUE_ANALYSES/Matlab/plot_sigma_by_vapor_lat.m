function R = plot_sigma_by_vapor_lat(varargin)
%PLOT_SIGMA_BY_VAPOR_LAT  Three-way sigma by vapour decile within latitude bands, bands aligned on buoy sigma (Task #79).
%
%   R = PLOT_SIGMA_BY_VAPOR_LAT() reads the headline set (cascade_stage == 8) of the ten source files of
%   the current version (matchup_source('pcmask1c')), with A, M and B as PLOT_SIGMA_BY_VAPOR_CLW. It cuts
%   the matchups into the ten global equal-count groups of l2eqa_amsre_water_vapor (the groups of
%   sigma_by_vapor.pdf) and into the latitude bands 'LatEdges' (default -60:15:60, centres -52.5 ... 52.5),
%   and solves the three-way system in every vapour group x band cell with at least 'MinN' (200) matchups.
%
%   Panel (a): each band's three curves are moved by one constant, the same for all three sensors and all
%   vapour groups of that band: sigma_buoy of the reference band ('RefLat', the band containing 7.5) minus
%   sigma_buoy of the band, each from all of the band's matchups pooled. The reference band is unmoved.
%   Panel (b): the same curves unmoved. AMSR-E blue, MODIS red, buoy black, no symbols.
%   Output ISSUE_ANALYSES/amsre_water_vapour/sigma_by_vapor_lat.pdf.
%
%   'Fold' true pools the two hemispheres: bands of |latitude| ('LatEdges' default then 0:15:60), one line
%   style per band (solid, dashed, dotted, dash-dot from the equator out), all lines one width. Output
%   sigma_by_vapor_lat_folded.pdf.

    p = inputParser;
    p.addParameter('LatEdges', []);
    p.addParameter('Fold', false);
    p.addParameter('RefLat', 7.5);
    p.addParameter('MinN', 200);
    p.addParameter('NBins', 10);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_water_vapour'));
    p.parse(varargin{:});  o = p.Results;
    if isempty(o.LatEdges)
        if o.Fold, o.LatEdges = 0:15:60; else, o.LatEdges = -60:15:60; end
    end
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
    sg0 = tw(A, M, B);
    fprintf('headline set: %d matchups; global sigma A %.3f  M %.3f  buoy %.3f\n', numel(A), sg0);
    ok = isfinite(x);
    q = quantile(x(ok), linspace(0, 1, o.NBins + 1));  q(1) = q(1) - eps;  q(end) = q(end) + eps;
    kv = discretize(x, q);
    if o.Fold, lat = abs(lat); end
    kl = discretize(lat, o.LatEdges);
    fprintf('outside %g to %g latitude: %d matchups (left out)\n', o.LatEdges(1), o.LatEdges(end), nnz(isnan(kl)));
    nl = numel(o.LatEdges) - 1;  nv = o.NBins;
    ctr = (o.LatEdges(1:end-1) + o.LatEdges(2:end)) / 2;
    ref = find(o.RefLat >= o.LatEdges(1:end-1) & o.RefLat < o.LatEdges(2:end));
    sig = nan(nv, nl, 3);  med = nan(nv, nl);  n = zeros(nv, nl);  band = nan(nl, 3);  nband = zeros(nl, 1);
    for l = 1:nl
        jl = ok & kl == l;  nband(l) = nnz(jl);
        band(l, :) = tw(A(jl), M(jl), B(jl));
        for v = 1:nv
            j = jl & kv == v;  n(v, l) = nnz(j);
            if n(v, l) < o.MinN, continue, end
            med(v, l) = median(x(j));
            sig(v, l, :) = tw(A(j), M(j), B(j));
        end
    end
    shift = band(ref, 3) - band(:, 3);
    fprintf('\nband (centre)  N band  sigma A M buoy (band)   shift (K)\n');
    for l = 1:nl
        fprintf('%7.1f %9d   %.3f %.3f %.3f   %+.3f\n', ctr(l), nband(l), band(l, :), shift(l));
    end
    nm = {'AMSR-E', 'MODIS', 'buoy'};
    for c = 1:3
        fprintf('\nsigma %s, unshifted (rows vapour group, columns band centre; blank = N < %d)\n', nm{c}, o.MinN);
        fprintf('%8s', 'vap med');  fprintf('%8.1f', ctr);  fprintf('\n');
        for v = 1:nv
            fprintf('%8.1f', median(x(ok & kv == v)));
            fprintf('%8.3f', sig(v, :, c));  fprintf('\n');
        end
    end
    fprintf('\nN per cell\n');  disp(array2table(n, 'VariableNames', compose('lat_%g', ctr)));

    fh = figure('Color', 'w', 'Position', [80 80 1100 420], 'Visible', 'off');
    tl = tiledlayout(fh, 1, 2, 'TileSpacing', 'compact');
    cl = {[0.00 0.45 0.74], [0.85 0.20 0.10], [0 0 0]};
    ls = {'-', '--', ':', '-.'};
    for pnl = 1:2
        ax = nexttile(tl);  hold(ax, 'on');  h = gobjects(1, 3);
        for l = 1:nl
            d = 0;  if pnl == 1, d = shift(l); end
            for c = 1:3
                g = isfinite(sig(:, l, c));
                if ~any(g), continue, end
                if o.Fold
                    h(c) = plot(ax, med(g, l), sig(g, l, c) + d, ls{1 + mod(l - 1, 4)}, 'Color', cl{c}, 'LineWidth', 1.6);
                else
                    lw = 1;  if l == ref, lw = 2.5; end
                    h(c) = plot(ax, med(g, l), sig(g, l, c) + d, '-', 'Color', cl{c}, 'LineWidth', lw);
                end
            end
        end
        grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
        xlabel(ax, 'AMSR-E water vapour, cell median  [mm]', 'FontSize', 11);
        if pnl == 1
            ylabel(ax, 'σ̂ + shift  [K]', 'FontSize', 11);
            title(ax, sprintf('(a) each band moved so its σ_{buoy} = that of %g–%g°', o.LatEdges(ref), o.LatEdges(ref + 1)), 'FontWeight', 'normal');
        else
            ylabel(ax, 'σ̂  [K]', 'FontSize', 11);
            title(ax, '(b) unmoved', 'FontWeight', 'normal');
        end
        if o.Fold
            hl = gobjects(1, nl);
            for l = 1:nl
                hl(l) = plot(ax, NaN, NaN, ls{1 + mod(l - 1, 4)}, 'Color', [0.4 0.4 0.4], 'LineWidth', 1.6);
            end
            for c = 1:3, h(c) = plot(ax, NaN, NaN, '-', 'Color', cl{c}, 'LineWidth', 1.6); end
            if pnl == 2
                lg = legend(ax, [h hl], [nm cellstr(compose('%g–%g° N/S', [o.LatEdges(1:end-1); o.LatEdges(2:end)]'))'], ...
                    'Box', 'off');
                lg.Layout.Tile = 'east';
            end
        else
            legend(ax, h, nm, 'Location', 'best', 'Box', 'off');
        end
    end
    if o.Fold
        title(tl, sprintf('headline set, %d vapour groups × %d latitude bands, hemispheres pooled (N ≥ %d)', nv, nl, o.MinN), 'FontSize', 11);
        file = fullfile(o.OutDir, 'sigma_by_vapor_lat_folded.pdf');
    else
        title(tl, sprintf('headline set, %d vapour groups × %d latitude bands (N ≥ %d); thick = reference band', nv, nl, o.MinN), 'FontSize', 11);
        file = fullfile(o.OutDir, 'sigma_by_vapor_lat.pdf');
    end
    exportgraphics(fh, file, 'ContentType', 'vector');  fprintf('wrote %s\n', file);
    R = struct('vapEdges', q, 'latEdges', o.LatEdges, 'median', med, 'N', n, 'sigma', sig, ...
               'band', band, 'shift', shift, 'file', file);
end

function sg = tw(A, M, B)
% Three-way sigma from the pairwise difference variances (uncorrelated errors).
    ok = isfinite(A) & isfinite(M) & isfinite(B);
    vAM = var(A(ok) - M(ok));  vAB = var(A(ok) - B(ok));  vMB = var(M(ok) - B(ok));
    sg = sqrt(max([vAM + vAB - vMB, vAM + vMB - vAB, vAB + vMB - vAM] / 2, 0));
end
