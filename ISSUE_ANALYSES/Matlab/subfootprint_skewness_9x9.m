function R = subfootprint_skewness_9x9(mode, years)
% SUBFOOTPRINT_SKEWNESS_9X9  Is the skew of the 1 km MODIS differences cloud?
%
%   SUBFOOTPRINT_SKEWNESS_9X9('cache', 2005)        one year's invalid-pixel counts
%   R = SUBFOOTPRINT_SKEWNESS_9X9('analyse', 2002:2011)
%
%   Task #41, Peter 2026-10-01 (session 48e37de8, P8). SUBFOOTPRINT_SKEWNESS found
%   the 1 km MODIS value cold-skewed against everything else, most strongly against
%   the buoy. Residual cloud in single pixels and genuine cold small-scale structure
%   both predict that. They differ in one respect: cloud contamination should be
%   worst next to cloud. So the skewness is stratified by how many of the 81 pixels
%   in the 9x9 block of regridded_sst_9x9 around the matchup are invalid (NaN). If
%   the skew falls toward zero as the block clears, it was cloud.
%
%   'cache' reads one year's parquet and writes, for exactly the rows of
%   THREE_WAY_COMPARISON_MULTIYEAR's cache three_way_src_v2_YYYY.mat, the count of
%   NaN pixels among the 81 (int8; -1 where the block is missing). The 9x9 column
%   is too large to hold whole -- ~8M rows x 81 doubles -- so it is read one row
%   group at a time and reduced on the fly. The row mask is rebuilt from the same
%   columns and rules as LOAD_YEAR in that function, and the result is checked
%   against the cached central value before it is saved.
%
%   'analyse' joins the counts to the cached rows and prints the skewness of each
%   difference by invalid-pixel bin, all / day / night, plus a figure.
%
%   'clearplots' (P11) keeps only matchups whose 9x9 block has no invalid pixel and
%   draws one figure for day and one for night: each difference minus that
%   stratum's mean, against its mirror image, log scale.

    if nargin < 2 || isempty(years), years = 2002:2011; end
    cacheDir = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis');
    switch mode
        case 'cache',   for y = years, cache_year(y, cacheDir); end;  R = [];
        case 'analyse', R = analyse(years, cacheDir, 0);
        case 'clearplots', R = clear_plots(years, cacheDir);
        otherwise, error('mode is ''cache'', ''analyse'' or ''clearplots''');
    end
end

% ===================================================================== %
function cache_year(y, cacheDir)
    cf = fullfile(cacheDir, sprintf('subfootprint_nbad81_%d.mat', y));
    if isfile(cf), fprintf('%d: cached already\n', y); return; end
    newF = sprintf('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_%d.parquet', y);
    oldF = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                    sprintf('matchups_%d.parquet', y));
    t0 = tic;

    % --- the row mask, exactly as LOAD_YEAR in THREE_WAY_COMPARISON_MULTIYEAR ---
    N = parquetread(newF, 'SelectedVariableNames', ...
        {'buoy_sst','buoy_platform_type','l2eqa_modis_3x3','l2eqa_modis_sst', ...
         'l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed','l2eqa_local_hour', ...
         'L2eqa_AMSR_E_SST','regridded_sst_center','SST_In_center'});
    O = parquetread(oldF, 'SelectedVariableNames', {'l2eqa_amsre_sst'});
    if height(N) ~= height(O), error('%d: row counts differ', y); end
    WS = N.l2eqa_amsre_wind_speed;
    v3 = cellfun(@(x) ~any(isnan(x)), N.l2eqa_modis_3x3);
    dw = (N.l2eqa_local_hour >= 10 & N.l2eqa_local_hour <= 16) & (WS < 6);
    keep = ismember(N.buoy_platform_type,[2 3]) & v3 & ~isnan(N.buoy_sst) & ~isnan(WS) & ~dw;
    cols = {N.l2eqa_conv_modis_sst, N.l2eqa_modis_sst, N.L2eqa_AMSR_E_SST, ...
            N.regridded_sst_center, N.SST_In_center, O.l2eqa_amsre_sst};
    for k = 1:numel(cols), keep = keep & ~isnan(cols{k}); end
    centre = N.regridded_sst_center;
    nRows = height(N);
    clear N O cols
    fprintf('%d: %d rows, %d kept (%.0f s)\n', y, nRows, sum(keep), toc(t0));

    % --- the 9x9 column, one row group at a time ---
    ds = parquetDatastore(newF, 'SelectedVariableNames', {'regridded_sst_9x9'}, ...
                          'ReadSize', 'rowgroup');
    nBad = zeros(nRows, 1, 'int8');
    mid  = nan(nRows, 1);                     % element 41, to check orientation
    r = 0;
    while hasdata(ds)
        T = read(ds);  c = T.regridded_sst_9x9;  m = numel(c);
        nb = -ones(m,1,'int8');  md = nan(m,1);
        for i = 1:m
            x = c{i};
            if numel(x) == 81, nb(i) = sum(isnan(x(:))); md(i) = x(41); end
        end
        nBad(r+1:r+m) = nb;  mid(r+1:r+m) = md;  r = r + m;
    end
    if r ~= nRows, error('%d: 9x9 column has %d rows, table %d', y, r, nRows); end

    % --- checks before saving ---
    ok = keep & ~isnan(mid);
    centreMatch = mean(abs(mid(ok) - centre(ok)) < 1e-4);
    fprintf('%d: element 41 equals regridded_sst_center in %.4f of kept rows\n', y, centreMatch);
    S = load(fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y)), 'Mreg','wind');
    if numel(S.Mreg) ~= sum(keep), error('%d: %d kept rows vs %d cached', y, sum(keep), numel(S.Mreg)); end
    nBad = nBad(keep);
    fprintf('%d: rows match the v2 cache (%d); missing blocks %d; done in %.0f s\n', ...
            y, numel(nBad), sum(nBad < 0), toc(t0));
    save(cf, 'nBad', 'centreMatch');
