function R = plot_sst_wind_class_map(varargin)
%PLOT_SST_WIND_CLASS_MAP  Global map of the matchups in chosen buoy-SST x AMSR-E-wind classes.
%
%   R = PLOT_SST_WIND_CLASS_MAP(...) reads the post-clip table of MATCHUP_SOURCE(Generation) and
%   plots, at the buoy position, every matchup whose buoy SST and AMSR-E wind speed fall inside
%   one of the classes, one colour per class. Bounds are strict (lo < x < hi). Classes are drawn in
%   the order given, so a later class is drawn over an earlier one where they overlap.
%
%   'Classes' is a struct array with fields sst [lo hi] (degC), ws [lo hi] (m/s), color, label.
%   Default (Peter, LOG P816, 2026-11-09):
%       SST > 5,       ws < 10     red
%       10 < SST < 15, ws < 3      black
%       15 < SST < 20, 5 < ws < 15 cyan
%
%   Options: 'Generation' ('pcmask1c'), 'Classes', 'MarkerSize' (1), 'OutDir'
%   (ISSUE_ANALYSES/amsre_sigma_sst_vs_wind), 'Name' ('sst_wind_class_map'), 'Save' (true).
%   Used by: ISSUE_ANALYSES/amsre_sigma_sst_vs_wind/.  See also PLOT_SIGMA_SST_WIND_MAP.

    def = struct('sst', {[5 Inf], [10 15], [15 20]}, 'ws', {[-Inf 10], [-Inf 3], [5 15]}, ...
        'color', {[0.85 0 0], [0 0 0], [0 0.75 0.85]}, ...
        'label', {'SST > 5, ws < 10', '10 < SST < 15, ws < 3', '15 < SST < 20, 5 < ws < 15'});
    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('Classes', def);
    p.addParameter('MarkerSize', 1);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'amsre_sigma_sst_vs_wind'));
    p.addParameter('Name', 'sst_wind_class_map');
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;  C = o.Classes;

    S = matchup_source(o.Generation);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_wind_speed', ...
        'buoy_lat', 'buoy_lon'});
    sst = double(T.buoy_sst);  ws = double(T.l2eqa_amsre_wind_speed);
    lat = double(T.buoy_lat);  lon = double(T.buoy_lon);  lon(lon > 180) = lon(lon > 180) - 360;
    fprintf('generation %s: %d matchups\n', o.Generation, numel(sst));

    fh = figure('Color', 'w', 'Position', [60 60 1100 560]);
    ax = axes(fh);  hold(ax, 'on');
    K = load('coastlines');
    n = zeros(numel(C), 1);  h = gobjects(1, numel(C));  lab = cell(1, numel(C));
    for c = 1:numel(C)
        k = sst > C(c).sst(1) & sst < C(c).sst(2) & ws > C(c).ws(1) & ws < C(c).ws(2);
        n(c) = nnz(k);
        h(c) = plot(ax, lon(k), lat(k), '.', 'Color', C(c).color, 'MarkerSize', o.MarkerSize);
        lab{c} = sprintf('%s  (N = %d)', C(c).label, n(c));
        fprintf('%-30s N = %d\n', C(c).label, n(c));
    end
    plot(ax, K.coastlon, K.coastlat, '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 0.4);
    xlim(ax, [-180 180]);  ylim(ax, [-90 90]);  grid(ax, 'on');  box(ax, 'on');
    daspect(ax, [1 1 1]);  set(ax, 'FontSize', 10, 'XTick', -180:60:180, 'YTick', -90:30:90);
    xlabel(ax, 'Longitude');  ylabel(ax, 'Latitude');
    % legend with large markers (the plotted dots are too small to read in a legend)
    hl = gobjects(1, numel(C));
    for c = 1:numel(C), hl(c) = plot(ax, NaN, NaN, '.', 'Color', C(c).color, 'MarkerSize', 18); end
    legend(ax, hl, lab, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
    title(ax, sprintf('Matchups by buoy SST (\\circC) and AMSR-E wind speed (m s^{-1}), %s', o.Generation), ...
        'FontWeight', 'normal');
    hold(ax, 'off');

    file = '';
    if o.Save
        if ~isfolder(o.OutDir), mkdir(o.OutDir); end
        file = fullfile(o.OutDir, [o.Name '.png']);
        exportgraphics(fh, file, 'Resolution', 200);
        fprintf('wrote %s\n', file);
    end
    R = struct('N', n, 'classes', C, 'file', file, 'generation', o.Generation);
end
