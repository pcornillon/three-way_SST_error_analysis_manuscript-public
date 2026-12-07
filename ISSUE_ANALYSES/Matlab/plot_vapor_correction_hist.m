function R = plot_vapor_correction_hist(varargin)
%PLOT_VAPOR_CORRECTION_HIST  Histogram of the Gentemann (2014) low-vapour correction (Task #75).
%
%   R = PLOT_VAPOR_CORRECTION_HIST() reads l2eqa_amsre_vapor_correction, cascade_stage,
%   l2eqa_amsre_water_vapor, buoy_lat and L2eqa_AMSR_E_SST from the ten per-year matchup files of
%   matchup_source('pcmask1c') and histograms the correction (K, to be ADDED to
%   L2eqa_AMSR_E_SST) for (a) the current headline set (cascade_stage == 8, selected with the
%   UNcorrected AMSR-E SST) and (b) every row with an AMSR-E SST (all of which have a
%   correction; the correction also exists where the SST is masked, and those rows are left out). Prints N, the share
%   non-zero, mean, sd, percentiles, and the non-zero share and mean by 10-degree latitude band
%   of the headline set. Writes the figure to ISSUE_ANALYSES/amsre_water_vapour/.

    p = inputParser;
    p.addParameter('Years', 2002:2011);
    p.addParameter('OutFig', fullfile(fileparts(mfilename('fullpath')), '..', 'amsre_water_vapour', ...
        'vapor_correction_hist.pdf'));
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    cols = {'l2eqa_amsre_vapor_correction', 'cascade_stage', 'l2eqa_amsre_water_vapor', 'buoy_lat', 'L2eqa_AMSR_E_SST'};
    C = [];  K = [];  W = [];  L = [];  A = [];
    for y = o.Years
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        C = [C; double(T.l2eqa_amsre_vapor_correction)];      %#ok<AGROW>
        K = [K; T.cascade_stage];                             %#ok<AGROW>
        W = [W; double(T.l2eqa_amsre_water_vapor)];           %#ok<AGROW>
        L = [L; double(T.buoy_lat)];                          %#ok<AGROW>
        A = [A; ~isnan(T.L2eqa_AMSR_E_SST)];                  %#ok<AGROW>
    end
    head = K == 8;
    sets = {head & ~isnan(C), A & ~isnan(C)};
    names = {'headline set (cascade stage 8)', 'all rows with an AMSR-E SST'};
    edges = -0.455:0.005:0.155;
    figure('Visible', 'off', 'Position', [100 100 900 380]);
    for k = 1:2
        c = C(sets{k});
        R(k).set = names{k};  R(k).N = numel(c);  R(k).nonzero = mean(c ~= 0);
        R(k).mean = mean(c);  R(k).sd = std(c);
        R(k).meanNonzero = mean(c(c ~= 0));
        R(k).prc = prctile(c, [0.1 1 5 50 95 99 99.9]);
        R(k).fracAbsGt01 = mean(abs(c) > 0.1);
        R(k).min = min(c);  R(k).max = max(c);
        fprintf('%s: N %d; non-zero %.2f %%; mean %.4f K (non-zero only %.4f); sd %.4f K; min %.3f max %.3f; |c|>0.1 K %.2f %%\n', ...
            names{k}, R(k).N, 100*R(k).nonzero, R(k).mean, R(k).meanNonzero, R(k).sd, R(k).min, R(k).max, 100*R(k).fracAbsGt01);
        fprintf('   percentiles 0.1 1 5 50 95 99 99.9: %s\n', sprintf('%.3f ', R(k).prc));
        subplot(1, 2, k);
        histogram(c, edges, 'FaceColor', [0.3 0.45 0.7], 'EdgeColor', 'none');
        set(gca, 'YScale', 'log');  xlim([-0.46 0.16]);  grid on;
        xlabel('vapour correction added to AMSR-E SST (K)');  ylabel('matchups per 0.005 K');
        title(sprintf('(%s) %s', char('a' + k - 1), names{k}), 'FontWeight', 'normal');
        text(0.03, 0.95, sprintf('N = %s\nnon-zero %.1f %%\nmean %.4f K', ...
            num2str(R(k).N), 100*R(k).nonzero, R(k).mean), 'Units', 'normalized', 'VerticalAlignment', 'top');
    end
    exportgraphics(gcf, o.OutFig, 'ContentType', 'vector');
    fprintf('wrote %s\n', o.OutFig);
    % headline set by 10-degree latitude band
    h = sets{1};
    for b = -70:10:60
        s = h & L >= b & L < b + 10;
        if ~any(s), continue; end
        fprintf('   lat %4d..%4d: N %8d  non-zero %5.1f %%  mean %.4f K  median vapour %.1f mm\n', ...
            b, b + 10, sum(s), 100*mean(C(s) ~= 0), mean(C(s)), median(W(s), 'omitnan'));
    end
end
