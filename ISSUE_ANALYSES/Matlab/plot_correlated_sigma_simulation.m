function fh = plot_correlated_sigma_simulation(R, varargin)
% PLOT_CORRELATED_SIGMA_SIMULATION  Figure for one CORRELATED_SIGMA_SIMULATION run.
%
%   fh = PLOT_CORRELATED_SIGMA_SIMULATION(R) draws the result of
%   CORRELATED_SIGMA_SIMULATION and returns the figure handle. R is that
%   function's struct array; a char/string is taken as the path of a saved .mat
%   cache and loaded.
%
%   Three panels, left to right:
%
%     (a) Recovered sigma against the swept quantity, one line per instrument,
%         with error bars at the bootstrap confidence interval and the
%         large-N expectation as a dashed line. In experiments 1 and 2 that
%         expectation is the input sigma itself, since the estimator is
%         unbiased when the errors are uncorrelated; in experiment 3 it is the
%         biased limit sigma_A(sigma_A - r sigma_M) etc. The error bars are
%         very small at N = 100,000 -- that is the observation, not a drawing
%         defect, and panels (b) and (c) resolve it.
%
%     (b) The uncertainty itself: the bootstrap standard deviation of each
%         recovered sigma (solid) against the empirical standard deviation of
%         the same sigma over independent realizations (dashed). The empirical
%         spread is the estimator's true sampling uncertainty, so these two
%         curves coincide exactly when the bootstrap is honest.
%
%     (c) Their ratio, bootstrap / empirical, with unity marked. Above 1 the
%         bootstrap overstates the uncertainty; below 1 it understates it --
%         which is the question Task #2 asks of the manuscript's
%         "width <= 0.002 degC" intervals.
%
%   Name/Value options:
%
%     'Save'      true    write a PNG
%     'OutDir'    ''      [] -> ISSUE_ANALYSES/correlated_uncertainties/, beside
%                         this issue's README (its PNGs are committed; only .mat
%                         outputs go to Dropbox)
%     'FileName'  ''      [] -> correlated_sigma_<name>.png
%     'Resolution' 300    PNG dots per inch
%     'FigureSize' [1500 480]  figure size in pixels
%     'Instruments' {'AMSR-E','MODIS','buoy'}
%
%   Example:
%       R  = correlated_sigma_simulation(1);
%       fh = plot_correlated_sigma_simulation(R);
%
%   See also CORRELATED_SIGMA_SIMULATION, THREE_WAY_SIGMA.

    p = inputParser;
    p.addRequired( 'R');
    p.addParameter('Save',        true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',      '',    @(x) ischar(x) || isstring(x));
    p.addParameter('FileName',    '',    @(x) ischar(x) || isstring(x));
    p.addParameter('Resolution',  300,   @(x) isscalar(x) && x > 0);
    p.addParameter('FigureSize',  [1500 480], @(x) isnumeric(x) && numel(x) == 2);
    p.addParameter('Instruments', {'AMSR-E','MODIS','buoy'}, @iscell);
    p.parse(R, varargin{:});
    o = p.Results;

    if ischar(R) || isstring(R)
        S = load(char(R), 'R');
        R = S.R;
    end

    inst = o.Instruments;
    col  = [0.000 0.447 0.741;    % AMSR-E
            0.850 0.325 0.098;    % MODIS
            0.466 0.674 0.188];   % buoy
    mrk  = {'o', 's', '^'};

    x      = [R.x];
    xLab   = R(1).xLabel;
    expNo  = R(1).experiment;
    sTrue  = vertcat(R.sigmaTrue);          % nCases x 3
    sMean  = vertcat(R.sigmaMean);
    sEmp   = vertcat(R.sigmaEmpSD);
    sAsym  = vertcat(R.sigmaAsym);
    nNeg   = vertcat(R.nNegative);

    hasBoot = R(1).nBootReal > 0;
    if hasBoot
        sBoot = vertcat(R.bootSDMean);
        bLo   = cell2mat(arrayfun(@(s) mean(s.bootLo, 1), R, 'UniformOutput', false)');
        bHi   = cell2mat(arrayfun(@(s) mean(s.bootHi, 1), R, 'UniformOutput', false)');
    end

    fh = figure('Color', 'w', 'Position', [80 80 o.FigureSize(1) o.FigureSize(2)]);
    tl = tiledlayout(fh, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');

    % ---- (a) recovered sigma with bootstrap error bars ---------------------
    ax1 = nexttile(tl); hold(ax1, 'on'); box(ax1, 'on'); grid(ax1, 'on');
    h = gobjects(1, 3);
    for i = 1:3
        plot(ax1, x, sAsym(:,i), '--', 'Color', [col(i,:) 0.55], 'LineWidth', 1.2, ...
             'HandleVisibility', 'off');
        if hasBoot
            h(i) = errorbar(ax1, x, sMean(:,i), sMean(:,i) - bLo(:,i), ...
                            bHi(:,i) - sMean(:,i), '-', 'Color', col(i,:), ...
                            'Marker', mrk{i}, 'MarkerSize', 5, ...
                            'MarkerFaceColor', col(i,:), 'LineWidth', 1.4, ...
                            'CapSize', 6);
        else
            h(i) = plot(ax1, x, sMean(:,i), '-', 'Color', col(i,:), ...
                        'Marker', mrk{i}, 'MarkerSize', 5, ...
                        'MarkerFaceColor', col(i,:), 'LineWidth', 1.4);
        end
    end
    if any(sMean(:) < 0) || any(sAsym(:) < 0)
        yline(ax1, 0, 'k:', 'LineWidth', 1);
    end
    xlabel(ax1, xLab);
    ylabel(ax1, 'recovered \sigma (\circC)');
    title(ax1, '(a) recovered \sigma, bootstrap error bars');
    legend(ax1, h, inst, 'Location', 'best', 'Box', 'off');

    % ---- (b) bootstrap vs empirical uncertainty ----------------------------
    ax2 = nexttile(tl); hold(ax2, 'on'); box(ax2, 'on'); grid(ax2, 'on');
    hb = gobjects(1, 3);
    for i = 1:3
        if hasBoot
            hb(i) = plot(ax2, x, sBoot(:,i), '-', 'Color', col(i,:), ...
                         'Marker', mrk{i}, 'MarkerSize', 5, ...
                         'MarkerFaceColor', col(i,:), 'LineWidth', 1.4);
        end
        plot(ax2, x, sEmp(:,i), '--', 'Color', col(i,:), 'Marker', mrk{i}, ...
             'MarkerSize', 5, 'LineWidth', 1.4, 'HandleVisibility', 'off');
    end
    set(ax2, 'YScale', 'log');
    xlabel(ax2, xLab);
    ylabel(ax2, 'std of the recovered \sigma (\circC)');
    % Title kept short: a longer one runs into the axis exponent label (x10^-3).
    title(ax2, '(b) uncertainty on \sigma');
    if hasBoot
        % Two black dummy lines carry the solid/dashed key, so the panel needs no
        % legend text in its title.
        hk = [plot(ax2, NaN, NaN, '-',  'Color', 'k', 'LineWidth', 1.4), ...
              plot(ax2, NaN, NaN, '--', 'Color', 'k', 'LineWidth', 1.4)];
        legend(ax2, [hb hk], [inst, {'bootstrap', 'realizations'}], ...
               'Location', 'best', 'Box', 'off', 'NumColumns', 2);
    end

    % ---- (c) ratio ---------------------------------------------------------
    ax3 = nexttile(tl); hold(ax3, 'on'); box(ax3, 'on'); grid(ax3, 'on');
    if hasBoot
        for i = 1:3
            plot(ax3, x, sBoot(:,i) ./ sEmp(:,i), '-', 'Color', col(i,:), ...
                 'Marker', mrk{i}, 'MarkerSize', 5, 'MarkerFaceColor', col(i,:), ...
                 'LineWidth', 1.4);
        end
        yline(ax3, 1, 'k-', 'LineWidth', 1.2, 'HandleVisibility', 'off');
        legend(ax3, inst, 'Location', 'best', 'Box', 'off');
    else
        text(ax3, 0.5, 0.5, 'no bootstrap in this run', 'Units', 'normalized', ...
             'HorizontalAlignment', 'center');
    end
    xlabel(ax3, xLab);
    ylabel(ax3, 'bootstrap SD / empirical SD');
    title(ax3, '(c) is the bootstrap honest?');

    % ---- super-title -------------------------------------------------------
    expTitle = { 'Experiment 1 — no correlation, AMSR-E error increasing', ...
                 'Experiment 2 — no correlation, AMSR-E and MODIS errors increasing', ...
                 'Experiment 3 — as Experiment 2, true SST sampled from real buoys', ...
                 'Experiment 4 — AMSR-E/MODIS error correlation increasing' };
    sub = sprintf(['N = %s triples per realization,  %d realizations per case ' ...
                   '(%d bootstrapped, B = %d),  %d cases'], ...
                  addComma(R(1).N), R(1).nReal, R(1).nBootReal, R(1).nBoot, numel(R));
    if any(nNeg(:) > 0)
        sub = sprintf('%s\nnegative recovered variance in some realizations — plotted as sign(\\sigma^2)\\surd|\\sigma^2|', sub);
    end
    title(tl, expTitle{expNo}, 'FontWeight', 'bold');
    subtitle(tl, sub);

    % ---- save --------------------------------------------------------------
    if logical(o.Save)
        outDir = char(o.OutDir);
        if isempty(outDir)
            here   = fileparts(mfilename('fullpath'));       % .../ISSUE_ANALYSES/Matlab
            outDir = fullfile(here, '..', 'correlated_uncertainties');
        end
        if ~exist(outDir, 'dir')
            mkdir(outDir);
        end
        fname = char(o.FileName);
        if isempty(fname)
            fname = sprintf('correlated_sigma_%s.png', R(1).name);
        end
        outFile = fullfile(outDir, fname);
        exportgraphics(fh, outFile, 'Resolution', o.Resolution);
        fprintf('plot_correlated_sigma_simulation: wrote %s\n', outFile);
    end

    % ---- console summary ---------------------------------------------------
    fprintf('\n%s\n', expTitle{expNo});
    fprintf('%-8s %-22s %-24s %-24s %s\n', 'case', 'sigma_true', ...
            'sigma_hat (mean)', 'empirical SD', 'boot SD / emp SD');
    for k = 1:numel(R)
        if hasBoot
            ratio = sprintf('%.3f %.3f %.3f', sBoot(k,:) ./ sEmp(k,:));
        else
            ratio = '-';
        end
        fprintf('%-8d %6.3f %6.3f %6.3f  %7.4f %7.4f %7.4f  %8.5f %8.5f %8.5f  %s\n', ...
                k, sTrue(k,:), sMean(k,:), sEmp(k,:), ratio);
    end
    fprintf('\n');
end

% ---------------------------------------------------------------------------

function s = addComma(n)
% Thousands separators, so the caption reads 100,000 rather than 100000.
    s = regexprep(sprintf('%d', round(n)), '\d{1,3}(?=(\d{3})+$)', '$0,');
end
