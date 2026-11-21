function add_nearest_to_matchups(varargin)
%ADD_NEAREST_TO_MATCHUPS  Write the nearest-neighbour AMSR-E SST and its cascade stage into the matchup files.
%
%   ADD_NEAREST_TO_MATCHUPS() adds two columns to each matchups_<yyyy>.parquet of the
%   generation-'pcmask' source folder (Task #74, Peter, LOG.md P932):
%     L2eqa_AMSR_E_SST_nearest  double, from amsre_nearest_<yyyy>.parquet (NEAREST_AMSRE_SIDECARS)
%     cascade_stage_nearest     uint8, from cascade_stage_nearest_<yyyy>.parquet
%                               (CASCADE_STAGE_CODES('Nearest', true))
%   Safe by construction, as ADD_CASCADE_STAGE_TO_MATCHUPS: written to .new, read back, every
%   original column compared (isequaln); only then is the original moved to <dir>/pre_nearest/.
%   Nothing is deleted. A file that already has the columns is skipped.

    p = inputParser;
    p.addParameter('Dir', '');
    p.addParameter('CodeDir', '');
    p.addParameter('Years', 2002:2011);
    p.parse(varargin{:});  o = p.Results;
    if isempty(o.Dir), S = matchup_source('pcmask');  o.Dir = S.dataDir; end
    if isempty(o.CodeDir), S = matchup_source('pcmask1c');  o.CodeDir = S.outDir; end
    bak = fullfile(o.Dir, 'pre_nearest');
    if ~exist(bak, 'dir'), mkdir(bak); end
    for y = o.Years
        f = fullfile(o.Dir, sprintf('matchups_%d.parquet', y));  t0 = tic;
        info = parquetinfo(f);
        if any(strcmp(info.VariableNames, 'cascade_stage_nearest'))
            fprintf('%d: already has the nearest columns, skipped\n', y);  continue
        end
        N = parquetread(fullfile(o.CodeDir, sprintf('amsre_nearest_%d.parquet', y)));
        C = parquetread(fullfile(o.CodeDir, sprintf('cascade_stage_nearest_%d.parquet', y)));
        T = parquetread(f);
        if height(N) ~= height(T) || height(C) ~= height(T) || ~isequal(N.row, (1:height(T))') ...
                || ~isequal(C.row, (1:height(T))')
            error('%d: sidecars do not match the source rows', y);
        end
        T.L2eqa_AMSR_E_SST_nearest = double(N.L2eqa_AMSR_E_SST_nearest);
        T.cascade_stage_nearest = uint8(C.cascade_stage_nearest);
        g = [f '.new'];
        parquetwrite(g, T);
        clear T
        R = parquetread(g);  O = parquetread(f);
        v = info.VariableNames;  bad = {};
        if height(R) ~= height(O), error('%d: row count changed', y); end
        for k = 1:numel(v)
            if ~isequaln(R.(v{k}), O.(v{k})), bad{end + 1} = v{k}; end %#ok<AGROW>
        end
        if ~isequaln(R.L2eqa_AMSR_E_SST_nearest, double(N.L2eqa_AMSR_E_SST_nearest)), bad{end + 1} = 'L2eqa_AMSR_E_SST_nearest'; end
        if ~isequal(R.cascade_stage_nearest, uint8(C.cascade_stage_nearest)), bad{end + 1} = 'cascade_stage_nearest'; end
        if ~isempty(bad)
            error('%d: columns differ after the round trip: %s (new file left as %s)', y, strjoin(bad, ', '), g);
        end
        clear R O
        movefile(f, fullfile(bak, sprintf('matchups_%d.parquet', y)));
        movefile(g, f);
        fprintf('%d: verified (%d original columns identical) and replaced; original in %s (%.1f min)\n', ...
            y, numel(v), bak, toc(t0) / 60);
    end
end
