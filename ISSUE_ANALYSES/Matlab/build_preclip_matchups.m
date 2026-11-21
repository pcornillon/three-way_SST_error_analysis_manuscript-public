function P = build_preclip_matchups(varargin)
% BUILD_PRECLIP_MATCHUPS  Matchup table after the cascade but before the 3sigma clip.
%
%   P = BUILD_PRECLIP_MATCHUPS() returns the "pre-clip" triple-matchup table:
%   the 2,959,813-row table produced by filter-cascade stages 1-4 of Section
%   6.2 (platform-type -> missing SST -> missing wind -> 3x3 all-valid MODIS ->
%   diurnal warming; order D86, 2026-11-05), with the wind-dependent cool-skin correction applied to the
%   convolved MODIS value and stored in a new column conv_modis_sst_cs. It does
%   NOT apply the iterative-3sigma clip (Section 6.4) -- that final stage is left
%   to the caller (via iterative_clip / three_way_sigma) so this one table can
%   serve every column of Table 2 (the Unclipped and MAD columns use the full
%   pre-clip table; the iterative-3sigma columns use its clipped subset).
%
%   The table is cached to
%       ~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_preclip.parquet
%   On the first call it is built from the ten per-year files (~minutes); on
%   later calls the cache is read back (~seconds).
%
%   P = BUILD_PRECLIP_MATCHUPS('Rebuild', true) forces a rebuild from the raw
%   per-year files even if the cache exists.
%
%   P = BUILD_PRECLIP_MATCHUPS('Generation', 'lonfix') uses the natural-neighbour,
%   longitude-fixed generation instead (D63); the AMSR-E column is then
%   L2eqa_AMSR_E_SST and the cache is matchups_preclip_lonfix.parquet in
%   ~/Data/three-way/lonfix_derived/. See MATCHUP_SOURCE. The table RETURNED
%   carries that column under the name l2eqa_amsre_sst (ALIAS_AMSRE_COLUMN), so
%   callers work unchanged; the file on disk keeps the true name.
%
%   See also THREE_WAY_SIGMA, ITERATIVE_CLIP, FILTER_MATCHUPS.

    p = inputParser;
    p.addParameter('Rebuild', false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Generation', 'v2', @(x) ischar(x) || isstring(x));
    p.parse(varargin{:});
    rebuild = logical(p.Results.Rebuild);

    S         = matchup_source(char(p.Results.Generation));
    aCol      = S.amsreCol;
    cacheFile = S.derived('preclip');
    if ~isfolder(S.outDir), mkdir(S.outDir); end

    if ~rebuild && isfile(cacheFile)
        P = alias_amsre_column(parquetread(cacheFile));
        fprintf('build_preclip_matchups: loaded cache (%d rows) from %s\n', ...
                height(P), cacheFile);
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
        % Stage 2: missing-SST filter; stage 3: missing-wind filter (D86).
        T = T(~isnan(T.buoy_sst) & ~isnan(T.(aCol)) & ~isnan(T.l2eqa_conv_modis_sst), :);
        T = T(~isnan(T.l2eqa_amsre_wind_speed), :);
        % Stage 4: 3x3 all-valid MODIS neighbourhood.
        T = T(cellfun(@(x) ~any(isnan(x)), T.l2eqa_modis_3x3), :);
        % Stage 5: diurnal-warming exclusion (10-16 h local AND wind < 6 m/s).
        h = T.l2eqa_local_hour; ws = T.l2eqa_amsre_wind_speed;
        T = T(~((h >= 10 & h <= 16) & (ws < 6)), :);

        parts{k} = T;
        fprintf('build_preclip_matchups: %d -> %d rows\n', yr, height(T));
        clear T
    end

    P = vertcat(parts{~cellfun(@isempty, parts)});
    if isfield(S, 'onePerCell') && S.onePerCell                % D85, Task #64
        [P, nAll] = one_per_satellite_cell(P);
        fprintf('one row per satellite cell: %d -> %d rows\n', nAll, height(P));
    end
    if isfield(S, 'onePerBuoy') && S.onePerBuoy                % D87, Task #65
        [P, nAll] = one_per_buoy_per_orbit(P, 'Rule', S.buoyRule);
        fprintf('one row per buoy per orbit: %d -> %d rows\n', nAll, height(P));
    end

    % Cool-skin correction (Donlon 2002) on the convolved MODIS value; add as
    % a new column, leaving the originals untouched.
    WS = P.l2eqa_amsre_wind_speed;
    dT_cs = -0.14 - 0.30 .* exp(-WS ./ 3.7);
    P.conv_modis_sst_cs = P.l2eqa_conv_modis_sst - dT_cs;

    parquetwrite(cacheFile, P);
    fprintf('build_preclip_matchups: built %d rows, cached to %s\n', ...
            height(P), cacheFile);
    P = alias_amsre_column(P);
end
