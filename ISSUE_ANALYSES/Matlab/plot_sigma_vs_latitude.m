function F = plot_sigma_vs_latitude(varargin)
%PLOT_SIGMA_VS_LATITUDE  The 24 stratified sigmas as 12 lines, sigma against latitude.
%
%   A compact alternative to the twelve-panel Figure 10: sigma on the horizontal
%   axis, the orbit-position latitude of Figure 10 on the vertical, and twelve
%   lines -- three instruments x four seasons. Symbol distinguishes the
%   instrument, colour the season, and line style repeats the instrument so the
%   figure survives being printed in black and white.
%
%   WHY THE VERTICAL AXIS IS NOT LITERAL LATITUDE. Taking each region's
%   count-weighted mean latitude gives R1 -39.8, R2 -1.3, R3 +38.5, R4 +0.6,
%   R5 -40.4 and R6 -35.2 degrees: on a literal latitude axis R1 and R5 sit on
%   top of one another, and so do R2 and R4. They are distinct because one is the
%   night branch and the other the day branch, and with symbols spent on the
%   instrument and colour on the season there is nothing left to separate them.
%   The vertical coordinate is therefore the along-track position within the
%   orbit -- exactly the vertical axis of Figure 10 -- which threads the six
%   regions in orbit order and keeps day and night apart. Each region is placed
%   at the count-weighted mean along-track row of its bins. The left-hand tick
%   labels give the region's count-weighted mean latitude, which is the number
%   worth reading; the right-hand labels give the region and its branch.
%
%   R5 and R6 are the left and right halves of the SAME swath at the same
%   latitudes and local times, so they sit almost on top of each other. Their
%   separation on this figure is the daytime left-right asymmetry, which is the
%   feature the figure exists to make visible in one glance.
%
%   Name/value arguments:
%     'Panels'   'dataset' (default) | 'season'
%                'dataset' gives one panel per table, each carrying all twelve
%                lines with colour spent on the season. 'season' gives four
%                panels, one per season, each carrying only three lines -- which
%                frees colour to reinforce the instrument, so every line in a
%                panel differs in colour AND symbol AND line style. Less
%                information per panel, far less to disentangle; use it when the
%                comparison of interest is between instruments rather than
%                between seasons.
%     'Dataset'  which cached result tables to draw, so that nothing has to be
%                loaded by hand. One name, or a list of names for one panel
%                each:
%                    'all'      the whole post-clip table
%                    'lowdT'    dT3x3 <  0.155 degC, the most homogeneous decile
%                    'highdT'   dT3x3 >= 0.835 degC, the least homogeneous one
%                Two shortcuts: 'both' is {'all','lowdT'} and 'all3' is
%                {'all','lowdT','highdT'}. In season mode each entry becomes a
%                COLUMN of season panels; in dataset mode each becomes a panel.
%                The two dT3x3 thresholds are the outer decile boundaries of
%                Section 6.8; build their tables with REGION_SEASON_DT3X3_SUBSET
%                if a cache is missing. Ignored when 'Tables' is given
%                explicitly. Default 'all'.
%     'Tables'   cell array of {table, label} pairs, one panel each in 'dataset'
%                mode; in 'season' mode only the FIRST is drawn. Leave it unset
%                and 'Dataset' loads the right table for you. Default is
%                two panels: the full post-clip table and the most homogeneous
%                dT3x3 decile, loaded from the Dropbox analysis folder. Pass a
%                single pair for a one-panel figure.
%     'Connect'  'stratum' (default) | 'both' | 'season' | 'none'
%                'both' is 'stratum' plus, on top of it, one dotted line per
%                instrument threading the strata named in 'Thread' across the
%                four panels. The solid lines then say how an instrument varies
%                with stratum within a season, and the dotted ones say how one
%                chosen stratum varies through the year -- two readings of the
%                same points without either obscuring the other.
%     'Thread'   strata threaded across the panels when 'Connect' is 'both'.
%                Each entry is {region, linestyle, linewidth}; the width may be
%                omitted (default 1.6) and a bare region name defaults to a
%                dotted 1.6. Default {{'R6',':',2.0}, {'R2','-.',0.6}} -- the
%                southern daytime right half-swath, which carries the anomaly,
%                and the night-time equatorial stratum, which is the quiet
%                control. The two widths differ because the styles do not lay
%                down equal ink: a dotted line is roughly half gaps, so at equal
%                nominal width it reads as much fainter than a dash-dot one.
%                The width lives INSIDE this argument, as the third element of
%                each entry -- there is no separate 'ThreadWidth' parameter. To
%                change only the dash-dot R2 line, pass the whole cell:
%                    'Thread', {{'R6',':',2.0}, {'R2','-.',0.6}}
%                To drop the R2 line entirely:
%                    'Thread', {{'R6',':',2.0}}
%     'PanelLine'  line style joining the strata WITHIN a panel (default '-').
%                The three line types are therefore separable and each is a
%                single argument: solid within a season, dotted for the R6
%                thread, dash-dot for the R2 thread.
%                What the lines join. 'stratum' joins the six strata within a
%                panel, so a line is one instrument in one season. 'season'
%                instead leaves the markers unjoined inside each panel and draws
%                ACROSS the stacked panels, joining one named stratum through
%                DJF-MAM-JJA-SON, so a line is one instrument in one stratum
%                through the year and its horizontal wander IS the seasonal
%                cycle. Only the strata named in 'ConnectRegions' are joined,
%                since joining all six would put 18 lines across the figure.
%     'ConnectPairs'    the default form of the cross-panel lines: each entry is
%                       {regionA, regionB, linestyle, linewidth} and draws ONE
%                       zig-zag per instrument through
%                           A(DJF) - B(DJF) - A(MAM) - B(MAM) - ... - B(SON)
%                       so the line carries both the seasonal march and the
%                       A-versus-B contrast at every season. Default
%                       {{'R2','R4','-',1.0}, {'R6','R5',':',1.6}}: the two
%                       tropical strata, night and day, which should behave
%                       alike; and the two halves of the southern daytime swath,
%                       which should also behave alike and do not.
%                       ORDER MATTERS. Each pair is written top-of-frame first,
%                       so the zig-zag always steps downward within a panel
%                       before jumping to the next: R2 sits above R4, and R6
%                       above R5. Writing a pair the other way round makes every
%                       within-panel segment run upward against the page and the
%                       line reads as a tangle rather than a march.
%     'ConnectRegions'  the older single-stratum form -- one line per instrument
%                       per named stratum, no zig-zag. Used only when
%                       'ConnectPairs' is set to {}.
%     'Orient'   'vertical' (default in 'season' mode) | 'horizontal'
%                How the season panels are stacked. Vertical shares the sigma
%                axis down a single column, which is the arrangement that lets a
%                reader compare the same stratum across seasons by looking
%                straight down; horizontal puts them in a row, which is wider and
%                shorter and matches the season columns of Figure 10.
%     'YSpacing' 'equal' (default) | 'row'
%                'row' places each stratum at its true count-weighted along-track
%                row, which is faithful to Figure 10 but puts R5 and R6 only 1.2
%                rows apart against 14 between R2 and R3, so the two most
%                interesting strata end up squashed together and unreadable.
%                'equal' spaces the six evenly in the same orbit order. Nothing
%                is lost: the vertical coordinate is along-track position, not a
%                metric latitude, so the spacing was never quantitative.
%     'XLim'     sigma axis limits, degC                 (default [0 0.7])
%     'Save'     write the PDF into the issue folder     (default true)
%     'Name'     output basename            (default 'sigma_vs_latitude')
%
%   See also PLOT_REGION_SEASON_SIGMA_MAPS, REGION_SEASON_THREE_WAY,
%   REGION_SEASON_LOW_DT3X3.

    defDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');

    p = inputParser;
    p.addParameter('Panels', 'dataset', @(x) any(strcmpi(x, {'dataset','season'})));
    p.addParameter('Dataset', 'all', @(x) ischar(x) || isstring(x) || iscellstr(x));
    p.addParameter('Tables', {}, @iscell);
    p.addParameter('Connect', 'stratum', @(x) any(strcmpi(x, {'stratum','both','season','none'})));
    p.addParameter('Thread', {{'R6',':',2.0}, {'R2','-.',0.6}}, @iscell);
    p.addParameter('PanelLine', '-', @(s) ischar(s) || isstring(s));
    p.addParameter('ConnectPairs', {{'R2','R4','-',1.0}, {'R6','R5',':',1.6}}, @iscell);
    p.addParameter('ConnectRegions', {'R2','R6'}, @(c) iscellstr(c) || isstring(c));
    p.addParameter('Orient', 'vertical', @(x) any(strcmpi(x, {'vertical','horizontal'})));
    p.addParameter('YSpacing', 'equal', @(x) any(strcmpi(x, {'equal','row'})));
    p.addParameter('XLim', [0 0.7], @isnumeric);
    p.addParameter('Save', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Name', 'sigma_vs_latitude', @ischar);
    p.addParameter('DataDir', defDir, @ischar);
    p.parse(varargin{:});
    opt = p.Results;

    % A default 'Name' shared by every mode would let one call silently
    % overwrite another mode's figure, so derive it when the caller did not
    % supply one.
    if ismember('Name', p.UsingDefaults)
        if strcmpi(opt.Panels, 'season')
            if strcmpi(opt.Connect, 'both')
                opt.Name = 'sigma_vs_season_R6thread';
            elseif strcmpi(opt.Connect, 'season')
                opt.Name = 'sigma_vs_season_connected';
            else
                opt.Name = 'sigma_vs_latitude_by_season';
            end
        end
        opt.Name = [opt.Name dataset_suffix(resolve_datasets(opt.Dataset))];
    end

    if isempty(opt.Tables)
        keys = resolve_datasets(opt.Dataset);
        opt.Tables = cellfun(@(k) dataset_pair(k, opt.DataDir), keys, ...
                             'UniformOutput', false);
    end

    % ---- region geometry ----------------------------------------------------
    L = load(fullfile(opt.DataDir, 'sigma_regions_c8_r64.mat'), 'R');
    R = L.R;  g = R(1).grid;
    [~, rowIdx] = meshgrid(1:g.nColBins, 1:g.nRowBins);
    rowIdx = rowIdx';
    nR = numel(R);
    y   = nan(1, nR);   latc = nan(1, nR);   nm = strings(1, nR);   br = strings(1, nR);
    for k = 1:nR
        m = R(k).mask & g.count > 0;
        w = g.count(m);
        y(k)    = sum(rowIdx(m) .* w) / sum(w);
        latc(k) = sum(g.meanLat(m) .* w) / sum(w);
        nm(k)   = string(R(k).name);
        br(k)   = string(R(k).branch);
    end
    [y, ord] = sort(y);                       % bottom of the orbit axis upward
    latc = latc(ord);  nm = nm(ord);  br = br(ord);
    yrow = y;
    if strcmpi(opt.YSpacing, 'equal')
        y = 1:nR;
    end
    pad = 0.06 * range(y);

    % ---- style --------------------------------------------------------------
    % Okabe-Ito, chosen for separation in print and for colour-blind readers, and
    % ordered so the season reads intuitively: winter blue, spring green, summer
    % vermillion, autumn amber.
    seasons = {'DJF', 'MAM', 'JJA', 'SON'};
    scol    = [0.00 0.45 0.70;      % blue
               0.00 0.62 0.45;      % bluish green
               0.84 0.37 0.00;      % vermillion
               0.90 0.62 0.00];     % orange
    % Instrument: a distinct marker AND a distinct line style, so neither colour
    % nor a single visual channel is load-bearing.
    inst = {'buoy',   'sigB', 'o', '-'; ...
            'MODIS',  'sigM', 's', '--'; ...
            'AMSR-E', 'sigA', '^', '-.'};

    bySeason = strcmpi(opt.Panels, 'season');
    if bySeason
        % Colour is free once each panel holds one season, so it goes to the
        % instrument, on top of the marker and the line style it already has.
        icol = [0.00 0.62 0.45;      % buoy   bluish green
                0.00 0.45 0.70;      % MODIS  blue
                0.84 0.37 0.00];     % AMSR-E vermillion
        nP   = numel(seasons);
        nD   = numel(opt.Tables);          % one COLUMN of panels per dataset
        vert = strcmpi(opt.Orient, 'vertical');
        if nD > 1 && ~vert
            warning('plot_sigma_vs_latitude:bothNeedsVertical', ...
                    ['more than one dataset in season mode puts the seasons ' ...
                     'down the rows and the datasets across the columns; ' ...
                     'forcing Orient = vertical.']);
            vert = true;
        end
        if vert
            F  = figure('Position', [60 60 380*nD + 240, 250*nP + 110], 'Color', 'w');
            tl = tiledlayout(F, nP, nD, 'Padding', 'compact', 'TileSpacing', 'compact');
        else
            F  = figure('Position', [60 60 320*nP + 180, 520], 'Color', 'w');
            tl = tiledlayout(F, 1, nP, 'Padding', 'compact', 'TileSpacing', 'compact');
        end
        xSeason  = strcmpi(opt.Connect, 'season') && vert;
        threading = strcmpi(opt.Connect, 'both') && vert;
        if strcmpi(opt.Connect, 'both') && ~vert
            warning('plot_sigma_vs_latitude:threadNeedsVertical', ...
                    'Connect = both threads across stacked panels; forcing vertical.');
            threading = true;
        end
        useOverlay = xSeason || threading;
        if strcmpi(opt.Connect, 'season') && ~vert
            warning('plot_sigma_vs_latitude:connectNeedsVertical', ...
                    ['Connect = season draws across the stacked panels and ' ...
                     'assumes they are stacked; forcing Orient = vertical.']);
            xSeason = true;
        end
        V  = cell(size(inst,1), nP, nD);
        AX = gobjects(nP, nD);
        for q = 1:nP                                   % rows: season
            for d = 1:nD                               % columns: dataset
                T  = opt.Tables{d}{1};
                ax = nexttile(tl);
                hold(ax, 'on');
                for i = 1:size(inst, 1)
                    v = stratum_values(T, inst{i,2}, nm, seasons{q}, nR);
                    V{i,q,d} = v;
                    if xSeason
                        ls = 'none';
                    else
                        % Colour and marker already identify the instrument
                        % inside a panel, so the line style is free -- and
                        % spending it here would clash with the cross-panel
                        % threads, where line style is the whole distinction.
                        ls = char(opt.PanelLine);
                    end
                    plot(ax, v, y, 'LineStyle', ls, 'Marker', inst{i,3}, ...
                         'Color', mute(icol(i,:)), 'MarkerEdgeColor', icol(i,:), ...
                         'MarkerFaceColor', icol(i,:), 'MarkerSize', 6.5, ...
                         'LineWidth', 1.4);
                end
                AX(q,d) = ax;
                if vert
                    finish_axes(ax, opt, y, pad, latc, nm, br, nR, ...
                                d == 1, d == nD, q == nP);
                else
                    finish_axes(ax, opt, y, pad, latc, nm, br, nR, ...
                                q == 1, q == nP, true);
                end
                % With several datasets the column needs naming, so the dataset
                % label takes the top row and the season label moves onto the
                % overlay, drawn once per row.
                if nD > 1 && q == 1
                    title(ax, opt.Tables{d}{2});
                elseif nD == 1 && ~useOverlay
                    title(ax, seasons{q});
                end
                if q == 1 && d == 1
                    h = gobjects(1, size(inst,1));
                    for i = 1:size(inst,1)
                        if useOverlay
                            % line style is spent on the cross-panel lines here,
                            % so the key must not imply it identifies an
                            % instrument
                            lsk = 'none';
                        else
                            lsk = inst{i,4};
                        end
                        h(i) = plot(ax, nan, nan, 'LineStyle', lsk, ...
                                    'Marker', inst{i,3}, 'Color', icol(i,:), ...
                                    'MarkerFaceColor', icol(i,:), ...
                                    'MarkerSize', 6.5, 'LineWidth', 1.4);
                    end
                    legend(ax, h, inst(:,1), 'Location', 'northeast', ...
                           'Box', 'on', 'AutoUpdate', 'off');
                end
            end
        end
        if nD > 1
            % The column titles already name the datasets; repeating them in the
            % figure title only gets stale as columns are added.
            lab = '';
        else
            lab = ['  \bf' opt.Tables{1}{2}];
        end
        if xSeason
            title(tl, ['Three-way \sigma through the year' lab]);
            draw_season_connectors(F, AX, V, y, nm, seasons, inst, icol, opt, 'connect');
        elseif threading
            title(tl, ['Three-way \sigma by stratum and season' lab]);
            draw_season_connectors(F, AX, V, y, nm, seasons, inst, icol, opt, 'thread');
        else
            title(tl, ['Three-way \sigma by stratum and season' lab]);
            if nD > 1, draw_season_labels(F, AX, seasons); end
        end
    else
        nP  = numel(opt.Tables);
        F   = figure('Position', [60 60 460*nP + 260, 620], 'Color', 'w');
        tl  = tiledlayout(F, 1, nP, 'Padding', 'compact', 'TileSpacing', 'compact');
        for q = 1:nP
            T   = opt.Tables{q}{1};
            lab = opt.Tables{q}{2};
            ax  = nexttile(tl);
            hold(ax, 'on');
            for i = 1:size(inst, 1)
                for s = 1:numel(seasons)
                    v = stratum_values(T, inst{i,2}, nm, seasons{s}, nR);
                    plot(ax, v, y, inst{i,4}, 'Marker', inst{i,3}, 'Color', scol(s,:), ...
                         'MarkerFaceColor', scol(s,:), 'MarkerSize', 6, 'LineWidth', 1.1);
                end
            end
            finish_axes(ax, opt, y, pad, latc, nm, br, nR, q == 1, q == nP, true);
            title(ax, lab);
            if q == 1, add_legends(ax, inst, seasons, scol); end
        end
        title(tl, 'Three-way \sigma by stratum: instrument by symbol, season by colour');
    end

    if opt.Save
        outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
        if isfolder(outdir)
            f = fullfile(outdir, [opt.Name '.pdf']);
            exportgraphics(F, f, 'ContentType', 'vector');
            fprintf('  wrote %s\n', f);
        end
    end
end

% ---------------------------------------------------------------------------
function keys = resolve_datasets(d)
% Accept a single name, a list of names, or one of the shortcuts.
    if ischar(d) || isstring(d), d = cellstr(string(d)); end
    if numel(d) == 1
        switch lower(d{1})
            case 'both', keys = {'all', 'lowdT'};              return
            case 'all3', keys = {'all', 'lowdT', 'highdT'};    return
        end
    end
    known = {'all', 'lowdT', 'highdT'};
    keys  = cell(1, numel(d));
    for j = 1:numel(d)
        hit = find(strcmpi(d{j}, known), 1);
        if isempty(hit)
            error('plot_sigma_vs_latitude:dataset', ...
                  ['unknown dataset %s; use all, lowdT, highdT, or the ' ...
                   'shortcuts both and all3'], d{j});
        end
        keys{j} = known{hit};
    end
end

function pr = dataset_pair(key, dataDir)
% Map a dataset key to its cached result table and its panel label. The
% thresholds are the decile boundaries of Section 6.8: 0.155 is the top of the
% first decile and 0.835 the bottom of the tenth.
    switch key
        case 'all'
            f = 'region_season_three_way.mat';
            lab = 'all matchups';
        case 'lowdT'
            f = 'region_season_three_way_dT155.mat';
            lab = '\DeltaT_{3\times3} < 0.155 \circC';
        case 'highdT'
            f = 'region_season_three_way_dT835hi.mat';
            lab = '\DeltaT_{3\times3} \geq 0.835 \circC';
    end
    path = fullfile(dataDir, f);
    if ~isfile(path)
        error('plot_sigma_vs_latitude:missingCache', ...
              ['%s not found. Build it with region_season_dT3x3_subset, e.g.\n' ...
               '    region_season_dT3x3_subset(0.835, ''atleast'')'], path);
    end
    L  = load(path, 'T');
    pr = {L.T, lab};
end

function sfx = dataset_suffix(keys)
    if isequal(keys, {'all'})
        sfx = '';
    elseif isequal(keys, {'all', 'lowdT'})
        sfx = '_both';
    elseif isequal(keys, {'all', 'lowdT', 'highdT'})
        sfx = '_all3';
    else
        sfx = ['_' strjoin(keys, '_')];
    end
end

function c = mute(c)
% Lighten a line colour toward white while the markers keep the full-strength
% version: the markers are the data, the connector only shows the ordering, and
% at equal intensity the connectors were the loudest thing on the page.
    c = 1 - 0.55 * (1 - c);
end

function draw_season_connectors(F, AX, V, y, nm, seasons, inst, icol, opt, mode)
% Join one stratum across the stacked season panels. The panels are separate
% axes, so the lines are drawn on one transparent overlay spanning the whole
% figure, with each point converted from its own panel's data coordinates into
% figure coordinates.
%
% AX is nSeason x nDataset and V is {instrument, season, dataset}: with more
% than one dataset the figure is a grid, seasons down the rows and datasets
% across the columns, and each column is threaded independently -- a thread
% must never join a point in one dataset to a point in another.
    drawnow;
    ov = axes('Parent', F, 'Position', [0 0 1 1], 'XLim', [0 1], 'YLim', [0 1], ...
              'Visible', 'off', 'HitTest', 'off');
    hold(ov, 'on');
    [nS, nD] = size(AX);

    if strcmpi(mode, 'thread')
        [want, styles, widths] = parse_threads(opt.Thread);
        for d = 1:nD
            for i = 1:size(inst,1)
                for w = 1:numel(want)
                    k = find(nm == string(want{w}), 1);
                    if isempty(k), continue; end
                    xf = nan(1, nS);  yf = nan(1, nS);
                    for q = 1:nS
                        v = V{i,q,d};
                        if isnan(v(k)), continue; end
                        [xf(q), yf(q)] = ax2fig(AX(q,d), v(k), y(k));
                    end
                    plot(ov, xf, yf, 'LineStyle', styles{w}, ...
                         'Color', mute(icol(i,:)), 'LineWidth', widths{w});
                end
            end
            % Short tags only, once per column: with more than one thread the
            % long form crowds the first panel, and the caption is the place to
            % say what the lines are.
            for w = 1:numel(want)
                k = find(nm == string(want{w}), 1);
                if isempty(k), continue; end
                v = V{end,1,d};
                if isnan(v(k)), continue; end
                [a, b] = ax2fig(AX(1,d), v(k), y(k));
                text(ov, a, b + 0.010, want{w}, 'Color', [0.25 0.25 0.25], ...
                     'FontWeight', 'bold', 'FontSize', 9, 'BackgroundColor', 'w', ...
                     'Margin', 0.5, 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'bottom');
            end
        end

    elseif ~isempty(opt.ConnectPairs)
        % Zig-zag form: one polyline per instrument per pair, alternating
        % between the two strata as it steps down the seasons.
        for d = 1:nD
            for c = 1:numel(opt.ConnectPairs)
                pr = opt.ConnectPairs{c};
                kA = find(nm == string(pr{1}), 1);
                kB = find(nm == string(pr{2}), 1);
                if isempty(kA) || isempty(kB), continue; end
                for i = 1:size(inst,1)
                    xf = [];  yf = [];
                    for q = 1:nS
                        for k = [kA kB]
                            v = V{i,q,d};
                            if isnan(v(k)), continue; end
                            [a, b] = ax2fig(AX(q,d), v(k), y(k));
                            xf(end+1) = a;  yf(end+1) = b; %#ok<AGROW>
                        end
                    end
                    plot(ov, xf, yf, 'LineStyle', pr{3}, ...
                         'Color', mute(icol(i,:)), 'LineWidth', pr{4});
                end
                v = V{end,1,d};
                if ~isnan(v(kA))
                    [a, b] = ax2fig(AX(1,d), v(kA), y(kA));
                    text(ov, a, b + 0.010, sprintf('%s-%s', pr{1}, pr{2}), ...
                         'Color', [0.25 0.25 0.25], 'FontWeight', 'bold', ...
                         'FontSize', 9, 'BackgroundColor', 'w', 'Margin', 0.5, ...
                         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
                end
            end
        end

    else
        want = cellstr(string(opt.ConnectRegions(:)'));
        for d = 1:nD
            for i = 1:size(inst,1)
                for w = 1:numel(want)
                    k = find(nm == string(want{w}), 1);
                    if isempty(k), continue; end
                    xf = nan(1, nS);  yf = nan(1, nS);
                    for q = 1:nS
                        v = V{i,q,d};
                        if isnan(v(k)), continue; end
                        [xf(q), yf(q)] = ax2fig(AX(q,d), v(k), y(k));
                    end
                    plot(ov, xf, yf, inst{i,4}, 'Color', mute(icol(i,:)), ...
                         'LineWidth', 1.6);
                end
            end
            for w = 1:numel(want)
                k = find(nm == string(want{w}), 1);
                if isempty(k), continue; end
                v = V{end,1,d};
                if isnan(v(k)), continue; end
                [a, b] = ax2fig(AX(1,d), v(k), y(k));
                text(ov, a, b + 0.010, want{w}, 'Color', [0.25 0.25 0.25], ...
                     'FontWeight', 'bold', 'FontSize', 9, 'BackgroundColor', 'w', ...
                     'Margin', 0.5, 'HorizontalAlignment', 'center', ...
                     'VerticalAlignment', 'bottom');
            end
        end
    end

    % Season labels last, so they sit ON TOP of every connector, and opaque, so
    % a line passing behind one cannot be read as part of the text. They go
    % INSIDE the top-left of the leftmost panel of each row: above the first row
    % is where the figure title lives, and the two collide.
    place_season_labels(ov, F, AX, seasons);
    uistack(ov, 'top');
end

function draw_season_labels(F, AX, seasons)
% Season labels for the multi-dataset grid when no connector overlay is drawn:
% the dataset name has taken the panel title, so the season has to go inside.
    drawnow;
    ov = axes('Parent', F, 'Position', [0 0 1 1], 'XLim', [0 1], 'YLim', [0 1], ...
              'Visible', 'off', 'HitTest', 'off');
    place_season_labels(ov, F, AX, seasons);
    uistack(ov, 'top');
end

function place_season_labels(ov, F, AX, seasons)
    for q = 1:size(AX,1)
        ax = AX(q,1);
        xl = xlim(ax);  yl = ylim(ax);
        [xf1, yf1] = ax2fig(ax, xl(1) + 0.035*diff(xl), yl(2) - 0.06*diff(yl));
        text(ov, xf1, yf1, seasons{q}, 'HorizontalAlignment', 'left', ...
             'VerticalAlignment', 'top', 'FontWeight', 'bold', 'FontSize', 12, ...
             'BackgroundColor', 'w', 'Margin', 1);
    end
end


function [want, styles, widths] = parse_threads(th)
% Accept {'R6','R2'} or {{'R6',':'},{'R2','-.',1.3}}; a bare name defaults to a
% dotted 1.6, and an omitted width to 1.6.
    want = cell(1, numel(th));  styles = cell(1, numel(th));
    widths = cell(1, numel(th));
    for j = 1:numel(th)
        e = th{j};
        widths{j} = 1.6;
        if iscell(e)
            want{j} = char(e{1});
            if numel(e) > 1, styles{j} = char(e{2}); else, styles{j} = ':'; end
            if numel(e) > 2, widths{j} = e{3}; end
        else
            want{j} = char(string(e));  styles{j} = ':';
        end
    end
end

function [xf, yf] = ax2fig(ax, xd, yd)
    % Only switch rulers on an axes that ALREADY has two. Calling yyaxis on a
    % single-ruler axes CREATES the second one, which both draws a spurious
    % 0-1 scale on the right and narrows the axes to make room for it -- so
    % coordinates computed before and after the first call disagree, and the
    % overlay lines land in the wrong place.
    if numel(ax.YAxis) > 1
        yyaxis(ax, 'left');
    end
    p  = getpixelposition(ax, true);
    fp = get(ancestor(ax, 'figure'), 'Position');
    xl = xlim(ax);  yl = ylim(ax);
    xf = (p(1) + p(3) * (xd - xl(1)) / diff(xl)) / fp(3);
    yf = (p(2) + p(4) * (yd - yl(1)) / diff(yl)) / fp(4);
end

function v = stratum_values(T, col, nm, season, nR)
    v = nan(1, nR);
    for k = 1:nR
        sel = string(T.region) == nm(k) & string(T.season) == season;
        if any(sel), v(k) = T.(col)(find(sel, 1)); end
    end
end

function finish_axes(ax, opt, y, pad, latc, nm, br, nR, showLeft, showRight, showX)
    for k = 1:nR
        plot(ax, opt.XLim, [y(k) y(k)], ':', 'Color', [0.75 0.75 0.75], ...
             'LineWidth', 0.5, 'HandleVisibility', 'off');
    end
    xlim(ax, opt.XLim);
    ylim(ax, [min(y)-pad max(y)+pad]);
    grid(ax, 'on');  box(ax, 'on');
    if showX
        xlabel(ax, 'three-way \sigma  (\circC)');
    else
        set(ax, 'XTickLabel', []);
    end
    if showLeft
        set(ax, 'YTick', y, 'YTickLabel', arrayfun(@(v) sprintf('%.0f\\circ%s', ...
            abs(v), ternary(v >= 0, 'N', 'S')), latc, 'UniformOutput', false), ...
            'FontSize', 9);
        ylabel(ax, 'mean latitude of the stratum');
    else
        set(ax, 'YTick', y, 'YTickLabel', []);
    end
    if showRight
        yyaxis(ax, 'right');
        set(ax, 'YColor', 'k');
        ylim(ax, [min(y)-pad max(y)+pad]);
        set(ax, 'YTick', y, 'YTickLabel', ...
            arrayfun(@(k) sprintf('%s %s', nm(k), short_branch(br(k))), 1:nR, ...
                     'UniformOutput', false), 'FontSize', 9);
        yyaxis(ax, 'left');
    end
end

function add_legends(ax, inst, seasons, scol)
% One legend of seven entries rather than two of three and four. Two legends
% need a second axes, which a tiledlayout will not host, and seven entries in
% two visually distinct groups -- black marker-and-line for the instrument,
% thick colour bar for the season -- read as two groups without needing to be
% two objects. It goes on the LEFT, which is empty: the smallest sigma anywhere
% is 0.067 degC, so nothing is drawn below x = 0.06.
    h = gobjects(1, size(inst,1) + numel(seasons));
    lab = cell(1, numel(h));
    for i = 1:size(inst,1)
        h(i) = plot(ax, nan, nan, inst{i,4}, 'Marker', inst{i,3}, 'Color', 'k', ...
                    'MarkerFaceColor', 'k', 'MarkerSize', 6, 'LineWidth', 1.1);
        lab{i} = inst{i,1};
    end
    for s = 1:numel(seasons)
        j = size(inst,1) + s;
        h(j) = plot(ax, nan, nan, '-', 'Color', scol(s,:), 'LineWidth', 3);
        lab{j} = seasons{s};
    end
    l = legend(ax, h, lab, 'Location', 'northwest', 'Box', 'on', 'AutoUpdate', 'off');
    l.Title.String = 'instrument / season';
end

function s = short_branch(b)
    b = char(b);
    if startsWith(b, 'ascending'),  s = 'day';
    elseif startsWith(b, 'descending'), s = 'night';
    else, s = 'both'; end
end

function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
