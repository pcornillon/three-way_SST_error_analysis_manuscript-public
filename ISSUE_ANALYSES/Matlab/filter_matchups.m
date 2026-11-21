function filter_matchups(varargin)
% FILTER_MATCHUPS  Apply the manuscript's full filter cascade and write the
%                  post-cascade triple-matchup table to a single parquet file.
%
%   Reproduces the filter cascade of Section 6.2 of the three-way SST
%   error-analysis manuscript (Table "tab:filter_cascade"), applied to the
%   per-year files
%       ~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_yyyy.parquet   (2002-2011)
%   and writes the surviving rows to
%       ~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_filtered.parquet
%
%   Cascade (D86, 2026-11-05: missing data before the 3x3 screen, and missing SST
%   and missing wind as separate stages; every stage is a per-row rule, so the
%   order changes only the intermediate counts). Targets are the v2 values for
%   the old order (D8) and are printed only where the stage is unchanged:
%     0. All raw matchups .................................... 77,980,509
%     1. Platform-type filter: keep iQuam types 2 (drifting)
%        and 3 (tropical moored) ............................. 45,472,832
%     2. Missing-SST filter: buoy_sst, the AMSR-E SST and
%        l2eqa_conv_modis_sst all non-NaN
%     3. Missing-wind filter: l2eqa_amsre_wind_speed non-NaN
%     4. 3x3 all-valid MODIS neighbourhood: all nine cells of
%        l2eqa_modis_3x3 non-NaN
%     5. Diurnal-warming exclusion: drop matchups with local
%        solar time in [10,16] h AND AMSR-E wind < 6 m/s ...... 2,959,813
%     -- cool-skin correction applied to convolved MODIS (value
%        correction, not a row filter; Eqs. coolskin/coolskin_apply)
%     6. Iterative 3-sigma clip on A - M_cs, to convergence .... 2,892,670
%
%   The cool-skin-corrected convolved MODIS value used as "M" in the
%   three-way analysis is added as a new column, conv_modis_sst_cs, so the
%   original columns are all preserved unchanged.
%
%   Usage:
%       filter_matchups                       % matchups_v2 (nearest-neighbour)
%       filter_matchups('Generation','lonfix')    % natural-neighbour, lon-fixed (D63)
%
%   'Generation' selects the generation through MATCHUP_SOURCE, which also fixes the
%   AMSR-E column (l2eqa_amsre_sst or L2eqa_AMSR_E_SST) and the output path. The
%   manuscript targets printed beside the counts are the v2 values.
%
%   Author: generated for P. Cornillon, three-way SST error-analysis project.

    p = inputParser;
    p.addParameter('Generation', 'v2', @(x) ischar(x) || isstring(x));
    p.parse(varargin{:});
    S       = matchup_source(char(p.Results.Generation));
    aCol    = S.amsreCol;
    outFile = S.derived('filtered');
    if ~isfolder(S.outDir), mkdir(S.outDir); end
    years   = 2002:2011;

    parts = cell(1, numel(years));
    n0=0; n1=0; n2=0; n3=0; n3b=0; n4=0;

    for k = 1:numel(years)
        yr = years(k);
        T = read_matchup_year(S, yr);
        if isempty(T), continue, end
        n0 = n0 + height(T);

        % --- Stage 1: platform-type filter (drifting=2, tropical moored=3) ---
        T = T(ismember(T.buoy_platform_type, [2 3]), :);
        n1 = n1 + height(T);

        % --- Stage 2: missing-SST filter (D86) ---
        keep = ~isnan(T.buoy_sst) ...
             & ~isnan(T.(aCol)) ...
             & ~isnan(T.l2eqa_conv_modis_sst);
        T = T(keep, :);
        n2 = n2 + height(T);

        % --- Stage 3: missing-wind filter (D86) ---
        T = T(~isnan(T.l2eqa_amsre_wind_speed), :);
        n3 = n3 + height(T);

        % --- Stage 4: 3x3 all-valid MODIS neighbourhood ---
        allValid = cellfun(@(x) ~any(isnan(x)), T.l2eqa_modis_3x3);
        T = T(allValid, :);
        n3b = n3b + height(T);

        % --- Stage 5: diurnal-warming exclusion ---
        h  = T.l2eqa_local_hour;
        ws = T.l2eqa_amsre_wind_speed;
        dw = (h >= 10 & h <= 16) & (ws < 6);
        T = T(~dw, :);
        n4 = n4 + height(T);

        parts{k} = T;
        fprintf('%d: kept %d after diurnal filter\n', yr, height(T));
        clear T
    end

    parts = parts(~cellfun(@isempty, parts));
    Combined = vertcat(parts{:});
    clear parts
    if isfield(S, 'onePerCell') && S.onePerCell                % D85, Task #64
        [Combined, nAll] = one_per_satellite_cell(Combined);
        fprintf('one row per satellite cell: %d -> %d rows\n', nAll, height(Combined));
    end
    nCell = height(Combined);
    if isfield(S, 'onePerBuoy') && S.onePerBuoy                % D87, Task #65
        [Combined, nAll] = one_per_buoy_per_orbit(Combined, 'Rule', S.buoyRule);
        fprintf('one row per buoy per orbit: %d -> %d rows\n', nAll, height(Combined));
    end
    nOne = height(Combined);

    % --- Cool-skin correction on the convolved MODIS value (Donlon 2002) ---
    %   dT_cs = -0.14 - 0.30*exp(-WS/3.7);   M_cs = M - dT_cs
    WS      = Combined.l2eqa_amsre_wind_speed;
    dT_cs   = -0.14 - 0.30 .* exp(-WS ./ 3.7);
    M_cs    = Combined.l2eqa_conv_modis_sst - dT_cs;
    Combined.conv_modis_sst_cs = M_cs;

    % --- Stage 6: iterative 3-sigma clip on A - M_cs, to convergence ---
    A    = Combined.(aCol);
    diff = A - M_cs;                 % residual driving the clip
    keep = true(size(diff));
    prevKept = -1;
    nIter = 0;
    while sum(keep) ~= prevKept
        prevKept = sum(keep);
        mu = mean(diff(keep));
        sd = std(diff(keep));
        keep = abs(diff - mu) < 3*sd;   % points with |x-mu| >= 3*sd removed
        nIter = nIter + 1;
    end
    Combined = Combined(keep, :);
    n5 = height(Combined);

    % --- Report cascade vs. manuscript targets ---
    fprintf('\n--- Filter cascade, source %s (N ; manuscript v2 target) ---\n', S.name);
    fprintf('raw       %10d   77980509\n', n0);
    fprintf('platform  %10d   45472832\n', n1);
    fprintf('missingSST%10d\n', n2);
    fprintf('missingWS %10d\n', n3);
    fprintf('3x3valid  %10d\n', n3b);
    fprintf('diurnal   %10d    2959813\n', n4);
    fprintf('onePerCell%10d\n', nCell);
    fprintf('onePerBuoy%10d\n', nOne);
    fprintf('iter3sig  %10d    2892670   (%d iterations)\n', n5, nIter);

    fprintf('\nWriting %d rows x %d columns to:\n  %s\n', ...
            height(Combined), width(Combined), outFile);
    parquetwrite(outFile, Combined);
    fprintf('Done.\n');
end
