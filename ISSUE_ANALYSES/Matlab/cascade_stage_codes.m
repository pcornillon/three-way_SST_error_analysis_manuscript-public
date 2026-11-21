function R = cascade_stage_codes(varargin)
%CASCADE_STAGE_CODES  For every raw matchup, where it left the filter cascade of Table 1.
%
%   R = CASCADE_STAGE_CODES() repeats the cascade of FILTER_MATCHUPS for generation
%   'pcmask1c' (the headline) on every row of the per-year 'pcmask' source files, carrying
%   each row's index through, and gives each row a code (Task #72, Peter, LOG.md P911-P912):
%
%     1 removed by the platform-type filter         5 removed by one matchup per satellite cell
%     2 removed by the missing-data filter           6 removed by one matchup per buoy per orbit
%       (SSTs and AMSR-E wind speed)                 7 removed by the iterative 3-sigma clip
%     3 removed by the 3x3 all-valid MODIS screen    8 kept: the headline set
%     4 removed by the diurnal-warming filter
%
%   Rows outside the analysis period (September 2002 - August 2011, D66) -- the files hold
%   July 2002 - October 2011 (D88) -- go through the same filters as a separate set and get
%   the code + 10 (11-18). The one-per selections are made within each set, as the headline
%   makes them within the period. The clip of the out-of-period set uses the final mean and
%   standard deviation of the headline clip, not a clip of its own, so that "the same
%   filters" means the same limits (|A - M_cs - mu| < 3 sd).
%
%   Writes cascade_stage_<yyyy>.parquet (columns row, the 1-based row of the source file,
%   and cascade_stage, uint8) to OutDir (default ~/Data/three-way/pcmask1c_derived/), and
%   prints the counts per code, the cascade they imply against Table 1, and whether the
%   code-8 rows are exactly the rows of the pcmask1c filtered table.
%
%   See also FILTER_MATCHUPS, ADD_CASCADE_STAGE_TO_MATCHUPS.

    p = inputParser;
    p.addParameter('OutDir', '');
    p.addParameter('Years', 2002:2011);
    p.addParameter('Nearest', false);     % Task #74: the same cascade on the nearest-neighbour AMSR-E
    p.parse(varargin{:});  o = p.Results;
    pre = 'cascade_stage';  if o.Nearest, pre = 'cascade_stage_nearest'; end
    S = matchup_source('pcmask1c');
    if isempty(o.OutDir), o.OutDir = S.outDir; end
    aCol = S.amsreCol;
    cols = {'year', 'month', 'buoy_platform_type', 'buoy_sst', aCol, 'l2eqa_conv_modis_sst', ...
            'l2eqa_amsre_wind_speed', 'l2eqa_modis_3x3', 'l2eqa_local_hour', 'orbit_number', ...
            'l2eqa_row', 'l2eqa_col', 'time_diff_hours', 'distance_km', 'buoy_lat', 'buoy_lon', ...
            'buoy_time_unix'};
    p0 = S.period(1) * 12 + S.period(2);  p1 = S.period(3) * 12 + S.period(4);

    code = cell(1, numel(o.Years));  pass = cell(1, numel(o.Years));
    for k = 1:numel(o.Years)
        y = o.Years(k);
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        if o.Nearest                       % masked nearest values from NEAREST_AMSRE_SIDECARS
            Q = parquetread(fullfile(o.OutDir, sprintf('amsre_nearest_%d.parquet', y)));
            if height(Q) ~= height(T), error('%d: nearest sidecar rows differ', y); end
            T.(aCol) = Q.L2eqa_AMSR_E_SST_nearest;
        end
        n = height(T);  c = zeros(n, 1, 'uint8');
        ym = double(T.year) * 12 + double(T.month);
        out = ym < p0 | ym > p1;
        alive = true(n, 1);
        % stage 1: platform type (drifting 2, tropical moored 3)
        r = alive & ~ismember(T.buoy_platform_type, [2 3]);  c(r) = 1;  alive(r) = false;
        % stage 2: missing SSTs or wind (D86)
        r = alive & (isnan(T.buoy_sst) | isnan(T.(aCol)) | isnan(T.l2eqa_conv_modis_sst) | ...
                     isnan(T.l2eqa_amsre_wind_speed));
        c(r) = 2;  alive(r) = false;
        % stage 3: 3x3 all-valid MODIS neighbourhood
        v = false(n, 1);  v(alive) = cellfun(@(x) ~any(isnan(x)), T.l2eqa_modis_3x3(alive));
        r = alive & ~v;  c(r) = 3;  alive(r) = false;
        % stage 4: diurnal warming (10-16 h local and wind < 6 m/s)
        r = alive & (T.l2eqa_local_hour >= 10 & T.l2eqa_local_hour <= 16) & (T.l2eqa_amsre_wind_speed < 6);
        c(r) = 4;  alive(r) = false;
        P = T(alive, setdiff(cols, {'l2eqa_modis_3x3'}, 'stable'));
        P.src_year = repmat(y, height(P), 1);  P.src_row = find(alive);  P.out = out(alive);
        code{k} = c;  pass{k} = P;
        fprintf('%d: %d rows (%d outside the period), %d through stage 4\n', y, n, nnz(out), height(P));
        clear T
    end

    P = vertcat(pass{:});  clear pass
    WS = P.l2eqa_amsre_wind_speed;
    P.d = double(P.(aCol)) - (P.l2eqa_conv_modis_sst - (-0.14 - 0.30 .* exp(-WS ./ 3.7)));
    stage = zeros(height(P), 1, 'uint8');
    mu = NaN;  sd = NaN;
    for set = [false true]                             % the period first: its clip limits are reused
        idx = find(P.out == set);
        Q = P(idx, :);  Q.k = (1:height(Q))';
        Q1 = one_per_satellite_cell(Q);
        Q2 = one_per_buoy_per_orbit(Q1, 'Rule', S.buoyRule);
        s = 5 * ones(height(Q), 1, 'uint8');
        s(Q1.k) = 6;
        if set == false
            keep = true(height(Q2), 1);  prev = -1;
            while nnz(keep) ~= prev
                prev = nnz(keep);  mu = mean(Q2.d(keep));  sd = std(Q2.d(keep));
                keep = abs(Q2.d - mu) < 3 * sd;
            end
            fprintf('headline clip: mu %.6f, sd %.6f\n', mu, sd);
        else
            keep = abs(Q2.d - mu) < 3 * sd;
        end
        s(Q2.k) = 7;  s(Q2.k(keep)) = 8;
        stage(idx) = s;
    end
    for k = 1:numel(o.Years)
        m = P.src_year == o.Years(k);
        code{k}(P.src_row(m)) = stage(m);
    end

    % codes + 10 outside the period, then write and report
    all = [];  allOut = [];
    for k = 1:numel(o.Years)
        y = o.Years(k);
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', {'year', 'month'});
        ym = double(T.year) * 12 + double(T.month);  out = ym < p0 | ym > p1;
        c = code{k};
        if any(c == 0), error('%d: %d rows without a code', y, nnz(c == 0)); end
        c(out) = c(out) + 10;
        W = table((1:numel(c))', c, 'VariableNames', {'row', pre});
        parquetwrite(fullfile(o.OutDir, sprintf('%s_%d.parquet', pre, y)), W);
        code{k} = c;  all = [all; c]; %#ok<AGROW>
        allOut = [allOut; out]; %#ok<AGROW>
    end
    fprintf('\n%5s %10s\n', 'code', 'rows');
    for c = [1:8 11:18], fprintf('%5d %10d\n', c, nnz(all == c)); end
    allOut = logical(allOut);  inP = all(~allOut);
    names = {'All raw (period)', 'after platform type', 'after missing data', 'after 3x3', ...
             'after diurnal warming', 'one per satellite cell', 'one per buoy per orbit', 'after 3-sigma clip'};
    fprintf('\nimplied cascade, analysis period (Table 1: 75050376 44014350 7534587 3279605 2521372 716948 502719 495187)\n');
    for j = 0:7, fprintf('  %-24s %10d\n', names{j + 1}, nnz(inP > j)); end
    outC = all(allOut) - 10;
    fprintf('implied cascade, outside the period\n');
    for j = 0:7, fprintf('  %-24s %10d\n', names{j + 1}, nnz(outC > j)); end

    K8 = P(stage == 8 & ~P.out, :);  W8 = K8.l2eqa_amsre_wind_speed;
    A8 = double(K8.(aCol));  M8 = K8.l2eqa_conv_modis_sst - (-0.14 - 0.30 .* exp(-W8 ./ 3.7));  B8 = double(K8.buoy_sst);
    V = [var(A8 - M8), var(A8 - B8), var(M8 - B8)];
    fprintf('\ncode 8 three-way: N %d, sigma A %.4f, M %.4f, B %.4f\n', numel(A8), sqrt((V(1) + V(2) - V(3)) / 2), ...
            sqrt((V(1) + V(3) - V(2)) / 2), sqrt((V(2) + V(3) - V(1)) / 2));
    if o.Nearest, R = struct('code', {code}, 'mu', mu, 'sd', sd); return, end
    % the code-8 rows against the headline filtered table
    F = parquetread(S.derived('filtered'), 'SelectedVariableNames', {'orbit_number', 'l2eqa_row', 'l2eqa_col', 'buoy_time_unix', 'buoy_sst'});
    key = @(T) [double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col) double(T.buoy_time_unix) round(double(T.buoy_sst) * 1e4)];
    K = P(stage == 8 & ~P.out, :);
    fprintf('\ncode 8: %d rows; filtered table %d rows; same rows: %d\n', height(K), height(F), ...
            isequal(sortrows(key(K)), sortrows(key(F))));
    R = struct('code', {code}, 'mu', mu, 'sd', sd);
end
