function R = three_way_comparison_table(yr)
% THREE_WAY_COMPARISON_TABLE  Every three-way configuration run to date, side by side.
%
%   Six configurations, differing in which parquet the AMSR-E value comes from,
%   which MODIS field plays M, and -- in the last one -- whether AMSR-E is in the
%   triplet at all.  All six use the manuscript's Section 6.2 cascade and the
%   Donlon cool-skin correction on whichever MODIS value is in use.
%
%     1  old parquet   B, convolved MODIS, AMSR-E NEAREST-neighbour
%     2  new parquet   B, convolved MODIS, AMSR-E NATURAL-neighbour
%     3  new parquet   B, L2eqa MODIS (10 km, unconvolved), AMSR-E natural
%     4  new parquet   B, 1 km regridded_sst_center,        AMSR-E natural
%     5  new parquet   B, 1 km SST_In_center,               AMSR-E natural
%     6  new parquet   B, 1 km regridded_sst_center, CONVOLVED MODIS  -- no AMSR-E
%
%   Configuration 6 puts two MODIS-derived values in one triplet and therefore
%   BREAKS the uncorrelated-error assumption: the convolved value is built by
%   averaging and convolving the very 1 km pixels the other value is drawn from,
%   so their errors share a large common component.  It is reported because it
%   isolates the scale term, not because its sigmas mean what the others' do, and
%   the negative-variance flag is printed for it explicitly.
%
%   Each configuration is reported twice:
%     own rows    -- its own cascade, requiring its own three inputs non-NaN.
%                    This is what that analysis would report on its own.
%     common rows -- the intersection of all six, so the only thing that differs
%                    between rows is which fields are being compared.
%
%   Pairwise difference sds are MEASURED from the data rather than derived from
%   the sigma triplet, so the triple-collocation identity is a check rather than
%   an assumption.
%
%   The clip is per-year, so none of these is on the manuscript's ten-year
%   convention.
%
%   See also THREE_WAY_SIGMA, COMPARE_NATURAL_VS_NEAREST_SIGMA, THREE_WAY_1KM_MODIS.

    if nargin < 1 || isempty(yr), yr = 2002; end
    oldF = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                    sprintf('matchups_%d.parquet', yr));
    newF = sprintf('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_%d.parquet', yr);

    fprintf('Reading %s\n', newF);
    N = parquetread(newF, 'SelectedVariableNames', ...
        {'buoy_sst','buoy_platform_type','l2eqa_modis_3x3','l2eqa_modis_sst', ...
         'l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed','l2eqa_local_hour', ...
         'L2eqa_AMSR_E_SST','regridded_sst_center','regridded_dist_km', ...
         'SST_In_center','SST_In_dist_km'});
    fprintf('Reading %s\n', oldF);
    O = parquetread(oldF, 'SelectedVariableNames', {'l2eqa_amsre_sst'});

    B    = N.buoy_sst;
    WS   = N.l2eqa_amsre_wind_speed;
    dTcs = -0.14 - 0.30 .* exp(-WS ./ 3.7);          % Donlon 2002, skin -> bulk

    Anear = O.l2eqa_amsre_sst;                        % nearest-neighbour AMSR-E
    Anat  = N.L2eqa_AMSR_E_SST;                       % natural-neighbour AMSR-E
    Mconv = N.l2eqa_conv_modis_sst   - dTcs;          % ~50 km, AMSR-E footprint
    Ml2   = N.l2eqa_modis_sst        - dTcs;          % ~10 km L2eqa cell
    Mreg  = N.regridded_sst_center   - dTcs;          % 1 km, MR2019 regridded_sst
    Min   = N.SST_In_center          - dTcs;          % 1 km, SST_In, qual_sst<=1

    % --- Section 6.2 cascade, stages 1, 2 and 4 (stage 3 is per configuration) ---
    v3 = cellfun(@(x) ~any(isnan(x)), N.l2eqa_modis_3x3);
    dw = (N.l2eqa_local_hour >= 10 & N.l2eqa_local_hour <= 16) & (WS < 6);
    base = ismember(N.buoy_platform_type,[2 3]) & v3 & ~isnan(B) & ~isnan(WS) & ~dw;
    fprintf('\ncascade stages 1,2,4 leave %d rows\n', sum(base));

    % name1/name2/name3 are the three sources in the order sigma is reported
    cfg = { ...
      1, 'old', 'AMSR-E (nearest)',  Anear, 'convolved MODIS',  Mconv; ...
      2, 'new', 'AMSR-E (natural)',  Anat,  'convolved MODIS',  Mconv; ...
      3, 'new', 'AMSR-E (natural)',  Anat,  'L2eqa MODIS 10km', Ml2;   ...
      4, 'new', 'AMSR-E (natural)',  Anat,  '1km regridded',    Mreg;  ...
      5, 'new', 'AMSR-E (natural)',  Anat,  '1km SST_In',       Min;   ...
      6, 'new', 'convolved MODIS',   Mconv, '1km regridded',    Mreg };

    n = size(cfg,1);
    own = base & true(size(B));
    common = base;
    for k = 1:n
        common = common & ~isnan(cfg{k,4}) & ~isnan(cfg{k,6});
    end
    fprintf('intersection of all six configurations: %d rows\n', sum(common));

    R = struct('year', yr, 'nBase', sum(base), 'nCommon', sum(common));

    for pass = 1:2
        if pass == 1
            fprintf('\n======== OWN ROWS (each configuration''s own cascade) ========\n');
        else
            fprintf('\n======== COMMON ROWS (intersection of all six, n = %d) ========\n', sum(common));
        end
        fprintf('%-3s %-4s %-18s %-18s | %8s %8s %8s | %8s %8s %8s | %8s %s\n', ...
            '#','pq','source 1','source 2','sig1','sig2','sig_buoy', ...
            'sd 1-2','sd 1-B','sd 2-B','N','neg');
        for k = 1:n
            X = cfg{k,4}; Y = cfg{k,6};
            if pass == 1
                keep = base & ~isnan(X) & ~isnan(Y);
            else
                keep = common;
            end
            s = one(cfg{k,1}, cfg{k,2}, cfg{k,3}, cfg{k,5}, X, Y, B, keep);
            if pass == 1, R.own(k) = s; else, R.common(k) = s; end
        end
    end

    % identity check: derived vs measured pairwise sd, configuration 2
    s = R.common(2);
    fprintf('\nidentity check on configuration 2 (common rows):\n');
    fprintf('  sd(1-2) measured %.4f   from sigmas %.4f\n', s.sd12, hypot(s.sig1,s.sig2));
    fprintf('  sd(1-B) measured %.4f   from sigmas %.4f\n', s.sd1B, hypot(s.sig1,s.sigB));
    fprintf('  sd(2-B) measured %.4f   from sigmas %.4f\n', s.sd2B, hypot(s.sig2,s.sigB));
    fprintf('  (these agree only where the uncorrelated-error assumption holds)\n');

    % separation of the 1 km pixels on the common rows, for the write-up
    fprintf('\nbuoy-to-pixel separation on the common rows:\n');
    fprintf('  regridded_sst_center : median %.2f km, p90 %.2f, p99 %.2f\n', ...
        median(N.regridded_dist_km(common)), prctile(N.regridded_dist_km(common),90), ...
        prctile(N.regridded_dist_km(common),99));
    fprintf('  SST_In_center        : median %.2f km, p90 %.2f, p99 %.2f\n', ...
        median(N.SST_In_dist_km(common)), prctile(N.SST_In_dist_km(common),90), ...
        prctile(N.SST_In_dist_km(common),99));
    R.sepRegridded = prctile(N.regridded_dist_km(common),[50 90 99]);
    R.sepSSTIn     = prctile(N.SST_In_dist_km(common),[50 90 99]);
end

function s = one(num, pq, n1, n2, X, Y, B, keep)
    x = X(keep); y = Y(keep); b = B(keep);
    [sig, out] = three_way_sigma(x, y, b, 'Clip', 3);
    % recompute the retained rows so the measured sds use the same sample
    [kp, ~] = iterative_clip(x - y, 3);
    x = x(kp); y = y(kp); b = b(kp);
    s = struct('num',num,'parquet',pq,'src1',n1,'src2',n2, ...
        'sig1',sig.A,'sig2',sig.M,'sigB',sig.B,'N',out.N, ...
        'sd12',std(x-y),'sd1B',std(x-b),'sd2B',std(y-b), ...
        'negative',out.negative);
    fprintf('%-3d %-4s %-18s %-18s | %8.4f %8.4f %8.4f | %8.4f %8.4f %8.4f | %8d %s\n', ...
        num, pq, n1, n2, sig.A, sig.M, sig.B, s.sd12, s.sd1B, s.sd2B, out.N, ...
        tern(out.negative,'YES',''));
end

function t = tern(c,a,b), if c, t=a; else, t=b; end, end
