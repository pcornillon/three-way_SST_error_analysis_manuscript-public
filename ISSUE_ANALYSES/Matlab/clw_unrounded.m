function R = clw_unrounded(yr, varargin)
%CLW_UNROUNDED  AMSR-E cloud liquid water at every matchup of one year, regridded WITHOUT the 0.01 mm
%   storage rounding of L2eqa_AMSR_E_cloud_liquid_water (Task #79, the cloud-water rounding test).
%
%   R = CLW_UNROUNDED(2002) reads the keys of matchups_<yr>.parquet (matchup_source('pcmask1c')) and, for
%   each orbit, regrids the NATIVE AMSR_E_cloud_liquid_water of the URI orbit file to the matchup cells
%   exactly as EXTRACT_AMSRE_VAPOR regrids the vapour (MODIS_L2 Task #14 method: longitude-fixed native
%   lon/lat, scans with finite lon at pixel 122, natural-neighbour scatteredInterpolant, no extrapolation,
%   duplicates averaged, queried at medfilt2(L2eqaLon,'symmetric') and L2eqaLat), and keeps the result
%   in double precision.
%
%   The native field is itself stored in 0.01 mm steps (scale_factor 0.01 in the orbit files), so this
%   removes the second rounding, at the 10 km cell, not the first.
%
%   Method check: the unrounded value rounded to 0.01 mm must equal the stored L2eqa value. The share of
%   cells that agree, and the largest difference, are printed.
%
%   Output <OutDir>/clw_unrounded_<yr>.parquet: row (1-based source row), clw_stored, clw_unrounded.
%   Options: 'OrbitRoot' (/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits), 'MatchupDir'
%   (matchup_source('pcmask1c').dataDir, i.e. ~/Data/three-way/PCC-matchups_natural_pcmask on the machine
%   running it; on a machine without that copy pass the share's
%   /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask), 'OutDir'
%   (matchup_source('pcmask1c').outDir), 'MaxOrbits' (Inf), 'Workers' (0 = serial).

    p = inputParser;
    addParameter(p, 'OrbitRoot', '/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits');
    addParameter(p, 'OutDir', '');
    addParameter(p, 'MatchupDir', '');
    addParameter(p, 'MaxOrbits', Inf);
    addParameter(p, 'Workers', 0);
    parse(p, varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    if isempty(o.OutDir), o.OutDir = S.outDir; end
    if isempty(o.MatchupDir), o.MatchupDir = S.dataDir; end

    t0 = tic;
    src = fullfile(o.MatchupDir, sprintf('matchups_%d.parquet', yr));
    T = parquetread(src, 'SelectedVariableNames', {'orbit_name', 'l2eqa_row', 'l2eqa_col', 'l2eqa_amsre_cloud_liquid_water'});
    n = height(T);
    fprintf('%d: %d rows read (%.0f s)\n', yr, n, toc(t0));
    [names, ~, g] = unique(string(T.orbit_name));
    idx = accumarray(g, (1:n)', [], @(v) {v});
    nDo = min(numel(names), o.MaxOrbits);
    cols = cellfun(@(r) double(T.l2eqa_col(r)) + 1, idx(1:nDo), 'UniformOutput', false);
    rows = cellfun(@(r) double(T.l2eqa_row(r)) + 1, idx(1:nDo), 'UniformOutput', false);
    files = strings(nDo, 1);
    for k = 1:nDo
        tok = regexp(names(k), '_(\d{4})(\d{2})\d{2}T', 'tokens', 'once');
        files(k) = fullfile(o.OrbitRoot, tok{1}, tok{2}, names(k));
    end

    out = cell(nDo, 1);  tL = tic;
    if o.Workers > 0
        pool = gcp('nocreate');
        if isempty(pool) || pool.NumWorkers ~= o.Workers, delete(pool);  parpool('Processes', o.Workers); end
        parfor k = 1:nDo
            out{k} = one_orbit(files(k), cols{k}, rows{k});
        end
    else
        for k = 1:nDo
            out{k} = one_orbit(files(k), cols{k}, rows{k});
            if mod(k, 100) == 0, fprintf('%d: orbit %d/%d, %.2f s/orbit\n', yr, k, nDo, toc(tL)/k); end
        end
    end
    secs = toc(tL);

    ST = nan(n, 1);  UN = nan(n, 1);  bad = false(nDo, 1);
    for k = 1:nDo
        q = out{k};
        if q.msg ~= "ok", bad(k) = true;  fprintf('  failed: %s -- %s\n', names(k), q.msg);  continue, end
        ST(idx{k}) = q.stored;  UN(idx{k}) = q.un;
    end
    fprintf('%d: %d orbits in %.1f min (%.2f s/orbit); %d failed\n', yr, nDo, secs/60, secs/nDo, sum(bad));
    c = isfinite(ST) & isfinite(UN);
    dR = abs(round(UN(c) * 100) / 100 - ST(c));
    fprintf('%d: method check over %d cells: round(unrounded, 0.01) == stored in %.3f %%; max |difference| %.3g mm\n', ...
        yr, nnz(c), 100 * mean(dR < 1e-6), max(dR));
    fprintf('%d: stored in the source file equals the stored field read here in %.3f %% of %d rows\n', yr, ...
        100 * mean(abs(double(T.l2eqa_amsre_cloud_liquid_water(isfinite(ST))) - ST(isfinite(ST))) < 1e-6), nnz(isfinite(ST)));
    fprintf('%d: unrounded - stored: mean %+.4f, sd %.4f, max |.| %.4f mm\n', yr, mean(UN(c) - ST(c)), ...
        std(UN(c) - ST(c)), max(abs(UN(c) - ST(c))));
    R = struct('year', yr, 'nRows', n, 'nOrbits', nDo, 'nFailed', sum(bad), 'secs', secs, 'file', '');
    if isfinite(o.MaxOrbits), fprintf('%d: timing test, nothing written\n', yr);  return, end
    file = fullfile(o.OutDir, sprintf('clw_unrounded_%d.parquet', yr));
    parquetwrite(file, table(uint32((1:n)'), ST, UN, 'VariableNames', {'row', 'clw_stored', 'clw_unrounded'}));
    R.file = file;  fprintf('%d: wrote %s (%.1f min total)\n', yr, file, toc(t0)/60);
end

function q = one_orbit(f, c, r)
    q = struct('msg', "ok", 'stored', [], 'un', []);
    G = '/Regrid_to_L2eqa/';
    try
        if ~isfile(f), q.msg = "file missing";  return, end
        Llon = double(ncread(f, [G 'L2eqaLon']));
        Llat = double(ncread(f, [G 'L2eqaLat']));
        lin = sub2ind(size(Llon), c, r);
        L = double(ncread(f, [G 'L2eqa_AMSR_E_cloud_liquid_water']));
        q.stored = L(lin);
        lon = double(ncread(f, [G 'AMSR_E_lon']));
        if any(size(lon) < 3), q.msg = "no AMSR-E";  return, end
        lat = double(ncread(f, [G 'AMSR_E_lat']));
        clw = double(ncread(f, [G 'AMSR_E_cloud_liquid_water']));
        LlonMed = medfilt2(Llon, 'symmetric');
        rr = find(isfinite(lon(122, :)));
        lonU = lon(:, rr);  latU = lat(:, rr);  cU = clw(:, rr);
        use = isfinite(lonU) & isfinite(latU);
        ws = warning('off', 'MATLAB:scatteredInterpolant:DupPtsAvValuesWarnId');
        F = scatteredInterpolant(lonU(use), latU(use), cU(use), 'natural', 'none');
        warning(ws);
        xq = LlonMed(lin);  yq = Llat(lin);  ok = isfinite(xq);
        q.un = nan(size(lin));  q.un(ok) = F(xq(ok), yq(ok));
    catch ME
        q.msg = string(ME.message);
    end
end
