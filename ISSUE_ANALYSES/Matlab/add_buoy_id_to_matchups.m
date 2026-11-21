function add_buoy_id_to_matchups(varargin)
% ADD_BUOY_ID_TO_MATCHUPS  Write the iQuam platform_id of each buoy into the matchup source files.
%
%   ADD_BUOY_ID_TO_MATCHUPS() adds a column buoy_id (string, the iQuam v2.10 platform_id of the
%   matchup's buoy report; "" where none was found) to each matchups_<yyyy>.parquet of the
%   generation-'pcmask' source folder, from the BUILD_BUOY_ID_LOOKUP tables (BUOY_ID_OF). Peter,
%   LOG.md P738: the ID belongs in the matchup tables, as one more column carried over from iQuam.
%
%   Safe by construction, per year: the new table is written to matchups_<yyyy>.parquet.new, read
%   back, and every original column compared with the original file (isequaln); only if all agree
%   is the original moved to <dir>/pre_buoy_id/ and the new file renamed into its place. Nothing is
%   deleted. A file that already has buoy_id is skipped. Prints, per year, rows, rows without an
%   ID (by platform type and month where any), and distinct IDs.
%
%   Options: 'Dir' (the 'pcmask' source folder), 'Years' (2002:2011).
%   D88, Task #65; issue ISSUE_ANALYSES/buoy_id_iquam/.

    p = inputParser;
    p.addParameter('Dir', '');
    p.addParameter('Years', 2002:2011);
    p.parse(varargin{:});  o = p.Results;
    if isempty(o.Dir), S = matchup_source('pcmask');  o.Dir = S.dataDir; end
    bak = fullfile(o.Dir, 'pre_buoy_id');
    if ~exist(bak, 'dir'), mkdir(bak); end
    for y = o.Years
        f = fullfile(o.Dir, sprintf('matchups_%d.parquet', y));  t0 = tic;
        info = parquetinfo(f);
        if any(strcmp(info.VariableNames, 'buoy_id'))
            fprintf('%d: already has buoy_id, skipped\n', y);  continue
        end
        T = parquetread(f);
        [~, name] = buoy_id_of(T.buoy_time_unix, T.buoy_lat, T.buoy_lon, T.buoy_platform_type);
        T.buoy_id = name;
        miss = name == "";
        fprintf('%d: %d rows; without ID %d (%.3f%%); distinct IDs %d\n', y, height(T), sum(miss), ...
            100 * mean(miss), numel(unique(name(~miss))));
        if any(miss)
            pt = double(T.buoy_platform_type(miss));
            mo = month(datetime(double(T.buoy_time_unix(miss)), 'ConvertFrom', 'posixtime', 'TimeZone', 'UTC'));
            fprintf('    without ID by platform type: %s\n', mat2str([unique(pt), histc(pt, unique(pt))]'));
            fprintf('    without ID by month: %s\n', mat2str([unique(mo), histc(mo, unique(mo))]'));
        end
        g = [f '.new'];
        parquetwrite(g, T);
        R = parquetread(g);
        v = info.VariableNames;  bad = {};
        O = parquetread(f);
        if height(R) ~= height(O), error('%d: row count changed (%d vs %d)', y, height(R), height(O)); end
        for k = 1:numel(v)
            if ~isequaln(R.(v{k}), O.(v{k})), bad{end + 1} = v{k}; end %#ok<AGROW>
        end
        if ~isequal(string(R.buoy_id), name), bad{end + 1} = 'buoy_id'; end
        if ~isempty(bad)
            error('%d: columns differ after the round trip: %s (new file left as %s)', y, strjoin(bad, ', '), g);
        end
        movefile(f, fullfile(bak, sprintf('matchups_%d.parquet', y)));
        movefile(g, f);
        fprintf('    verified (%d original columns identical) and replaced; original in %s (%.1f min)\n', ...
            numel(v), bak, toc(t0) / 60);
    end
end
