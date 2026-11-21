function C = build_cloudbin_matchups(varargin)
% BUILD_CLOUDBIN_MATCHUPS  Matchup table retaining the 3x3 MODIS NaN count.
%
%   C = BUILD_CLOUDBIN_MATCHUPS() returns a slim matchup table built with every
%   stage of the Section 6.2 filter cascade EXCEPT stage 2 (the 3x3 all-valid
%   MODIS neighbourhood), and with the number of invalid cells in that
%   neighbourhood carried as a new column n3x3_nan (0-8).
%
%   Stage 2 is the one stage that cannot be applied here: it is exactly the
%   condition n3x3_nan == 0, so applying it would collapse the very
%   stratification this table exists to provide. The consequence worth
%   remembering is that
%
%       C(C.n3x3_nan == 0, :)  ==  build_preclip_matchups()
%
%   so the zero-NaN stratum of this table IS the manuscript's pre-clip table,
%   and every other stratum is data the manuscript's headline analysis excludes.
%   This is the stratification behind Figure 5 (sigma vs. 3x3 invalid count).
%
%   The centre cell is never invalid -- stage 3 requires a finite
%   l2eqa_conv_modis_sst -- so n3x3_nan runs 0 to 8, not 0 to 9.
%
%   Columns kept (the table is deliberately slim; the full 30-column table is
%   ~14 M rows and there is no reason to carry it):
%
%       l2eqa_amsre_sst      A  (L2eqa_AMSR_E_SST for 'Generation','lonfix')
%       conv_modis_sst_cs    M, cool-skin corrected as in BUILD_PRECLIP_MATCHUPS
%       buoy_sst             B
%       n3x3_nan             0-8 invalid cells in the 3x3 MODIS neighbourhood
%       l2eqa_lat/lon, l2eqa_amsre_wind_speed, is_day, year, month, orbit_number
%
%   Cached to
%       ~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_cloudbin.parquet
%   The first call builds it from the ten per-year files (~minutes); later calls
%   read the cache back (~seconds).
%
%   C = BUILD_CLOUDBIN_MATCHUPS('Rebuild', true) forces a rebuild.
%   C = BUILD_CLOUDBIN_MATCHUPS('Generation', 'lonfix') uses the natural-neighbour,
%   longitude-fixed generation (D63); see MATCHUP_SOURCE.
%
%   See also BUILD_PRECLIP_MATCHUPS, PLOT_SAT_BUOY_DIFF_SCATTER.

    p = inputParser;
    p.addParameter('Rebuild', false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Generation', 'v2', @(x) ischar(x) || isstring(x));
    p.parse(varargin{:});
    rebuild = logical(p.Results.Rebuild);

    S         = matchup_source(char(p.Results.Generation));
    aCol      = S.amsreCol;
    cacheFile = S.derived('cloudbin');
    if ~isfolder(S.outDir), mkdir(S.outDir); end

    if ~rebuild && isfile(cacheFile)
        C = parquetread(cacheFile);
        fprintf('build_cloudbin_matchups: loaded cache (%d rows) from %s\n', ...
                height(C), cacheFile);
        return
    end

    years = 2002:2011;
    parts = cell(1, numel(years));
    for k = 1:numel(years)
        yr = years(k);
        T = read_matchup_year(S, yr);
        if isempty(T), continue, end

        % Stage 1: platform-type filter (drifting = 2, tropical moored = 3).
        T = T(ismember(T.buoy_platform_type, [2 3]), :);
        % Stage 2 (3x3 all-valid) DELIBERATELY NOT APPLIED -- see the help above.
        % Stage 3: missing-SST and missing-wind filter.
        T = T(~isnan(T.buoy_sst) & ~isnan(T.(aCol)) ...
            & ~isnan(T.l2eqa_conv_modis_sst) & ~isnan(T.l2eqa_amsre_wind_speed), :);
        % Stage 4: diurnal-warming exclusion (10-16 h local AND wind < 6 m/s).
        h = T.l2eqa_local_hour; ws = T.l2eqa_amsre_wind_speed;
        T = T(~((h >= 10 & h <= 16) & (ws < 6)), :);

        % Cool-skin correction (Donlon 2002), identical to build_preclip_matchups.
        WS    = T.l2eqa_amsre_wind_speed;
        dT_cs = -0.14 - 0.30 .* exp(-WS ./ 3.7);

        % Invalid-cell count in the 3x3 MODIS neighbourhood.
        X = reshape(cell2mat(T.l2eqa_modis_3x3), 9, [])';
        nNaN = uint8(sum(isnan(X), 2));

        parts{k} = table(T.(aCol), T.l2eqa_conv_modis_sst - dT_cs, ...
                         T.buoy_sst, nNaN, T.l2eqa_lat, T.l2eqa_lon, WS, ...
                         T.is_day, T.year, T.month, T.orbit_number, ...
                         T.l2eqa_row, T.l2eqa_col, T.time_diff_hours, T.distance_km, ...
                         T.buoy_lat, T.buoy_lon, T.buoy_time_unix, T.buoy_platform_type, ...  % D87
                         'VariableNames', {aCol,'conv_modis_sst_cs', ...
                         'buoy_sst','n3x3_nan','l2eqa_lat','l2eqa_lon', ...
                         'l2eqa_amsre_wind_speed','is_day','year','month','orbit_number', ...
                         'l2eqa_row','l2eqa_col','time_diff_hours','distance_km', ...
                         'buoy_lat','buoy_lon','buoy_time_unix','buoy_platform_type'});
        fprintf('build_cloudbin_matchups: %d -> %d rows\n', yr, height(parts{k}));
        clear T X
    end

    C = vertcat(parts{~cellfun(@isempty, parts)});
    if isfield(S, 'onePerCell') && S.onePerCell                % D85, Task #64
        [C, nAll] = one_per_satellite_cell(C);
        fprintf('one row per satellite cell: %d -> %d rows\n', nAll, height(C));
    end
    if isfield(S, 'onePerBuoy') && S.onePerBuoy                % D87, Task #65
        % Within each 3x3 NaN-count stratum, so that the 0-NaN stratum is the pre-clip table
        % (the NaN count is not a property of the buoy, so a pooled dedupe could keep a buoy's
        % cloudier-neighbour report in place of its clear one).
        nAll = height(C);  parts = {};
        for q = unique(C.n3x3_nan)'
            parts{end + 1} = one_per_buoy_per_orbit(C(C.n3x3_nan == q, :), 'Rule', S.buoyRule); %#ok<AGROW>
        end
        C = vertcat(parts{:});
        fprintf('one row per buoy per orbit (within each NaN-count stratum): %d -> %d rows\n', nAll, height(C));
    end
    parquetwrite(cacheFile, C);
    fprintf('build_cloudbin_matchups: built %d rows, cached to %s\n', ...
            height(C), cacheFile);
    fprintf('  n3x3_nan histogram: ');
    fprintf('%d ', histcounts(double(C.n3x3_nan), -0.5:1:8.5));
    fprintf('\n');
end
