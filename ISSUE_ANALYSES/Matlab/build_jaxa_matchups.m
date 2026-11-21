function S = build_jaxa_matchups(yr, varargin)
% BUILD_JAXA_MATCHUPS  Task #60: one year of the 'jaxa' generation -- the masked matchups with
%                      JAXA's AMSR-E SST in the columns the manuscript's scripts read.
%
%   S = BUILD_JAXA_MATCHUPS(YR, 'Wind', 'jaxa') builds the 'jaxawind' generation instead:
%   input PCC-matchups_natural_pcmask_jaxawind (MODIS_L2 Task #18), output
%   ~/Data/three-way/PCC-matchups_natural_jaxawind/, and l2eqa_amsre_wind_speed <-
%   l2eqa_jaxa_wind_natural (JAXA's own wind, masked as its SST; Peter, 2026-11-01). The
%   unmasked RSS wind is then kept as rss_l2eqa_amsre_wind_speed.
%
%   S = BUILD_JAXA_MATCHUPS(YR) reads PCC-matchups_natural_pcmask_jaxa/matchups_YR.parquet
%   (MODIS_L2 Task #17: the pcmask rows plus the JAXA columns) and the same year of
%   PCC-matchups_natural_lonfix, and writes ~/Data/three-way/PCC-matchups_natural_jaxa/
%   matchups_YR.parquet with
%
%     L2eqa_AMSR_E_SST        <- l2eqa_jaxa_sst_natural  (JAXA, proximity_confidence 12 or
%                                13 kept, MODIS_L2 D29; regridded as the RSS column, D30)
%     native_amsre_sst        <- native_jaxa_sst
%     l2eqa_amsre_wind_speed  <- the lonfix wind: RSS wind without RSS's proximity mask
%                                (Peter, 2026-10-31, MODIS_L2 session 090f3062 P4)
%
%   and the RSS values kept beside them as rss_L2eqa_AMSR_E_SST, rss_native_amsre_sst and
%   rss_l2eqa_amsre_wind_speed_masked. The two 81-element columns (regridded_sst_9x9,
%   SST_In_9x9), which matchup_source drops on reading anyway, are left out. Every other
%   column is unchanged, so every script runs on 'jaxa' through MATCHUP_SOURCE alone.
%
%   The lonfix and pcmask rows must be the same rows in the same order (they are for 2002,
%   proximity_mask_rerun/README.md); checked here on the keys, and on the wind being
%   identical wherever the masked wind is finite. Any mismatch is an error.
%
%   Name/value: 'Wind' ('rss', default, or 'jaxa'), 'InDir', 'LonfixDir', 'OutDir',
%   'Overwrite' (default false).
%
%   See also MATCHUP_SOURCE, READ_MATCHUP_YEAR.

    p = inputParser;
    p.addParameter('Wind',      'rss', @(x) any(strcmpi(x, {'rss', 'jaxa'})));
    p.addParameter('InDir',     '', @ischar);
    p.addParameter('LonfixDir', '/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_lonfix', @ischar);
    p.addParameter('OutDir',    '', @ischar);
    p.addParameter('InFile',    '', @ischar);       % test: a part-year file in place of InDir's
    p.addParameter('Overwrite', false, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;
    jw = strcmpi(opt.Wind, 'jaxa');
    if isempty(opt.InDir)
        opt.InDir = '/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask_jaxa';
        if jw, opt.InDir = [opt.InDir 'wind']; end
    end
    if isempty(opt.OutDir)
        opt.OutDir = fullfile(getenv('HOME'), 'Data', 'three-way', 'PCC-matchups_natural_jaxa');
        if jw, opt.OutDir = [opt.OutDir 'wind']; end
    end

    inFile = opt.InFile;
    if isempty(inFile), inFile = fullfile(opt.InDir, sprintf('matchups_%d.parquet', yr)); end
    [~, stem] = fileparts(inFile);
    outFile = fullfile(opt.OutDir, [stem '.parquet']);
    S = struct('year', yr, 'out', outFile);
    if isfile(outFile) && ~opt.Overwrite
        fprintf('build_jaxa_matchups: %s exists, skipping\n', outFile);  return
    end
    if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end

    t0 = tic;
    info = parquetinfo(inFile);
    keep = setdiff(info.VariableNames, {'regridded_sst_9x9', 'SST_In_9x9'}, 'stable');
    T = parquetread(inFile, 'SelectedVariableNames', keep);
    keys = {'orbit_number', 'l2eqa_row', 'l2eqa_col', 'buoy_time_unix', 'buoy_lat', 'buoy_lon'};
    L = parquetread(fullfile(opt.LonfixDir, sprintf('matchups_%d.parquet', yr)), ...
                    'SelectedVariableNames', [keys, {'l2eqa_amsre_wind_speed'}]);
    if ~isempty(opt.InFile)             % a part-year test file: the lonfix rows of its months
        [tf, loc] = ismember(T(:, keys), L(:, keys), 'rows');
        if ~all(tf), error('build_jaxa_matchups: %d rows not in lonfix', nnz(~tf)), end
        L = L(loc, :);
    end
    if height(L) ~= height(T)
        error('build_jaxa_matchups: %d rows here, %d in lonfix', height(T), height(L))
    end
    for k = 1:numel(keys)
        if ~isequaln(T.(keys{k}), L.(keys{k}))
            error('build_jaxa_matchups: lonfix and pcmask differ in %s', keys{k})
        end
    end
    wm = T.l2eqa_amsre_wind_speed;  wl = L.l2eqa_amsre_wind_speed;
    f  = isfinite(wm);
    if ~isequal(wm(f), wl(f)), error('build_jaxa_matchups: masked wind differs from lonfix'), end

    T.rss_L2eqa_AMSR_E_SST              = T.L2eqa_AMSR_E_SST;
    T.rss_native_amsre_sst              = T.native_amsre_sst;
    T.rss_l2eqa_amsre_wind_speed_masked = wm;
    T.L2eqa_AMSR_E_SST       = cast(T.l2eqa_jaxa_sst_natural, 'like', T.L2eqa_AMSR_E_SST);
    T.native_amsre_sst       = cast(T.native_jaxa_sst, 'like', T.native_amsre_sst);
    T.l2eqa_amsre_wind_speed = wl;
    if jw
        T.rss_l2eqa_amsre_wind_speed = wl;
        T.l2eqa_amsre_wind_speed = cast(T.l2eqa_jaxa_wind_natural, 'like', wl);
    end
    parquetwrite(outFile, T);

    S.n = height(T);
    S.n_rss = nnz(isfinite(T.rss_L2eqa_AMSR_E_SST));
    S.n_jaxa = nnz(isfinite(T.L2eqa_AMSR_E_SST));
    S.n_both = nnz(isfinite(T.rss_L2eqa_AMSR_E_SST) & isfinite(T.L2eqa_AMSR_E_SST));
    S.n_wind_masked = nnz(f);  S.n_wind_unmasked = nnz(isfinite(wl));
    S.n_jaxa_with_wind = nnz(isfinite(T.L2eqa_AMSR_E_SST) & isfinite(T.l2eqa_amsre_wind_speed));
    S.minutes = toc(t0) / 60;
    fprintf(['build_jaxa_matchups: %s, %d rows, %.1f min\n  finite AMSR-E SST: RSS %d, JAXA %d, ' ...
             'both %d; wind masked %d, unmasked %d; JAXA with wind %d\n'], outFile, S.n, ...
            S.minutes, S.n_rss, S.n_jaxa, S.n_both, S.n_wind_masked, S.n_wind_unmasked, S.n_jaxa_with_wind);
end
