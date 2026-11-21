function S = compare_native_vs_l2eqa_amsre(varargin)
%COMPARE_NATIVE_VS_L2EQA_AMSRE  Does regridding AMSR-E change its error statistics?
%
%   Task #22. The objection Peter expects a referee to raise is that the analysis does
%   not use raw {\amsre} values but {\amsre} interpolated onto the MODIS equal-area grid.
%   That was an argument until 2026-08-09, when the matchup parquet turned out to carry
%   BOTH fields: NATIVE_AMSRE_SST alongside L2EQA_AMSRE_SST. So it is now a measurement,
%   and no database needs rebuilding.
%
%   The test: recompute the pairwise spread against the buoys, and the full three-way
%   solution, using each AMSR-E field in turn on exactly the same matchups.
%
%       sd(A_native - B)   vs   sd(A_l2eqa - B)
%       sigma_A, sigma_M, sigma_buoy from each
%
%   WHAT A DIFFERENCE WOULD AND WOULD NOT MEAN. The two fields are not at the same
%   place. NATIVE_AMSRE_SST is the AMSR-E value at its own sample location
%   (NATIVE_ROW/NATIVE_COL); L2EQA_AMSRE_SST is interpolated to the L2eqa cell the buoy
%   matched into. So the l2eqa field is BETTER COLLOCATED with the buoy and possibly
%   SMOOTHED, and both effects push its spread down. A lower sd for the l2eqa field is
%   therefore ambiguous between the two.
%
%   The informative outcome is the other one. If sd(A_l2eqa - B) is NOT lower than
%   sd(A_native - B), neither smoothing nor a collocation gain is operating at a level
%   that matters, and the objection is answered outright. That asymmetry is the reason
%   this test is worth running even though it cannot cleanly separate the two effects.
%
%   ON THE INTERPOLATION ITSELF. Two different remappings exist in the MODIS_L2
%   repository and they are not equivalent:
%
%     Functions/General_Functions/regrid_AMSRE_to_L2eqa.m:128
%         griddata(..., 'natural') -- natural-neighbour (Sibson) interpolation, a
%         weighted mean over Voronoi neighbours. This one DOES average.
%     Main_Programs/convolve_MODIS/process_orbit.m, local remap_amsre_to_modis
%         2-D nearest neighbour via knnsearch. This one does NOT average at all; it
%         relabels the nearest AMSR-E sample onto the cell.
%
%   Which of the two produced the L2EQA_AMSRE_SST column is not determinable from the
%   manuscript repository, because the matchup table is built by an external Python
%   pipeline. This script sidesteps the question by measuring the outcome.
%
%   Even for the 'natural' case the averaging is far less damaging than it looks:
%   AMSR-E samples are spaced 10 km while the 6.9 GHz footprint is about 75 x 43 km, so
%   neighbouring samples share most of their footprint and their errors are strongly
%   correlated. Averaging correlated errors reduces variance much less than averaging
%   independent ones, and in the perfectly-correlated limit not at all.
%
%   Name/Value options:
%     'File'    <matchups_v2>/matchups_filtered.parquet   The headline post-clip set.
%     'Save'    true   Write the summary to 'OutDir' as a .mat.
%     'OutDir'  <Dropbox three-way-analysis>
%
%   Returns a struct with the two pairwise spreads, the two three-way solutions, and
%   the count of matchups on which both fields are finite.
%
%   Example:
%     S = compare_native_vs_l2eqa_amsre;
%
%   See also THREE_WAY_SIGMA, REGION_SEASON_THREE_WAY.

    defDir  = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');
    defFile = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2', ...
                       'matchups_filtered.parquet');

    p = inputParser;
    p.addParameter('File',   defFile, @ischar);
    p.addParameter('Save',   true,    @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir', defDir,  @ischar);
    p.parse(varargin{:});
    opt = p.Results;

    want = {'buoy_sst', 'native_amsre_sst', 'l2eqa_amsre_sst', 'conv_modis_sst_cs'};
    T = parquetread(opt.File, 'SelectedVariableNames', want);

    B  = T.buoy_sst;
    An = T.native_amsre_sst;
    Al = T.l2eqa_amsre_sst;
    M  = T.conv_modis_sst_cs;

    % Same matchups for both AMSR-E fields, or the comparison is not like-for-like.
    ok = isfinite(B) & isfinite(An) & isfinite(Al) & isfinite(M);
    B = B(ok); An = An(ok); Al = Al(ok); M = M(ok);
    n = numel(B);

    fprintf('\n=== Native vs L2eqa AMSR-E ===\n');
    fprintf('%s\n', opt.File);
    fprintf('%d matchups with both AMSR-E fields finite (of %d rows)\n\n', n, numel(ok));

    sdAnB = std(An - B);
    sdAlB = std(Al - B);
    sdMB  = std(M  - B);
    sdAnM = std(An - M);
    sdAlM = std(Al - M);

    fprintf('pairwise spreads [degC]\n');
    fprintf('  sd(A_native - buoy)  = %.4f\n', sdAnB);
    fprintf('  sd(A_l2eqa  - buoy)  = %.4f   (difference %+.4f)\n', sdAlB, sdAlB - sdAnB);
    fprintf('  sd(MODIS    - buoy)  = %.4f\n', sdMB);
    fprintf('  sd(A_native - MODIS) = %.4f\n', sdAnM);
    fprintf('  sd(A_l2eqa  - MODIS) = %.4f   (difference %+.4f)\n\n', sdAlM, sdAlM - sdAnM);

    % Three-way solution from each AMSR-E field, same MODIS and buoy throughout.
    [sAn, sMn, sBn] = three_way(An, M, B);
    [sAl, sMl, sBl] = three_way(Al, M, B);

    fprintf('three-way sigma [degC]        AMSR-E   MODIS    buoy\n');
    fprintf('  using native AMSR-E         %.4f   %.4f   %.4f\n', sAn, sMn, sBn);
    fprintf('  using L2eqa  AMSR-E         %.4f   %.4f   %.4f\n', sAl, sMl, sBl);
    fprintf('  difference (l2eqa - native) %+.4f  %+.4f  %+.4f\n\n', sAl-sAn, sMl-sMn, sBl-sBn);

    if sdAlB >= sdAnB
        fprintf(['READING: the L2eqa field is NOT less variable against the buoys than\n' ...
                 'the native field, so neither smoothing nor a collocation gain is\n' ...
                 'operating at a level that matters. The objection is answered.\n\n']);
    else
        fprintf(['READING: the L2eqa field is %.4f degC less variable against the buoys.\n' ...
                 'That is an upper bound on the smoothing effect, NOT a measurement of\n' ...
                 'it, because interpolating to the matchup cell also improves collocation\n' ...
                 'and both effects reduce the spread.\n\n'], sdAnB - sdAlB);
    end

    S = struct('n', n, 'file', opt.File, ...
               'sd_native_buoy', sdAnB, 'sd_l2eqa_buoy', sdAlB, 'sd_modis_buoy', sdMB, ...
               'sd_native_modis', sdAnM, 'sd_l2eqa_modis', sdAlM, ...
               'sigma_native', [sAn sMn sBn], 'sigma_l2eqa', [sAl sMl sBl]);

    if opt.Save
        if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
        f = fullfile(opt.OutDir, 'native_vs_l2eqa_amsre.mat');
        save(f, 'S');
        fprintf('Saved: %s\n\n', f);
    end
end

% ======================================================================
function [sA, sM, sB] = three_way(A, M, B)
% Equation (tc_solution) with no clipping -- the inputs are already the post-clip set.
    vAM = var(A - M);  vAB = var(A - B);  vMB = var(M - B);
    sA = sqrt(max(0.5 * (vAM + vAB - vMB), 0));
    sM = sqrt(max(0.5 * (vAM + vMB - vAB), 0));
    sB = sqrt(max(0.5 * (vAB + vMB - vAM), 0));
end
