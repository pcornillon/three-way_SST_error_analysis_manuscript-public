function R = amsre_buoy_by_vapor_clw(varargin)
%AMSRE_BUOY_BY_VAPOR_CLW  AMSR-E - buoy against vapour and cloud liquid water, every AMSR-E row (Task #79).
%
%   R = AMSRE_BUOY_BY_VAPOR_CLW() reads the ten source files of matchup_source('pcmask1c') -- every row
%   with an AMSR-E SST (L2eqa_AMSR_E_SST, uncorrected) and a buoy SST, whatever its cascade_stage -- and
%     1. histograms l2eqa_amsre_cloud_liquid_water by stored value (0.01 mm steps), for these rows and for
%        the headline set (cascade_stage 8), and prints the counts;
%     2. plots mean and sd of A - B in ten equal-count groups of l2eqa_amsre_water_vapor;
%     3. prints mean and sd of A - B for each stored cloud-water value (no plot: grouping undecided).
%   Rows without cloud water are counted and left out of 1 and 3 only. Figures to
%   ISSUE_ANALYSES/amsre_water_vapour/.

    p = inputParser;
    p.addParameter('OutDir', fullfile(fileparts(mfilename('fullpath')), '..', 'amsre_water_vapour'));
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    cols = {'L2eqa_AMSR_E_SST', 'buoy_sst', 'l2eqa_amsre_water_vapor', 'l2eqa_amsre_cloud_liquid_water', 'cascade_stage'};
    D = [];  V = [];  C = [];  H = [];
    for y = 2002:2011
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        k = ~isnan(T.L2eqa_AMSR_E_SST) & ~isnan(T.buoy_sst);
        D = [D; T.L2eqa_AMSR_E_SST(k) - T.buoy_sst(k)];            %#ok<AGROW>
        V = [V; double(T.l2eqa_amsre_water_vapor(k))];             %#ok<AGROW>
        C = [C; double(T.l2eqa_amsre_cloud_liquid_water(k))];      %#ok<AGROW>
        H = [H; T.cascade_stage(k) == 8];                          %#ok<AGROW>
    end
    H = logical(H);
    fprintf('rows with AMSR-E and buoy SST: %d; headline among them %d; cloud water missing %d (headline %d)\n', ...
        numel(D), sum(H), sum(isnan(C)), sum(H & isnan(C)));

    % 1. cloud-water histogram by stored value
    Cr = round(C * 100) / 100;
    u = unique(Cr(~isnan(Cr)));
    nAll = arrayfun(@(x) sum(Cr == x), u);  nHead = arrayfun(@(x) sum(Cr(H) == x), u);
    fprintf('\ncloud liquid water (mm): %d distinct values, min %.2f, max %.2f\n', numel(u), min(u), max(u));
    fprintf('   value      all rows   %%all   headline  %%head   mean A-B   sd A-B\n');
    for i = 1:numel(u)
        s = Cr == u(i);
        if nAll(i) >= 1000 || i <= 12
            fprintf('  %6.2f %12d %6.2f %10d %6.2f   %+.3f    %.3f\n', u(i), nAll(i), 100 * nAll(i) / sum(nAll), ...
                nHead(i), 100 * nHead(i) / max(sum(nHead), 1), mean(D(s)), std(D(s)));
        end
    end
    f = figure('Visible', 'off', 'Position', [100 100 1000 380]);
    subplot(1, 2, 1);  bar(u, nAll, 1, 'EdgeColor', 'none');  set(gca, 'YScale', 'log');  grid on;
    xlabel('AMSR-E cloud liquid water (mm)');  ylabel('rows per stored value');
    title(sprintf('(a) every row with AMSR-E and buoy SST (N = %s)', num2str(sum(nAll))), 'FontWeight', 'normal');
    subplot(1, 2, 2);  bar(u, nHead, 1, 'EdgeColor', 'none');  set(gca, 'YScale', 'log');  grid on;
    xlabel('AMSR-E cloud liquid water (mm)');  ylabel('matchups per stored value');
    title(sprintf('(b) headline set (N = %s)', num2str(sum(nHead))), 'FontWeight', 'normal');
    exportgraphics(f, fullfile(o.OutDir, 'clw_histogram.pdf'), 'ContentType', 'vector');

    % 2. A - B by vapour decile
    e = prctile(V, 0:10:100);  e(end) = e(end) + eps(e(end));
    g = discretize(V, e);
    R = table((1:10)', zeros(10, 1), zeros(10, 1), zeros(10, 1), zeros(10, 1), zeros(10, 1), ...
        'VariableNames', {'group', 'vapLo', 'vapHi', 'N', 'meanAB', 'sdAB'});
    for k = 1:10
        s = g == k;
        R{k, 2:6} = [min(V(s)), max(V(s)), sum(s), mean(D(s)), std(D(s))];
    end
    fprintf('\nA - B by vapour group (ties at the 0.3 mm storage step make the counts unequal):\n');  disp(R);
    f = figure('Visible', 'off', 'Position', [100 100 560 420]);
    xm = arrayfun(@(k) median(V(g == k)), 1:10)';
    errorbar(xm, R.meanAB, R.sdAB, 'o-', 'LineWidth', 1.2, 'MarkerFaceColor', 'auto');  grid on;
    xlabel('AMSR-E water vapour, group median (mm)');  ylabel('AMSR-E - buoy (K): mean \pm sd');
    title(sprintf('ten vapour groups, N = %s rows', num2str(numel(D))), 'FontWeight', 'normal');
    exportgraphics(f, fullfile(o.OutDir, 'amsre_buoy_by_vapor.pdf'), 'ContentType', 'vector');
    fprintf('wrote clw_histogram.pdf and amsre_buoy_by_vapor.pdf in %s\n', o.OutDir);
end
