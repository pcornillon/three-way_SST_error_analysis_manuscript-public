function odd_one_out_clip_margin()
% ODD_ONE_OUT_CLIP_MARGIN  Why the A-M iterative-3sigma clip removes 96.0% (not 100%) of the
%   AMSR-E-odd and 97.4% of the MODIS-odd matchups (Peter, LOG P604): compares the
%   classification threshold (3 scaled MADs about the median, pre-clip table) with the clip's
%   final bound (3 std about the mean) on A-M, headline pcmask matchups.
%
%   Used by: ISSUE_ANALYSES/odd_one_out_clip_margin/.  See also OUTLIER_ATTRIBUTION, ITERATIVE_CLIP.
    S = matchup_source('pcmask');
    T = read_matchup_table(S.derived('preclip'), {'buoy_sst','l2eqa_amsre_sst','conv_modis_sst_cs'});
    A = double(T.l2eqa_amsre_sst); M = double(T.conv_modis_sst_cs); B = double(T.buoy_sst);
    ok = isfinite(A)&isfinite(M)&isfinite(B); A=A(ok); M=M(ok); B=B(ok);
    rz = @(d) (d - median(d)) / (1.4826*median(abs(d - median(d))));
    zAM = rz(A-M); zAB = rz(A-B); zMB = rz(M-B); t = 3;
    oddA = abs(zAM)>t & abs(zAB)>t & abs(zMB)<=t;  oddM = abs(zAM)>t & abs(zMB)>t & abs(zAB)<=t;
    [keep, nIter] = iterative_clip(A - M, 3);
    d = A - M;  mu = mean(d(keep)); s = std(d(keep));
    dAM = d - median(d); smad = 1.4826*median(abs(dAM));
    fprintf('N preclip %d; clip keeps %d (%d iters)\n', numel(d), nnz(keep), nIter);
    fprintf('classification on A-M: median %.4f, scaled MAD %.4f -> |A-M - median| > %.4f\n', median(d), smad, 3*smad);
    fprintf('clip on A-M: final mean %.4f, std %.4f -> kept if |A-M - mean| <= %.4f (range %.4f..%.4f)\n', mu, s, 3*s, mu-3*s, mu+3*s);
    fprintf('classification band in A-M: outside %.4f..%.4f\n', median(d)-3*smad, median(d)+3*smad);
    for c = {oddA, 'AMSR-E odd'; oddM, 'MODIS odd'}'
        m = c{1}; k = m & keep;
        fprintf('%s: %d, removed %.1f%%, kept %d; kept |zAM| range %.2f..%.2f, max |zAM| of kept %.2f\n', c{2}, nnz(m), 100*nnz(m&~keep)/nnz(m), nnz(k), min(abs(zAM(k))), max(abs(zAM(k))), max(abs(zAM(k))));
    end
end
