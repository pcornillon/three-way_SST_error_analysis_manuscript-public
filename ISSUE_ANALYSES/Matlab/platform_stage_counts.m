function C = platform_stage_counts(gen)
%PLATFORM_STAGE_COUNTS  Matchups of each iQuam platform type left after each cascade stage.
%
%   C = PLATFORM_STAGE_COUNTS(GEN) follows PLATFORM_SD_BY_TYPE stage by stage on the per-year
%   matchups of MATCHUP_SOURCE(GEN) (default 'pcmask1c'), without the platform filter and
%   without outlier rejection, and prints for each platform type the count after each stage
%   and the fraction of the previous count kept. It also prints, for the raw rows, the
%   fraction of each type that is NaN in each tested field, so the stage that removes a type
%   can be traced to the field responsible.
%
%   Question (LOG P873, 2026-11-11, Peter's answer to the P872 ASK 2): why do only 440 of
%   about 4.3 million high-resolution drifter (type 7) matchups survive the cascade, against
%   about 1 % of ordinary drifters? Not for this paper: for a possible 1 km follow-on study.
%   See also PLATFORM_SD_BY_TYPE, BUILD_PRECLIP_MATCHUPS.

    if nargin < 1, gen = 'pcmask1c'; end
    S = matchup_source(gen);  aCol = S.amsreCol;
    stages = {'raw', 'buoy SST', 'AMSR-E SST', 'conv MODIS SST', 'AMSR-E wind', ...
              '3x3 complete', 'diurnal warming', 'one per cell', 'one per buoy/orbit'};
    fields = {'buoy_sst', aCol, 'l2eqa_conv_modis_sst', 'l2eqa_amsre_wind_speed'};
    types = [1 2 3 4 5 7];
    cnt = zeros(numel(types), numel(stages));
    nanRaw = zeros(numel(types), numel(fields) + 1);  nRaw = zeros(numel(types), 1);
    parts = {};
    for yr = 2002:2011
        T = read_matchup_year(S, yr);
        if isempty(T), continue, end
        pt = double(T.buoy_platform_type);
        bad3 = cellfun(@(x) any(isnan(x)), T.l2eqa_modis_3x3);
        for i = 1:numel(types)
            k = pt == types(i);  nRaw(i) = nRaw(i) + nnz(k);
            for f = 1:numel(fields), nanRaw(i, f) = nanRaw(i, f) + nnz(k & isnan(T.(fields{f}))); end
            nanRaw(i, end) = nanRaw(i, end) + nnz(k & bad3);
        end
        keep = true(height(T), 1);  cnt(:, 1) = cnt(:, 1) + tally(pt, keep, types);
        for f = 1:numel(fields)
            keep = keep & ~isnan(T.(fields{f}));
            cnt(:, f + 1) = cnt(:, f + 1) + tally(pt, keep, types);
        end
        keep = keep & ~bad3;  cnt(:, 6) = cnt(:, 6) + tally(pt, keep, types);
        h = T.l2eqa_local_hour;  ws = T.l2eqa_amsre_wind_speed;
        keep = keep & ~((h >= 10 & h <= 16) & (ws < 6));
        cnt(:, 7) = cnt(:, 7) + tally(pt, keep, types);
        parts{end+1} = T(keep, :); %#ok<AGROW>
    end
    P = vertcat(parts{:});
    if isfield(S, 'onePerCell') && S.onePerCell, P = one_per_satellite_cell(P); end
    cnt(:, 8) = tally(double(P.buoy_platform_type), true(height(P), 1), types);
    if isfield(S, 'onePerBuoy') && S.onePerBuoy, P = one_per_buoy_per_orbit(P, 'Rule', S.buoyRule); end
    cnt(:, 9) = tally(double(P.buoy_platform_type), true(height(P), 1), types);

    fprintf('generation %s: matchups left after each stage (fraction of the previous stage kept)\n', gen);
    fprintf('%-20s', 'stage');  fprintf('%20d', types);  fprintf('\n');
    for s = 1:numel(stages)
        fprintf('%-20s', stages{s});
        for i = 1:numel(types)
            if s == 1, fprintf('%20d', cnt(i, s));
            else, fprintf('%20s', sprintf('%d (%.3f)', cnt(i, s), cnt(i, s) / max(cnt(i, s - 1), 1))); end
        end
        fprintf('\n');
    end
    fprintf('\nfraction of raw rows NaN in each field (3x3: any of the nine cells NaN)\n');
    fprintf('%-24s', 'field');  fprintf('%10d', types);  fprintf('\n');
    names = [fields, {'l2eqa_modis_3x3'}];
    for f = 1:numel(names)
        fprintf('%-24s', names{f});  fprintf('%10.3f', nanRaw(:, f) ./ max(nRaw, 1));  fprintf('\n');
    end
    C = struct('types', types, 'stages', {stages}, 'count', cnt, 'nanRaw', nanRaw, 'nRaw', nRaw);
end

function n = tally(pt, keep, types)
    n = zeros(numel(types), 1);
    for i = 1:numel(types), n(i) = nnz(keep & pt == types(i)); end
end
