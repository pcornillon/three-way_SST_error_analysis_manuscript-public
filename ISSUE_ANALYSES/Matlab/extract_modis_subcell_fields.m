function S = extract_modis_subcell_fields(yr, varargin)
% EXTRACT_MODIS_SUBCELL_FIELDS  Per-year extract of the L2eqa sub-cell MODIS
%   fields (within-cell pixel count and std) for the clear-fraction analysis.
%
%   S = EXTRACT_MODIS_SUBCELL_FIELDS(2003) reads
%       /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_2003.parquet
%   and returns / caches two things:
%
%   1. NUMHIST -- a 232 x 111 count matrix: for every L2eqa across-track column
%      (0..231, row index col+1) the histogram of L2eqa_MODIS_num_SST values
%      (0..110, column index num+1), accumulated over ALL NINE cells of every
%      matchup's 3x3 block, each at its own column (l2eqa_col-1, col, col+1).
%      All rows, no filtering: this is a property of the grid, not of the
%      screened sample.  The maximum number of 1 km pixels per cell as a
%      function of across-track (MODIS scan) position is read from it.
%
%   2. Per-row arrays for the rows passing the Section 6.2 cascade WITHOUT
%      stage 2 (the 3x3 all-valid screen) and WITHOUT requiring AMSR-E SST:
%        col      l2eqa_col (0-based)
%        num3     9 x n single, l2eqa_modis_num_3x3
%        std3     9 x n single, l2eqa_modis_std_3x3 (degC)
%        dMB      single, cool-skin-corrected convolved MODIS minus buoy (degC)
%        A, M, B  single, natural-neighbour AMSR-E SST (NaN allowed -- not a
%                 filter here), cool-skin-corrected convolved MODIS, buoy SST
%        hour     single, l2eqa_local_hour
%      Stage 2 is dropped because a clear fraction below 1 is exactly what is
%      being examined; AMSR-E SST is not required because MODIS-buoy does not
%      use it, and it keeps the sample independent of the AMSR-E longitude fix
%      (MODIS_L2 Task #14).  AMSR-E WIND is still required -- the cool-skin
%      correction and the diurnal-warming filter both use it, and it comes
%      from the .nc4, which that fix does not touch.
%
%   3x3 ordering (DOCS/matchup_rebuild_spec.md): column-major, across-track
%   index fastest, element 5 the centre -- so elements 1,4,7 sit at col-1,
%   2,5,8 at col, 3,6,9 at col+1.
%
%   Cached to <three-way-analysis>/modis_subcell/modis_subcell_<yr>.mat; a
%   cached year is loaded rather than re-read unless 'Force', true.
%
%   See also PLOT_MODIS_CLEARFRAC_STD, COMPARE_NATURAL_VS_NEAREST_SIGMA.

    p = inputParser;
    addParameter(p, 'Force', false);
    addParameter(p, 'OutDir', fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2', ...
                                       'three-way-analysis','modis_subcell'));
    parse(p, varargin{:});
    o = p.Results;

    outMat = fullfile(o.OutDir, sprintf('modis_subcell_%d.mat', yr));
    if isfile(outMat) && ~o.Force
        S = load(outMat);
        fprintf('%d: loaded cache %s\n', yr, outMat);
        return
    end

    f = fullfile('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural', ...
                 sprintf('matchups_%d.parquet', yr));
    vars = {'buoy_sst','buoy_platform_type','l2eqa_col', ...
            'l2eqa_modis_num_3x3','l2eqa_modis_std_3x3', ...
            'l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed','l2eqa_local_hour', ...
            'L2eqa_AMSR_E_SST'};
    t0 = tic;
    T = parquetread(f, 'SelectedVariableNames', vars);
    tRead = toc(t0);
    n = height(T);
    fprintf('%d: read %d rows in %.0f s\n', yr, n, tRead);

    num3 = single([T.l2eqa_modis_num_3x3{:}]);    % 9 x n
    std3 = single([T.l2eqa_modis_std_3x3{:}]);    % 9 x n
    col  = double(T.l2eqa_col(:))';               % 1 x n, 0-based

    % ---- 1. num histogram by across-track column, all rows, all nine cells ----
    dc   = repmat([-1 0 1]', 3, 1);               % column offset of elements 1..9
    C    = col + dc;                              % 9 x n
    ok   = C >= 0 & C <= 231 & ~isnan(num3) & num3 >= 0 & num3 <= 110;
    numhist = accumarray([C(ok)+1, double(num3(ok))+1], 1, [232 111]);

    % ---- 2. cascade without stage 2 and without AMSR-E SST ----
    B    = double(T.buoy_sst);
    Mraw = double(T.l2eqa_conv_modis_sst);
    WS   = double(T.l2eqa_amsre_wind_speed);
    hr   = double(T.l2eqa_local_hour);
    keep = ismember(T.buoy_platform_type, [2 3]) & ~isnan(B) & ~isnan(Mraw) & ~isnan(WS);
    keep = keep & ~((hr >= 10 & hr <= 16) & (WS < 6));
    dTcs = -0.14 - 0.30 .* exp(-WS ./ 3.7);        % Donlon 2002, as in the cascade
    dMB  = single(Mraw - dTcs - B);

    S = struct('year', yr, 'nRows', n, 'nKeep', sum(keep), 'tRead', tRead, ...
               'numhist', numhist, ...
               'col', int16(col(keep)), 'num3', num3(:,keep), 'std3', std3(:,keep), ...
               'dMB', dMB(keep)', ...
               'A', single(T.L2eqa_AMSR_E_SST(keep))', ...
               'M', single(Mraw(keep) - dTcs(keep))', ...
               'B', single(B(keep))', ...
               'hour', single(hr(keep))');
    if ~isfolder(o.OutDir), mkdir(o.OutDir); end
    save(outMat, '-struct', 'S', '-v7.3');
    fprintf('%d: kept %d of %d rows; saved %s (%.0f s total)\n', ...
            yr, S.nKeep, n, outMat, toc(t0));
end
