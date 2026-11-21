function R = coolskin_sigma_effect(gen)
% COOLSKIN_SIGMA_EFFECT  Three-way sigmas with and without the cool-skin correction.
%
%   R = COOLSKIN_SIGMA_EFFECT() uses the headline matchups (MATCHUP_SOURCE('pcmask'),
%   pre-clip table = cascade stages 1-4) and solves the three-way system for convolved
%   MODIS taken two ways:
%     corrected   conv_modis_sst_cs = l2eqa_conv_modis_sst - dT_cs, Donlon 2002
%                 (the headline; Section 5.2, Eqs. coolskin/coolskin_apply)
%     uncorrected l2eqa_conv_modis_sst
%   in three configurations:
%     (a) corrected, iterative-3sigma clip on its own A - M   -- the headline
%     (b) uncorrected, iterative-3sigma clip on its own A - M
%     (c) uncorrected on the rows (a) keeps                    -- same rows
%   Also the mean of each satellite-minus-buoy difference, since the correction is
%   chiefly a mean shift that the three-way d-terms absorb.
%
%   Used by: ISSUE_ANALYSES/coolskin_effect/.
%   See also FILTER_MATCHUPS, THREE_WAY_SIGMA, ITERATIVE_CLIP.

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    S = matchup_source(gen);
    T = read_matchup_table(S.derived('preclip'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'l2eqa_conv_modis_sst', 'conv_modis_sst_cs', 'l2eqa_amsre_wind_speed'});
    A  = double(T.l2eqa_amsre_sst);  B = double(T.buoy_sst);
    Mu = double(T.l2eqa_conv_modis_sst);  Mc = double(T.conv_modis_sst_cs);
    dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
    fprintf('Generation %s, pre-clip rows %d; max |stored M_cs - recomputed| %.2g degC\n', ...
            gen, height(T), max(abs(Mc - (Mu - dT))));
    fprintf('Correction -dT_cs: mean %+.4f  SD %.4f  min %+.4f  max %+.4f degC\n', ...
            mean(-dT), std(dT), min(-dT), max(-dT));

    [kc, ic] = iterative_clip(A - Mc, 3);
    [ku, iu] = iterative_clip(A - Mu, 3);
    cfg = {'(a) corrected, own clip',   kc, Mc, ic;
           '(b) uncorrected, own clip', ku, Mu, iu;
           '(c) uncorrected, rows of (a)', kc, Mu, NaN};
    fprintf('\n%-30s %9s %5s | %7s %7s %7s | %8s %8s\n', 'configuration', 'N', 'iter', ...
            'sigA', 'sigM', 'sigB', 'mean M-B', 'mean A-M');
    for i = 1:size(cfg, 1)
        k = cfg{i,2};  M = cfg{i,3};
        s = three_way_sigma(A(k), M(k), B(k));
        R.(char('a' + i - 1)) = struct('label', cfg{i,1}, 'N', nnz(k), 'nIter', cfg{i,4}, ...
            'sigA', s.A, 'sigM', s.M, 'sigB', s.B, ...
            'meanMB', mean(M(k) - B(k)), 'meanAM', mean(A(k) - M(k)));
        fprintf('%-30s %9d %5g | %7.4f %7.4f %7.4f | %+8.4f %+8.4f\n', cfg{i,1}, nnz(k), ...
                cfg{i,4}, s.A, s.M, s.B, mean(M(k) - B(k)), mean(A(k) - M(k)));
    end
    fprintf('Rows in (a) not (b): %d; in (b) not (a): %d\n', nnz(kc & ~ku), nnz(ku & ~kc));
    R.gen = gen;
end
