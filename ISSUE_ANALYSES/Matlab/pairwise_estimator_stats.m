function R = pairwise_estimator_stats
% PAIRWISE_ESTIMATOR_STATS  Shape statistics of the three pairwise difference
% distributions, on the same table, for the estimators of Table 3.
%
%   The Robustness-across-estimators paragraph of Section 7.1 argued about the
%   *recovered* sigma values, which are derived residuals of Equation (8). This
%   script measures the quantities the estimators are actually applied to: the
%   three pairwise differences A-M, A-B and M-B. For each pair it reports N,
%   mean, ordinary SD, scaled MAD (1.4826*MAD), the MAD/SD ratio, skewness and
%   excess kurtosis, on the pre-clip table and again on the post-clip table.
%
%   Two things this settles that Table 3 alone cannot (D42):
%
%     1. Whether the non-Gaussianity is concentrated in the two buoy-containing
%        pairs. Back-solving Table 3 suggested it was, but that comparison mixed
%        pre-clip MAD with post-clip variance. Here both are on one table.
%
%     2. Whether the unclipped -> MAD change is close to a uniform rescaling of
%        all three pairwise scales. If it is, Equation (8) amplifies nothing and
%        the "small residual" explanation for the buoy does not apply.
%
%   A = AMSR-E (l2eqa_amsre_sst), M = cool-skin-corrected convolved MODIS
%   (conv_modis_sst_cs), B = buoy (buoy_sst) -- the convention of
%   REPLICATE_TABLE2.
%
%   Returns struct R and caches it to the Dropbox analysis folder.
%
%   See also THREE_WAY_SIGMA, ITERATIVE_CLIP, REPLICATE_TABLE2.

    P = build_preclip_matchups();

    A = P.l2eqa_amsre_sst;
    M = P.conv_modis_sst_cs;
    B = P.buoy_sst;

    ok = isfinite(A) & isfinite(M) & isfinite(B);
    A = A(ok);  M = M(ok);  B = B(ok);
    fprintf('pre-clip table: %d rows, %d finite triples\n', numel(ok), sum(ok));

    % the iterative-3sigma clip is defined on A-M alone (Equation 11)
    keep = iterative_clip(A - M, 3);
    fprintf('post-clip     : %d triples (%.2f%% removed)\n', ...
            sum(keep), 100*(1 - sum(keep)/numel(keep)));

    R.preclip  = pair_block(A,       M,       B);
    R.postclip = pair_block(A(keep), M(keep), B(keep));

    show('PRE-CLIP  table', R.preclip);
    show('POST-CLIP table', R.postclip);

    % --- the two questions, answered from the pre-clip block only -----------
    p = R.preclip;
    fprintf('\nMAD/SD on the SAME (pre-clip) table:\n');
    fprintf('   A-M %.4f   A-B %.4f   M-B %.4f\n', ...
            p.AM.madsd, p.AB.madsd, p.MB.madsd);
    f = mean([p.AM.madsd p.AB.madsd p.MB.madsd]);
    fprintf('   mean ratio %.4f; a uniform rescale by that factor would move\n', f);
    fprintf('   every recovered sigma by %+.1f%% and nothing else.\n', 100*(f-1));

    R.note = ['MAD/SD computed on one table; the Table 3 comparison mixes ' ...
              'pre-clip MAD with post-clip variance.'];

    out = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis');
    if ~isfolder(out), mkdir(out); end
    save(fullfile(out,'pairwise_estimator_stats.mat'), '-struct', 'R');
    fprintf('\nsaved to %s\n', fullfile(out,'pairwise_estimator_stats.mat'));
end

% ---------------------------------------------------------------------------
function S = pair_block(A, M, B)
    S.AM = shape(A - M);
    S.AB = shape(A - B);
    S.MB = shape(M - B);
    S.N  = numel(A);
    % three-way solution under each estimator, from these pairwise scales
    S.sigma_sd  = solve3(S.AM.sd^2,    S.AB.sd^2,    S.MB.sd^2);
    S.sigma_mad = solve3(S.AM.smad^2,  S.AB.smad^2,  S.MB.smad^2);
end

function s = shape(d)
    d       = d(isfinite(d));
    s.n     = numel(d);
    s.mean  = mean(d);
    s.sd    = std(d);
    s.smad  = 1.4826 * median(abs(d - median(d)));
    s.madsd = s.smad / s.sd;
    s.skew  = skewness(d);
    s.exkurt= kurtosis(d) - 3;          % excess, so Gaussian is 0
end

function v = solve3(VAM, VAB, VMB)
    v2 = 0.5 * [VAM + VAB - VMB, VAM + VMB - VAB, VAB + VMB - VAM];
    v  = sqrt(max(v2, NaN));            % NaN rather than a complex sigma
end

function show(label, S)
    fprintf('\n%s   (N = %d)\n', label, S.N);
    fprintf('  pair    mean       SD    1.4826MAD   MAD/SD    skew   ex.kurt\n');
    for p = ["AM" "AB" "MB"]
        s = S.(p);
        fprintf('  %s   %7.4f  %7.4f  %9.4f  %7.4f  %6.2f  %8.2f\n', ...
                p, s.mean, s.sd, s.smad, s.madsd, s.skew, s.exkurt);
    end
    fprintf('  three-way sigma  [A M B]:  SD  %.3f %.3f %.3f   MAD %.3f %.3f %.3f\n', ...
            S.sigma_sd, S.sigma_mad);
end