end

% ===================================================================== %
function R = analyse(years, cacheDir, nBoot)
    if nargin < 3, nBoot = 200; end
    P = struct('B',[],'Anat',[],'Mconv',[],'Ml2',[],'Mreg',[],'isDay',[],'yr',[]);  nBad = [];
    f = fieldnames(P);
    for y = years
        S = load(fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y)), f{:});
        for k = 1:numel(f), P.(f{k}) = [P.(f{k}); S.(f{k})]; end
        C = load(fullfile(cacheDir, sprintf('subfootprint_nbad81_%d.mat', y)), 'nBad');
        nBad = [nBad; double(C.nBad)]; %#ok<AGROW>
    end
    fprintf('loaded %d rows; block missing in %d\n', numel(nBad), sum(nBad < 0));

    name = {'M1 - A','M1 - MA','M1 - M10','B - A','B - MA','MA - A (control)', ...
            'B - M1','B - M10'};
    D = [P.Mreg-P.Anat, P.Mreg-P.Mconv, P.Mreg-P.Ml2, P.B-P.Anat, P.B-P.Mconv, ...
         P.Mconv-P.Anat, P.B-P.Mreg, P.B-P.Ml2];

    edges = [0 1 5 10 20 40 82];              % bins: 0, 1-4, 5-9, 10-19, 20-39, 40-81
    lab = {'0','1-4','5-9','10-19','20-39','40-81'};
    nb = numel(lab);
    bin = discretize(nBad, edges);            % NaN for missing blocks
    fprintf('\ninvalid pixels of 81:'); fprintf(' %9s', lab{:});
    fprintf('\nrows               :'); fprintf(' %9d', accumarray(bin(~isnan(bin)), 1, [nb 1]));
    fprintf('\n');

    sub = {'all', true(size(nBad)); 'day', P.isDay==1; 'night', P.isDay==0};
    R.name = name; R.binLabel = lab; R.years = years;
    for s = 1:size(sub,1)
        p = nan(numel(name), nb);  k3 = p;  sd = p;  nn = p;  seB = p;  seY = p;
        for b = 1:nb
            m = sub{s,2} & bin == b;
            yrs = P.yr(m);
            for k = 1:numel(name)
                x = D(m,k);  ok = ~isnan(x);  x = x(ok);  yk = yrs(ok);
                if numel(x) < 1000, continue; end
                p(k,b)  = p1p99(x);
                k3(k,b) = mean((x - mean(x)).^3);
                sd(k,b) = std(x);  nn(k,b) = numel(x);
                % Row-wise i.i.d. bootstrap (P12): a FLOOR on the sampling
                % uncertainty, since matchups are not independent.
                % Off by default since P13: Peter asked for the year-to-year bars only.
                if nBoot > 0
                    rng(42 + 100*s + 10*b + k);
                    pb = zeros(nBoot,1);
                    for r = 1:nBoot, pb(r) = p1p99(x(randi(numel(x), numel(x), 1))); end
                    seB(k,b) = std(pb);
                end
                % Year-to-year: the ten per-year values, sd / sqrt(10). Years are
                % far closer to independent than rows, so this is the rough check
                % on how much the bootstrap understates.
                py = arrayfun(@(y) p1p99(x(yk==y)), years);
                seY(k,b) = std(py) / sqrt(numel(years));
            end
        end
        R.(sub{s,1}) = struct('p1p99',p,'k3',k3,'sd',sd,'n',nn,'seBoot',seB,'seYear',seY);
        fprintf('\n[%s] p1/p99 skewness by invalid-pixel bin (N per bin: %s)\n%-17s', ...
                sub{s,1}, strjoin(arrayfun(@(v) sprintf('%d',v), nn(1,:), 'UniformOutput', false), ', '), '');
        fprintf(' %9s', lab{:}); fprintf('\n');
        for k = 1:numel(name), fprintf('%-17s', name{k}); fprintf(' %+9.3f', p(k,:)); fprintf('\n'); end
        fprintf('[%s] third cumulant (degC^3)\n', sub{s,1});
        for k = 1:numel(name), fprintf('%-17s', name{k}); fprintf(' %+9.4f', k3(k,:)); fprintf('\n'); end
        fprintf('[%s] sd (degC)\n', sub{s,1});
        for k = 1:numel(name), fprintf('%-17s', name{k}); fprintf(' %9.4f', sd(k,:)); fprintf('\n'); end
        if nBoot > 0
            fprintf('[%s] p1/p99 standard error, i.i.d. bootstrap (%d replicates)\n', sub{s,1}, nBoot);
            for k = 1:numel(name), fprintf('%-17s', name{k}); fprintf(' %9.4f', seB(k,:)); fprintf('\n'); end
        end
        fprintf('[%s] p1/p99 standard error, year-to-year sd/sqrt(%d)\n', sub{s,1}, numel(years));
        for k = 1:numel(name), fprintf('%-17s', name{k}); fprintf(' %9.4f', seY(k,:)); fprintf('\n'); end
    end

    % Figure: p1/p99 skewness against bin, one panel per difference, day and night.
    fig = figure('Visible','off','Position',[0 0 1700 750]);
    for k = 1:numel(name)
        ax = subplot(2,4,k); hold(ax,'on');
        dx = 0.12;                            % offset so the bars do not overlap
        errorbar(ax, (1:nb)-dx, R.day.p1p99(k,:),   1.96*R.day.seYear(k,:),   '-s', ...
                 'Color',[0.85 0.33 0.10], 'CapSize',3, 'DisplayName','day');
        errorbar(ax, (1:nb),    R.all.p1p99(k,:),   1.96*R.all.seYear(k,:),   'k-o', ...
                 'LineWidth',1.4, 'CapSize',3, 'DisplayName','all');
        errorbar(ax, (1:nb)+dx, R.night.p1p99(k,:), 1.96*R.night.seYear(k,:), '-^', ...
                 'Color',[0.00 0.45 0.74], 'CapSize',3, 'DisplayName','night');
        yline(ax, 0, ':', 'HandleVisibility','off');
        set(ax,'XTick',1:nb,'XTickLabel',lab); xlim(ax,[0.5 nb+0.5]); grid(ax,'on');
        title(ax, name{k}); xlabel(ax,'invalid 1 km pixels of 81');
        if k == 1, ylabel(ax,'p1/p99 skewness'); legend(ax,'Location','best'); end
    end
    sgtitle(fig, {'Skewness of each difference against the number of invalid pixels in the 9×9 block', ...
                 sprintf('bars: ±1.96 SE from the spread of the %d per-year values, sd/sqrt(%d)', numel(years), numel(years))});
    out = fullfile(fileparts(mfilename('fullpath')), '..', 'subfootprint_skewness', ...
                   'skewness_by_invalid_pixels.png');
    exportgraphics(fig, out, 'Resolution', 150);  close(fig);
    save(fullfile(cacheDir, 'subfootprint_skewness_9x9.mat'), '-struct', 'R');
    fprintf('\nsaved figure and result struct\n');
