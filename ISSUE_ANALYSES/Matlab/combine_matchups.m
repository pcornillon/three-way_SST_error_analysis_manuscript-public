function combine_matchups
% COMBINE_MATCHUPS  Build a single parquet file of valid three-way matchups.
%
%   Reads the per-year matchup files
%       ~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_yyyy.parquet
%   for yyyy = 2002 ... 2011, keeps only the rows for which all three SST
%   sources are present (buoy_sst, l2eqa_amsre_sst and l2eqa_conv_modis_sst
%   are all non-NaN), and concatenates the surviving rows -- carrying every
%   column of the original tables -- into a single output file
%       ~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_combined.parquet
%
%   Rows that are dropped are those where at least one of the three SST
%   sources is NaN; those matchups cannot enter the three-way analysis and
%   are of no interest here.
%
%   Usage:
%       combine_matchups          % run from anywhere; paths are absolute
%
%   Author: generated for P. Cornillon, three-way SST error-analysis project.

    dataDir  = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2');
    outFile  = fullfile(dataDir, 'matchups_combined.parquet');
    years    = 2002:2011;

    % The three SST fields that must all be present (non-NaN) for a matchup
    % to be retained.
    keyVars  = {'buoy_sst', 'l2eqa_amsre_sst', 'l2eqa_conv_modis_sst'};

    parts    = cell(1, numel(years));   % filtered table for each year
    totalIn  = 0;
    totalOut = 0;

    for k = 1:numel(years)
        yr    = years(k);
        inFile = fullfile(dataDir, sprintf('matchups_%d.parquet', yr));

        if ~isfile(inFile)
            warning('combine_matchups:missingFile', ...
                    'File not found, skipping: %s', inFile);
            continue
        end

        T = parquetread(inFile);
        nIn = height(T);

        % Confirm the key columns exist before filtering.
        missing = keyVars(~ismember(keyVars, T.Properties.VariableNames));
        if ~isempty(missing)
            error('combine_matchups:missingColumn', ...
                  'File %s is missing column(s): %s', ...
                  inFile, strjoin(missing, ', '));
        end

        % Keep rows where all three SST sources are non-NaN.
        keep = ~isnan(T.buoy_sst) ...
             & ~isnan(T.l2eqa_amsre_sst) ...
             & ~isnan(T.l2eqa_conv_modis_sst);

        parts{k} = T(keep, :);

        nOut     = sum(keep);
        totalIn  = totalIn  + nIn;
        totalOut = totalOut + nOut;

        fprintf('%d: %10d rows read, %10d valid triples kept (%.2f%%)\n', ...
                yr, nIn, nOut, 100 * nOut / max(nIn, 1));

        clear T   % release the full-year table before reading the next year
    end

    % Drop years that were skipped/empty, then stack all surviving rows.
    parts = parts(~cellfun(@isempty, parts));
    if isempty(parts)
        error('combine_matchups:noData', 'No valid matchups found in any year.');
    end
    Combined = vertcat(parts{:});

    fprintf('----\n');
    fprintf('TOTAL: %d rows read across %d years, %d valid triples kept (%.2f%%)\n', ...
            totalIn, numel(years), totalOut, 100 * totalOut / max(totalIn, 1));
    fprintf('Writing %d rows x %d columns to:\n  %s\n', ...
            height(Combined), width(Combined), outFile);

    parquetwrite(outFile, Combined);

    fprintf('Done.\n');
end
