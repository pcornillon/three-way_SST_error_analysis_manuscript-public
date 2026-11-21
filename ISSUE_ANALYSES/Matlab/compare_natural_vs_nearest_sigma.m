function R = compare_natural_vs_nearest_sigma(yr, outMat)
% COMPARE_NATURAL_VS_NEAREST_SIGMA  Three-way sigmas from the old (nearest-
%   neighbour) and new (natural-neighbour) matchup parquets for one year.
%
%   R = COMPARE_NATURAL_VS_NEAREST_SIGMA(2002) reads
%       ~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_<yr>.parquet          (old)
%       /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_<yr>.parquet  (new)
%   applies the manuscript's Section 6.2 filter cascade to each independently,
%   and reports sigma_AMSR-E, sigma_MODIS, sigma_buoy for both.
%
%   The only intended difference between the two tables is the AMSR-E column:
%   the old file's l2eqa_amsre_sst is a NEAREST-neighbour regridding of the RSS
%   field, the new file's L2eqa_AMSR_E_SST is the NATURAL-neighbour regridding
%   (D56).  Every other cascade input is supposed to be carried through
%   unchanged, and this function checks that rather than assuming it.
%
%   Three sigma triplets are reported so the value change and the sampling
%   change can be told apart:
%     old   -- old file, its own surviving rows
%     new   -- new file, its own surviving rows
%     common-- both, restricted to rows that survive in BOTH files, so the row
%              set is identical and only the AMSR-E value differs
%
%   NOTE: the clip here is per-year.  The manuscript's headline 3-sigma clip is
%   computed over all ten years at once, so a single year's clip threshold is
%   not identical to the published one.  Both columns below use the same
%   per-year convention, which is what makes them comparable to each other.
%
%   See also THREE_WAY_SIGMA, FILTER_MATCHUPS.

    if nargin < 1 || isempty(yr), yr = 2002; end
    if nargin < 2 || isempty(outMat)
        outMat = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2', ...
                          'three-way-analysis', ...
                          sprintf('natural_vs_nearest_sigma_%d.mat', yr));
    end

    oldFile = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                       sprintf('matchups_%d.parquet', yr));
    newFile = fullfile('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural', ...
                       sprintf('matchups_%d.parquet', yr));

    shared = {'buoy_time_unix','buoy_sst','buoy_platform_type','l2eqa_row', ...
              'l2eqa_col','l2eqa_modis_3x3','l2eqa_conv_modis_sst', ...
              'l2eqa_amsre_wind_speed','l2eqa_local_hour'};

    fprintf('Reading %s\n', oldFile);
    O = parquetread(oldFile, 'SelectedVariableNames', [shared {'l2eqa_amsre_sst'}]);
    fprintf('Reading %s\n', newFile);
    N = parquetread(newFile, 'SelectedVariableNames', [shared {'L2eqa_AMSR_E_SST'}]);

    fprintf('\nrows: old %d, new %d\n', height(O), height(N));
    if height(O) ~= height(N)
        error('compare:rowCount','Row counts differ; rows cannot be paired.');
    end

    % ---- Verify the two tables are row-aligned and share every other input ----
    fprintf('\n--- alignment / carry-through check ---\n');
    ok = true;
    for v = {'buoy_time_unix','l2eqa_row','l2eqa_col','buoy_sst', ...
             'l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed','l2eqa_local_hour'}
        a = double(O.(v{1})); b = double(N.(v{1}));
        same = isequaln(a, b);
        d = max(abs(a - b), [], 'omitnan');
        if isempty(d), d = 0; end
        fprintf('  %-24s identical=%d  maxabsdiff=%.3g\n', v{1}, same, d);
        ok = ok && same;
    end
    same_pt = isequaln(O.buoy_platform_type, N.buoy_platform_type);
    fprintf('  %-24s identical=%d\n', 'buoy_platform_type', same_pt);
    ok = ok && same_pt;

    v3o = cellfun(@(x) ~any(isnan(x)), O.l2eqa_modis_3x3);
    v3n = cellfun(@(x) ~any(isnan(x)), N.l2eqa_modis_3x3);
    fprintf('  %-24s 3x3-valid masks identical=%d (old %d, new %d)\n', ...
            'l2eqa_modis_3x3', isequal(v3o, v3n), sum(v3o), sum(v3n));
    ok = ok && isequal(v3o, v3n);
    fprintf('  ALL SHARED INPUTS IDENTICAL: %d\n', ok);

    % ---- The AMSR-E columns themselves ----
    Aold = O.l2eqa_amsre_sst;
    Anew = N.L2eqa_AMSR_E_SST;
    both = ~isnan(Aold) & ~isnan(Anew);
    dA   = Anew(both) - Aold(both);
    fprintf('\n--- AMSR-E column: natural (new) vs nearest (old), all rows ---\n');
    fprintf('  non-NaN: old %d, new %d, both %d\n', sum(~isnan(Aold)), sum(~isnan(Anew)), sum(both));
    fprintf('  old non-NaN & new NaN: %d\n', sum(~isnan(Aold) & isnan(Anew)));
    fprintf('  new non-NaN & old NaN: %d\n', sum(isnan(Aold) & ~isnan(Anew)));
    fprintf('  new-old: mean %+.4f  median %+.4f  sd %.4f  max|d| %.3f degC\n', ...
            mean(dA), median(dA), std(dA), max(abs(dA)));
    fprintf('  identical values: %d of %d (%.2f%%)\n', sum(dA==0), numel(dA), 100*sum(dA==0)/numel(dA));

    % ---- Cascade, each file on its own ----
    [kOld, cOld] = cascade(O.buoy_platform_type, v3o, O.buoy_sst, Aold, ...
                           O.l2eqa_conv_modis_sst, O.l2eqa_amsre_wind_speed, ...
                           O.l2eqa_local_hour);
    [kNew, cNew] = cascade(N.buoy_platform_type, v3n, N.buoy_sst, Anew, ...
                           N.l2eqa_conv_modis_sst, N.l2eqa_amsre_wind_speed, ...
                           N.l2eqa_local_hour);

    fprintf('\n--- filter cascade, stages 1-4 (per year %d) ---\n', yr);
    fprintf('  %-12s %12s %12s\n', 'stage', 'old', 'new');
    st = {'raw','platform','3x3valid','missing','diurnal'};
    for k = 1:5
        fprintf('  %-12s %12d %12d\n', st{k}, cOld(k), cNew(k));
    end

    % Cool-skin correction (Donlon 2002), value correction not a row filter.
    WS   = O.l2eqa_amsre_wind_speed;
    dTcs = -0.14 - 0.30 .* exp(-WS ./ 3.7);
    Mcs  = O.l2eqa_conv_modis_sst - dTcs;   % identical in both files (checked above)
    B    = O.buoy_sst;

    R = struct('year', yr, 'sharedInputsIdentical', ok, ...
               'nRows', height(O), 'dA', struct('mean',mean(dA),'median',median(dA), ...
               'sd',std(dA),'maxabs',max(abs(dA)),'nBoth',sum(both)), ...
               'cascadeOld', cOld, 'cascadeNew', cNew);

    fprintf('\n--- three-way sigmas (degC) ---\n');
    fprintf('  %-34s %8s %8s %8s %12s\n', 'case', 'sigA', 'sigM', 'sigB', 'N');
    R.preclip_old = report('pre-clip   old (nearest)', Aold(kOld), Mcs(kOld), B(kOld), []);
    R.preclip_new = report('pre-clip   new (natural)', Anew(kNew), Mcs(kNew), B(kNew), []);
    R.clip_old    = report('iter-3sig  old (nearest)', Aold(kOld), Mcs(kOld), B(kOld), 3);
    R.clip_new    = report('iter-3sig  new (natural)', Anew(kNew), Mcs(kNew), B(kNew), 3);

    kC = kOld & kNew;
    fprintf('  --- common rows only (identical sampling, N = %d) ---\n', sum(kC));
    R.common_preclip_old = report('pre-clip   old (nearest), common', Aold(kC), Mcs(kC), B(kC), []);
    R.common_preclip_new = report('pre-clip   new (natural), common', Anew(kC), Mcs(kC), B(kC), []);
    R.common_clip_old    = report('iter-3sig  old (nearest), common', Aold(kC), Mcs(kC), B(kC), 3);
    R.common_clip_new    = report('iter-3sig  new (natural), common', Anew(kC), Mcs(kC), B(kC), 3);
    R.nCommon = sum(kC);
    R.nOldOnly = sum(kOld & ~kNew);
    R.nNewOnly = sum(kNew & ~kOld);
    fprintf('\n  post-cascade row sets: common %d, old-only %d, new-only %d\n', ...
            sum(kC), R.nOldOnly, R.nNewOnly);

    d = fileparts(outMat);
    if ~isfolder(d), mkdir(d); end
    save(outMat, '-struct', 'R');
    fprintf('\nSaved %s\n', outMat);
end

% -------------------------------------------------------------------------
function [keep, counts] = cascade(ptype, v3, B, A, Mraw, WS, hr)
% Stages 1-4 of the Section 6.2 cascade, as a single mask over the input rows.
    n0 = numel(B);
    s1 = ismember(ptype, [2 3]);
    s2 = s1 & v3;
    s3 = s2 & ~isnan(B) & ~isnan(A) & ~isnan(Mraw) & ~isnan(WS);
    dw = (hr >= 10 & hr <= 16) & (WS < 6);
    s4 = s3 & ~dw;
    keep   = s4;
    counts = [n0, sum(s1), sum(s2), sum(s3), sum(s4)];
end

% -------------------------------------------------------------------------
function s = report(label, A, M, B, clip)
    [sig, out] = three_way_sigma(A, M, B, 'Clip', clip);
    fprintf('  %-34s %8.4f %8.4f %8.4f %12d\n', label, sig.A, sig.M, sig.B, out.N);
    s = struct('label', label, 'sigA', sig.A, 'sigM', sig.M, 'sigB', sig.B, ...
               'N', out.N, 'VAM', out.V.VAM, 'VAB', out.V.VAB, 'VMB', out.V.VMB, ...
               'nIter', out.nIter);
end
