function R = headline_bootstrap_bounds(nBoot, gen)
% HEADLINE_BOOTSTRAP_BOUNDS  Sampling error of the headline sigma and of the upper bounds.
%
%   R = HEADLINE_BOOTSTRAP_BOUNDS(NBOOT, GEN) resamples the post-clip headline table
%   (MATCHUP_SOURCE(GEN), default 'pcmask', 2,484,326 rows) with replacement NBOOT times
%   (default 200, seed 1) and prints the point value and bootstrap SD of sigma_A, sigma_M,
%   sigma_B (THREE_WAY_SIGMA, no further clip) and of sd(A-B) and sd(M-B), the upper bounds
%   of Equation tc_upper.  Answers whether the lower and upper bounds of Section 6.2 can be
%   crossed by sampling error alone (Peter, LOG P611).
%
%   Used by: ISSUE_ANALYSES/bounds_sampling_error/.

    if nargin < 1 || isempty(nBoot), nBoot = 200; end
    if nargin < 2 || isempty(gen), gen = 'pcmask'; end
    S = matchup_source(gen);
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', 'conv_modis_sst_cs'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    n = numel(A);  f = @(a, m, b) stat(a, m, b);
    v0 = f(A, M, B);  r = nan(nBoot, 5);  rng(1);
    for q = 1:nBoot
        w = randi(n, n, 1);  r(q, :) = f(A(w), M(w), B(w));
    end
    R = struct('N', n, 'nBoot', nBoot, 'names', {{'sigma_A', 'sigma_M', 'sigma_B', 'sd(A-B)', 'sd(M-B)'}}, ...
               'value', v0, 'sd', std(r));
    fprintf('N %d, %d bootstrap resamples\n', n, nBoot);
    for k = 1:5
        fprintf('  %-8s %.4f  boot SD %.5f\n', R.names{k}, v0(k), R.sd(k));
    end
end

function v = stat(A, M, B)
    t = three_way_sigma(A, M, B);
    v = [t.A t.M t.B std(A - B) std(M - B)];
end
