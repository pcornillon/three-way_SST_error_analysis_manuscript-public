function nearest_amsre_sidecars(varargin)
%NEAREST_AMSRE_SIDECARS  Nearest-neighbour AMSR-E SST for every row of the 'pcmask' matchup files.
%
%   NEAREST_AMSRE_SIDECARS() writes amsre_nearest_<yyyy>.parquet (columns row, the 1-based row of
%   the 'pcmask' source file, and L2eqa_AMSR_E_SST_nearest) to OutDir (default pcmask1c_derived).
%   The value is l2eqa_amsre_sst of matchups_v2 -- the RSS AMSR-E sample nearest the L2eqa cell
%   centre (D56) -- set to NaN where l2eqa_amsre_proximity_mask is not 1, exactly as
%   LONFIX_NATURAL_VS_NEAREST_SIGMA masks it for the "Nearest" column of Table 2.
%
%   The 'pcmask' files are matchups_v2 row for row, except that D88 trimmed them to July 2002 -
%   October 2011; the v2 rows are therefore restricted to that window and the alignment then
%   checked on buoy time, L2eqa row and column and orbit number, not assumed.
%   Task #74 (Peter, LOG.md P932): the tables must let a reader reproduce Table 2's Nearest column.

    p = inputParser;
    p.addParameter('OutDir', '');
    p.addParameter('Years', 2002:2011);
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source('pcmask1c');
    if isempty(o.OutDir), o.OutDir = S.outDir; end
    v2Dir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2');
    k = {'buoy_time_unix', 'l2eqa_row', 'l2eqa_col', 'orbit_number'};
    for y = o.Years
        L = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), ...
                        'SelectedVariableNames', [k {'l2eqa_amsre_proximity_mask'}]);
        V = parquetread(fullfile(v2Dir, sprintf('matchups_%d.parquet', y)), ...
                        'SelectedVariableNames', [k {'year', 'month', 'l2eqa_amsre_sst'}]);
        ym = double(V.year) * 12 + double(V.month);
        V = V(ym >= 2002 * 12 + 7 & ym <= 2011 * 12 + 10, :);
        ok = height(L) == height(V);
        for j = 1:numel(k), ok = ok && isequaln(double(L.(k{j})), double(V.(k{j}))); end
        if ~ok, error('%d: pcmask and v2 rows are not aligned (%d vs %d rows)', y, height(L), height(V)); end
        a = double(V.l2eqa_amsre_sst);
        a(double(L.l2eqa_amsre_proximity_mask) ~= 1) = NaN;
        W = table((1:height(L))', a, 'VariableNames', {'row', 'L2eqa_AMSR_E_SST_nearest'});
        parquetwrite(fullfile(o.OutDir, sprintf('amsre_nearest_%d.parquet', y)), W);
        fprintf('%d: %d rows aligned; nearest finite %d (unmasked %d)\n', y, height(L), nnz(isfinite(a)), ...
                nnz(isfinite(double(V.l2eqa_amsre_sst))));
    end
end
