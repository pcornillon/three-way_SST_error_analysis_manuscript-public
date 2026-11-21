function add_cascade_stage_to_matchups(varargin)
%ADD_CASCADE_STAGE_TO_MATCHUPS  Write the cascade-stage code of each row into the matchup source files.
%
%   ADD_CASCADE_STAGE_TO_MATCHUPS() adds a column cascade_stage (uint8) to each
%   matchups_<yyyy>.parquet of the generation-'pcmask' source folder, from the
%   cascade_stage_<yyyy>.parquet files written by CASCADE_STAGE_CODES: 1-7 the stage of
%   Table 1 at which the row was removed, 8 kept in the headline set, and the same + 10 for
%   rows outside September 2002 - August 2011 (Task #72, Peter, LOG.md P911-P912).
%
%   Safe by construction, per year, as ADD_BUOY_ID_TO_MATCHUPS: the new table is written to
%   matchups_<yyyy>.parquet.new, read back, and every original column compared with the
%   original file (isequaln); only if all agree is the original moved to
%   <dir>/pre_cascade_stage/ and the new file renamed into its place. Nothing is deleted. A
%   file that already has cascade_stage is skipped.
%
%   Options: 'Dir' (the 'pcmask' source folder), 'CodeDir' (pcmask1c_derived), 'Years'.

    p = inputParser;
    p.addParameter('Dir', '');
    p.addParameter('CodeDir', '');
    p.addParameter('Years', 2002:2011);
    p.parse(varargin{:});  o = p.Results;
    if isempty(o.Dir), S = matchup_source('pcmask');  o.Dir = S.dataDir; end
    if isempty(o.CodeDir), S = matchup_source('pcmask1c');  o.CodeDir = S.outDir; end
    bak = fullfile(o.Dir, 'pre_cascade_stage');
    if ~exist(bak, 'dir'), mkdir(bak); end
    for y = o.Years
        f = fullfile(o.Dir, sprintf('matchups_%d.parquet', y));  t0 = tic;
        info = parquetinfo(f);
        if any(strcmp(info.VariableNames, 'cascade_stage'))
            fprintf('%d: already has cascade_stage, skipped\n', y);  continue
        end
        C = parquetread(fullfile(o.CodeDir, sprintf('cascade_stage_%d.parquet', y)));
        T = parquetread(f);
        if height(C) ~= height(T) || ~isequal(C.row, (1:height(T))')
            error('%d: code file does not match the source rows (%d vs %d)', y, height(C), height(T));
        end
        T.cascade_stage = uint8(C.cascade_stage);
        g = [f '.new'];
        parquetwrite(g, T);
        clear T
        R = parquetread(g);  O = parquetread(f);
        v = info.VariableNames;  bad = {};
        if height(R) ~= height(O), error('%d: row count changed (%d vs %d)', y, height(R), height(O)); end
        for k = 1:numel(v)
            if ~isequaln(R.(v{k}), O.(v{k})), bad{end + 1} = v{k}; end %#ok<AGROW>
        end
        if ~isequal(R.cascade_stage, uint8(C.cascade_stage)), bad{end + 1} = 'cascade_stage'; end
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
