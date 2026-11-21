function R = three_way_comparison_multiyear(years, nBoot)
% THREE_WAY_COMPARISON_MULTIYEAR  The six three-way configurations over several
%   years, on ONE row set shared by all six, with bootstrap intervals.
%
%   R = THREE_WAY_COMPARISON_MULTIYEAR([2002 2003 2006 2009], 1000)
%
%   Extends THREE_WAY_COMPARISON_TABLE in three ways Peter asked for:
%
%   1. SEVERAL YEARS, POOLED.  Only the years whose natural-neighbour parquet is
%      finished. The clip then runs over the pooled set, which is closer to the
%      manuscript's convention than a per-year clip. Per-year results are also
%      produced, so year-to-year stability is visible.
%
%   2. IDENTICAL N ACROSS ALL SIX.  The earlier table shared a pre-clip row set
%      but let each configuration clip its own residual, so N differed by up to
%      800 rows between rows of the table. Here the six clip masks are
%      INTERSECTED and every configuration is evaluated on that one set, so N is
%      the same everywhere and nothing in the comparison can be a sampling
%      artefact. Each configuration's own-clip count is reported alongside, so
%      the cost of intersecting is visible.
%
%   3. BOOTSTRAP INTERVALS.  B resamples of the shared row set, percentile
%      [2.5, 97.5]. The SAME resample indices are used for all six
%      configurations in a replicate, so intervals on DIFFERENCES between
%      configurations are meaningful -- which is what the 10 km question needs,
%      since the quantity in doubt is sd(MODIS-buoy) at 10 km minus the same at
%      50 km, not either one alone.
%
%   CAVEAT ON THE INTERVALS. This is the row-wise i.i.d. bootstrap of Section 6.5,
%   and it treats every matchup as an independent draw. They are not: SST fields
%   and retrieval errors are spatially autocorrelated well beyond the matchup
%   radius, and the same buoy recurs. The intervals below are therefore a floor
%   on the sampling uncertainty, not an estimate of it (Task #2, D12 under
%   review). They are still the right tool for the DIFFERENCES, where the shared
%   resample cancels most of the common dependence.
%
%   See also THREE_WAY_COMPARISON_TABLE, THREE_WAY_SIGMA, ITERATIVE_CLIP.

    if nargin < 1 || isempty(years), years = [2002 2003 2006 2009]; end
    if nargin < 2 || isempty(nBoot), nBoot = 1000; end
    cacheDir = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis');

    cfgName = { 'AMSR-E nearest / convolved MODIS / buoy'
                'AMSR-E natural / convolved MODIS / buoy'
                'AMSR-E natural / L2eqa MODIS 10km / buoy'
                'AMSR-E natural / 1km regridded / buoy'
                'AMSR-E natural / 1km SST_In / buoy'
                'convolved MODIS / 1km regridded / buoy' };
    src1 = {'Anear','Anat','Anat','Anat','Anat','Mconv'};
    src2 = {'Mconv','Mconv','Ml2','Mreg','Min','Mreg'};
    nCfg = 6;

    P = struct('B',[],'Anear',[],'Anat',[],'Mconv',[],'Ml2',[],'Mreg',[],'Min',[], ...
               'distReg',[],'distIn',[],'lat',[],'isDay',[],'wind',[],'yr',[]);
    R = struct('years', years, 'nBoot', nBoot, 'cfgName', {cfgName});

    % Reading the parquets is the expensive step -- 2010 alone is 2.3 GB and takes
    % minutes over SMB -- and the post-cascade vectors are small, so they are
    % cached. The cache is PER YEAR, not per year-set: the share drops without
    % warning and MATLAB's parquet reader crashes rather than erroring when it
    % does (fault in libmwparquetcore), so a whole-run cache meant a dropped link
    % cost every year read so far. Per-year files cost at most the year in flight,
    % and the shell can simply re-invoke.
    for y = years
        cf = fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y));
        if isfile(cf), continue; end
        fprintf('\n===== %d =====\n', y);
        S = load_year(y, src1, src2, nCfg);
        save(cf, '-struct', 'S', '-v7.3');
        fprintf('  cached -> %s\n', cf);
        clear S
    end
    for y = years
        S = load(fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y)));
        f = fieldnames(P);
        for k = 1:numel(f), P.(f{k}) = [P.(f{k}); S.(f{k})]; end
        clear S
    end
    fprintf('\nloaded %d cached rows over %d years\n', numel(P.B), numel(years));

    for y = years
        m = P.yr == y;
        Sy = subset(P, m);
        R.perYear.(sprintf('y%d',y)) = analyse(Sy, cfgName, src1, src2, nCfg, nBoot, ...
                                               sprintf('%d', y));
    end

    fprintf('\n\n=================== POOLED, %s ===================\n', mat2str(years));
    R.pooled = analyse(P, cfgName, src1, src2, nCfg, nBoot, 'pooled');
    R.pooledSepReg = prctile(P.distReg, [50 90 99]);
    R.pooledSepIn  = prctile(P.distIn,  [50 90 99]);
    fprintf('\nbuoy-to-pixel separation on the shared set:\n');
    fprintf('  regridded_sst_center : median %.2f km, p90 %.2f, p99 %.2f\n', R.pooledSepReg);
    fprintf('  SST_In_center        : median %.2f km, p90 %.2f, p99 %.2f\n', R.pooledSepIn);
    R.perYearCounts = arrayfun(@(y) numel(R.perYear.(sprintf('y%d',y)).keepIdx), years);
