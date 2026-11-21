function T = plot_iter_sigma_sweep(varargin)
% PLOT_ITER_SIGMA_SWEEP  Figure fig:iter_clip -- three-way sigma vs clip threshold.
%
%   T = PLOT_ITER_SIGMA_SWEEP(Name, Value) applies the iterative n-sigma clip of
%   Section 6.4 (ITERATIVE_CLIP on A-M) to the pre-clip table at each threshold in
%   'Levels' (default 1.5:0.1:4), solves the three-way sigmas on the survivors, and
%   plots them. Returns and prints a table: level, iterations, N kept, sigma A M B.
%   The 3.0 row is the headline cascade, so it must equal the filtered table.
%
%   Options: 'Generation' (default 'lonfix'), 'Levels', 'OutDir', 'Format'.

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('Levels', 1.5:0.1:4, @isnumeric);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures'), @ischar);
    p.addParameter('Format', 'pdf', @ischar);
    p.addParameter('Bootstrap', 200, @isscalar);   % LOG P787: whole-orbit bootstrap SD per level, 0 = none
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));

    D = read_matchup_table(G.derived('preclip'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'orbit_number'});
    A = D.l2eqa_amsre_sst;  M = D.conv_modis_sst_cs;  B = D.buoy_sst;  orb = double(D.orbit_number);  clear D
    L = o.Levels(:);  n = numel(L);
    T = table(L, zeros(n,1), zeros(n,1), zeros(n,3), zeros(n,3), 'VariableNames', {'level','nIter','N','sigma','sd'});
    for i = 1:n
        [keep, T.nIter(i)] = iterative_clip(A - M, L(i));
        sig = three_way_sigma(A(keep), M(keep), B(keep));
        T.N(i) = nnz(keep);  T.sigma(i, :) = [sig.A sig.M sig.B];
        % sampling SD on the retained set; the clip itself is not redone in each resample
        if o.Bootstrap > 0, T.sd(i, :) = cluster_bootstrap_sigma(A(keep), M(keep), B(keep), orb(keep), o.Bootstrap); end
        fprintf('clip %.1f: %2d iter  N %9d  sigA %.4f  sigM %.4f  sigB %.4f  boot SD %.4f %.4f %.4f\n', ...
            L(i), T.nIter(i), T.N(i), T.sigma(i, :), T.sd(i, :));
    end

    f = figure('Visible', 'off', 'Position', [50 50 750 450]);   % LOG P669: manuscript size and type, about 8 pt printed (Peter, P35 of session 213efd0e)
    ax = axes(f); hold(ax, 'on'); grid(ax, 'on');
    c = [0.29 0.59 0.89; 0.95 0.6 0.2; 0.4 0.68 0.33];  mk = 'os^';
    for j = 1:3
        errorbar(ax, L, T.sigma(:, j), T.sd(:, j), ['-' mk(j)], 'Color', c(j,:), 'MarkerFaceColor', c(j,:), ...
            'LineWidth', 1.5, 'MarkerSize', 5, 'CapSize', 3);   % +-1 orbit-bootstrap SD (sampling only; Peter, LOG P787)
    end
    legend(ax, 'σ̂ AMSR-E', 'σ̂ MODIS', 'σ̂ Buoy', 'Location', 'southeast');   % LOG P874 (review B27): northwest hid the buoy points at clip 1.5-1.9
    xlabel(ax, 'Iterative sigma-clipping threshold'); ylabel(ax, 'Three-way error σ̂ (°C)');
    title(ax, 'Three-way errors vs iterative sigma-clipping threshold');
    fontsize(f, 13, 'points');
    save_figure(f, o.OutDir, 'iter_sigma_sweep', o.Format);
end
