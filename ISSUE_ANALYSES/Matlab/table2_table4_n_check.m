function table2_table4_n_check
% TABLE2_TABLE4_N_CHECK  Task #38: why Table 2's N per region differs from Table 4's.
%
%   Table 2 (DEFINE_SIGMA_REGIONS) counts matchups only in "sampled" orbit-grid bins,
%   those with at least MinCount (10) matchups; Table 4 (REGION_SEASON_THREE_WAY)
%   assigns every matchup inside a region's mask, sparse bins included. This sums,
%   per region, the matchups in the region's mask that fall in bins below 10, from
%   the same annual caches Table 2 reads, and sets them beside Table 4 - Table 2.

    G = matchup_source('lonfix');
    L = load(fullfile(G.matDir, 'sigma_regions_c8_r64.mat'), 'R');  R = L.R;
    cnt = 0;
    for y = R(1).grid.years
        S = load(fullfile(G.matDir, sprintf('matchups_filtered_orbitpos_all_%d_c8_r64.mat', y)), 'S');
        cnt = cnt + S.S.count;
    end
    T4 = readtable(fullfile(G.matDir, 'region_season_three_way.csv'));
    fprintf('years %d-%d, MinCount %d\n', R(1).grid.years([1 end]), R(1).grid.minCount);
    fprintf('reg   Table2_N   Table4_N   T4-T2   in mask, bins<10   bins<10\n');
    for k = 1:6
        n4 = sum(T4.N(strcmp(string(T4.region), R(k).name)));
        sparse = R(k).mask & cnt < R(1).grid.minCount;
        fprintf('%-3s %10d %10d %7d %18d %9d\n', R(k).name, round(R(k).N), n4, ...
            n4 - round(R(k).N), sum(cnt(sparse)), nnz(sparse & cnt > 0));
    end
end
