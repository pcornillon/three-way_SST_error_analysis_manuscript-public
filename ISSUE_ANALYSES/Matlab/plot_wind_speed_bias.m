function T = plot_wind_speed_bias(varargin)
% PLOT_WIND_SPEED_BIAS  Figure fig:wind_speed -- satellite-minus-buoy bias vs wind.
%
%   T = PLOT_WIND_SPEED_BIAS(Name, Value) plots mean A-B and cool-skin-corrected M-B
%   in 1 m/s wind bins, day and night, with +-1 sd bands (the spread within the bin; 'Bands',
%   default false since LOG P786), error
%   bars of +-1 standard error of the bin mean (sd/sqrt(n), LOG P785) and the 6 m/s cut, and
%   returns and prints the binned table. 'Table' picks the matchups:
%     'filtered' (default)  the full cascade including the diurnal cut and the clip.
%                           On v2 this reproduces the published figure's points to
%                           two decimals (checked 2026-10-08), so it is what the
%                           published figure was drawn from.
%     'stages13'            cascade stages 1-3 only, read from the per-year files:
%                           before the diurnal-warming cut, so the warming the cut
%                           removes is visible (day biases near +1 degC at 0-1 m/s).
%
%   Day and night are the matchup's is_day flag, as in the cloudbin table and Table 3.
%
%   Options: 'Generation' (default 'lonfix'), 'OutDir', 'Format'.

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('Table', 'filtered', @(x) any(strcmpi(x, {'filtered', 'stages13'})));
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'lonfix_regeneration', 'figures'), @ischar);
    p.addParameter('Format', 'pdf', @ischar);
    p.addParameter('YLim', [-0.5 1.0], @isnumeric);   % [-1.5 2.5] while the bands were drawn (LOG P787)
    p.addParameter('XMax', 20, @(x) isscalar(x) && x > 0);   % 10 tried for Figure 1 (LOG P1208)
    p.addParameter('Bands', false, @(x) islogical(x) || isnumeric(x));   % true before LOG P786
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));  aCol = G.amsreCol;

    if strcmpi(o.Table, 'filtered')
        D = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
            'buoy_sst', 'l2eqa_amsre_wind_speed', 'is_day'});
        D = table(D.l2eqa_amsre_sst, D.conv_modis_sst_cs, D.buoy_sst, D.l2eqa_amsre_wind_speed, ...
            logical(D.is_day), 'VariableNames', {'A', 'M', 'B', 'ws', 'day'});
    else
        parts = {};
        for yr = 2002:2011
            X = read_matchup_year(G, yr);
            if isempty(X), continue, end
            X = X(ismember(X.buoy_platform_type, [2 3]), :);
            X = X(cellfun(@(c) ~any(isnan(c)), X.l2eqa_modis_3x3), :);
            X = X(~isnan(X.buoy_sst) & ~isnan(X.(aCol)) & ~isnan(X.l2eqa_conv_modis_sst) ...
                  & ~isnan(X.l2eqa_amsre_wind_speed), :);
            if isfield(G, 'onePerCell') && G.onePerCell, X = one_per_satellite_cell(X); end   % D85
            if isfield(G, 'onePerBuoy') && G.onePerBuoy, X = one_per_buoy_per_orbit(X, 'Rule', G.buoyRule); end   % D87
            parts{end+1} = table(X.(aCol), X.l2eqa_conv_modis_sst, X.buoy_sst, ...
                X.l2eqa_amsre_wind_speed, logical(X.is_day), ...
                'VariableNames', {'A', 'M', 'B', 'ws', 'day'}); %#ok<AGROW>
            fprintf('%d: %d rows after stages 1-3\n', yr, height(X));
        end
        D = vertcat(parts{:});  clear parts X
        D.M = D.M - (-0.14 - 0.30 .* exp(-D.ws ./ 3.7));      % cool skin, Donlon 2002
    end
    day = D.day;
    fprintf('%s: %d rows (%d day, %d night)\n', o.Table, height(D), nnz(day), nnz(~day));

    edges = 0:1:20;  ctr = edges(1:end-1) + 0.5;  nb = numel(ctr);
    bin = discretize(D.ws, edges);
    T = table(ctr(:), 'VariableNames', {'ws'});
    pairs = {'A', 'AMSR-E'; 'M', 'MODIS'};  br = {'day', day; 'night', ~day};
    for i = 1:2
        d = D.(pairs{i,1}) - D.B;
        for j = 1:2
            k = br{j,2} & ~isnan(bin);
            T.(sprintf('%s_%s_n',    pairs{i,1}, br{j,1})) = accumarray(bin(k), 1, [nb 1]);
            T.(sprintf('%s_%s_mean', pairs{i,1}, br{j,1})) = accumarray(bin(k), d(k), [nb 1], @mean, NaN);
            T.(sprintf('%s_%s_sd',   pairs{i,1}, br{j,1})) = accumarray(bin(k), d(k), [nb 1], @std,  NaN);
        end
    end
    disp(T)
    se = @(x) T.([x '_sd']) ./ sqrt(T.([x '_n']));
    for x = {'A_day', 'A_night', 'M_day', 'M_night'}
        v = se(x{1});  fprintf('%-8s standard error of the bin mean: min %.4f  median %.4f  max %.4f degC\n', ...
            x{1}, min(v), median(v, 'omitnan'), max(v));
    end

    f = figure('Visible', 'off', 'Position', [50 50 1150 420]);   % LOG P669: manuscript size and type, about 8 pt printed (Peter, P35 of session 213efd0e)
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
    title(tl, 'Mean bias vs wind speed');
    col = {[0.93 0.49 0.19], [0.22 0.46 0.69]};
    for i = 1:2
        ax = nexttile(tl); hold(ax, 'on'); grid(ax, 'on');
        hl = gobjects(1, 2);
        for j = 1:2
            m = T.(sprintf('%s_%s_mean', pairs{i,1}, br{j,1}));
            s = T.(sprintf('%s_%s_sd',   pairs{i,1}, br{j,1}));
            ok = ~isnan(m) & ~isnan(s);
            if o.Bands      % +-1 sd spread bands, off since LOG P786 (Peter)
                fill(ax, [ctr(ok) fliplr(ctr(ok))], [m(ok)' + s(ok)' fliplr(m(ok)' - s(ok)')], ...
                     col{j}, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
            end
            n = T.(sprintf('%s_%s_n',    pairs{i,1}, br{j,1}));
            hl(j) = plot(ax, ctr(ok), m(ok), '-o', 'Color', col{j}, 'MarkerFaceColor', col{j}, ...
                'LineWidth', 1.5, 'MarkerSize', 4);
            % +-1 standard error of the bin mean, sd/sqrt(n) (Peter, LOG P785)
            errorbar(ax, ctr(ok), m(ok), s(ok) ./ sqrt(n(ok)), 'LineStyle', 'none', 'Color', col{j}, ...
                'LineWidth', 1.2, 'CapSize', 4);
        end
        yline(ax, 0, 'k');
        hx = xline(ax, 6, '--', 'Color', [0.9 0.4 0.4]);
        xlim(ax, [0 o.XMax]); ylim(ax, o.YLim);
        xlabel(ax, 'Wind speed (m/s)'); ylabel(ax, sprintf('%s minus Buoy (K)', pairs{i,2}));
        title(ax, sprintf('%s: day vs night bias', pairs{i,2}));
        legend(ax, [hl hx], 'Day mean bias', 'Night mean bias', '6 m/s (DW filter cut)');
    end
    name = 'wind_speed';  if strcmpi(o.Table, 'stages13'), name = 'wind_speed_stages13'; end
    if o.XMax ~= 20, name = sprintf('%s_to%g', name, o.XMax); end
    fontsize(f, 15, 'points');
    save_figure(f, o.OutDir, name, o.Format);
end
