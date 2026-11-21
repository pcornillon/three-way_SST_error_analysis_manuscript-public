function R = pooled_natural_vs_nearest_sigma(years, outMat)
% POOLED_NATURAL_VS_NEAREST_SIGMA  Three-way sigmas from the old (nearest-
%   neighbour) and new (natural-neighbour) matchup parquets, pooled over years
%   with a SINGLE iterative-3sigma clip over the whole pooled sample.
%
%   R = POOLED_NATURAL_VS_NEAREST_SIGMA() pools 2002:2011.
%   R = POOLED_NATURAL_VS_NEAREST_SIGMA(years) pools the years given.
%
%   This is the companion to COMPARE_NATURAL_VS_NEAREST_SIGMA, which clips each
%   year separately.  The per-year clip is NOT the manuscript's convention: the
%   published iterative-3sigma clip is computed once over the whole record, so
%   only the numbers from this function are directly comparable to the published
%   sigmas.  Everything else -- the Section 6.2 cascade, the cool-skin
%   correction, the three sigma triplets -- is identical to that function, and
%   the CASCADE subfunction below is a deliberate copy of its counterpart there.
%   If one changes, change both.
%
%   Memory: the pooled clip does not need the pooled table.  Each year is read,
%   reduced to its surviving rows, and only those rows are retained; the
%   l2eqa_modis_3x3 cell column -- which dominates the footprint -- is collapsed
%   to a per-year logical valid-mask and discarded before the next year is read.
%   Peak memory is therefore one year's columns, not ten.
%
%   Three sigma triplets are reported, as in the per-year function:
%     old    -- old file, its own surviving rows
%     new    -- new file, its own surviving rows
%     common -- both, restricted to rows surviving in BOTH files, so the row set
%               is identical and only the AMSR-E value differs
%
%   See also COMPARE_NATURAL_VS_NEAREST_SIGMA, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(years), years = 2002:2011; end
    if nargin < 2 || isempty(outMat)
        outMat = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2', ...
                          'three-way-analysis', ...
                          'natural_vs_nearest_sigma_pooled.mat');
    end

    shared = {'buoy_time_unix','buoy_sst','buoy_platform_type','l2eqa_row', ...
              'l2eqa_col','l2eqa_modis_3x3','l2eqa_conv_modis_sst', ...
              'l2eqa_amsre_wind_speed','l2eqa_local_hour'};

    ny = numel(years);
    [Ao, Mo, Bo]     = deal(cell(ny,1));   % old file, own surviving rows
    [An, Mn, Bn]     = deal(cell(ny,1));   % new file, own surviving rows
    [Ac_o, Ac_n, Mc, Bc] = deal(cell(ny,1)); % common rows
    cOldAll = zeros(ny,5); cNewAll = zeros(ny,5);
    nRows = zeros(ny,1); allShared = true(ny,1);
    nCommon = zeros(ny,1); nOldOnly = zeros(ny,1); nNewOnly = zeros(ny,1);

    for i = 1:ny
        yr = years(i);
        oldFile = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                           sprintf('matchups_%d.parquet', yr));
        newFile = fullfile('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural', ...
                           sprintf('matchups_%d.parquet', yr));
        fprintf('\n--- %d ---\n', yr);
        O = parquetread(oldFile, 'SelectedVariableNames', [shared {'l2eqa_amsre_sst'}]);
        N = parquetread(newFile, 'SelectedVariableNames', [shared {'L2eqa_AMSR_E_SST'}]);
        nRows(i) = height(O);
        if height(O) ~= height(N)
            error('pooled:rowCount','%d: row counts differ; rows cannot be paired.', yr);
        end

        % Shared-input carry-through, same checks as the per-year function.
        ok = true;
        for v = {'buoy_time_unix','l2eqa_row','l2eqa_col','buoy_sst', ...
                 'l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed','l2eqa_local_hour'}
            ok = ok && isequaln(double(O.(v{1})), double(N.(v{1})));
        end
        ok = ok && isequaln(O.buoy_platform_type, N.buoy_platform_type);

        % Collapse the 3x3 cell column to a logical mask, then drop it.
        v3o = cellfun(@(x) ~any(isnan(x)), O.l2eqa_modis_3x3);
        v3n = cellfun(@(x) ~any(isnan(x)), N.l2eqa_modis_3x3);
        O.l2eqa_modis_3x3 = []; N.l2eqa_modis_3x3 = [];
        ok = ok && isequal(v3o, v3n);
        allShared(i) = ok;
        fprintf('  rows %d, shared inputs identical = %d\n', nRows(i), ok);

        Aold = O.l2eqa_amsre_sst;  Anew = N.L2eqa_AMSR_E_SST;

        [kOld, cOld] = cascade(O.buoy_platform_type, v3o, O.buoy_sst, Aold, ...
                               O.l2eqa_conv_modis_sst, O.l2eqa_amsre_wind_speed, ...
                               O.l2eqa_local_hour);
        [kNew, cNew] = cascade(N.buoy_platform_type, v3n, N.buoy_sst, Anew, ...
                               N.l2eqa_conv_modis_sst, N.l2eqa_amsre_wind_speed, ...
                               N.l2eqa_local_hour);
        cOldAll(i,:) = cOld; cNewAll(i,:) = cNew;

        % Cool-skin correction (Donlon 2002); a value correction, not a filter.
        WS   = O.l2eqa_amsre_wind_speed;
        dTcs = -0.14 - 0.30 .* exp(-WS ./ 3.7);
        Mcs  = O.l2eqa_conv_modis_sst - dTcs;
        B    = O.buoy_sst;

        Ao{i} = Aold(kOld); Mo{i} = Mcs(kOld); Bo{i} = B(kOld);
        An{i} = Anew(kNew); Mn{i} = Mcs(kNew); Bn{i} = B(kNew);

        kC = kOld & kNew;
        Ac_o{i} = Aold(kC); Ac_n{i} = Anew(kC); Mc{i} = Mcs(kC); Bc{i} = B(kC);
        nCommon(i) = sum(kC);
        nOldOnly(i) = sum(kOld & ~kNew);
        nNewOnly(i) = sum(kNew & ~kOld);
        fprintf('  post-cascade: old %d, new %d, common %d (old-only %d, new-only %d)\n', ...
                sum(kOld), sum(kNew), nCommon(i), nOldOnly(i), nNewOnly(i));

        clear O N Aold Anew Mcs B WS dTcs v3o v3n kOld kNew kC
    end

    Ao = vertcat(Ao{:}); Mo = vertcat(Mo{:}); Bo = vertcat(Bo{:});
    An = vertcat(An{:}); Mn = vertcat(Mn{:}); Bn = vertcat(Bn{:});
    Ac_o = vertcat(Ac_o{:}); Ac_n = vertcat(Ac_n{:});
    Mc = vertcat(Mc{:}); Bc = vertcat(Bc{:});

    fprintf('\n=== POOLED over %d-%d ===\n', min(years), max(years));
    fprintf('  total input rows        %d\n', sum(nRows));
    fprintf('  post-cascade  old %d, new %d, common %d\n', ...
            numel(Ao), numel(An), numel(Ac_o));
    fprintf('  all years shared-inputs identical: %d\n', all(allShared));

    fprintf('\n--- pooled three-way sigmas (degC), single %d-year clip ---\n', numel(years));
    fprintf('  %-40s %8s %8s %8s %12s %6s\n', 'case','sigA','sigM','sigB','N','iters');
    R = struct('years', years, 'nRowsPerYear', nRows, ...
               'allSharedIdentical', all(allShared), ...
               'cascadeOld', cOldAll, 'cascadeNew', cNewAll, ...
               'nCommonPerYear', nCommon, 'nOldOnlyPerYear', nOldOnly, ...
               'nNewOnlyPerYear', nNewOnly);
    R.preclip_old = report('pre-clip   old (nearest)', Ao, Mo, Bo, []);
    R.preclip_new = report('pre-clip   new (natural)', An, Mn, Bn, []);
    R.clip_old    = report('iter-3sig  old (nearest)', Ao, Mo, Bo, 3);
    R.clip_new    = report('iter-3sig  new (natural)', An, Mn, Bn, 3);
    fprintf('  --- common rows only (identical sampling, N = %d) ---\n', numel(Ac_o));
    R.common_preclip_old = report('pre-clip   old (nearest), common', Ac_o, Mc, Bc, []);
    R.common_preclip_new = report('pre-clip   new (natural), common', Ac_n, Mc, Bc, []);
    R.common_clip_old    = report('iter-3sig  old (nearest), common', Ac_o, Mc, Bc, 3);
    R.common_clip_new    = report('iter-3sig  new (natural), common', Ac_n, Mc, Bc, 3);
    R.nPooledOld = numel(Ao); R.nPooledNew = numel(An); R.nPooledCommon = numel(Ac_o);

    % The AMSR-E change over the pooled common rows.
    dA = Ac_n - Ac_o; g = ~isnan(dA);
    R.dA = struct('mean', mean(dA(g)), 'median', median(dA(g)), 'sd', std(dA(g)), ...
                  'maxabs', max(abs(dA(g))), 'n', sum(g));
    fprintf('\n--- AMSR-E natural-nearest over pooled common rows ---\n');
    fprintf('  n %d, mean %+.4f, median %+.4f, sd %.4f, max|d| %.3f degC\n', ...
            R.dA.n, R.dA.mean, R.dA.median, R.dA.sd, R.dA.maxabs);

    d = fileparts(outMat);
    if ~isfolder(d), mkdir(d); end
    save(outMat, '-struct', 'R');
    fprintf('\nSaved %s\n', outMat);
end

% -------------------------------------------------------------------------
function [keep, counts] = cascade(ptype, v3, B, A, Mraw, WS, hr)
% Stages 1-4 of the Section 6.2 cascade.  Copied verbatim from
% COMPARE_NATURAL_VS_NEAREST_SIGMA so the two functions cannot drift apart
% silently; keep them in sync.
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
    fprintf('  %-40s %8.4f %8.4f %8.4f %12d %6d\n', label, sig.A, sig.M, sig.B, ...
            out.N, out.nIter);
    s = struct('label', label, 'sigA', sig.A, 'sigM', sig.M, 'sigB', sig.B, ...
               'N', out.N, 'VAM', out.V.VAM, 'VAB', out.V.VAB, 'VMB', out.V.VMB, ...
               'nIter', out.nIter);
end
