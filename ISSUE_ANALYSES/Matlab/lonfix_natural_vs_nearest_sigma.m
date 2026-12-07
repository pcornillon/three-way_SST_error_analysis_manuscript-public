function R = lonfix_natural_vs_nearest_sigma(years, outMat, gen)
% LONFIX_NATURAL_VS_NEAREST_SIGMA  Effect of the AMSR-E interpolation choice on
%   the three-way sigmas, on the matchups the manuscript now uses.
%
%   R = LONFIX_NATURAL_VS_NEAREST_SIGMA() pools 2002:2011.
%   R = LONFIX_NATURAL_VS_NEAREST_SIGMA(years, outMat, 'pcmask') does the same on the
%   proximity-masked headline (Task #50): the nearest value is then also dropped
%   where l2eqa_amsre_proximity_mask is not 1, so both arms see the same mask.
%
%   Every input comes from the _lonfix matchups (MATCHUP_SOURCE('lonfix'),
%   D66 study period, Sep 2002 - Aug 2011) EXCEPT the AMSR-E value, which is
%   taken two ways:
%     natural -- L2eqa_AMSR_E_SST from the _lonfix file (the manuscript's field)
%     nearest -- l2eqa_amsre_sst from matchups_v2 (nearest-neighbour, D56),
%                row-aligned with _lonfix; alignment is checked on buoy time and
%                L2eqa row/col, not assumed.
%   So buoy, MODIS, wind, the 3x3 mask and the period are bit-identical between
%   the two arms, and only the AMSR-E value differs.  This replaces
%   POOLED_NATURAL_VS_NEAREST_SIGMA (2026-09-26), whose natural field predates
%   the longitude fix and whose wind and period were not the manuscript's.
%
%   Reported: per-year clip and the manuscript's single pooled clip, each for
%   natural (own rows), nearest (own rows) and common rows (identical row set).
%   Check: the pooled natural own-rows triplet must equal the published headline.
%
%   Used by: ISSUE_ANALYSES/nearest_vs_natural_lonfix/ (Section 5.2 sentence).
%   See also POOLED_NATURAL_VS_NEAREST_SIGMA, MATCHUP_SOURCE, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(years), years = 2002:2011; end
    if nargin < 3 || isempty(gen), gen = 'lonfix'; end
    S = matchup_source(gen);
    masked = any(strcmp(gen, {'pcmask', 'pcmask5', 'pcmask1', 'pcmask1b', 'pcmask1c', 'pcmask1v'}));
    one = isfield(S, 'onePerCell') && S.onePerCell;   % D85, Task #64: one row per satellite cell
    if nargin < 2 || isempty(outMat)
        outMat = fullfile(S.matDir, sprintf('natural_vs_nearest_sigma_%s.mat', gen));
    end
    v2Dir = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2');

    cols = {'buoy_time_unix','buoy_sst','buoy_platform_type','l2eqa_row','l2eqa_col', ...
            'l2eqa_modis_3x3','l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed', ...
            'l2eqa_local_hour','year','month','L2eqa_AMSR_E_SST'};
    if masked, cols{end+1} = 'l2eqa_amsre_proximity_mask'; end
    if one, cols = [cols {'orbit_number', 'time_diff_hours', 'distance_km'}]; end
    buoy1 = isfield(S, 'onePerBuoy') && S.onePerBuoy;  % D87, Task #65: then one per buoy per orbit
    if buoy1, cols = [cols {'buoy_lat', 'buoy_lon'}]; end
    ny = numel(years);
    [Anat,Anear,Mn,Bn,Mr,Br,Ac_nat,Ac_near,Mc,Bc] = deal(cell(ny,1));
    perYear = struct('year',{},'nat',{},'near',{},'common_nat',{},'common_near',{});

    for i = 1:ny
        yr = years(i);
        fprintf('\n--- %d ---\n', yr);
        L = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', yr)), ...
                        'SelectedVariableNames', cols);
        V = parquetread(fullfile(v2Dir, sprintf('matchups_%d.parquet', yr)), ...
                        'SelectedVariableNames', {'buoy_time_unix','l2eqa_row','l2eqa_col','l2eqa_amsre_sst'});
        if height(L) ~= height(V) || ~isequaln(double(L.buoy_time_unix), double(V.buoy_time_unix)) ...
                || ~isequaln(double(L.l2eqa_row), double(V.l2eqa_row)) ...
                || ~isequaln(double(L.l2eqa_col), double(V.l2eqa_col))
            error('lonfixcmp:align', '%d: _lonfix and v2 rows are not aligned.', yr);
        end
        ym = double(L.year)*12 + double(L.month);
        inP = ym >= S.period(1)*12 + S.period(2) & ym <= S.period(3)*12 + S.period(4);
        v3  = cellfun(@(x) ~any(isnan(x)), L.l2eqa_modis_3x3);
        L.l2eqa_modis_3x3 = [];

        aNat  = double(L.L2eqa_AMSR_E_SST);
        aNear = double(V.l2eqa_amsre_sst);
        if masked, aNear(double(L.l2eqa_amsre_proximity_mask) ~= 1) = NaN; end
        B  = double(L.buoy_sst);  Mraw = double(L.l2eqa_conv_modis_sst);
        WS = double(L.l2eqa_amsre_wind_speed);  hr = double(L.l2eqa_local_hour);
        base = inP & ismember(L.buoy_platform_type, [2 3]) & v3 & ~isnan(B) & ~isnan(Mraw) & ~isnan(WS) ...
               & ~((hr >= 10 & hr <= 16) & (WS < 6));
        kNat = base & ~isnan(aNat);  kNear = base & ~isnan(aNear);
        if one, kNat = keep_one(L, kNat, buoy1, S.buoyRule);  kNear = keep_one(L, kNear, buoy1, S.buoyRule); end
        kC = kNat & kNear;
        Mcs = Mraw - (-0.14 - 0.30 .* exp(-WS ./ 3.7));      % cool-skin (Donlon 2002)
        fprintf('  in period %d; post-cascade natural %d, nearest %d, common %d\n', ...
                sum(inP), sum(kNat), sum(kNear), sum(kC));

        Anat{i}=aNat(kNat); Mn{i}=Mcs(kNat); Bn{i}=B(kNat);
        Anear{i}=aNear(kNear); Mr{i}=Mcs(kNear); Br{i}=B(kNear);
        Ac_nat{i}=aNat(kC); Ac_near{i}=aNear(kC); Mc{i}=Mcs(kC); Bc{i}=B(kC);

        if any(kC)
            perYear(i).year        = yr;
            perYear(i).nat         = report(sprintf('%d natural', yr), Anat{i}, Mn{i}, Bn{i}, 3);
            perYear(i).near        = report(sprintf('%d nearest', yr), Anear{i}, Mr{i}, Br{i}, 3);
            perYear(i).common_nat  = report(sprintf('%d natural, common', yr), Ac_nat{i}, Mc{i}, Bc{i}, 3);
            perYear(i).common_near = report(sprintf('%d nearest, common', yr), Ac_near{i}, Mc{i}, Bc{i}, 3);
        end
        clear L V
    end

    cat1 = @(c) vertcat(c{:});
    fprintf('\n=== POOLED %d-%d, single iterative-3sigma clip ===\n', min(years), max(years));
    R = struct('years', years, 'perYear', perYear, 'source', S.dataDir, 'period', S.period);
    R.nat         = report('pooled natural (own rows)',  cat1(Anat),  cat1(Mn), cat1(Bn), 3);
    R.near        = report('pooled nearest (own rows)',  cat1(Anear), cat1(Mr), cat1(Br), 3);
    R.common_nat  = report('pooled natural, common',     cat1(Ac_nat),  cat1(Mc), cat1(Bc), 3);
    R.common_near = report('pooled nearest, common',     cat1(Ac_near), cat1(Mc), cat1(Bc), 3);

    d = fileparts(outMat); if ~isfolder(d), mkdir(d); end
    save(outMat, '-struct', 'R');
    fprintf('\nSaved %s\n', outMat);
end

function k = keep_one(L, k, buoy1, buoyRule)
% Rows of mask k reduced to one per satellite cell (ONE_PER_SATELLITE_CELL) and, with BUOY1, then
% to one per buoy per orbit (ONE_PER_BUOY_PER_ORBIT, D87).
    c = {'orbit_number', 'l2eqa_row', 'l2eqa_col', 'time_diff_hours', 'distance_km'};
    if buoy1, c = [c {'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'buoy_platform_type'}]; end
    r = find(k);  T = L(r, c);
    T.idx = r;  T = one_per_satellite_cell(T);
    if buoy1, T = one_per_buoy_per_orbit(T, 'Rule', buoyRule); end
    k = false(size(k));  k(T.idx) = true;
end

function s = report(label, A, M, B, clip)
    [sig, out] = three_way_sigma(A, M, B, 'Clip', clip);
    fprintf('  %-32s sigA %.4f  sigM %.4f  sigB %.4f  N %9d  iters %d\n', ...
            label, sig.A, sig.M, sig.B, out.N, out.nIter);
    s = struct('label', label, 'sigA', sig.A, 'sigM', sig.M, 'sigB', sig.B, 'N', out.N, 'nIter', out.nIter);
end
