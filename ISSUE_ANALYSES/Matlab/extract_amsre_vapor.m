function R = extract_amsre_vapor(yr, varargin)
% EXTRACT_AMSRE_VAPOR  AMSR-E water vapour, cloud liquid water and the Gentemann (2014)
%   low-vapour SST correction at every matchup of one year (Task #75, D99, D100).
%
%   R = EXTRACT_AMSRE_VAPOR(2005) reads the keys of every row of
%       <MatchupDir>/matchups_2005.parquet   (generation-pcmask source, ~6.7 M rows)
%   and, for each orbit file named in orbit_name, in parallel over orbits:
%
%   1. reads the stored L2eqa fields at the matchup cell (l2eqa_col+1, l2eqa_row+1):
%        L2eqa_AMSR_E_water_vapor, L2eqa_AMSR_E_cloud_liquid_water   (mm)
%      These were regridded by MODIS_L2 Task #14 together with the SST.
%   2. computes the Gentemann (2014, JGR Oceans 119, Eqs. 2-3) correction on the NATIVE
%      AMSR-E samples from the native vapour v (mm),
%        c = (0.7/64)(8-v)^2                                   10 <= v < 12
%        c = (0.7/64)(8-v)^2 - (1.15/10^1.52)(10-v)^1.52               v < 10
%        c = 0                                                  v >= 12
%        c = NaN                                                v NaN
%      and regrids c to the matchup cells exactly as MODIS_L2 fix_amsre_lon_and_regrid.m
%      (Task #14, step 3) regrids the other AMSR-E fields: the stored (longitude-fixed)
%      AMSR_E_lon/lat, scans with finite lon at pixel 122, finite lon/lat samples,
%      natural-neighbour scatteredInterpolant, no extrapolation, duplicate points averaged,
%      queried at medfilt2(L2eqaLon,'symmetric') and L2eqaLat. The corrected SST is
%      L2eqa_AMSR_E_SST + correction: the correction is regridded, not computed from the
%      regridded vapour, because it is nonlinear in vapour (Peter, LOG P1108).
%   3. checks the method: the same interpolant, with the native SST and vapour as values,
%      must reproduce the stored L2eqa_AMSR_E_SST and L2eqa_AMSR_E_water_vapor at the
%      matchup cells to within half a storage step (0.0025 degC; 0.15 mm). The largest
%      differences are printed and returned; a year that exceeds them is refused.
%   4. the correction for the NEAREST-neighbour AMSR-E SST (L2eqa_AMSR_E_SST_nearest, Task
%      #74, Table 2's "Nearest" column): the correction of the native sample nearest the
%      query point on the sphere. Checked by comparing that sample's native SST with
%      L2eqa_AMSR_E_SST_nearest; the share that agrees is printed (not a refusal test: the
%      nearest column comes from matchups_v2, before the longitude fix).
%
%   Output: <OutDir>/amsre_vapor_<yr>.parquet, one row per source row, in source order:
%       row (1-based source row), l2eqa_amsre_water_vapor, l2eqa_amsre_cloud_liquid_water,
%       l2eqa_amsre_vapor_correction  (degC, to be ADDED to L2eqa_AMSR_E_SST)
%       l2eqa_amsre_vapor_correction_nearest (degC, to be ADDED to L2eqa_AMSR_E_SST_nearest)
%       nearest_check  int8: 1 the nearest native SST equals L2eqa_AMSR_E_SST_nearest (within
%                      0.0025), 0 it does not, -1 not comparable (either NaN)
%   ADD_VAPOR_TO_MATCHUPS then writes the three columns into the matchup files.
%
%   Options
%     'MatchupDir'  default matchup_source('pcmask').dataDir
%     'OrbitRoot'   default /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits
%                   (files are <OrbitRoot>/<yyyy>/<mm>/<orbit_name>)
%     'OutDir'      default matchup_source('pcmask1c').outDir (beside the Task #74 sidecars)
%     'MaxOrbits'   Inf; a small number is a timing test and writes nothing
%     'Workers'     0 = serial (default); n > 0 uses a parpool of n process workers
%     'Force'       false; an existing output is not overwritten unless true
%
%   See also ADD_VAPOR_TO_MATCHUPS, GENTEMANN_VAPOR_CORRECTION, MATCHUP_SOURCE.

    p = inputParser;
    addParameter(p, 'MatchupDir', '');
    addParameter(p, 'OrbitRoot', '/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits');
    addParameter(p, 'OutDir', '');
    addParameter(p, 'MaxOrbits', Inf);
    addParameter(p, 'Workers', 0);
    addParameter(p, 'Force', false);
    parse(p, varargin{:});
    o = p.Results;
    if isempty(o.MatchupDir), S = matchup_source('pcmask');   o.MatchupDir = S.dataDir; end
    if isempty(o.OutDir),     S = matchup_source('pcmask1c'); o.OutDir = S.outDir;      end

    outFile = fullfile(o.OutDir, sprintf('amsre_vapor_%d.parquet', yr));
    test = isfinite(o.MaxOrbits);
    if ~test && isfile(outFile) && ~o.Force
        fprintf('%d: %s exists; pass ''Force'',true to redo\n', yr, outFile);
        R = struct('year', yr, 'file', outFile, 'skipped', true);
        return
    end

    t0 = tic;
    src = fullfile(o.MatchupDir, sprintf('matchups_%d.parquet', yr));
    T = parquetread(src, 'SelectedVariableNames', {'orbit_name', 'l2eqa_row', 'l2eqa_col', 'L2eqa_AMSR_E_SST_nearest'});
    n = height(T);
    fprintf('%d: %d rows read from %s (%.0f s)\n', yr, n, src, toc(t0));

    [names, ~, g] = unique(string(T.orbit_name));
    idx  = accumarray(g, (1:n)', [], @(v) {v});
    nDo  = min(numel(names), o.MaxOrbits);
    cols = cellfun(@(r) double(T.l2eqa_col(r)) + 1, idx(1:nDo), 'UniformOutput', false);
    rows = cellfun(@(r) double(T.l2eqa_row(r)) + 1, idx(1:nDo), 'UniformOutput', false);
    nrst = cellfun(@(r) double(T.L2eqa_AMSR_E_SST_nearest(r)), idx(1:nDo), 'UniformOutput', false);
    files = strings(nDo, 1);
    for k = 1:nDo
        tok = regexp(names(k), '_(\d{4})(\d{2})\d{2}T', 'tokens', 'once');
        files(k) = fullfile(o.OrbitRoot, tok{1}, tok{2}, names(k));
    end

    out = cell(nDo, 1);
    tLoop = tic;
    if o.Workers > 0
        pool = gcp('nocreate');
        if isempty(pool) || pool.NumWorkers ~= o.Workers
            delete(pool);  parpool('Processes', o.Workers);
        end
        parfor k = 1:nDo
            out{k} = one_orbit(files(k), cols{k}, rows{k}, nrst{k});
        end
    else
        for k = 1:nDo
            out{k} = one_orbit(files(k), cols{k}, rows{k}, nrst{k});
            if mod(k, 100) == 0
                el = toc(tLoop);
                fprintf('%d: orbit %d/%d, %.2f s/orbit\n', yr, k, nDo, el/k);
            end
        end
    end
    secs = toc(tLoop);

    WV = nan(n, 1);  CLW = nan(n, 1);  COR = nan(n, 1);  CORN = nan(n, 1);  NCHK = -ones(n, 1, 'int8');
    dS = zeros(nDo, 1);  dV = zeros(nDo, 1);  msg = strings(nDo, 1);  nCmp = zeros(nDo, 1);
    for k = 1:nDo
        r = idx{k};  q = out{k};
        msg(k) = q.msg;
        if q.msg ~= "ok", continue, end
        WV(r) = q.wv;  CLW(r) = q.clw;  COR(r) = q.cor;  CORN(r) = q.corN;  NCHK(r) = q.nchk;
        dS(k) = q.dSST;  dV(k) = q.dWV;  nCmp(k) = q.nCmp;
    end
    bad = msg ~= "ok";
    done = ismember(g, find(~bad));
    fprintf('%d: %d orbits in %.1f min (%.2f s/orbit wall); %d failed\n', ...
            yr, nDo, secs/60, secs/nDo, sum(bad));
    for k = find(bad)'
        fprintf('  failed: %s -- %s\n', names(k), msg(k));
    end
    fprintf('%d: method check over %d matchup cells: max |stored - recomputed| SST %.2g degC, vapour %.2g mm\n', ...
            yr, sum(nCmp), max(dS), max(dV));
    fprintf('%d: correction non-zero in %d of %d rows (%.1f %%); NaN in %d; range %.3f to %.3f degC\n', ...
            yr, sum(COR(done) ~= 0 & isfinite(COR(done))), sum(done), ...
            100*mean(COR(done) ~= 0 & isfinite(COR(done))), sum(isnan(COR(done))), ...
            min(COR(done)), max(COR(done)));

    fprintf('%d: nearest check: native SST at the nearest sample equals L2eqa_AMSR_E_SST_nearest in %d of %d comparable rows (%.2f %%)\n', ...
            yr, sum(NCHK(done) == 1), sum(NCHK(done) >= 0), 100*sum(NCHK(done) == 1)/max(1, sum(NCHK(done) >= 0)));

    R = struct('year', yr, 'nRows', n, 'nOrbits', numel(names), 'nDone', nDo, ...
               'nFailed', sum(bad), 'secs', secs, 'maxdSST', max(dS), 'maxdWV', max(dV), 'file', '');
    if test
        fprintf('%d: timing test, %d orbits; nothing written\n', yr, nDo);
        return
    end
    if max(dS) > 0.0025 + 1e-6 || max(dV) > 0.15 + 1e-6
        error('%d: the regrid does not reproduce the stored fields; nothing written', yr);
    end

    tab = table(uint32((1:n)'), WV, CLW, COR, CORN, NCHK, 'VariableNames', {'row', ...
        'l2eqa_amsre_water_vapor', 'l2eqa_amsre_cloud_liquid_water', 'l2eqa_amsre_vapor_correction', ...
        'l2eqa_amsre_vapor_correction_nearest', 'nearest_check'});
    if ~isfolder(o.OutDir), mkdir(o.OutDir); end
    parquetwrite(outFile, tab);
    R.file = outFile;
    fprintf('%d: wrote %s (%.1f min total)\n', yr, outFile, toc(t0)/60);
end

function q = one_orbit(f, c, r, sNear)
% Stored L2eqa vapour and cloud water at the cells, and the regridded correction.
    q = struct('msg', "ok", 'wv', [], 'clw', [], 'cor', [], 'corN', [], 'nchk', [], ...
               'dSST', 0, 'dWV', 0, 'nCmp', 0);
    G = '/Regrid_to_L2eqa/';
    try
        if ~isfile(f), q.msg = "file missing"; return, end
        Llon = double(ncread(f, [G 'L2eqaLon']));
        Llat = double(ncread(f, [G 'L2eqaLat']));
        lin  = sub2ind(size(Llon), c, r);
        wvL  = double(ncread(f, [G 'L2eqa_AMSR_E_water_vapor']));
        clwL = double(ncread(f, [G 'L2eqa_AMSR_E_cloud_liquid_water']));
        sstL = double(ncread(f, [G 'L2eqa_AMSR_E_SST']));
        q.wv = wvL(lin);  q.clw = clwL(lin);

        lon = double(ncread(f, [G 'AMSR_E_lon']));
        if any(size(lon) < 3), q.msg = "no AMSR-E"; return, end
        lat = double(ncread(f, [G 'AMSR_E_lat']));
        sst = double(ncread(f, [G 'AMSR_E_SST']));
        wv  = double(ncread(f, [G 'AMSR_E_water_vapor']));

        LlonMed = medfilt2(Llon, 'symmetric');
        rr   = find(isfinite(lon(122,:)));
        lonU = lon(:,rr);  latU = lat(:,rr);
        use  = isfinite(lonU) & isfinite(latU);
        ws = warning('off', 'MATLAB:scatteredInterpolant:DupPtsAvValuesWarnId');
        sU = sst(:,rr);
        F  = scatteredInterpolant(lonU(use), latU(use), sU(use), 'natural', 'none');
        [~, loc] = ismember([lonU(use) latU(use)], F.Points, 'rows');
        xq = LlonMed(lin);  yq = Llat(lin);
        ok = isfinite(xq);
        sstQ = nan(size(lin));  sstQ(ok) = F(xq(ok), yq(ok));
        wU = wv(:,rr);
        F.Values = accumarray(loc, wU(use), [size(F.Points,1) 1], @mean);
        wvQ = nan(size(lin));  wvQ(ok) = F(xq(ok), yq(ok));
        cU = gentemann_vapor_correction(wU);
        F.Values = accumarray(loc, cU(use), [size(F.Points,1) 1], @mean);
        q.cor = nan(size(lin));  q.cor(ok) = F(xq(ok), yq(ok));
        warning(ws);

        % nearest native sample on the sphere, for the nearest-neighbour column
        P = xyz(lonU(use), latU(use));
        q.corN = nan(size(lin));  q.nchk = -ones(size(lin), 'int8');
        if any(ok)
            j = knnsearch(P, xyz(xq(ok), yq(ok)));
            sV = sU(use);  cV = cU(use);
            q.corN(ok) = cV(j);
            sn = nan(size(lin));  sn(ok) = sV(j);
            cmpN = isfinite(sn) & isfinite(sNear);
            q.nchk(cmpN) = int8(abs(sn(cmpN) - sNear(cmpN)) <= 0.0025 + 1e-6);
        end

        both = isfinite(sstL(lin)) & isfinite(sstQ);
        q.nCmp = sum(both);
        q.dSST = max([abs(sstL(lin(both)) - sstQ(both)); 0]);
        bw = isfinite(wvL(lin)) & isfinite(wvQ);
        q.dWV  = max([abs(wvL(lin(bw)) - wvQ(bw)); 0]);
    catch ME
        q.msg = string(ME.message);
    end
end

function P = xyz(lon, lat)
    P = [cosd(lat(:)).*cosd(lon(:)), cosd(lat(:)).*sind(lon(:)), sind(lat(:))];
end
