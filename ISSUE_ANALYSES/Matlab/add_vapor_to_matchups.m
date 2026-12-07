function add_vapor_to_matchups(varargin)
%ADD_VAPOR_TO_MATCHUPS  Write AMSR-E vapour, cloud water and the Gentemann correction into the matchup files.
%
%   ADD_VAPOR_TO_MATCHUPS() adds four columns to each matchups_<yyyy>.parquet of the
%   generation-'pcmask' source folder (Task #75, D99, D100; Peter, LOG.md P1108):
%     l2eqa_amsre_water_vapor         double, mm   -- stored L2eqa field at the matchup cell
%     l2eqa_amsre_cloud_liquid_water  double, mm   -- stored L2eqa field at the matchup cell
%     l2eqa_amsre_vapor_correction    double, degC -- Gentemann (2014) Eqs. 2-3 computed on the
%                                     native AMSR-E samples, then natural-neighbour regridded.
%                                     ADD it to L2eqa_AMSR_E_SST to get the corrected SST.
%     l2eqa_amsre_vapor_correction_nearest  double, degC -- the correction of the native sample
%                                     nearest the cell; ADD it to L2eqa_AMSR_E_SST_nearest.
%   from the sidecars amsre_vapor_<yyyy>.parquet written by EXTRACT_AMSRE_VAPOR.
%
%   Safe by construction, as ADD_NEAREST_TO_MATCHUPS: written to .new, read back, every
%   original column compared (isequaln); only then is the original moved to
%   <dir>/pre_vapor/. Nothing is deleted. A file that already has the columns is skipped;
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
    new = {'l2eqa_amsre_water_vapor', 'l2eqa_amsre_cloud_liquid_water', 'l2eqa_amsre_vapor_correction', ...
           'l2eqa_amsre_vapor_correction_nearest'};
    bak = fullfile(o.Dir, 'pre_vapor');
    if ~exist(bak, 'dir'), mkdir(bak); end

    for y = o.Years
        f = fullfile(o.Dir, sprintf('matchups_%d.parquet', y));  t0 = tic;
        info = parquetinfo(f);
        if any(strcmp(info.VariableNames, new{4}))
            fprintf('%d: already has the vapour columns, skipped\n', y);  continue
        end
        sc = fullfile(o.CodeDir, sprintf('amsre_vapor_%d.parquet', y));
        if ~isfile(sc)
            fprintf('%d: no sidecar %s, skipped\n', y, sc);  continue
        end
        V = parquetread(sc);
        T = parquetread(f);
        if height(V) ~= height(T) || ~isequal(double(V.row), (1:height(T))')
            error('%d: sidecar does not match the source rows', y);
        end
        for k = 1:numel(new), T.(new{k}) = double(V.(new{k})); end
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
            if ~isequaln(R.(new{k}), double(V.(new{k}))), bad{end + 1} = new{k}; end %#ok<AGROW>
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
