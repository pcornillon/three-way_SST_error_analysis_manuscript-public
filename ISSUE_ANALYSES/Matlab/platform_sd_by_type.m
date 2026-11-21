function R = platform_sd_by_type(gen)
%PLATFORM_SD_BY_TYPE  sd(A-B) and sd(M-B) per iQuam platform type, cascade without the platform filter.
%
%   R = PLATFORM_SD_BY_TYPE(GEN) applies every stage of BUILD_PRECLIP_MATCHUPS except
%   stage 1 (the platform-type filter) to the per-year matchups of MATCHUP_SOURCE(GEN)
%   (default 'pcmask1c'), including the one-row-per-cell (D85) and one-row-per-buoy-
%   per-orbit (D87) thinning and the cool-skin correction, and no outlier rejection.
%   It prints, for each platform type, N and sd(A-B), sd(M-B) pooled over 2002-2011 and
%   their range over the individual years, and the number of matchups of each type in
%   each year before and after the cascade.
%
%   Question (LOG P872, 2026-11-10, Peter's review answers A14 and A21): are the
%   Section 3.3 ranges "0.59-0.86 for ships and coastal moorings against 0.30-0.41 for
%   drifters and tropical moorings" pooled over the whole record, and what is the span
%   of each range over? How many high-resolution drifters are there, and when?
%
%   Platform types (iQuam): 1 ship, 2 drifter, 3 tropical moored, 4 coastal moored,
%   5 Argo, 6 high-resolution drifter, 7 (as present in the files).
%   See also BUILD_PRECLIP_MATCHUPS, PLATFORM_SD_VARIANTS.

    if nargin < 1, gen = 'pcmask1c'; end
    S = matchup_source(gen);  aCol = S.amsreCol;
    years = 2002:2011;  parts = {};  raw = {};
    for yr = years
        T = read_matchup_year(S, yr);
        if isempty(T), continue, end
        raw{end+1} = table(repmat(yr, height(T), 1), double(T.buoy_platform_type), ...
            'VariableNames', {'year', 'pt'}); %#ok<AGROW>
        T = T(~isnan(T.buoy_sst) & ~isnan(T.(aCol)) & ~isnan(T.l2eqa_conv_modis_sst), :);
        T = T(~isnan(T.l2eqa_amsre_wind_speed), :);
        T = T(cellfun(@(x) ~any(isnan(x)), T.l2eqa_modis_3x3), :);
        h = T.l2eqa_local_hour;  ws = T.l2eqa_amsre_wind_speed;
        T = T(~((h >= 10 & h <= 16) & (ws < 6)), :);
        T.year = repmat(yr, height(T), 1);
        parts{end+1} = T; %#ok<AGROW>
    end
    P = vertcat(parts{:});
    if isfield(S, 'onePerCell') && S.onePerCell, P = one_per_satellite_cell(P); end
    if isfield(S, 'onePerBuoy') && S.onePerBuoy, P = one_per_buoy_per_orbit(P, 'Rule', S.buoyRule); end
    WS = P.l2eqa_amsre_wind_speed;
    M = P.l2eqa_conv_modis_sst - (-0.14 - 0.30 .* exp(-WS ./ 3.7));
    AB = P.(aCol) - P.buoy_sst;  MB = M - P.buoy_sst;  pt = double(P.buoy_platform_type);

    fprintf('generation %s: %d matchups after the cascade without the platform filter, no clip\n', gen, height(P));
    fprintf('%-4s %9s %8s %8s   %-15s %-15s\n', 'type', 'N', 'sd(A-B)', 'sd(M-B)', 'yearly sd(A-B)', 'yearly sd(M-B)');
    types = unique(pt)';  R = struct('type', {}, 'N', {}, 'sdAB', {}, 'sdMB', {}, 'yrAB', {}, 'yrMB', {});
    for t = types
        k = pt == t;  ya = nan(size(years));  ym = ya;
        for j = 1:numel(years)
            kk = k & P.year == years(j);
            if nnz(kk) >= 30, ya(j) = std(AB(kk));  ym(j) = std(MB(kk)); end
        end
        fprintf('%-4d %9d %8.3f %8.3f   %6.3f-%-8.3f %6.3f-%-8.3f\n', t, nnz(k), std(AB(k)), std(MB(k)), ...
            min(ya), max(ya), min(ym), max(ym));
        R(end+1) = struct('type', t, 'N', nnz(k), 'sdAB', std(AB(k)), 'sdMB', std(MB(k)), ...
            'yrAB', ya, 'yrMB', ym); %#ok<AGROW>
    end
    Q = vertcat(raw{:});
    fprintf('\nmatchups per year and platform type, before -> after the cascade (no platform filter)\n');
    fprintf('%-6s', 'year');  fprintf('%16d', types);  fprintf('\n');
    for yr = years
        fprintf('%-6d', yr);
        for t = types
            fprintf('%16s', sprintf('%d->%d', nnz(Q.year == yr & Q.pt == t), nnz(P.year == yr & pt == t)));
        end
        fprintf('\n');
    end
end
