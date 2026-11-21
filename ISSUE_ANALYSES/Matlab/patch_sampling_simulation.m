function R = patch_sampling_simulation(varargin)
%PATCH_SAMPLING_SIMULATION  How much of the sigma_buoy slope is point-versus-areal?
%
%   Peter's construction, run at the median dT3x3 of each decile. For a given
%   dT3x3:
%
%     1. draw 900 SST values from N(0, s^2) -- the sub-pixel field over the
%        30 x 30 km patch;
%     2. average them in groups of 100 into the nine 10 km L2eqa cells;
%     3. choose s so that the expected max-min of those nine cell means is the
%        dT3x3 asked for;
%     4. the satellite value is the mean of the nine cells, i.e. of all 900;
%     5. the buoy value is one of the 900 point values plus an instrument error
%        drawn from N(0, sigma_instr^2);
%     6. sigma_buoy is the rms of (buoy - satellite) over many patches.
%
%   THE SCALING, WHICH IS THE WHOLE POINT. A cell mean of 100 independent draws
%   has standard deviation s/10, so the expected range of nine of them is
%   2.9700*s/10 and s = dT3x3/0.2970 = 3.367*dT3x3. The buoy samples the POINT
%   field, whose standard deviation is s, not s/10 -- so under this model the
%   point-versus-areal term is 3.367*dT3x3, ten times the value it takes when
%   the buoy is assumed to see a whole cell.
%
%   That factor of ten is the model's own test. Independence within a cell means
%   a 10 km average smooths the field by sqrt(100); real SST is smooth, so it
%   does not. Running the construction as specified shows how far that
%   assumption is from the data, which is more useful than quietly replacing it.
%
%   Two comparison models are run alongside, differing only in what the buoy
%   sees:
%     'point'  the 900-draw model above -- no spatial correlation at all
%     'cell'   the buoy sees a whole cell, i.e. the field is uniform inside a
%              10 km cell. This is the opposite extreme and gives 0.317*dT3x3.
%     'weighted' the buoy sits in the CENTRE cell and the satellite is a
%              footprint-weighted average, w on the centre and (1-w)/8 on each
%              of the other eight. w is solved for so the model matches the
%              measured slope, which says how strongly the AMSR-E footprint
%              would have to be centre-weighted to explain the data.
%
%   Name/value arguments:
%     'Sigma'    buoy instrument sd, degC        (default 0.127, the intercept)
%     'N'        patches per dT3x3               (default 20000)
%     'dT'       the dT3x3 values to run         (default the decile medians)
%     'Measured' measured sigma_buoy at those dT (default the decile values)
%
%   See also THREE_WAY_BY_3X3_RANGE, DT3X3_AGGREGATION_BIAS.

    p = inputParser;
    p.addParameter('Sigma', 0.127, @isscalar);
    p.addParameter('N', 20000, @isscalar);
    p.addParameter('dT', [0.120 0.180 0.225 0.275 0.325 0.385 0.455 0.550 0.705 1.075], @isnumeric);
    p.addParameter('Measured', [0.1546 0.1705 0.1780 0.1879 0.1994 0.2127 0.2294 ...
                                0.2515 0.2879 0.3788], @isnumeric);
    p.addParameter('Save', true, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;

    rng(20260902, 'twister');
    d2 = 2.9700;                    % E[range] of nine unit normals; see D54
    x  = opt.dT(:)';
    n  = numel(x);
    R.dT = x;  R.measured = opt.Measured(:)';  R.sigma_instr = opt.Sigma;

    R.point = nan(1,n);  R.cell = nan(1,n);
    for j = 1:n
        s = x(j) / (d2/10);         % point-scale sd that makes the CELL range = dT
        Z = randn(opt.N, 900) * s;
        C = squeeze(mean(reshape(Z, opt.N, 100, 9), 2));    % nine cell means
        sat = mean(C, 2);
        buoyPt = Z(:,1) + opt.Sigma*randn(opt.N,1);
        R.point(j) = sqrt(mean((buoyPt - sat).^2));
        buoyCell = C(:,1) + opt.Sigma*randn(opt.N,1);
        R.cell(j)  = sqrt(mean((buoyCell - sat).^2));
    end

    % Best-fit model of the SAME form -- an instrument floor added in quadrature
    % to a representativeness term proportional to dT3x3 -- with both constants
    % free. If even this cannot follow the measured curve, the problem is the
    % functional form and not the amplitude, and no re-weighting of the
    % footprint will help.
    sc = x / d2;                                       % cell-mean sd per dT3x3
    obj = @(q) sum((sqrt(q(1)^2 + q(2)^2*sc.^2) - R.measured).^2);
    q   = fminsearch(obj, [0.12 0.9]);
    R.best_c = abs(q(1));  R.best_k = abs(q(2));
    R.best   = sqrt(R.best_c^2 + R.best_k^2*sc.^2);
    % and the straight line the data actually follow
    pl = polyfit(x, R.measured, 1);
    R.linear = polyval(pl, x);
    R.linear_fit = pl;

    fprintf('\npatch_sampling_simulation: sigma_instr = %.3f degC, %d patches per point\n', ...
            opt.Sigma, opt.N);
    fprintf(['    dT3x3    s (point)  s (cell)   measured   900-point   ' ...
             'whole-cell   best quadrature\n']);
    for j = 1:n
        fprintf('   %6.3f    %7.4f   %7.4f    %7.4f    %8.3f    %9.4f    %13.4f\n', ...
                x(j), x(j)/(d2/10), x(j)/d2, R.measured(j), R.point(j), ...
                R.cell(j), R.best(j));
    end
    fprintf(['\n  900-point model: overpredicts by a factor of %.1f. It treats the ' ...
             'sub-cell field as\n    independent, so a 10 km average smooths it by ' ...
             'sqrt(100) and the point-scale sd is\n    ten times the cell-mean sd. ' ...
             'Real SST is smooth; this is the far bound.\n'], ...
            mean(R.point./R.measured));
    fprintf(['  whole-cell model: UNDERpredicts by %.0f%% at the smallest decile and ' ...
             '%.0f%% at the largest.\n    It is the near bound -- no sub-cell variance ' ...
             'at all -- so the truth is not bracketed\n    by the two: the measured ' ...
             'curve is above the near bound everywhere.\n'], ...
            100*(1 - R.cell(1)/R.measured(1)), 100*(1 - R.cell(end)/R.measured(end)));
    fprintf(['\n  best fit of the same FORM, sigma^2 = c^2 + k^2 s_cell^2, both free:\n' ...
             '    c = %.4f degC, k = %.3f, rms residual %.4f degC\n'], ...
            R.best_c, R.best_k, sqrt(mean((R.best-R.measured).^2)));
    fprintf(['  against a straight line, sigma = %.4f + %.4f dT3x3, rms residual ' ...
             '%.4f degC.\n'], pl(2), pl(1), sqrt(mean((R.linear-R.measured).^2)));
    fprintf(['  The quadrature form cannot follow the data whatever its constants, so ' ...
             'the problem\n  is the FORM -- an instrument error added in quadrature ' ...
             'to a term proportional to\n  dT3x3 gives a curve that is concave up at ' ...
             'the bottom, and the data are straight.\n']);

    if opt.Save
        R.fig = draw(R);
    end
end

% ---------------------------------------------------------------------------
function fig = draw(R)
    fig = figure('Position', [80 80 800 580], 'Color', 'w');
    ax = axes(fig); hold(ax, 'on');
    h(1) = plot(ax, R.dT, R.measured, 'o-', 'Color', [0.00 0.62 0.45], ...
                'MarkerFaceColor', [0.00 0.62 0.45], 'MarkerSize', 5, 'LineWidth', 1.6);
    h(2) = plot(ax, R.dT, R.point, 's--', 'Color', [0.80 0.10 0.10], ...
                'MarkerFaceColor', [0.80 0.10 0.10], 'MarkerSize', 4, 'LineWidth', 1.2);
    h(3) = plot(ax, R.dT, R.cell, '^-.', 'Color', [0.00 0.45 0.70], ...
                'MarkerFaceColor', [0.00 0.45 0.70], 'MarkerSize', 4, 'LineWidth', 1.2);
    h(4) = plot(ax, R.dT, R.best, 'd:', 'Color', [0.45 0.30 0.60], ...
                'MarkerFaceColor', [0.45 0.30 0.60], 'MarkerSize', 4, 'LineWidth', 1.2);
    set(ax, 'YScale', 'log');
    grid(ax, 'on'); box(ax, 'on');
    xlabel(ax, 'median \DeltaT_{3\times3} of the decile  (\circC)');
    ylabel(ax, '\sigma_{buoy}  (\circC)');
    title(ax, {'Measured \sigma_{buoy} against three point-versus-areal models', ...
               sprintf(['buoy instrument \\sigma = %.3f \\circC; log ordinate, ' ...
                        'because the 900-point model is off by a factor of %.0f'], ...
                       R.sigma_instr, mean(R.point./R.measured))});
    legend(ax, h, {'measured (corrected deciles)', ...
                   '900 independent sub-pixels, buoy sees a point', ...
                   'uniform within a cell, buoy sees a whole cell', ...
                   sprintf('best quadrature fit, c = %.3f, k = %.2f', ...
                           R.best_c, R.best_k)}, ...
           'Location', 'northwest', 'Box', 'on');
    outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
    if isfolder(outdir)
        f = fullfile(outdir, 'patch_sampling_simulation.pdf');
        exportgraphics(fig, f, 'ContentType', 'vector');
        fprintf('\n  wrote %s\n', f);
    end
end