end

% ===================================================================== %
function S = load_year(y, src1, src2, nCfg)
    oldF = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                    sprintf('matchups_%d.parquet', y));
    newF = sprintf('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_%d.parquet', y);

    t0 = tic;
    N = parquetread(newF, 'SelectedVariableNames', ...
        {'buoy_sst','buoy_lat','is_day','buoy_platform_type','l2eqa_modis_3x3', ...
         'l2eqa_modis_sst','l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed', ...
         'l2eqa_local_hour','L2eqa_AMSR_E_SST','regridded_sst_center', ...
         'regridded_dist_km','SST_In_center','SST_In_dist_km'});
    O = parquetread(oldF, 'SelectedVariableNames', {'l2eqa_amsre_sst'});
    fprintf('  read %d rows (new) / %d (old) in %.0f s\n', height(N), height(O), toc(t0));
    if height(N) ~= height(O)
        error('multiyear:rows','%d: row counts differ, new %d old %d — cannot pair', ...
              y, height(N), height(O));
    end

    WS   = N.l2eqa_amsre_wind_speed;
    dTcs = -0.14 - 0.30 .* exp(-WS ./ 3.7);              % Donlon 2002

    V.B     = N.buoy_sst;
    V.Anear = O.l2eqa_amsre_sst;
    V.Anat  = N.L2eqa_AMSR_E_SST;
    V.Mconv = N.l2eqa_conv_modis_sst - dTcs;
    V.Ml2   = N.l2eqa_modis_sst      - dTcs;
    V.Mreg  = N.regridded_sst_center - dTcs;
    V.Min   = N.SST_In_center        - dTcs;

    v3 = cellfun(@(x) ~any(isnan(x)), N.l2eqa_modis_3x3);
    dw = (N.l2eqa_local_hour >= 10 & N.l2eqa_local_hour <= 16) & (WS < 6);
    keep = ismember(N.buoy_platform_type,[2 3]) & v3 & ~isnan(V.B) & ~isnan(WS) & ~dw;
    fprintf('  cascade stages 1,2,4: %d rows\n', sum(keep));

    for k = 1:nCfg
        keep = keep & ~isnan(V.(src1{k})) & ~isnan(V.(src2{k}));
    end
    fprintf('  all six configurations available: %d rows\n', sum(keep));

    S.B = V.B(keep);  S.Anear = V.Anear(keep);  S.Anat = V.Anat(keep);
    S.Mconv = V.Mconv(keep); S.Ml2 = V.Ml2(keep);
    S.Mreg = V.Mreg(keep);   S.Min = V.Min(keep);
    S.distReg = N.regridded_dist_km(keep);
    S.distIn  = N.SST_In_dist_km(keep);
    S.lat   = N.buoy_lat(keep);
    S.isDay = double(N.is_day(keep));
    S.wind  = WS(keep);
    S.yr = repmat(y, sum(keep), 1);
