function C = stratum_size_histogram(outDir)
% STRATUM_SIZE_HISTOGRAM  Diagnostic (Peter, LOG P571): how many matchups go into each
%   three-way solution of the paper's stratified analyses.  The global solution
%   (2,484,326) is left out so it does not set the binning.
%
%   C = STRATUM_SIZE_HISTOGRAM() reads the post-clip headline table
%   (MATCHUP_SOURCE('pcmask')) and counts the matchups in each stratum drawn in the paper:
%     band x branch    Fig. zonal_sigma: 23 latitude bands x all/day/night, N >= 500
%     band x season    Fig. zonal_sigma_season: 23 bands x 4 seasons, N >= 2000
%     across-track     Appendix A: 5 latitude bands x 8-px column bins, N >= 500
%     2 x 2 deg cells  Fig. spatial_sigma: N >= 100
%   and histograms log10(N), one panel per family plus all families stacked.
%   Writes stratum_size_histogram.pdf/.png to outDir (default
%   ISSUE_ANALYSES/geo_vs_orbit_strata).  Diagnostic only, not a paper figure.
%
%   See also ZONAL_SIGMA_BY_SEASON, APPENDIX_REGION_SIGMA_PROFILES.

    if nargin < 1 || isempty(outDir), outDir = fullfile('ISSUE_ANALYSES', 'geo_vs_orbit_strata'); end
    S = matchup_source('pcmask');
    T = read_matchup_table(S.derived('filtered'), {'l2eqa_lat', 'l2eqa_lon', 'l2eqa_col', 'is_day', 'month'});
    lat = double(T.l2eqa_lat);  lon = double(T.l2eqa_lon);  day = logical(T.is_day);
    mo = double(T.month);  col = double(T.l2eqa_col);
    fprintf('%d post-clip matchups (global solution, excluded)\n', numel(lat));

    zb = discretize(lat, [-70 -60 -50 -40:5:40 50 60 70 80]);  nb = max(zb);
    br = {true(size(day)), day, ~day};  n1 = [];
    for b = 1:3, n1 = [n1; accumarray(zb(br{b} & ~isnan(zb)), 1, [nb 1])]; end %#ok<AGROW>
    sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};  n2 = [];
    for s = 1:4
        k = ismember(mo, sm{s}) & ~isnan(zb);  n2 = [n2; accumarray(zb(k), 1, [nb 1])]; %#ok<AGROW>
    end
    ab = discretize(lat, [-70 -40 -15 15 40 80]);  cb = floor(col / 8) + 1;  k = ~isnan(ab);
    n3 = accumarray([ab(k) cb(k)], 1);  n3 = n3(:);
    lo = mod(lon + 180, 360) - 180;
    g = [floor((lat + 90) / 2) + 1, floor((lo + 180) / 2) + 1];
    n4 = accumarray(g, 1, [90 180]);  n4 = n4(:);
    C = struct('name', {'band x branch (Fig. 10)', 'band x season (Fig. 11)', ...
                        'across-track bins (App. A)', '2 x 2 deg cells (Fig. 8)'}, ...
               'N', {n1(n1 >= 500), n2(n2 >= 2000), n3(n3 >= 500), n4(n4 >= 100)});
    for f = 1:4
        x = C(f).N;
        fprintf('%-28s %5d solutions  N min %7d  median %8.0f  max %8d  (< 1000: %d, < 5000: %d)\n', ...
                C(f).name, numel(x), min(x), median(x), max(x), nnz(x < 1000), nnz(x < 5000));
    end

    edges = 2:0.1:5.6;
    fig = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 30 16]);
    tl = tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    for f = 1:4
        ax = nexttile(tl);  histogram(ax, log10(C(f).N), edges);  grid(ax, 'on');
        title(ax, sprintf('%s: %d solutions', C(f).name, numel(C(f).N)), 'FontWeight', 'normal');
        xlabel(ax, 'log_{10} N per three-way solution');  ylabel(ax, 'count');
        xline(ax, log10([500 1000]), ':', {'500', '1000'});
    end
    ax = nexttile(tl, [1 2]);
    h = cell2mat(arrayfun(@(c) histcounts(log10(c.N), edges)', C, 'UniformOutput', false));
    bar(ax, edges(1:end-1) + 0.05, h, 1, 'stacked');  grid(ax, 'on');
    legend(ax, {C.name}, 'Location', 'northwest');
    xlabel(ax, 'log_{10} N per three-way solution');  ylabel(ax, 'count');
    title(ax, 'all stratified solutions (global, N = 2,484,326, excluded)', 'FontWeight', 'normal');
    exportgraphics(fig, fullfile(outDir, 'stratum_size_histogram.pdf'), 'ContentType', 'vector');
    exportgraphics(fig, fullfile(outDir, 'stratum_size_histogram.png'), 'Resolution', 150);
    close(fig);
end
