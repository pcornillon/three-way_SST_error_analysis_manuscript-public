function check_cascade_reorder(backupDir)
% CHECK_CASCADE_REORDER  Rebuild pcmask1 with the D86 cascade order and compare with the old build.
%
%   CHECK_CASCADE_REORDER(backupDir) runs FILTER_MATCHUPS and BUILD_PRECLIP_MATCHUPS ('pcmask1',
%   rebuilt) under the reordered cascade (platform -> missing SST -> missing wind -> 3x3 ->
%   diurnal warming), then compares the new filtered and preclip tables with the copies made
%   before the change (matchups_filtered_pcmask1.parquet and matchups_preclip_pcmask1.parquet in
%   backupDir): row counts, identity of every row (orbit, L2eqa row/col, buoy time) in the same
%   order, and the three-way sigma (all, day and night by is_day) on both. Task #64, 2026-11-05.

    filter_matchups('Generation', 'pcmask1');
    build_preclip_matchups('Generation', 'pcmask1', 'Rebuild', true);
    S = matchup_source('pcmask1');
    pairs = {'filtered', 'preclip'};
    for k = 1:2
        newT = alias_amsre_column(parquetread(S.derived(pairs{k})));
        oldT = alias_amsre_column(parquetread(fullfile(backupDir, ...
                   sprintf('matchups_%s_pcmask1.parquet', pairs{k}))));
        fprintf('\n=== %s: old %d rows, new %d rows ===\n', pairs{k}, height(oldT), height(newT));
        same = height(oldT) == height(newT);
        if same
            cols = intersect(oldT.Properties.VariableNames, newT.Properties.VariableNames);
            nDiff = 0;
            for c = 1:numel(cols)
                a = oldT.(cols{c}); b = newT.(cols{c});
                if ~isequaln(a, b), nDiff = nDiff + 1; fprintf('  column differs: %s\n', cols{c}); end
            end
            fprintf('  %d of %d common columns identical, in the same row order\n', ...
                    numel(cols) - nDiff, numel(cols));
            only = setxor(oldT.Properties.VariableNames, newT.Properties.VariableNames);
            if ~isempty(only), fprintf('  columns in one table only: %s\n', strjoin(only, ', ')); end
        end
        for v = {oldT, newT; 'old', 'new'}
            T = v{1}; tag = v{2};
            day = logical(T.is_day);
            for g = {true(height(T),1), day, ~day; 'all', 'day', 'night'}
                r = g{1};
                s = three_way_sigma(T.l2eqa_amsre_sst(r), T.conv_modis_sst_cs(r), T.buoy_sst(r));
                fprintf('  %s %-5s N=%7d  sigma A/M/B = %.4f / %.4f / %.4f\n', tag, g{2}, sum(r), s.A, s.M, s.B);
            end
        end
    end
end
