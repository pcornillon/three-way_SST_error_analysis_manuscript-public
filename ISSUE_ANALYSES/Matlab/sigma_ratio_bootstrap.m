function R = sigma_ratio_bootstrap(varargin)
% SIGMA_RATIO_BOOTSTRAP  Sampling uncertainty on the unclipped/clipped sigma ratios.
%
%   R = SIGMA_RATIO_BOOTSTRAP() answers the question "is the ratio of the
%   Unclipped column of Table 3 to the Iterative-3sigma column significantly
%   different from 1?" for each of the three sources. The point ratios are
%   AMSR-E 0.471/0.374 = 1.259, MODIS 0.312/0.270 = 1.156, buoy 0.235/0.243 =
%   0.967.
%
%   Two things are computed, and they answer different questions:
%
%     1. SAMPLING UNCERTAINTY. A bootstrap over the pre-clip table. Each
%        replicate recomputes BOTH sigmas -- unclipped, and after a fresh
%        iterative-3sigma clip on A-M -- on the same resample, so the strong
%        correlation between numerator and denominator (the clipped set is a
%        subset of the unclipped one) is carried correctly into the ratio.
%
%        Two resampling schemes are run. 'iid' resamples individual triples,
%        which assumes matchups are independent; they are not, since matchups
%        from one orbit share a retrieval scene and an atmospheric state.
%        'orbit' resamples whole orbits with replacement (a cluster bootstrap)
%        and is the honest interval. The iid interval is reported only to show
%        how much the independence assumption understates the width.
%
%     2. WHAT THE RATIO WOULD BE IF NOTHING WERE WRONG. Clipping on A-M
%        truncates the joint distribution of all three sources, so every
%        recovered sigma falls a little even when the three errors are
%        independent and exactly Gaussian. A Monte-Carlo of that null -- three
%        independent Gaussians with the Table 3 headline sigmas, same N, same
%        clip -- gives the ratio expected from the clip geometry alone. The
%        measured ratio is surprising only insofar as it exceeds this.
%
%   Name/value arguments:
%     'NBoot'   number of bootstrap replicates          (default 200)
%     'NNull'   number of Monte-Carlo null replicates   (default 200)
%     'Seed'    RNG seed                                (default 20260829)
%
%     'Generation'  matchup generation, 'v2' or 'lonfix' (default 'v2', Task #38)
%
%   See also THREE_WAY_SIGMA, ITERATIVE_CLIP, PAIRWISE_ESTIMATOR_STATS.

    p = inputParser;
    p.addParameter('NBoot', 200, @isscalar);
    p.addParameter('NNull', 200, @isscalar);
    p.addParameter('Seed', 20260829, @isscalar);
    p.addParameter('Generation', 'v2', @(s) ischar(s) || isstring(s));   % Task #38
    p.parse(varargin{:});
    nBoot = p.Results.NBoot;
    nNull = p.Results.NNull;

    rng(p.Results.Seed, 'twister');

    P = build_preclip_matchups('Generation', p.Results.Generation);
    A = P.l2eqa_amsre_sst;
    M = P.conv_modis_sst_cs;
    B = P.buoy_sst;
    orb = double(P.orbit_number);
    ok = isfinite(A) & isfinite(M) & isfinite(B) & isfinite(orb);
    A = A(ok); M = M(ok); B = B(ok); orb = orb(ok);
    N = numel(A);
    fprintf('sigma_ratio_bootstrap: %d finite triples, %d distinct orbits\n', ...
            N, numel(unique(orb)));

    % ---- point estimate -----------------------------------------------------
    R.point = ratio_once(A, M, B);
    fprintf('\npoint estimates\n');
    fprintf('  unclipped sigma  A %.4f  M %.4f  B %.4f\n', R.point.sig_unc);
    fprintf('  clipped   sigma  A %.4f  M %.4f  B %.4f\n', R.point.sig_clp);
    fprintf('  ratio unc/clip   A %.4f  M %.4f  B %.4f\n', R.point.ratio);

    % ---- 1a. iid bootstrap --------------------------------------------------
    fprintf('\niid bootstrap (%d replicates)...\n', nBoot);
    Rii = nan(nBoot, 3);
    t0 = tic;
    for k = 1:nBoot
        idx = randi(N, N, 1);
        r = ratio_once(A(idx), M(idx), B(idx));
        Rii(k,:) = r.ratio;
        if k == 1, fprintf('  first replicate %.1f s\n', toc(t0)); end
    end
    R.iid = summarize(Rii, R.point.ratio, 'iid');

    % ---- 1b. orbit-cluster bootstrap ---------------------------------------
    fprintf('\norbit-cluster bootstrap (%d replicates)...\n', nBoot);
    [~, ~, g] = unique(orb);
    [gs, ord] = sort(g);
    As = A(ord); Ms = M(ord); Bs = B(ord);
    cnt   = accumarray(gs, 1);
    stop  = cumsum(cnt);
    start = stop - cnt + 1;
    nG    = numel(cnt);
    Rcl = nan(nBoot, 3);
    for k = 1:nBoot
        pick = randi(nG, nG, 1);
        idx  = build_cluster_index(start(pick), cnt(pick));
        r = ratio_once(As(idx), Ms(idx), Bs(idx));
        Rcl(k,:) = r.ratio;
    end
    R.orbit = summarize(Rcl, R.point.ratio, 'orbit-cluster');

    % ---- 2. Gaussian-null Monte Carlo --------------------------------------
    sig0 = R.point.sig_clp;                  % headline sigmas as the null truth
    fprintf('\nGaussian null (%d replicates, sigma = [%.3f %.3f %.3f])...\n', ...
            nNull, sig0);
    Rn = nan(nNull, 3);
    for k = 1:nNull
        T = randn(N,1) * 5;                  % true SST anomaly, scale irrelevant
        r = ratio_once(T + sig0(1)*randn(N,1), ...
                       T + sig0(2)*randn(N,1), ...
                       T + sig0(3)*randn(N,1));
        Rn(k,:) = r.ratio;
    end
    R.null = summarize(Rn, R.point.ratio, 'Gaussian null');

    % ---- measured vs null, in units of the honest (cluster) bootstrap sd ----
    fprintf('\n  measured ratio against the Gaussian-null expectation\n');
    nm = ["AMSR-E" "MODIS " "buoy  "];
    R.excess_over_null = R.point.ratio - R.null.mean;
    R.z_over_null      = R.excess_over_null ./ R.orbit.sd;
    for j = 1:3
        fprintf(['    %s  measured %.4f   null %.4f   excess %+0.4f' ...
                 '   = %+.1f cluster-bootstrap sd\n'], ...
                nm(j), R.point.ratio(j), R.null.mean(j), ...
                R.excess_over_null(j), R.z_over_null(j));
    end

    R.N = N;
    R.nBoot = nBoot;
    R.nNull = nNull;

    out = matchup_source(char(p.Results.Generation)).matDir;   % per generation (Task #48)
    if ~isfolder(out), mkdir(out); end
    save(fullfile(out,'sigma_ratio_bootstrap.mat'), '-struct', 'R');
    fprintf('\nsaved to %s\n', fullfile(out,'sigma_ratio_bootstrap.mat'));
end

% ---------------------------------------------------------------------------
function r = ratio_once(A, M, B)
% unclipped and iterative-3sigma sigmas on the SAME sample, and their ratio
    VAM = var(A-M); VAB = var(A-B); VMB = var(M-B);
    r.sig_unc = solve3(VAM, VAB, VMB);

    keep = iterative_clip(A - M, 3);
    a = A(keep); m = M(keep); b = B(keep);
    r.sig_clp = solve3(var(a-m), var(a-b), var(m-b));
    r.frac_removed = 1 - sum(keep)/numel(keep);
    r.ratio = r.sig_unc ./ r.sig_clp;
end

function v = solve3(VAM, VAB, VMB)
    v2 = 0.5 * [VAM + VAB - VMB, VAM + VMB - VAB, VAB + VMB - VAM];
    v  = sqrt(max(v2, NaN));
end

function idx = build_cluster_index(st, c)
% Concatenate the row ranges st(i):st(i)+c(i)-1 for all i, without a loop.
% Build a vector of first differences and cumsum it: the first element of
% block i must land on st(i), and the running total just before it is
% st(i-1)+c(i-1)-1, so the stored increment is the difference of the two.
    tot  = sum(c);
    idx  = ones(tot, 1);
    ends = cumsum(c);
    begs = ends - c + 1;
    idx(begs(1)) = st(1);
    if numel(c) > 1
        idx(begs(2:end)) = st(2:end) - (st(1:end-1) + c(1:end-1) - 1);
    end
    idx = cumsum(idx);
end

function S = summarize(Rmat, point, label)
    S.label = label;
    S.mean  = mean(Rmat, 1, 'omitnan');
    S.sd    = std(Rmat, 0, 1, 'omitnan');
    S.ci    = prctile(Rmat, [2.5 97.5], 1);
    S.z_vs1 = (point - 1) ./ S.sd;
    S.replicates = Rmat;
    nm = ["AMSR-E" "MODIS " "buoy  "];
    fprintf('  %s\n', label);
    for j = 1:3
        fprintf('    %s  ratio %.4f  boot mean %.4f  sd %.5f  95%% CI [%.4f %.4f]  z vs 1 = %+8.1f\n', ...
                nm(j), point(j), S.mean(j), S.sd(j), S.ci(1,j), S.ci(2,j), S.z_vs1(j));
    end
end
