function build_vapor_matchups(varargin)
%BUILD_VAPOR_MATCHUPS  Source files of generation 'pcmask1v': AMSR-E SST with the vapour correction (Task #78).
%
%   BUILD_VAPOR_MATCHUPS() reads each per-year file of matchup_source('pcmask1c') (the headline
%   source, PCC-matchups_natural_pcmask/) and writes the same rows, in the same order, to
%   ~/Data/three-way/PCC-matchups_natural_pcmask_vapor/, with
%
%     L2eqa_AMSR_E_SST          <- L2eqa_AMSR_E_SST + l2eqa_amsre_vapor_correction
%     L2eqa_AMSR_E_SST_nearest  <- L2eqa_AMSR_E_SST_nearest + l2eqa_amsre_vapor_correction_nearest
%
%   (Gentemann 2014, Eqs. 2-3; D99, D100). The uncorrected values stay beside them as
%   L2eqa_AMSR_E_SST_uncorrected and L2eqa_AMSR_E_SST_nearest_uncorrected. The two cascade-code
%   columns describe the pcmask1c cascade, not this one, so they are renamed
%   cascade_stage_pcmask1c and cascade_stage_nearest_pcmask1c. The two 81-element 1 km columns
%   (regridded_sst_9x9, SST_In_9x9) are left out, as every generation from 'pcmask' on drops
%   them on read. native_amsre_sst is left uncorrected (it is the native sample, not the cell).
%
%   A year is refused if any row has an AMSR-E SST but no correction, in either column.
%   Options: 'Years' (2002:2011), 'OutDir'.

    p = inputParser;
    p.addParameter('Years', 2002:2011);
    p.addParameter('OutDir', fullfile(getenv('HOME'), 'Data', 'three-way', 'PCC-matchups_natural_pcmask_vapor'));
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    if ~isfolder(o.OutDir), mkdir(o.OutDir); end
    for y = o.Years
        t = tic;
        f = fullfile(S.dataDir, sprintf('matchups_%d.parquet', y));
        info = parquetinfo(f);
        keep = setdiff(info.VariableNames, {'regridded_sst_9x9', 'SST_In_9x9'}, 'stable');
        T = parquetread(f, 'SelectedVariableNames', keep);
        n = height(T);
        a = T.L2eqa_AMSR_E_SST;              ca = T.l2eqa_amsre_vapor_correction;
        b = T.L2eqa_AMSR_E_SST_nearest;      cb = T.l2eqa_amsre_vapor_correction_nearest;
        bad = sum(~isnan(a) & isnan(ca)) + sum(~isnan(b) & isnan(cb));
        if bad > 0, error('%d: %d rows have an AMSR-E SST but no correction', y, bad); end
        T.L2eqa_AMSR_E_SST_uncorrected         = a;
        T.L2eqa_AMSR_E_SST_nearest_uncorrected = b;
        T.L2eqa_AMSR_E_SST         = a + ca;
        T.L2eqa_AMSR_E_SST_nearest = b + cb;
        T = renamevars(T, {'cascade_stage', 'cascade_stage_nearest'}, ...
                          {'cascade_stage_pcmask1c', 'cascade_stage_nearest_pcmask1c'});
        out = fullfile(o.OutDir, sprintf('matchups_%d.parquet', y));
        parquetwrite(out, T);
        % read back and check
        R = parquetread(out, 'SelectedVariableNames', {'L2eqa_AMSR_E_SST', 'L2eqa_AMSR_E_SST_uncorrected', ...
                                                       'L2eqa_AMSR_E_SST_nearest', 'buoy_sst'});
        ok = height(R) == n && isequaln(R.L2eqa_AMSR_E_SST, T.L2eqa_AMSR_E_SST) && ...
             isequaln(R.L2eqa_AMSR_E_SST_uncorrected, a) && isequaln(R.buoy_sst, T.buoy_sst);
        d = R.L2eqa_AMSR_E_SST - R.L2eqa_AMSR_E_SST_uncorrected;
        fprintf('%d: %d rows, %d columns; SST changed in %d rows (%.1f %% of %d with SST), mean change %.4f K; read-back %s (%.1f min)\n', ...
            y, n, width(T), sum(d ~= 0 & ~isnan(d)), 100 * mean(d(~isnan(d)) ~= 0), sum(~isnan(a)), ...
            mean(d, 'omitnan'), string(ok), toc(t) / 60);
        if ~ok, error('%d: read-back differs', y); end
    end
end
