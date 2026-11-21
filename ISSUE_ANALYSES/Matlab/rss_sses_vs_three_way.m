function R = rss_sses_vs_three_way(years, outMat, cellDeg, minN)
% RSS_SSES_VS_THREE_WAY  RSS's per-pixel SSES standard deviation against the three-way sigma_AMSR-E.
%
%   R = RSS_SSES_VS_THREE_WAY() builds, on the headline matchups (generation 'pcmask1c'), two
%   arms that differ only in how AMSR-E is put on the L2eqa grid:
%     natural -- L2eqa_AMSR_E_SST (the manuscript's field), with RSS's SSES regridded the same
%                way (l2eqa_amsre_sses_sd_natural / _bias_natural);
%     nearest -- l2eqa_amsre_sst from matchups_v2 (nearest-neighbour, row-aligned and checked as
%                in LONFIX_NATURAL_VS_NEAREST_SIGMA), with the nearest-neighbour SSES
%                (l2eqa_amsre_sses_sd_nearest / _bias_nearest). The nearest SST is kept only where
%                the nearest SSES is finite, i.e. where the nearest RSS sample has
%                proximity_confidence 4 (MODIS_L2 D32, D26) -- the SST and its error then describe
%                the same sample.
%   Everything else -- buoy, MODIS, wind, cool-skin, the 3x3 screen, D66 period, one per
%   satellite cell, one per buoy per orbit by iQuam ID (D85, D87, D88) -- is the cascade of
%   LONFIX_NATURAL_VS_NEAREST_SIGMA, whose natural arm reproduces the headline (N 495,187;
%   0.3171 / 0.2699 / 0.2327). The check is repeated here.
%
%   Each arm gets its own pooled iterative-3sigma clip on A-M (as the headline). Then, in every
%   CELLDEG x CELLDEG cell (default 5, as fig:spatial_sigma) with at least MINN matchups (default
%   200, as fig:spatial_sigma), it reports the three-way sigma_A and RSS's SSES over the same
%   matchups: rms sd = sqrt(mean(sd.^2)) (the sd a random error drawn from the per-pixel sds
%   would have), mean sd, mean bias and sd of bias.
%
%   Matchup source: /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask_sses/ (MODIS_L2
%   Task #19) -- every row and column of PCC-matchups_natural_pcmask plus the six SSES columns.
%
%   Used by: ISSUE_ANALYSES/rss_sses_evaluation/. See also PLOT_RSS_SSES_VS_THREE_WAY,
%   LONFIX_NATURAL_VS_NEAREST_SIGMA, GROUPED_THREE_WAY.

    if nargin < 1 || isempty(years), years = 2002:2011; end
    if nargin < 3 || isempty(cellDeg), cellDeg = 5; end
    if nargin < 4 || isempty(minN), minN = 200; end
    gen = 'pcmask1c';
    S = matchup_source(gen);
    if nargin < 2 || isempty(outMat)
        outMat = fullfile(S.matDir, 'rss_sses_vs_three_way.mat');
    end
    ssesDir = '/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask_sses';
    v2Dir   = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2');

    cols = {'buoy_time_unix','buoy_sst','buoy_platform_type','l2eqa_row','l2eqa_col', ...
            'l2eqa_modis_3x3','l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed', ...
            'l2eqa_local_hour','year','month','L2eqa_AMSR_E_SST','l2eqa_amsre_proximity_mask', ...
            'orbit_number','time_diff_hours','distance_km','buoy_lat','buoy_lon', ...
            'l2eqa_lat','l2eqa_lon', ...
            'l2eqa_amsre_sses_sd_natural','l2eqa_amsre_sses_bias_natural', ...
            'l2eqa_amsre_sses_sd_nearest','l2eqa_amsre_sses_bias_nearest'};
    arms = {'natural', 'nearest'};
    ny = numel(years);
    C = struct();  for a = 1:2, C.(arms{a}) = cell(ny, 1); end

    for i = 1:ny
        yr = years(i);
        fprintf('\n--- %d ---\n', yr);
        L = parquetread(fullfile(ssesDir, sprintf('matchups_%d.parquet', yr)), 'SelectedVariableNames', cols);
        V = parquetread(fullfile(v2Dir, sprintf('matchups_%d.parquet', yr)), ...
                        'SelectedVariableNames', {'buoy_time_unix','l2eqa_row','l2eqa_col','l2eqa_amsre_sst'});
        % 2011: matchups_v2 also holds Nov-Dec, after AMSR-E stopped; the pcmask/SSES files end in
        % October. Their rows are a prefix of v2's (checked below), and D66 ends in Aug 2011.
        if height(V) > height(L), V = V(1:height(L), :); end
        if height(L) ~= height(V) || ~isequaln(double(L.buoy_time_unix), double(V.buoy_time_unix)) ...
                || ~isequaln(double(L.l2eqa_row), double(V.l2eqa_row)) ...
                || ~isequaln(double(L.l2eqa_col), double(V.l2eqa_col))
            error('rss_sses:align', '%d: SSES and v2 rows are not aligned.', yr);
        end
        ym  = double(L.year)*12 + double(L.month);
        inP = ym >= S.period(1)*12 + S.period(2) & ym <= S.period(3)*12 + S.period(4);
        v3  = cellfun(@(x) ~any(isnan(x)), L.l2eqa_modis_3x3);
        L.l2eqa_modis_3x3 = [];

        aNat  = double(L.L2eqa_AMSR_E_SST);
        aNear = double(V.l2eqa_amsre_sst);
        sdNat = double(L.l2eqa_amsre_sses_sd_natural);   bNat  = double(L.l2eqa_amsre_sses_bias_natural);
        sdNea = double(L.l2eqa_amsre_sses_sd_nearest);   bNea  = double(L.l2eqa_amsre_sses_bias_nearest);
        aNear(~isfinite(sdNea)) = NaN;                   % nearest sample has proximity_confidence 4
        fprintf('  natural SST finite %d, natural SSES finite %d, mismatched %d\n', ...
                nnz(isfinite(aNat)), nnz(isfinite(sdNat)), nnz(isfinite(aNat) ~= isfinite(sdNat)));

        B  = double(L.buoy_sst);  Mraw = double(L.l2eqa_conv_modis_sst);
        WS = double(L.l2eqa_amsre_wind_speed);  hr = double(L.l2eqa_local_hour);
        base = inP & ismember(L.buoy_platform_type, [2 3]) & v3 & ~isnan(B) & ~isnan(Mraw) & ~isnan(WS) ...
               & ~((hr >= 10 & hr <= 16) & (WS < 6));
        Mcs = Mraw - (-0.14 - 0.30 .* exp(-WS ./ 3.7));      % cool-skin (Donlon 2002)
        k.natural = keep_one(L, base & ~isnan(aNat) & isfinite(sdNat), S.buoyRule);
        k.nearest = keep_one(L, base & ~isnan(aNear), S.buoyRule);
        fprintf('  post-cascade natural %d, nearest %d\n', nnz(k.natural), nnz(k.nearest));
        Aa.natural = aNat;  Sd.natural = sdNat;  Bi.natural = bNat;
        Aa.nearest = aNear; Sd.nearest = sdNea;  Bi.nearest = bNea;
        for a = 1:2
            r = k.(arms{a});
            C.(arms{a}){i} = [Aa.(arms{a})(r), Mcs(r), B(r), Sd.(arms{a})(r), Bi.(arms{a})(r), ...
                              double(L.l2eqa_lat(r)), double(L.l2eqa_lon(r))];
        end
        clear L V
    end

    R = struct('years', years, 'generation', gen, 'source', ssesDir, 'period', S.period, ...
               'cellDeg', cellDeg, 'minN', minN);
    nx = 360 / cellDeg;  nyc = 180 / cellDeg;
    for a = 1:2
        X = vertcat(C.(arms{a}){:});
        A = X(:,1); M = X(:,2); Bb = X(:,3); sd = X(:,4); bias = X(:,5); lat = X(:,6); lon = X(:,7);
        [sig, out] = three_way_sigma(A, M, Bb, 'Clip', 3);
        q = out.keep;                                     % all rows finite, so keep indexes X
        A = A(q); M = M(q); Bb = Bb(q); sd = sd(q); bias = bias(q); lat = lat(q); lon = lon(q);
        sigMinus = three_way_sigma(A - bias, M, Bb);     % diagnostic: bias removed, both signs
        sigPlus  = three_way_sigma(A + bias, M, Bb);
        fprintf('\n%s: sigA %.4f sigM %.4f sigB %.4f N %d | rms SSES sd %.4f mean %.4f median %.4f | mean bias %+.4f sd %.4f\n', ...
            arms{a}, sig.A, sig.M, sig.B, out.N, sqrt(mean(sd.^2)), mean(sd), median(sd), mean(bias), std(bias));
        fprintf('   sigA of A-bias %.4f, of A+bias %.4f\n', sigMinus.A, sigPlus.A);

        lonw = mod(lon + 180, 360) - 180;
        ix = min(floor((lonw + 180) / cellDeg) + 1, nx);
        iy = min(floor((lat + 90) / cellDeg) + 1, nyc);
        g  = sub2ind([nyc nx], iy, ix);
        [SG, N] = grouped_three_way(A, M, Bb, g, nyc * nx);
        rmsSd  = sqrt(accumarray(g, sd.^2, [nyc*nx 1]) ./ N);
        meanSd = accumarray(g, sd, [nyc*nx 1]) ./ N;
        meanB  = accumarray(g, bias, [nyc*nx 1]) ./ N;
        sdB    = sqrt(max(accumarray(g, bias.^2, [nyc*nx 1]) ./ N - meanB.^2, 0) .* N ./ max(N - 1, 1));
        keep = N >= minN;
        [cy, cx] = ind2sub([nyc nx], find(keep));
        T = table(-180 + (cx - 0.5) * cellDeg, -90 + (cy - 0.5) * cellDeg, N(keep), SG(keep,1), SG(keep,2), SG(keep,3), ...
                  rmsSd(keep), meanSd(keep), meanB(keep), sdB(keep), ...
                  'VariableNames', {'lon','lat','N','sigA','sigM','sigB','rms_sd','mean_sd','mean_bias','sd_bias'});
        ok = isfinite(T.sigA);
        rho = corr(T.rms_sd(ok), T.sigA(ok));  rhoS = corr(T.rms_sd(ok), T.sigA(ok), 'Type', 'Spearman');
        fprintf('   cells N>=%d: %d (%d with finite sigA), matchups in them %d; median sigA %.4f, median rms sd %.4f; r %.3f, Spearman %.3f\n', ...
            minN, height(T), nnz(ok), sum(T.N), median(T.sigA,'omitnan'), median(T.rms_sd), rho, rhoS);
        R.(arms{a}) = struct('sig', sig, 'N', out.N, 'nIter', out.nIter, 'sd', single(sd), 'bias', single(bias), ...
            'rms_sd', sqrt(mean(sd.^2)), 'mean_sd', mean(sd), 'median_sd', median(sd), ...
            'mean_bias', mean(bias), 'sd_bias', std(bias), 'sigA_minus_bias', sigMinus.A, 'sigA_plus_bias', sigPlus.A, ...
            'cells', T, 'r_cells', rho, 'spearman_cells', rhoS);
    end
    if abs(R.natural.sig.A - 0.3171) > 5e-5 || R.natural.N ~= 495187
        warning('rss_sses:headline', 'natural arm does not reproduce the pcmask1c headline (N %d, sigA %.4f).', ...
                R.natural.N, R.natural.sig.A);
    end
    d = fileparts(outMat); if ~isfolder(d), mkdir(d); end
    save(outMat, '-struct', 'R');
    fprintf('\nSaved %s\n', outMat);
end

function k = keep_one(L, k, buoyRule)
% Rows of mask k reduced to one per satellite cell, then one per buoy per orbit (D85, D87, D88).
    c = {'orbit_number', 'l2eqa_row', 'l2eqa_col', 'time_diff_hours', 'distance_km', ...
         'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'buoy_platform_type'};
    r = find(k);  T = L(r, c);
    T.idx = r;  T = one_per_satellite_cell(T);
    T = one_per_buoy_per_orbit(T, 'Rule', buoyRule);
    k = false(size(k));  k(T.idx) = true;
end
