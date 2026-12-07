function R = modis_buoy_by_vapor_clw(varargin)
%MODIS_BUOY_BY_VAPOR_CLW  MODIS - buoy (and AMSR-E - buoy) against vapour and cloud liquid water (Task #79).
%
%   R = MODIS_BUOY_BY_VAPOR_CLW() reads the ten source files of matchup_source('pcmask1c'), every row
%   whatever its cascade_stage, and for
%     M - B : conv_modis_sst_cs - buoy_sst, rows with both (the cool-skin-corrected convolved MODIS,
%             the M of every three-way solution)
%     A - B : L2eqa_AMSR_E_SST - buoy_sst, rows with both (uncorrected AMSR-E; as AMSRE_BUOY_BY_VAPOR_CLW)
%   computes mean and sd of the difference
%     1. in ten equal-count groups of l2eqa_amsre_water_vapor (edges from the A - B rows, used for both);
%     2. per stored value of l2eqa_amsre_cloud_liquid_water (0.01 mm steps), values with N >= MinN.
%   Vapour and cloud water are AMSR-E fields, so M - B rows without them drop out of that panel only.
%   Figure modis_buoy_by_vapor_clw.pdf in ISSUE_ANALYSES/amsre_water_vapour/.

    p = inputParser;
    p.addParameter('OutDir', fullfile(fileparts(mfilename('fullpath')), '..', 'amsre_water_vapour'));
    p.addParameter('MinN', 1000);
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    cols = {'L2eqa_AMSR_E_SST', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_amsre_water_vapor', ...
            'l2eqa_amsre_cloud_liquid_water', 'cascade_stage'};
    A = [];  M = [];  B = [];  V = [];  C = [];  H = [];
    for y = 2002:2011
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        k = ~isnan(T.buoy_sst) & (~isnan(T.L2eqa_AMSR_E_SST) | ~isnan(T.conv_modis_sst_cs));
        A = [A; double(T.L2eqa_AMSR_E_SST(k))];                  %#ok<AGROW>
        M = [M; double(T.conv_modis_sst_cs(k))];                 %#ok<AGROW>
        B = [B; double(T.buoy_sst(k))];                          %#ok<AGROW>
        V = [V; double(T.l2eqa_amsre_water_vapor(k))];           %#ok<AGROW>
        C = [C; double(T.l2eqa_amsre_cloud_liquid_water(k))];    %#ok<AGROW>
        H = [H; T.cascade_stage(k) == 8];                        %#ok<AGROW>
        fprintf('%d read\n', y);
    end
    H = logical(H);
    D = {A - B, M - B};  nm = {'A - B', 'M - B'};
    for i = 1:2
        d = D{i};  f = isfinite(d);
        fprintf('%s: %d rows (headline %d); vapour finite on %d, cloud water on %d; mean %+.3f sd %.3f K\n', ...
            nm{i}, nnz(f), nnz(f & H), nnz(f & isfinite(V)), nnz(f & isfinite(C)), mean(d(f)), std(d(f)));
    end
    fprintf('rows with all three SSTs: %d\n', nnz(isfinite(A) & isfinite(M) & isfinite(B)));

    % 1. ten vapour groups, edges from the A - B rows
    fa = isfinite(D{1}) & isfinite(V);
    e = prctile(V(fa), 0:10:100);  e(end) = e(end) + eps(e(end));
    g = discretize(V, e);
    Rv = table((1:10)', zeros(10, 1), zeros(10, 1), zeros(10, 1), zeros(10, 4), zeros(10, 4), ...
        'VariableNames', {'group', 'vapLo', 'vapHi', 'vapMed', 'N_AB_MB', 'mean_sd_AB_MB'});
    for b = 1:10
        s = g == b;
        Rv.vapLo(b) = min(V(s));  Rv.vapHi(b) = max(V(s));  Rv.vapMed(b) = median(V(s));
        for i = 1:2
            j = s & isfinite(D{i});
            Rv.N_AB_MB(b, i) = nnz(j);
            Rv.mean_sd_AB_MB(b, 2*i-1:2*i) = [mean(D{i}(j)), std(D{i}(j))];
        end
    end
    Rv.N_AB_MB = Rv.N_AB_MB(:, 1:2);
    fprintf('\nby vapour group (mm): N(A-B) N(M-B) | mean sd A-B | mean sd M-B\n');
    for b = 1:10
        fprintf('%5.1f-%5.1f %9d %9d | %+.3f %.3f | %+.3f %.3f\n', Rv.vapLo(b), Rv.vapHi(b), Rv.N_AB_MB(b, :), ...
            Rv.mean_sd_AB_MB(b, :));
    end

    % 2. per stored cloud-water value
    Cr = round(C * 100) / 100;
    u = unique(Cr(isfinite(Cr)));
    Rc = table(u, zeros(numel(u), 2), nan(numel(u), 4), 'VariableNames', {'clw', 'N_AB_MB', 'mean_sd_AB_MB'});
    for v = 1:numel(u)
        s = Cr == u(v);
        for i = 1:2
            j = s & isfinite(D{i});
            Rc.N_AB_MB(v, i) = nnz(j);
            if nnz(j) >= o.MinN, Rc.mean_sd_AB_MB(v, 2*i-1:2*i) = [mean(D{i}(j)), std(D{i}(j))]; end
        end
    end
    fprintf('\nby stored cloud-water value (mm), N >= %d: N(A-B) N(M-B) | mean sd A-B | mean sd M-B\n', o.MinN);
    for v = 1:numel(u)
        fprintf('%6.2f %10d %10d | %+.3f %.3f | %+.3f %.3f\n', u(v), Rc.N_AB_MB(v, :), Rc.mean_sd_AB_MB(v, :));
    end

    % figure: (a) vapour, (b) cloud water per value, (c) cloud-water counts
    fh = figure('Color', 'w', 'Position', [80 80 1100 640], 'Visible', 'off');
    tl = tiledlayout(fh, 3, 2, 'TileSpacing', 'compact');
    st = {'-o', '--s'};  cl = {[0.00 0.45 0.74], [0.85 0.33 0.10]};
    lg = {'AMSR-E − buoy', 'MODIS − buoy'};
    ax = nexttile(tl, 1, [3 1]);  hold(ax, 'on');  h = gobjects(1, 2);
    for i = 1:2
        h(i) = errorbar(ax, Rv.vapMed + (i - 1.5) * 0.3, Rv.mean_sd_AB_MB(:, 2*i-1), Rv.mean_sd_AB_MB(:, 2*i), ...
            st{i}, 'Color', cl{i}, 'MarkerFaceColor', cl{i}, 'LineWidth', 1.4, 'MarkerSize', 5, 'CapSize', 4);
    end
    yline(ax, 0, ':k');  grid(ax, 'on');  box(ax, 'on');
    xlabel(ax, 'AMSR-E water vapour, group median  [mm]');  ylabel(ax, 'satellite − buoy: mean ± sd  [K]');
    legend(ax, h, lg, 'Location', 'best', 'Box', 'off');
    title(ax, '(a) ten equal-count vapour groups, every row', 'FontWeight', 'normal');
    ax = nexttile(tl, 2, [2 1]);  hold(ax, 'on');
    for i = 1:2
        h(i) = errorbar(ax, u + (i - 1.5) * 0.002, Rc.mean_sd_AB_MB(:, 2*i-1), Rc.mean_sd_AB_MB(:, 2*i), ...
            st{i}, 'Color', cl{i}, 'MarkerFaceColor', cl{i}, 'LineWidth', 1.4, 'MarkerSize', 5, 'CapSize', 3);
    end
    yline(ax, 0, ':k');  grid(ax, 'on');  box(ax, 'on');  xl = xlim(ax);
    ylabel(ax, 'satellite − buoy: mean ± sd  [K]');
    legend(ax, h, lg, 'Location', 'best', 'Box', 'off');
    title(ax, sprintf('(b) per stored cloud-water value, N ≥ %d', o.MinN), 'FontWeight', 'normal');
    ax = nexttile(tl, 6);  hold(ax, 'on');
    bar(ax, u, Rc.N_AB_MB(:, 2), 1, 'FaceColor', cl{2}, 'EdgeColor', 'none');
    set(ax, 'YScale', 'log');  grid(ax, 'on');  box(ax, 'on');  xlim(ax, xl);  yline(ax, o.MinN, ':k');
    xlabel(ax, 'AMSR-E cloud liquid water, stored value  [mm]');  ylabel(ax, 'M − B rows');
    title(ax, '(c) MODIS − buoy rows per value', 'FontWeight', 'normal');
    file = fullfile(o.OutDir, 'modis_buoy_by_vapor_clw.pdf');
    exportgraphics(fh, file, 'ContentType', 'vector');  fprintf('wrote %s\n', file);
    R = struct('vapor', Rv, 'clw', Rc, 'file', file);
end
