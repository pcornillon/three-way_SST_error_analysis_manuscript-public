function R = replicate_table2(varargin)
% REPLICATE_TABLE2  Reproduce Table 2 (three-way error standard deviations).
%
%   Rebuilds every computed column of Table 2 (tab:three_way_summary) of the
%   manuscript from the matchup files, using the reusable three_way_sigma /
%   iterative_clip functions, and prints the result next to the values in the
%   paper so the MATLAB result can be checked against the student's Python
%   pipeline. Returns a struct R with the recovered sigma values.
%
%   Columns (sigma_AMSR-E, sigma_MODIS, sigma_buoy, all in deg C):
%     Iterative-3sigma All/Day/Night : ordinary-variance three-way on the
%           pre-clip table after a single global iterative-3sigma clip on A-M,
%           then (Day/Night) split on is_day.
%     Unclipped                      : ordinary-variance three-way on the full
%           pre-clip table (no clip).
%     MAD-based                      : robust (scaled-MAD) three-way on the full
%           pre-clip table.
%     Gentemann (L3)                 : literature values, not recomputed here.
%
%   A = AMSR-E (l2eqa_amsre_sst), M = cool-skin-corrected convolved MODIS
%   (conv_modis_sst_cs), B = buoy (buoy_sst).
%
%   R = REPLICATE_TABLE2('Generation','lonfix') runs on the natural-neighbour,
%   longitude-fixed matchups (D63); the paper values printed alongside stay the
%   v2 ones.
%
%   See also THREE_WAY_SIGMA, ITERATIVE_CLIP, BUILD_PRECLIP_MATCHUPS.

    p = inputParser;
    p.addParameter('Generation', 'v2', @(x) ischar(x) || isstring(x));
    p.parse(varargin{:});
    P = build_preclip_matchups('Generation', char(p.Results.Generation));   % v2: 2,959,813 rows

    A   = P.l2eqa_amsre_sst;
    M   = P.conv_modis_sst_cs;
    B   = P.buoy_sst;
    day = logical(P.is_day);

    % Global iterative-3sigma clip on the A-M residual (defines the post-clip set).
    [keep, nIter] = iterative_clip(A - M, 3);

    % --- Computed columns -------------------------------------------------
    [sAll,  oAll ] = three_way_sigma(A(keep),        M(keep),        B(keep));
    [sDay,  oDay ] = three_way_sigma(A(keep & day),  M(keep & day),  B(keep & day));
    [sNit,  oNit ] = three_way_sigma(A(keep & ~day), M(keep & ~day), B(keep & ~day));
    [sUnc,  oUnc ] = three_way_sigma(A, M, B, 'Estimator', 'std');
    [sMad,  oMad ] = three_way_sigma(A, M, B, 'Estimator', 'mad');

    % --- Manuscript reference values (Table 2) ----------------------------
    ref.head = 'Iter3sig-All  Iter3sig-Day  Iter3sig-Night   Unclipped     MAD       Gentemann';
    refN   = [2892670 1167000 1725000 2959813 2959813 178353];
    refA   = [0.374   0.407   0.349   0.471   0.363   0.28];
    refM   = [0.270   0.260   0.278   0.312   0.269   0.38];
    refB   = [0.243   0.249   0.236   0.235   0.169   0.20];

    gotA = [sAll.A sDay.A sNit.A sUnc.A sMad.A NaN];
    gotM = [sAll.M sDay.M sNit.M sUnc.M sMad.M NaN];
    gotB = [sAll.B sDay.B sNit.B sUnc.B sMad.B NaN];
    gotN = [oAll.N oDay.N oNit.N oUnc.N oMad.N NaN];

    cols = {'Iter3s-All','Iter3s-Day','Iter3s-Ngt','Unclipped','MAD-based','Gentemann'};

    fprintf('\nGlobal iterative-3sigma clip converged in %d iterations; kept %d of %d.\n', ...
            nIter, sum(keep), numel(keep));
    fprintf('\n=== Table 2 replication (MATLAB vs manuscript) ===\n');
    fprintf('%-11s | %-16s | %-16s | %-16s | %-12s\n', ...
            'Column', 'sigma_AMSR-E', 'sigma_MODIS', 'sigma_buoy', 'N');
    fprintf('%s\n', repmat('-', 1, 84));
    for j = 1:numel(cols)
        fprintf('%-11s | %6.3f (%5.3f)  | %6.3f (%5.3f)  | %6.3f (%5.3f)  | %8d (%8d)\n', ...
            cols{j}, gotA(j), refA(j), gotM(j), refM(j), gotB(j), refB(j), gotN(j), refN(j));
    end
    fprintf('%s\n', repmat('-', 1, 84));
    fprintf('(each cell: MATLAB (manuscript);  Gentemann column is literature, not recomputed)\n');

    R = struct('cols', {cols}, 'sigmaA', gotA, 'sigmaM', gotM, 'sigmaB', gotB, ...
               'N', gotN, 'nIter', nIter);
end