end

% ===================================================================== %
function A = analyse(S, cfgName, src1, src2, nCfg, nBoot, tag)
    n0 = numel(S.B);

    % --- each configuration's own clip, then the intersection ---
    ownKeep = false(n0, nCfg);
    for k = 1:nCfg
        ownKeep(:,k) = iterative_clip(S.(src1{k}) - S.(src2{k}), 3);
    end
    shared = all(ownKeep, 2);
    nS = sum(shared);
    fprintf('\n[%s] pre-clip %d rows; own clips keep', tag, n0);
    fprintf(' %d', sum(ownKeep,1));
    fprintf('; intersection %d (%.2f%% of pre-clip)\n', nS, 100*nS/n0);

    % --- the scale question under all three clip conventions ---------------
    % A 0.005 degC difference is small enough that the clip convention could
    % decide its sign, so it is tested three ways rather than asserted once:
    %   own        each configuration clips its own residual (N differs)
    %   intersect  the six clip masks intersected (N identical) -- Peter's ask
    %   reference  configuration 2's clip, the manuscript's, applied to all six
    A.clipSweep = clip_sweep(S, src1, src2, ownKeep, shared, tag);

    % --- the 18 difference vectors on the shared set ---
    D = zeros(nS, 3*nCfg);
    for k = 1:nCfg
        x = S.(src1{k})(shared);  y = S.(src2{k})(shared);  b = S.B(shared);
        D(:,3*k-2) = x - y;   D(:,3*k-1) = x - b;   D(:,3*k) = y - b;
    end
    Vhat = var(D, 0, 1);
    sig  = sigmas(Vhat, nCfg);

    % --- bootstrap, shared resample indices across configurations ---
    t0 = tic;
    Vb = zeros(nBoot, 3*nCfg);
    rng(42);
    for b = 1:nBoot
        idx = randi(nS, nS, 1);
        Vb(b,:) = var(D(idx,:), 0, 1);
    end
    Sb = zeros(nBoot, 3*nCfg);
    for b = 1:nBoot, Sb(b,:) = sigmas(Vb(b,:), nCfg); end
    fprintf('[%s] %d bootstrap replicates in %.0f s\n', tag, nBoot, toc(t0));

    ciS = prctile(Sb, [2.5 97.5], 1);
    ciD = prctile(sqrt(Vb), [2.5 97.5], 1);
    sdHat = sqrt(Vhat);

    fprintf('\n%-3s %-42s %-22s %-22s %-22s %8s\n', '#','triplet (src1/src2/buoy)', ...
            'sigma_1 [95%]','sigma_2 [95%]','sigma_buoy [95%]','N');
    for k = 1:nCfg
        fprintf('%-3d %-42s %s %s %s %8d\n', k, cfgName{k}, ...
            fmt(sig(3*k-2), ciS(1,3*k-2), ciS(2,3*k-2)), ...
            fmt(sig(3*k-1), ciS(1,3*k-1), ciS(2,3*k-1)), ...
            fmt(sig(3*k),   ciS(1,3*k),   ciS(2,3*k)), nS);
    end
    fprintf('\n%-3s %-42s %-22s %-22s %-22s\n', '#','', ...
            'sd(1-2) [95%]','sd(1-buoy) [95%]','sd(2-buoy) [95%]');
    for k = 1:nCfg
        fprintf('%-3d %-42s %s %s %s\n', k, '', ...
            fmt(sdHat(3*k-2), ciD(1,3*k-2), ciD(2,3*k-2)), ...
            fmt(sdHat(3*k-1), ciD(1,3*k-1), ciD(2,3*k-1)), ...
            fmt(sdHat(3*k),   ciD(1,3*k),   ciD(2,3*k)));
    end

    % --- the scale question, on paired resamples ---
    fprintf('\n[%s] sd(MODIS - buoy) against MODIS scale, and the paired differences:\n', tag);
    lbl = {'~50 km convolved (cfg 2)','~10 km L2eqa (cfg 3)','1 km regridded (cfg 4)'};
    col = [6 9 12];                       % column of sd(src2 - buoy) for cfgs 2,3,4
    for j = 1:3
        fprintf('   %-26s %s\n', lbl{j}, fmt(sdHat(col(j)), ciD(1,col(j)), ciD(2,col(j))));
    end
    pairs = {[2 1] '10 km - 50 km'; [3 1] '1 km - 50 km'; [3 2] '1 km - 10 km'};
    for j = 1:size(pairs,1)
        a = col(pairs{j,1}(1)); b2 = col(pairs{j,1}(2));
        d  = sdHat(a) - sdHat(b2);
        db = sqrt(Vb(:,a)) - sqrt(Vb(:,b2));
        q  = prctile(db, [2.5 97.5]);
        fprintf('   %-26s %+7.4f  [%+7.4f, %+7.4f]  %s\n', pairs{j,2}, d, q(1), q(2), ...
                verdict(q));
        A.scale.(matlab.lang.makeValidName(pairs{j,2})) = [d q];
    end

    A.n0 = n0; A.nShared = nS; A.ownKeepCounts = sum(ownKeep,1);
    A.sigma = sig; A.sigmaCI = ciS; A.sd = sdHat; A.sdCI = ciD;
    A.keepIdx = find(shared);
