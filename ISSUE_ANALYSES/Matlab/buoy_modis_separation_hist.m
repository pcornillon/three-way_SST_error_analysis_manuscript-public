function R = buoy_modis_separation_hist(yr, doSave)
% BUOY_MODIS_SEPARATION_HIST  Distribution of the buoy-to-1km-MODIS separation.
%
%   R = BUOY_MODIS_SEPARATION_HIST(2002) histograms regridded_dist_km and
%   SST_In_dist_km -- the great-circle distance from the buoy to the 1 km MODIS
%   pixel that THREE_WAY_1KM_MODIS uses as M.
%
%   WHY IT MATTERS. The whole point of the 1 km analysis is to put M and B on a
%   common spatial scale, and that claim is only as good as this separation. The
%   swath search accepts any good pixel within 50 km, which is no closer to the
%   buoy than the footprint-convolved value already is, so the distribution --
%   not the 50 km ceiling -- is what says whether the scales really match.
%
%   Two populations are drawn per field, because they are very different:
%     available   -- every row where the field is non-NaN
%     analysed    -- the rows that survive the Section 6.2 cascade, which is
%                    what the sigmas are actually computed on.  Stage 2's 3x3
%                    all-valid screen indirectly forces a nearby pixel, so this
%                    population is far tighter than the raw one.
%
%   The two populations get their own row and their own x-scale rather than
%   sharing an axis. They differ by more than an order of magnitude in width --
%   the available set runs out to the 50 km search ceiling, the analysed set is
%   sub-kilometre -- and drawing both against 0-50 km compresses the one that
%   matters into the first bin.
%
%   Plotted as fractions rather than counts, so panels with very different N are
%   still comparable.
%
%   The two fields are separate columns, not overlaid: they are different pixels
%   found by independent searches against different geolocations, and Peter asked
%   for the two analyses kept apart.
%
%   See also THREE_WAY_1KM_MODIS.

    if nargin < 1 || isempty(yr),     yr = 2002;   end
    if nargin < 2 || isempty(doSave), doSave = true; end

    newF = sprintf('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_%d.parquet', yr);
    fprintf('Reading %s\n', newF);
    N = parquetread(newF, 'SelectedVariableNames', ...
        {'buoy_sst','buoy_platform_type','l2eqa_modis_3x3','l2eqa_conv_modis_sst', ...
         'l2eqa_amsre_wind_speed','l2eqa_local_hour','L2eqa_AMSR_E_SST', ...
         'regridded_sst_center','regridded_dist_km','SST_In_center','SST_In_dist_km'});

    WS = N.l2eqa_amsre_wind_speed;
    v3 = cellfun(@(x) ~any(isnan(x)), N.l2eqa_modis_3x3);
    dw = (N.l2eqa_local_hour >= 10 & N.l2eqa_local_hour <= 16) & (WS < 6);
    casc = ismember(N.buoy_platform_type,[2 3]) & v3 & ~isnan(N.buoy_sst) & ...
           ~isnan(WS) & ~dw & ~isnan(N.L2eqa_AMSR_E_SST);

    fields = { 'regridded_sst_center', N.regridded_dist_km, N.regridded_sst_center; ...
               'SST_In_center',        N.SST_In_dist_km,    N.SST_In_center };

    R = struct('year', yr);

    fig = figure('Color','w','Units','inches','Position',[1 1 11 6.4]);
    tl  = tiledlayout(fig, 2, 2, 'Padding','compact', 'TileSpacing','compact');

    % Row 1 = available (0-50 km), row 2 = analysed (0-10 km).  Separate rows
    % and separate x-scales because the two populations are not comparable on
    % one axis: the analysed set lives entirely inside the first bin of the
    % available set's range.
    edgesA = 0:1:50;
    edgesN = 0:0.25:10;
    fillCol = [0.72 0.78 0.86];  edgeCol = [0.55 0.62 0.72];
    lineCol = [0.13 0.29 0.55];

    stats = cell(1,2);
    for k = 1:2
        name = fields{k,1};  d = fields{k,2};  v = fields{k,3};
        avail = ~isnan(d) & ~isnan(v);
        anal  = avail & casc;

        s = struct();
        s.nAvailable = sum(avail);
        s.nAnalysed  = sum(anal);
        s.pAvailable = prctile(d(avail), [50 90 95 99]);
        s.pAnalysed  = prctile(d(anal),  [50 90 95 99]);
        s.fracAnalysedUnder1  = mean(d(anal) <= 1);
        s.fracAnalysedUnder5  = mean(d(anal) <= 5);
        s.fracAnalysedUnder10 = mean(d(anal) <= 10);
        s.meanAnalysed = mean(d(anal));
        stats{k} = s;
        R.(matlab.lang.makeValidName(name)) = s;

        fprintf('\n--- %s ---\n', name);
        fprintf('  available : n = %8d   median %5.2f km   p90 %5.2f   p95 %5.2f   p99 %5.2f\n', ...
            s.nAvailable, s.pAvailable(1), s.pAvailable(2), s.pAvailable(3), s.pAvailable(4));
        fprintf('  analysed  : n = %8d   median %5.2f km   p90 %5.2f   p95 %5.2f   p99 %5.2f\n', ...
            s.nAnalysed,  s.pAnalysed(1),  s.pAnalysed(2),  s.pAnalysed(3),  s.pAnalysed(4));
        fprintf('  analysed  : %.1f%% within 1 km, %.1f%% within 5 km, %.1f%% within 10 km, mean %.2f km\n', ...
            100*s.fracAnalysedUnder1, 100*s.fracAnalysedUnder5, 100*s.fracAnalysedUnder10, s.meanAnalysed);
    end

    for k = 1:2
        name = fields{k,1};  d = fields{k,2};  v = fields{k,3};
        avail = ~isnan(d) & ~isnan(v);
        s = stats{k};

        ax = nexttile(tl, k);
        h = histcounts(d(avail), edgesA, 'Normalization','probability');
        bar(ax, edgesA(1:end-1)+0.5, h, 1, 'FaceColor',fillCol, 'EdgeColor',edgeCol, 'LineWidth',0.3);
        dress(ax, [0 50], sprintf('%s  —  available, n = %s', name, comma(s.nAvailable)), ...
              s.pAvailable(1), k==1);
    end

    for k = 1:2
        name = fields{k,1};  d = fields{k,2};  v = fields{k,3};
        anal = ~isnan(d) & ~isnan(v) & casc;
        s = stats{k};

        ax = nexttile(tl, 2+k);
        h = histcounts(d(anal), edgesN, 'Normalization','probability');
        bar(ax, edgesN(1:end-1)+0.125, h, 1, 'FaceColor',lineCol, 'EdgeColor','none');
        dress(ax, [0 10], sprintf('%s  —  analysed, n = %s', name, comma(s.nAnalysed)), ...
              s.pAnalysed(1), k==1);
        text(ax, 0.97, 0.60, sprintf('%.1f%% within 1 km\n%.1f%% within 5 km\np99 = %.1f km', ...
             100*s.fracAnalysedUnder1, 100*s.fracAnalysedUnder5, s.pAnalysed(4)), ...
             'Units','normalized','HorizontalAlignment','right','VerticalAlignment','top', ...
             'FontSize',9,'Color',[0.30 0.30 0.30]);
    end

    title(tl, sprintf('Buoy to nearest good 1 km MODIS pixel, %d', yr), ...
          'FontWeight','normal','FontSize',13);
    subtitle(tl, ['the search accepts anything within 50 km (top); the matchups the three-way ' ...
                  'analysis actually uses are sub-kilometre (bottom, note the 0–10 km scale)'], ...
             'FontSize',9.5, 'Color',[0.35 0.35 0.35]);
    xlabel(tl, 'buoy to 1 km MODIS pixel (km)', 'FontSize',10.5);
    ylabel(tl, 'fraction of matchups', 'FontSize',10.5);

    if doSave
        out = fullfile(fileparts(fileparts(mfilename('fullpath'))), ...
                       'one_km_modis_three_way', sprintf('buoy_modis_separation_%d.pdf', yr));
        exportgraphics(fig, out, 'ContentType','vector');
        fprintf('\nWrote %s\n', out);
        R.figure = out;
    end
end

function dress(ax, xl, ttl, med, ~)
% One series per panel, so the title carries identity and no legend is needed.
    hold(ax,'on');
    yl = ylim(ax);
    plot(ax, [med med], yl, '--', 'Color',[0.85 0.33 0.10], 'LineWidth',1.3);
    text(ax, med + 0.02*diff(xl), yl(2)*0.93, sprintf(' median %.2f km', med), ...
        'Color',[0.85 0.33 0.10], 'FontSize',9, 'VerticalAlignment','top');
    ylim(ax, yl);
    grid(ax,'on'); ax.GridAlpha = 0.12; ax.Layer = 'top'; ax.Box = 'off';
    ax.FontSize = 10; xlim(ax, xl);
    title(ax, ttl, 'Interpreter','none', 'FontWeight','normal', 'FontSize',10.5);
end

function s = comma(n)
    s = regexprep(sprintf('%d', n), '(\d)(?=(\d{3})+$)', '$1,');
end
