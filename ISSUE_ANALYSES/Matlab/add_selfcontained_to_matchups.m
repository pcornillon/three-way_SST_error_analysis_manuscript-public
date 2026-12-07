function add_selfcontained_to_matchups(varargin)
%ADD_SELFCONTAINED_TO_MATCHUPS  Write conv_modis_sst_cs, n3x3_nan and in_cloudbin into the matchup files.
%
%   ADD_SELFCONTAINED_TO_MATCHUPS() adds three columns to each matchups_<yyyy>.parquet of the
%   generation-'pcmask' source folder (Task #80; Peter, LOG.md P1162), so that every table, figure and
%   number of the current version can be built from these files alone:
%     conv_modis_sst_cs  double, degC -- cool-skin-corrected convolved MODIS SST (Donlon 2002)
%     n3x3_nan           uint8 -- invalid cells in l2eqa_modis_3x3 (255: the 3x3 is not 9 values)
%     in_cloudbin        logical -- the row is in the cloudbin table (Figure cloud_proximity)
%   from the sidecars selfcontained_<yyyy>.parquet written by SELFCONTAINED_SIDECARS.
%
%   Safe by construction, as ADD_VAPOR_TO_MATCHUPS: written to .new, read back, every
%   original column compared (isequaln); only then is the original moved to
%   <dir>/pre_selfcontained/. Nothing is deleted. A file that already has the columns is skipped;
%   a year whose sidecar is missing is skipped with a message.
%
%   Options: 'Dir' (default matchup_source('pcmask').dataDir), 'CodeDir' (default
%   matchup_source('pcmask1c').outDir), 'Years' (default 2002:2011).

    p = inputParser;
    p.addParameter('Dir', '');
    p.addParameter('CodeDir', '');
    p.addParameter('Years', 2002:2011);
    p.parse(varargin{:});  o = p.Results;
    if isempty(o.Dir), S = matchup_source('pcmask');  o.Dir = S.dataDir; end
    if isempty(o.CodeDir), S = matchup_source('pcmask1c');  o.CodeDir = S.outDir; end
    new = {'conv_modis_sst_cs', 'n3x3_nan', 'in_cloudbin'};
    bak = fullfile(o.Dir, 'pre_selfcontained');
    if ~exist(bak, 'dir'), mkdir(bak); end

    for y = o.Years
        f = fullfile(o.Dir, sprintf('matchups_%d.parquet', y));  t0 = tic;
        info = parquetinfo(f);
        if any(strcmp(info.VariableNames, new{3}))
            fprintf('%d: already has the self-contained columns, skipped\n', y);  continue
        end
        sc = fullfile(o.CodeDir, sprintf('selfcontained_%d.parquet', y));
        if ~isfile(sc)
            fprintf('%d: no sidecar %s, skipped\n', y, sc);  continue
        end
        V = parquetread(sc);
        T = parquetread(f);
        if height(V) ~= height(T) || ~isequal(double(V.row), (1:height(T))')
            error('%d: sidecar does not match the source rows', y);
        end
        for k = 1:numel(new), T.(new{k}) = V.(new{k}); end
        g = [f '.new'];
        parquetwrite(g, T);
        clear T
        R = parquetread(g);  O = parquetread(f);
        v = info.VariableNames;  bad = {};
        if height(R) ~= height(O), error('%d: row count changed', y); end
        for k = 1:numel(v)
            if ~isequaln(R.(v{k}), O.(v{k})), bad{end + 1} = v{k}; end %#ok<AGROW>
        end
        for k = 1:numel(new)
            if ~isequaln(R.(new{k}), V.(new{k})), bad{end + 1} = new{k}; end %#ok<AGROW>
        end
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
