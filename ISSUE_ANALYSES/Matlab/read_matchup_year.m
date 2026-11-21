function T = read_matchup_year(S, yr)
% READ_MATCHUP_YEAR  Read one per-year matchup parquet of a given generation.
%
%   T = READ_MATCHUP_YEAR(S, YR) reads matchups_YR.parquet from S.dataDir, where S
%   comes from MATCHUP_SOURCE, leaving out the columns in S.dropCols. Returns []
%   with a warning if the file is missing. If S.period is set ([y0 m0 y1 m1], D66),
%   only rows whose year and month fall inside it are returned, so every builder
%   and every count downstream starts from the study period.
%
%   See also MATCHUP_SOURCE.

    inFile = fullfile(S.dataDir, sprintf('matchups_%d.parquet', yr));
    if ~isfile(inFile)
        warning('read_matchup_year:missingFile', 'Skipping missing file: %s', inFile);
        T = [];
        return
    end
    if isempty(S.dropCols)
        T = parquetread(inFile);
    else
        info = parquetinfo(inFile);
        keep = setdiff(info.VariableNames, S.dropCols, 'stable');
        T = parquetread(inFile, 'SelectedVariableNames', keep);
    end
    if isfield(S, 'period') && ~isempty(S.period)
        ym = double(T.year) * 12 + double(T.month);
        T  = T(ym >= S.period(1)*12 + S.period(2) & ym <= S.period(3)*12 + S.period(4), :);
    end
end