end

% ===================================================================== %
function R = clear_plots(years, cacheDir)
    P = struct('B',[],'Anat',[],'Mconv',[],'Ml2',[],'Mreg',[],'isDay',[]);  nBad = [];
    f = fieldnames(P);
    for y = years
        S = load(fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y)), f{:});
        for k = 1:numel(f), P.(f{k}) = [P.(f{k}); S.(f{k})]; end
        C = load(fullfile(cacheDir, sprintf('subfootprint_nbad81_%d.mat', y)), 'nBad');
        nBad = [nBad; double(C.nBad)]; %#ok<AGROW>
    end
    name = {'M1 - A','M1 - MA','M1 - M10','B - A','B - MA','MA - A (control)', ...
            'B - M1','B - M10'};
    D = [P.Mreg-P.Anat, P.Mreg-P.Mconv, P.Mreg-P.Ml2, P.B-P.Anat, P.B-P.Mconv, ...
         P.Mconv-P.Anat, P.B-P.Mreg, P.B-P.Ml2];
    clear0 = nBad == 0;
    outDir = fullfile(fileparts(mfilename('fullpath')), '..', 'subfootprint_skewness');
    strata = {'day',   clear0 & P.isDay==1, [0.85 0.33 0.10], 'DAY';
              'night', clear0 & P.isDay==0, [0.00 0.45 0.74], 'NIGHT'};
    R.name = name;
    for s = 1:2
        X = D(strata{s,2}, :);
        mu = mean(X, 1, 'omitnan');
        X = X - mu;
        fprintf('\n[%s, clear 9x9] N = %d\n%-17s %9s %8s %8s %9s\n', strata{s,1}, size(X,1), ...
                'difference','mean','sd','p1/p99','k3');
        p = nan(1,numel(name)); k3 = p; sd = p;
        for k = 1:numel(name)
            x = X(~isnan(X(:,k)),k);
            q = prctile(x, [1 50 99]);
            p(k) = (q(3) + q(1) - 2*q(2)) / (q(3) - q(1));
            k3(k) = mean(x.^3);  sd(k) = std(x);
            fprintf('%-17s %+9.4f %8.4f %+8.3f %+9.4f\n', name{k}, mu(k), sd(k), p(k), k3(k));
        end
        R.(strata{s,1}) = struct('n', size(X,1), 'mean', mu, 'sd', sd, 'p1p99', p, 'k3', k3);

        edges = -3:0.02:3;  c = edges(1:end-1) + 0.01;  col = strata{s,3};
        fig = figure('Visible','off','Position',[0 0 1950 850]);
        for k = 1:numel(name)
            ax = subplot(2,4,k); hold(ax,'on');
            h = histcounts(X(~isnan(X(:,k)),k), edges, 'Normalization','pdf');
            semilogy(ax, c, h, '-', 'Color', col, 'LineWidth', 1.2, 'DisplayName','distribution');
            semilogy(ax, c, fliplr(h), '--', 'Color', 0.45*col, 'LineWidth', 0.8, ...
                     'DisplayName','mirror image');
            set(ax,'YScale','log'); ylim(ax,[1e-5 5]); xlim(ax,[-3 3]); grid(ax,'on');
            xline(ax, 0, ':', 'HandleVisibility','off');
            title(ax, sprintf('%s   p1/p99 %+.3f', name{k}, p(k)));
            xlabel(ax, 'difference − mean (°C)');
            if k == 1, ylabel(ax,'pdf'); legend(ax,'Location','southwest','FontSize',8); end
        end
        sgtitle(fig, sprintf('%s rows, 9×9 block fully clear (N = %d), %s mean removed', ...
                strata{s,4}, size(X,1), lower(strata{s,4})));
        exportgraphics(fig, fullfile(outDir, sprintf('subfootprint_skewness_clear9x9_%s.png', ...
                       strata{s,1})), 'Resolution', 150);
        close(fig);
    end
end

% ===================================================================== %
function s = p1p99(x)
    q = prctile(x, [1 50 99]);
    s = (q(3) + q(1) - 2*q(2)) / (q(3) - q(1));
end
