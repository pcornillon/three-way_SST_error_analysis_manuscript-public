function S = region_nadir_1km_modis(varargin)
% REGION_NADIR_1KM_MODIS  Near-nadir 1 km MODIS statistics for the six regions, vs mean SST.
%
%   Peter, 2026-10-11 (P9). For the filtered lonfix matchups (D66) within 'Nadir' L2eqa
%   pixels of nadir (default 20, i.e. l2eqa_col 96-135, the five central 8-px column
%   bins), per region R1-R6 (DEFINE_SIGMA_REGIONS on the lonfix caches, D64):
%
%     sdMB      sd(M1 - B), M1 = regridded_sst_center (the 1 km pixel nearest the buoy,
%               D58), cool-skin corrected (Donlon 2002), B = buoy_sst
%     sig9      rms over matchups of the sd of the 1 km regridded_sst values in the 9x9
%               block centred on that pixel -- a stand-in for "the 1 km pixels of the L2eqa
%               cell nearest the buoy": near nadir a 10 km L2eqa cell holds ~8 x 10 1 km
%               pixels, but the stored block is centred on the buoy's pixel, not on the cell,
%               and the cell membership itself is not in the parquet. Blocks with fewer than
%               'MinValid' (default 41) valid pixels are skipped; sig9full uses complete
%               blocks only.
%     meanSST   mean buoy SST
%
%   The 9x9 blocks are dropped from the derived tables, so they are read from the raw
%   per-year files and joined to the filtered rows on (orbit_number, l2eqa_row, l2eqa_col,
%   buoy_time_unix, buoy_sst, regridded_sst_center).
%
%   Writes region_nadir_1km_modis.pdf/.png to 'OutDir' (ISSUE_ANALYSES/orbit_position_dependence)
%   and caches S in the Dropbox lonfix folder.

    p = inputParser;
    p.addParameter('Nadir', 20, @isscalar);
    p.addParameter('MinValid', 41, @isscalar);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'orbit_position_dependence'), @ischar);
    p.parse(varargin{:});  opt = p.Results;
    G = matchup_source('lonfix');

    T = read_matchup_table(G.derived('filtered'), {'orbit_number', 'l2eqa_row', 'l2eqa_col', ...
        'buoy_time_unix', 'buoy_sst', 'regridded_sst_center', 'l2eqa_amsre_wind_speed', 'year'});
    col = double(T.l2eqa_col);  row = double(T.l2eqa_row);
    Rg = define_sigma_regions('DataDir', G.matDir, 'Plot', false, 'Save', false);  g = Rg(1).grid;
    ci = floor(col / g.colBin) + 1;  ri = floor(row / g.rowBin) + 1;
    inG = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;
    lin = nan(height(T), 1);  lin(inG) = sub2ind([g.nColBins g.nRowBins], ci(inG), ri(inG));
    reg = zeros(height(T), 1);
    for k = 1:numel(Rg), reg(inG & ismember(lin, find(Rg(k).mask))) = k; end

    nad = abs(col - 115.5) <= opt.Nadir & reg > 0 & isfinite(T.regridded_sst_center) & isfinite(T.buoy_sst);
    T = T(nad, :);  reg = reg(nad);  col = col(nad);
    fprintf('near nadir (|col - 115.5| <= %g, cols %d-%d): %d matchups\n', opt.Nadir, min(col), max(col), height(T));
    dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
    M1 = double(T.regridded_sst_center) - dT;  B = double(T.buoy_sst);
    key = [double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col) double(T.buoy_time_unix) ...
           round(double(T.buoy_sst) * 1e4) round(double(T.regridded_sst_center) * 1e4)];

    % ---- 9x9 blocks from the raw per-year files -------------------------
    s9 = nan(height(T), 1);  nv = zeros(height(T), 1);
    for y = unique(double(T.year))'
        f = fullfile(G.dataDir, sprintf('matchups_%d.parquet', y));
        R = parquetread(f, 'SelectedVariableNames', {'orbit_number', 'l2eqa_row', 'l2eqa_col', ...
                        'buoy_time_unix', 'buoy_sst', 'regridded_sst_center'});
        kr = [double(R.orbit_number) double(R.l2eqa_row) double(R.l2eqa_col) double(R.buoy_time_unix) ...
              round(double(R.buoy_sst) * 1e4) round(double(R.regridded_sst_center) * 1e4)];
        [hit, loc] = ismember(kr, key, 'rows');
        ds = parquetDatastore(f, 'SelectedVariableNames', {'regridded_sst_9x9'}, 'ReadSize', 'rowgroup');
        r = 0;
        while hasdata(ds)
            cc = read(ds).regridded_sst_9x9;  m = numel(cc);
            for i = find(hit(r+1:r+m))'
                x = cc{i};
                if numel(x) ~= 81, continue; end
                v = x(isfinite(x));
                nv(loc(r+i)) = numel(v);
                if numel(v) >= opt.MinValid, s9(loc(r+i)) = std(v); end
            end
            r = r + m;
        end
        fprintf('%d: %d raw rows, %d joined\n', y, height(R), nnz(hit));
    end
    fprintf('blocks: joined %d of %d; >= %d valid %d; complete %d\n', nnz(nv > 0), numel(nv), ...
            opt.MinValid, nnz(isfinite(s9)), nnz(nv == 81));

    % ---- per region ---------------------------------------------------------
    nR = numel(Rg);
    S = table('Size', [nR 9], 'VariableTypes', [{'string'} repmat({'double'}, 1, 8)], ...
              'VariableNames', {'region', 'N', 'meanSST', 'sdMB', 'N9', 'sig9', 'N9full', 'sig9full', 'medSig9'});
    for k = 1:nR
        w = reg == k;  w9 = w & isfinite(s9);  wf = w9 & nv == 81;
        S(k, :) = {Rg(k).name, nnz(w), mean(B(w)), std(M1(w) - B(w)), nnz(w9), sqrt(mean(s9(w9).^2)), ...
                   nnz(wf), sqrt(mean(s9(wf).^2)), median(s9(w9))};
    end
    disp(S)
    save(fullfile(G.matDir, 'region_nadir_1km_modis.mat'), 'S', 'opt');

    % ---- figure ---------------------------------------------------------------
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 24 10]);
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    c = lines(nR);
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    for k = 1:nR
        plot(ax, S.meanSST(k), S.sdMB(k), 'o', 'MarkerSize', 9, 'MarkerFaceColor', c(k, :), 'MarkerEdgeColor', 'k');
        text(ax, S.meanSST(k), S.sdMB(k), "  " + S.region(k), 'FontSize', 10);
    end
    xlabel(ax, 'mean buoy SST (^{\circ}C)');  ylabel(ax, 'sd(M_{1 km} - B) (^{\circ}C)');
    title(ax, {'sd(1 km MODIS - buoy), near nadir', sprintf('|x| \\leq %g L2eqa px; 1 km pixel nearest the buoy, cool-skin corrected', opt.Nadir)}, ...
          'FontWeight', 'normal', 'FontSize', 9);
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    for k = 1:nR
        plot(ax, S.meanSST(k), S.sig9(k), 'o', 'MarkerSize', 9, 'MarkerFaceColor', c(k, :), 'MarkerEdgeColor', 'k');
        plot(ax, S.meanSST(k), S.sig9full(k), 's', 'MarkerSize', 8, 'MarkerEdgeColor', c(k, :), 'LineWidth', 1.2);
        text(ax, S.meanSST(k), S.sig9(k), "  " + S.region(k), 'FontSize', 10);
    end
    xlabel(ax, 'mean buoy SST (^{\circ}C)');  ylabel(ax, 'rms within-block \sigma (^{\circ}C)');
    title(ax, {'\sigma of the 1 km SSTs in the 9 \times 9 block around the buoy, near nadir', ...
               sprintf('filled: blocks with \\geq %d valid pixels; open squares: complete blocks only', opt.MinValid)}, ...
          'FontWeight', 'normal', 'FontSize', 9);
    title(tl, 'Six regions, near-nadir lonfix filtered matchups, Sep 2002 - Aug 2011', 'FontSize', 10);
    exportgraphics(f, fullfile(opt.OutDir, 'region_nadir_1km_modis.png'), 'Resolution', 200);
    save_figure(f, opt.OutDir, 'region_nadir_1km_modis', 'pdf');
end
