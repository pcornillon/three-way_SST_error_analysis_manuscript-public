function R = lost_rows_sigma_impact(yr)
% LOST_ROWS_SIGMA_IMPACT  What would fixing the AMSR-E coverage loss be worth?
%
%   Answers the question Peter put on 2026-09-12: does the longitude defect of
%   Task #33 change the SIGMAS, or only the number of matchups?
%
%   Two things could make a fix move the sigmas, and they are tested separately.
%
%   1. ROWS RESTORED.  The rows the natural-neighbour field drops still carry the
%      old nearest-neighbour AMSR-E value, so their error statistics can be
%      measured directly -- run the three-way on them with the OLD A and compare
%      against the rows that survive.  If the dropped rows are statistically
%      ordinary, restoring them changes N and not sigma.  The difference between
%      the old cascade's own sigma and the same cascade restricted to the rows
%      the new field keeps is the exact size of the whole effect, and a fix
%      recovers only the longitude-defect share of it.
%
%   2. VALUES ALREADY WRONG.  A query displaced onto the wrong longitude branch
%      could in principle land inside the convex hull somewhere else and return a
%      value interpolated from the wrong part of the orbit.  Those rows are kept,
%      not lost, so a fix would CHANGE them rather than add them.  They cannot be
%      identified without re-reading every orbit, but they can be bounded: such a
%      value would disagree with native_amsre_sst, which is a direct index and
%      cannot be displaced.  Dropping the rows with the largest |new - native|
%      and re-running is a sensitivity test on the whole concern.
%
%   See also COMPARE_NATURAL_VS_NEAREST_SIGMA, DIAGNOSE_LOST_AMSRE_CASES.

    if nargin < 1 || isempty(yr), yr = 2002; end
    oldF = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                    sprintf('matchups_%d.parquet', yr));
    newF = sprintf('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_%d.parquet', yr);

    O = parquetread(oldF, 'SelectedVariableNames', ...
        {'buoy_sst','buoy_platform_type','l2eqa_modis_3x3','l2eqa_conv_modis_sst', ...
         'l2eqa_amsre_wind_speed','l2eqa_local_hour','l2eqa_amsre_sst','native_amsre_sst'});
    N = parquetread(newF, 'SelectedVariableNames', {'L2eqa_AMSR_E_SST'});

    B    = O.buoy_sst;
    WS   = O.l2eqa_amsre_wind_speed;
    dTcs = -0.14 - 0.30 .* exp(-WS ./ 3.7);
    M    = O.l2eqa_conv_modis_sst - dTcs;
    Aold = O.l2eqa_amsre_sst;
    Anew = N.L2eqa_AMSR_E_SST;
    nat  = O.native_amsre_sst;

    v3 = cellfun(@(x) ~any(isnan(x)), O.l2eqa_modis_3x3);
    s1 = ismember(O.buoy_platform_type,[2 3]);
    dw = (O.l2eqa_local_hour >= 10 & O.l2eqa_local_hour <= 16) & (WS < 6);
    base = s1 & v3 & ~isnan(B) & ~isnan(M) & ~isnan(WS) & ~dw;

    kOld = base & ~isnan(Aold);
    kNew = base & ~isnan(Anew);
    kBoth= kOld & kNew;
    kLost= kOld & ~kNew;

    fprintf('\n=== 1. ARE THE DROPPED ROWS STATISTICALLY SPECIAL? (old A throughout) ===\n');
    fprintf('  post-cascade rows: old cascade %d, kept by new %d, dropped by new %d\n', ...
        sum(kOld), sum(kBoth), sum(kLost));
    fprintf('\n  %-46s %8s %8s %8s %10s\n','','sigA','sigM','sigB','N');
    a = rep('old cascade, all its rows',              Aold, M, B, kOld);
    b = rep('old cascade, rows the new field keeps',  Aold, M, B, kBoth);
    c = rep('old cascade, rows the new field drops',  Aold, M, B, kLost);
    fprintf('\n  effect of dropping ALL %d rows: sigA %+.4f, sigM %+.4f, sigB %+.4f degC\n', ...
        sum(kLost), b.sigA-a.sigA, b.sigM-a.sigM, b.sigB-a.sigB);
    fprintf('  that is the ceiling. A longitude fix recovers only the branch-mismatch\n');
    fprintf('  share of those rows -- about a quarter on the 50-row sample -- so the\n');
    fprintf('  sigma effect of the fix is roughly a quarter of the line above.\n');

    % how different are the dropped rows in the raw pairwise differences?
    fprintf('\n  raw pairwise sd on each set (degC), no inversion:\n');
    fprintf('  %-46s %10s %10s %10s\n','','A-M','A-B','M-B');
    prs('rows the new field keeps', Aold(kBoth), M(kBoth), B(kBoth));
    prs('rows the new field drops', Aold(kLost), M(kLost), B(kLost));

    R.restored = struct('all',a,'kept',b,'dropped',c, ...
        'dSigA',b.sigA-a.sigA,'dSigM',b.sigM-a.sigM,'dSigB',b.sigB-a.sigB, ...
        'nAll',sum(kOld),'nKept',sum(kBoth),'nDropped',sum(kLost));

    fprintf('\n=== 2. COULD SOME KEPT VALUES ALREADY BE WRONG? (new A) ===\n');
    dn = abs(Anew - nat);
    fprintf('  post-cascade rows with |new - native| > 0.5 / 1 / 2 / 3 degC: %d / %d / %d / %d of %d\n', ...
        sum(kNew & dn>0.5), sum(kNew & dn>1), sum(kNew & dn>2), sum(kNew & dn>3), sum(kNew));
    fprintf('\n  %-46s %8s %8s %8s %10s\n','','sigA','sigM','sigB','N');
    f0 = rep('new cascade, as is',                    Anew, M, B, kNew);
    f1 = rep('  excluding |new - native| > 1 degC',   Anew, M, B, kNew & ~(dn>1));
    f2 = rep('  excluding |new - native| > 0.5 degC', Anew, M, B, kNew & ~(dn>0.5));
    fprintf('\n  removing every row whose AMSR-E value is even mildly inconsistent with the\n');
    fprintf('  direct-index native value moves sigA by %+.4f degC.\n', f2.sigA-f0.sigA);
    R.suspect = struct('asis',f0,'ex1',f1,'ex05',f2);
end

function s = rep(label, A, M, B, keep)
    [sig, out] = three_way_sigma(A(keep), M(keep), B(keep), 'Clip', 3);
    fprintf('  %-46s %8.4f %8.4f %8.4f %10d\n', label, sig.A, sig.M, sig.B, out.N);
    s = struct('label',label,'sigA',sig.A,'sigM',sig.M,'sigB',sig.B,'N',out.N);
end

function prs(label, A, M, B)
    fprintf('  %-46s %10.4f %10.4f %10.4f\n', label, std(A-M), std(A-B), std(M-B));
end
