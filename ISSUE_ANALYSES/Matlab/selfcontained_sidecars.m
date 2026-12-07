function selfcontained_sidecars(varargin)
%SELFCONTAINED_SIDECARS  The three columns that make the source files self-contained (Task #80).
%
%   SELFCONTAINED_SIDECARS() writes, for each per-year source file of the current version
%   (matchup_source('pcmask1c'), PCC-matchups_natural_pcmask/), a sidecar
%   selfcontained_<yyyy>.parquet in matchup_source('pcmask1c').outDir with one row per source row,
%   in source order:
%     row                1-based source row
%     conv_modis_sst_cs  l2eqa_conv_modis_sst - dT_cs, dT_cs = -0.14 - 0.30 exp(-wind/3.7) (Donlon
%                        2002), exactly as BUILD_PRECLIP_MATCHUPS and BUILD_CLOUDBIN_MATCHUPS; every row
%     n3x3_nan           uint8, invalid cells in l2eqa_modis_3x3 (0-9 over all rows; 0-8 in the cloudbin
%                        table, whose stage 3 requires a valid centre); 255 where the 3x3 is not 9 values
%     in_cloudbin        logical, the row is in the cloudbin table (the cascade without stage 2, one per
%                        satellite cell, then one per buoy per orbit within each n3x3_nan stratum; Figure
%                        cloud_proximity), replayed here with the row carried through
%
%   Refuses to write unless the replayed cloudbin rows equal the cached pcmask1c cloudbin table
%   (count, and A, M, B, n3x3_nan, keys row for row after sorting), and the source rows with
%   cascade_stage 8 carry the conv_modis_sst_cs of the cached filtered table.
%   Options: 'Years' (2002:2011).

    p = inputParser;
    p.addParameter('Years', 2002:2011);
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');  aCol = S.amsreCol;
    p0 = S.period(1) * 12 + S.period(2);  p1 = S.period(3) * 12 + S.period(4);
    cols = {'year', 'month', 'buoy_platform_type', 'buoy_sst', aCol, 'l2eqa_conv_modis_sst', ...
            'l2eqa_amsre_wind_speed', 'l2eqa_local_hour', 'l2eqa_modis_3x3', 'l2eqa_lat', 'l2eqa_lon', ...
            'is_day', 'orbit_number', 'l2eqa_row', 'l2eqa_col', 'time_diff_hours', 'distance_km', ...
            'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'cascade_stage'};
    side = cell(1, numel(o.Years));  parts = cell(1, numel(o.Years));  head = cell(1, numel(o.Years));
    for k = 1:numel(o.Years)
        y = o.Years(k);  t = tic;
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        n = height(T);
        WS = T.l2eqa_amsre_wind_speed;
        cs = T.l2eqa_conv_modis_sst - (-0.14 - 0.30 .* exp(-WS ./ 3.7));
        L = cellfun(@numel, T.l2eqa_modis_3x3);
        nn = repmat(uint8(255), n, 1);
        g9 = L == 9;
        X = reshape(cell2mat(T.l2eqa_modis_3x3(g9)), 9, [])';
        nn(g9) = uint8(sum(isnan(X), 2));
        side{k} = table((1:n)', cs, nn, false(n, 1), 'VariableNames', {'row', 'conv_modis_sst_cs', 'n3x3_nan', 'in_cloudbin'});
        head{k} = [repmat(y, nnz(T.cascade_stage == 8), 1), find(T.cascade_stage == 8)];
        % the cloudbin cascade, as BUILD_CLOUDBIN_MATCHUPS (rows inside the study period only, D66)
        ym = double(T.year) * 12 + double(T.month);
        r = (1:n)';
        keep = ym >= p0 & ym <= p1 & ismember(T.buoy_platform_type, [2 3]) & ~isnan(T.buoy_sst) & ...
               ~isnan(T.(aCol)) & ~isnan(T.l2eqa_conv_modis_sst) & ~isnan(WS);
        h = T.l2eqa_local_hour;
        keep = keep & ~((h >= 10 & h <= 16) & (WS < 6));
        T = T(keep, :);
        parts{k} = table(T.(aCol), cs(keep), T.buoy_sst, nn(keep), T.l2eqa_lat, T.l2eqa_lon, ...
            T.l2eqa_amsre_wind_speed, T.is_day, T.year, T.month, T.orbit_number, T.l2eqa_row, T.l2eqa_col, ...
            T.time_diff_hours, T.distance_km, T.buoy_lat, T.buoy_lon, T.buoy_time_unix, T.buoy_platform_type, ...
            repmat(y, nnz(keep), 1), r(keep), ...
            'VariableNames', {aCol, 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan', 'l2eqa_lat', 'l2eqa_lon', ...
            'l2eqa_amsre_wind_speed', 'is_day', 'year', 'month', 'orbit_number', 'l2eqa_row', 'l2eqa_col', ...
            'time_diff_hours', 'distance_km', 'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'buoy_platform_type', ...
            'src_year', 'src_row'});
        fprintf('%d: %d rows; n3x3 not 9 values in %d; cloudbin cascade keeps %d (%.1f min)\n', ...
            y, n, nnz(~g9), height(parts{k}), toc(t) / 60);
        clear T X
    end
    C = vertcat(parts{:});
    [C, nAll] = one_per_satellite_cell(C);
    fprintf('one row per satellite cell: %d -> %d rows\n', nAll, height(C));
    nAll = height(C);  q = {};
    for s = unique(C.n3x3_nan)'
        q{end + 1} = one_per_buoy_per_orbit(C(C.n3x3_nan == s, :), 'Rule', S.buoyRule); %#ok<AGROW>
    end
    C = vertcat(q{:});
    fprintf('one row per buoy per orbit (within each stratum): %d -> %d rows\n', nAll, height(C));

    % check 1: the replay equals the cached cloudbin table
    K = parquetread(S.derived('cloudbin'));
    key = {'orbit_number', 'buoy_time_unix', 'buoy_lat', 'buoy_lon', 'l2eqa_row', 'l2eqa_col'};
    val = {aCol, 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan'};
    a = sortrows(C(:, [key val]), key);  b = sortrows(K(:, [key val]), key);
    ok1 = height(C) == height(K) && isequaln(a, b);
    fprintf('check 1, replay = cached cloudbin table (%d rows): %s\n', height(K), string(ok1));
    % check 2: conv_modis_sst_cs on the headline rows equals the cached filtered table
    H = vertcat(head{:});
    F = parquetread(S.derived('filtered'), 'SelectedVariableNames', [key {'conv_modis_sst_cs'}]);
    G = [];
    for k = 1:numel(o.Years)
        y = o.Years(k);
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', key);
        j = H(H(:, 1) == y, 2);
        Tj = T(j, :);  Tj.conv_modis_sst_cs = side{k}.conv_modis_sst_cs(j);
        G = [G; Tj]; %#ok<AGROW>
    end
    ok2 = height(G) == height(F) && isequaln(sortrows(G, key), sortrows(F, key));
    fprintf('check 2, headline conv_modis_sst_cs = cached filtered table (%d rows): %s\n', height(F), string(ok2));
    if ~(ok1 && ok2), error('checks failed; no sidecar written'); end

    for k = 1:numel(o.Years)
        y = o.Years(k);
        j = C.src_row(C.src_year == y);
        side{k}.in_cloudbin(j) = true;
        f = fullfile(S.outDir, sprintf('selfcontained_%d.parquet', y));
        parquetwrite(f, side{k});
        fprintf('%d: wrote %s (in_cloudbin %d)\n', y, f, numel(j));
    end
end
