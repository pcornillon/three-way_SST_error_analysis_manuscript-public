function stage3_nan_breakdown
% STAGE3_NAN_BREAKDOWN  Which column the missing-value stage removes rows on,
% per year, for the v2 (nearest) and lonfix (natural) generations (Task #38).
%
%   Applies cascade stages 1-2 of Section 6.2 to each per-year file of both
%   generations, then counts the rows with a NaN in each stage-3 column (AMSR-E
%   SST, convolved MODIS, AMSR-E wind, buoy) and the rows passing stage 3.
%   Columns overlap, so the NaN counts do not sum to the removed rows.
%   Run 2026-10-08: lonfix has more AMSR-E NaN but fewer wind NaN, and passes
%   4,085,322 rows against 3,899,026.
cols = {'buoy_sst','l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed','buoy_platform_type','l2eqa_modis_3x3'};
fprintf('year | v2: nanA nanM nanW nanB pass | lonfix: nanA nanM nanW nanB pass\n');
tot = zeros(1,10);
for yr = 2002:2011
  r = zeros(1,10);
  for g = 1:2
    if g==1, S = matchup_source('v2'); else, S = matchup_source('lonfix'); end
    f = fullfile(S.dataDir, sprintf('matchups_%d.parquet', yr));
    T = parquetread(f, 'SelectedVariableNames', [cols, {S.amsreCol}]);
    T = T(ismember(T.buoy_platform_type,[2 3]),:);
    T = T(cellfun(@(x) ~any(isnan(x)), T.l2eqa_modis_3x3),:);
    a=isnan(T.(S.amsreCol)); m=isnan(T.l2eqa_conv_modis_sst); w=isnan(T.l2eqa_amsre_wind_speed); b=isnan(T.buoy_sst);
    r((g-1)*5+(1:5)) = [sum(a) sum(m) sum(w) sum(b) sum(~(a|m|w|b))];
  end
  fprintf('%d | %8d %6d %8d %4d %8d | %8d %6d %8d %4d %8d\n', yr, r); tot = tot + r;
end
fprintf('all  | %8d %6d %8d %4d %8d | %8d %6d %8d %4d %8d\n', tot);
end
