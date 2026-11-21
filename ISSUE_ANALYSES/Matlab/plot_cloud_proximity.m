function T = plot_cloud_proximity(varargin)
% PLOT_CLOUD_PROXIMITY  Figure fig:cloud_proximity -- sigma vs 3x3 invalid-cell count.
%
%   T = PLOT_CLOUD_PROXIMITY(Name, Value) reads the cloudbin table (the cascade
%   without stage 2, carrying n3x3_nan = 0..8), applies the iterative 3-sigma clip
%   of A-M, solves the three-way sigmas in each n3x3_nan bin, and plots them beside
%   the bin counts (log scale). Returns and prints the table.
%
%   'ClipMode' says where the clip is applied:
%     'perbin' (default)  separately within each bin -- bin 0 then reproduces the
%                         filtered table and the headline sigmas exactly.
%     'pooled'            once, on all bins together.
%     'onepass'           Arup's method (ISSUE_ANALYSES/Figure_8): a SINGLE pass,
%                         |A-M - mean| < 3*std (population std) over all rows,
%                         bins 0-9 pooled, no iteration. Reproduces the published
%                         Figure 8 on v2. Not part of 'both'; drawn as
%                         cloud_proximity_onepass so it never overwrites the figure.
%   The published figure does not say which it used; both are printed when
%   'ClipMode' is 'both' (the figure is drawn from 'perbin').
%
%   Rows with n3x3_nan = 9 (the centre cell of l2eqa_modis_3x3 invalid although the
%   convolved MODIS value is valid) are counted and solved in the table but not drawn.
%
%   Options: 'Generation' (default 'lonfix'), 'ClipMode', 'OutDir', 'Format'.

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('ClipMode', 'both', @(s) any(strcmpi(s, {'perbin', 'pooled', 'onepass', 'both'})));
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures'), @ischar);
    p.addParameter('Format', 'pdf', @ischar);
    p.addParameter('Bootstrap', 200, @isscalar);   % LOG P787: whole-orbit bootstrap SD per bin, 0 = none
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));

    D = read_matchup_table(G.derived('cloudbin'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan', 'orbit_number'});
    A = D.l2eqa_amsre_sst;  M = D.conv_modis_sst_cs;  B = D.buoy_sst;  nn = double(D.n3x3_nan);
    orb = double(D.orbit_number);
    clear D
    modes = {'perbin', 'pooled'};
    if ~strcmpi(o.ClipMode, 'both'), modes = {lower(o.ClipMode)}; end
    T = table((0:9)', 'VariableNames', {'n3x3_nan'});
    T.N_preclip = accumarray(nn + 1, 1, [10 1]);
    for mo = modes
        if strcmp(mo{1}, 'pooled'), keepAll = iterative_clip(A - M, 3); end
        if strcmp(mo{1}, 'onepass')
            d = A - M;  keepAll = abs(d - mean(d, 'omitnan')) < 3 * std(d, 1, 'omitnan');
        end
        N = zeros(10, 1);  S = nan(10, 3);  E = zeros(10, 3);
        for b = 0:9
            k = nn == b;
            if strcmp(mo{1}, 'perbin')
                kk = false(size(k));  kk(k) = iterative_clip(A(k) - M(k), 3);  k = kk;
            else
                k = k & keepAll;
            end
            if nnz(k) < 3, continue, end
            sig = three_way_sigma(A(k), M(k), B(k));
            N(b+1) = nnz(k);  S(b+1, :) = [sig.A sig.M sig.B];
            if o.Bootstrap > 0 && strcmp(mo{1}, modes{1})
                E(b+1, :) = cluster_bootstrap_sigma(A(k), M(k), B(k), orb(k), o.Bootstrap);
            end
        end
        T.(['N_' mo{1}]) = N;  T.(['sigma_' mo{1}]) = S;  T.(['sd_' mo{1}]) = E;
    end
    disp(T)

    S = T.(['sigma_' modes{1}])(1:9, :);  N = T.(['N_' modes{1}])(1:9);  E = T.(['sd_' modes{1}])(1:9, :);
    f = figure('Visible', 'off', 'Position', [50 50 1150 480]);   % LOG P669: manuscript size and type, about 8 pt printed (Peter, P35 of session 213efd0e)
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
    ax = nexttile(tl); hold(ax, 'on'); grid(ax, 'on');
    c = [0.29 0.59 0.89; 0.95 0.6 0.2; 0.4 0.68 0.33];  mk = 'os^';
    for j = 1:3
        errorbar(ax, 0:8, S(:, j), E(:, j), ['-' mk(j)], 'Color', c(j,:), 'MarkerFaceColor', c(j,:), ...
            'LineWidth', 1.5, 'MarkerSize', 5, 'CapSize', 3);   % +-1 orbit-bootstrap SD (sampling only; Peter, LOG P787)
    end
    legend(ax, 'σ̂ AMSR-E', 'σ̂ MODIS', 'σ̂ Buoy', 'Location', 'northoutside', 'Orientation', 'horizontal');   % was northwest, over the AMSR-E line at the larger type (LOG P669)
    xlabel(ax, {'NaN count in 3x3 MODIS neighbourhood', '(0 = all nine cells valid, 8 = only centre valid)'});   % two lines at the larger type, P669
    ylabel(ax, 'Three-way error σ̂ (°C)');
    title(ax, 'Three-way σ̂ vs cloud proximity (3\sigma-clipped)');  xticks(ax, 0:8);
    ax = nexttile(tl);
    bar(ax, 0:8, N, 'FaceColor', [0.33 0.51 0.7], 'BaseValue', 1); set(ax, 'YScale', 'log'); grid(ax, 'on');
    ylim(ax, [10^floor(log10(min(N))) 10^ceil(log10(max(N)))]);  xticks(ax, 0:8);
    xlabel(ax, 'NaN count in 3x3 MODIS neighbourhood'); ylabel(ax, 'Number of matchups');
    title(ax, 'Sample size by 3x3 NaN count');
    fname = 'cloud_proximity';  if strcmp(modes{1}, 'onepass'), fname = 'cloud_proximity_onepass'; end
    fontsize(f, 15, 'points');
    save_figure(f, o.OutDir, fname, o.Format);
end