end

% ===================================================================== %
function T = subset(P, m)
    f = fieldnames(P);
    for k = 1:numel(f), T.(f{k}) = P.(f{k})(m); end
end

function C = clip_sweep(S, src1, src2, ownKeep, shared, tag)
% sd(MODIS - buoy) at ~50 km, ~10 km and 1 km, and the 10 km - 50 km difference,
% under each clip convention. Configurations 2, 3 and 4 differ only in M's scale.
    cf = [2 3 4];  lbl = {'~50 km','~10 km',' 1 km'};
    masks = {'own', [], 'intersect', shared, 'reference', ownKeep(:,2)};
    fprintf('[%s] clip-convention sweep of sd(MODIS - buoy):\n', tag);
    fprintf('   %-10s %8s %8s %8s %10s %10s %9s\n','convention', ...
            lbl{1},lbl{2},lbl{3},'10-50km','1-50km','N');
    C = struct();
    for j = 1:3
        name = masks{2*j-1};  mk = masks{2*j};
        sd = nan(1,3); nn = nan(1,3);
        for i = 1:3
            k = cf(i);
            if isempty(mk), keep = ownKeep(:,k); else, keep = mk; end
            d = S.(src2{k})(keep) - S.B(keep);
            sd(i) = std(d);  nn(i) = sum(keep);
        end
        sameN = all(nn == nn(1));
        fprintf('   %-10s %8.4f %8.4f %8.4f %+10.4f %+10.4f %9s\n', name, sd, ...
                sd(2)-sd(1), sd(3)-sd(1), tern(sameN, sprintf('%d',nn(1)), 'varies'));
        C.(name) = struct('sd',sd,'n',nn,'d10_50',sd(2)-sd(1),'d1_50',sd(3)-sd(1));
    end
end

function t = tern(c,a,b), if c, t=a; else, t=b; end, end

function s = sigmas(V, nCfg)
    s = zeros(1, 3*nCfg);
    for k = 1:nCfg
        V12 = V(3*k-2); V13 = V(3*k-1); V23 = V(3*k);
        v = [0.5*(V12+V13-V23), 0.5*(V12+V23-V13), 0.5*(V13+V23-V12)];
        s(3*k-2:3*k) = sqrt(max(v,0));
    end
end

function t = fmt(v, lo, hi)
    t = sprintf('%.4f [%.4f,%.4f]', v, lo, hi);
end

function t = verdict(q)
    if q(1) > 0 || q(2) < 0, t = 'excludes 0'; else, t = 'includes 0'; end
end
