function R = correlated_sigma_simulation(experiment, varargin)
% CORRELATED_SIGMA_SIMULATION  Monte-Carlo of three-way sigma under prescribed
% error standard deviations and an AMSR-E/MODIS error correlation (Task #14).
%
%   R = CORRELATED_SIGMA_SIMULATION(EXPERIMENT) runs one of the four
%   experiments of Task #14 and returns a struct array R, one element per case:
%
%     1  no correlation, sigma_AMSR-E increasing, sigma_MODIS and sigma_buoy fixed
%     2  no correlation, sigma_AMSR-E and sigma_MODIS increasing in lockstep,
%        sigma_buoy fixed
%     3  experiment 2 with the true SST SAMPLED from the real buoy population
%        rather than generated Gaussian. It must return exactly what experiment 2
%        returns -- T cancels identically from the three-way inversion -- and is
%        run to demonstrate that rather than to add anything.
%     4  all three sigmas fixed, the AMSR-E/MODIS error correlation r increasing
%        from 0 to 1
%
%   Renumbered 2026-08-06: old 1/2/3 became 1/2/4, and the sampled-true-SST
%   variant of old 2 became 3. The other two sampled-T variants were dropped as
%   exact duplicates of their Gaussian counterparts.
%
%   Instrument 1/2/3 = AMSR-E / MODIS / buoy throughout, matching the manuscript's
%   A / M / B convention.
%
%   Each case draws 'N' synthetic triples,
%
%       A = T + eA,   M = T + eM,   B = T + eB,
%
%   with T ~ N(0, sigmaT^2) and zero-mean Gaussian errors whose standard
%   deviations are the case's prescribed values. The AMSR-E/MODIS error
%   correlation is imposed directly,
%
%       eA = sigmaA * z1,
%       eM = sigmaM * ( r*z1 + sqrt(1-r^2)*z2 ),
%       eB = sigmaB * z3,          z1, z2, z3 iid N(0,1),
%
%   which is exact at r = 1, where a Cholesky factorisation of the covariance
%   matrix is only marginally defined. The buoy error is independent of both
%   satellites. Note that T cancels identically from the three-way inversion,
%   which uses only variances of pairwise differences; it is generated to match
%   the formulation of Section 6.6 and its variance changes nothing.
%
%   WHY MORE THAN ONE REALIZATION PER CASE. With uncorrelated errors the
%   three-way estimator is exactly unbiased for any sigma triple, so in
%   experiments 1 and 2 the recovered sigmas must track the inputs by
%   construction and the only informative output is the uncertainty. A single
%   realization gives a bootstrap interval with nothing to check it against.
%   Each case therefore runs 'Realizations' independent realizations -- whose
%   spread is the TRUE sampling uncertainty of the estimator -- and the first
%   'BootRealizations' of them additionally get a full bootstrap. Comparing the
%   two is the point of the exercise, and bears directly on Task #2 (are the
%   reported bootstrap uncertainties too small?).
%
%   R = CORRELATED_SIGMA_SIMULATION(EXPERIMENT, Name, Value, ...) accepts:
%
%     'N'                100000   triples per realization
%     'NCases'           10       cases in the sweep (endpoints included)
%     'Realizations'     500      independent realizations per case. The empirical
%                                 standard deviation is itself only known to about
%                                 1/sqrt(2(R-1)); at R = 100 that is 7 %, enough to
%                                 make the ratio panel of the figure look ragged,
%                                 so the default is 500 (~3 %). The realizations
%                                 are cheap -- the bootstrap dominates the runtime.
%     'BootRealizations' 10       how many of those also get a bootstrap
%     'Bootstrap'        1000     bootstrap resamples (0 disables entirely)
%     'Alpha'            0.05     bootstrap CI level (0.05 -> 95 %)
%     'SigmaA'           [0.30 0.63]   AMSR-E sigma range, deg C
%     'SigmaM'           [0.15 0.31]   MODIS  sigma range, deg C
%     'SigmaB'           0.18          buoy sigma, deg C (fixed in all three)
%     'SigmaAFixed'      []       value used where sigma_A is held fixed
%                                 (experiment 4); [] -> 0.42 for experiment 4,
%                                 SigmaA(1) otherwise
%     'SigmaMFixed'      []       value used where sigma_M is held fixed
%                                 (experiments 1 and 4); [] -> 0.33 for experiment 4,
%                                 SigmaM(1) otherwise
%     'Rho'              [0 1]    correlation range for experiment 4
%     'SigmaT'           5        std of the simulated true SST field (cancels)
%     'TrueSST'    'gaussian'     how the true SST is generated: 'gaussian' (N(0,
%                                 SigmaT^2)), 'buoy' (sampled with replacement from
%                                 the real buoy_sst column of matchups_filtered.
%                                 parquet), or a numeric pool to sample from. This
%                                 CANNOT change any result -- see DRAW_TRIPLES --
%                                 and exists to demonstrate that invariance.
%     'Seed'             42       RNG seed; the stream is reset once at entry so
%                                 a rerun reproduces exactly
%     'Save'             true     write the result to a .mat cache
%     'OutDir'           ''       [] -> ~/Dropbox/Data/MODIS_L2/three-way-analysis
%     'Verbose'          true     per-case progress
%
%   The returned struct array R has one element per case with fields:
%
%     experiment, iCase, nCases
%     sigmaTrue     [sigA sigM sigB] prescribed for this case
%     rho           prescribed AMSR-E/MODIS error correlation
%     x, xLabel     the swept quantity for this experiment, for plotting
%     var2          Realizations x 3 recovered variances (SIGNED -- not clipped
%                   at zero, so cases where the inversion returns a negative
%                   variance are visible rather than NaN)
%     sigmaHat      Realizations x 3 signed sqrt of var2
%     sigmaMean     1x3 mean over realizations
%     sigmaEmpSD    1x3 std over realizations -- the TRUE sampling uncertainty
%     bootSD        BootRealizations x 3 bootstrap std of sigma
%     bootLo/bootHi BootRealizations x 3 bootstrap CI bounds on sigma
%     bootSDMean    1x3 mean bootstrap std over the bootstrapped realizations
%     nNegative     1x3 count of realizations with a negative recovered variance
%
%   ANALYTIC EXPECTATION, worth knowing before reading a plot. In the large-N
%   limit the inversion returns
%
%       sigma_A^2 -> sigma_A * (sigma_A - r*sigma_M)
%       sigma_M^2 -> sigma_M * (sigma_M - r*sigma_A)
%       sigma_B^2 -> sigma_B^2 + r*sigma_A*sigma_M
%
%   so experiments 1-3 (r = 0) recover the inputs exactly, and in experiment
%   4 the recovered MODIS variance turns NEGATIVE for r > sigma_M/sigma_A. That
%   is a real property of the estimator, not a bug, which is why var2 is kept
%   signed here. THREE_WAY_SIGMA returns NaN in that regime.
%
%   Peter runs MATLAB; this function is written to be run by him and reports its
%   progress and cache path on the way through.
%
%   Example -- experiment 1, then plot it:
%       R = correlated_sigma_simulation(1);
%       plot_correlated_sigma_simulation(R);
%
%   See also THREE_WAY_SIGMA, PLOT_CORRELATED_SIGMA_SIMULATION.

    p = inputParser;
    p.addRequired( 'experiment',       @(x) isscalar(x) && ismember(x, [1 2 3 4]));
    p.addParameter('N',                100000, @(x) isscalar(x) && x > 2);
    p.addParameter('NCases',           10,     @(x) isscalar(x) && x >= 2);
    p.addParameter('Realizations',     500,    @(x) isscalar(x) && x >= 1);
    p.addParameter('BootRealizations', 10,     @(x) isscalar(x) && x >= 0);
    p.addParameter('Bootstrap',        1000,   @(x) isscalar(x) && x >= 0);
    p.addParameter('Alpha',            0.05,   @(x) isscalar(x) && x > 0 && x < 1);
    p.addParameter('SigmaA',           [0.30 0.63], @(x) isnumeric(x) && numel(x) == 2);
    p.addParameter('SigmaM',           [0.15 0.31], @(x) isnumeric(x) && numel(x) == 2);
    p.addParameter('SigmaB',           0.18,   @(x) isscalar(x) && x > 0);
    p.addParameter('SigmaAFixed',      [],     @(x) isempty(x) || isscalar(x));
    p.addParameter('SigmaMFixed',      [],     @(x) isempty(x) || isscalar(x));
    p.addParameter('Rho',              [0 1],  @(x) isnumeric(x) && numel(x) == 2);
    p.addParameter('SigmaT',           5,      @(x) isscalar(x) && x >= 0);
    p.addParameter('TrueSST',          'gaussian', @(x) ischar(x) || isstring(x) || isnumeric(x));
    p.addParameter('Seed',             42,     @(x) isscalar(x));
    p.addParameter('Save',             true,   @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',           '',     @(x) ischar(x) || isstring(x));
    p.addParameter('Verbose',          true,   @(x) islogical(x) || isnumeric(x));
    p.parse(experiment, varargin{:});
    o = p.Results;

    o.Save    = logical(o.Save);
    o.Verbose = logical(o.Verbose);
    nBootReal = min(o.BootRealizations, o.Realizations);
    if o.Bootstrap == 0
        nBootReal = 0;
    end

    % Values used where a sigma is held fixed rather than swept. Experiment 4 gets
    % its own defaults: 0.42 / 0.33 degC are what the buoy bound of Section 7.1
    % implies at a nominal 0.15 degC drifter accuracy (D21), so the sweep runs
    % through a physically realizable population rather than the low end of the
    % range. It also pushes the negative-variance crossing from r = sigma_M/sigma_A
    % = 0.5 out to 0.79. Experiment 1's fixed MODIS value stays at the low end.
    sigAFixed = o.SigmaAFixed;
    sigMFixed = o.SigmaMFixed;
    if isempty(sigAFixed)
        if o.experiment == 4, sigAFixed = 0.42; else, sigAFixed = o.SigmaA(1); end
    end
    if isempty(sigMFixed)
        if o.experiment == 4, sigMFixed = 0.33; else, sigMFixed = o.SigmaM(1); end
    end

    % Build the per-case parameter grid. NCases points INCLUDING both endpoints
    % (Peter, 2026-08-06) -- linspace, not a step of (b-a)/NCases.
    sweepA = linspace(o.SigmaA(1), o.SigmaA(2), o.NCases);
    sweepM = linspace(o.SigmaM(1), o.SigmaM(2), o.NCases);
    sweepR = linspace(o.Rho(1),    o.Rho(2),    o.NCases);

    % The four experiments of Task #14 as renumbered 2026-08-06. Experiment 3 is
    % experiment 2 with the true SST sampled from the real buoy population instead
    % of generated Gaussian; it must return exactly what experiment 2 returns, and
    % exists to demonstrate that.
    switch o.experiment
        case 1
            sigA = sweepA;
            sigM = repmat(sigMFixed, 1, o.NCases);
            rho  = zeros(1, o.NCases);
            xVal = sigA;
            xLab = '\sigma_{AMSR-E} (true, \circC)';
            name = 'exp1_one_sigma_increasing';
        case {2, 3}
            sigA = sweepA;
            sigM = sweepM;
            rho  = zeros(1, o.NCases);
            xVal = sigA;
            xLab = '\sigma_{AMSR-E} (true, \circC)';
            if o.experiment == 2
                name = 'exp2_two_sigmas_increasing';
            else
                name = 'exp3_two_sigmas_increasing_sampled_T';
                if ~ismember('TrueSST', p.UsingDefaults)
                    % honour an explicit override, but the default IS the point
                else
                    o.TrueSST = 'buoy';
                end
            end
        case 4
            sigA = repmat(sigAFixed, 1, o.NCases);
            sigM = repmat(sigMFixed, 1, o.NCases);
            rho  = sweepR;
            xVal = rho;
            xLab = 'r(\epsilon_{AMSR-E}, \epsilon_{MODIS})';
            name = 'exp4_correlated_satellite_errors';
    end
    sigB = repmat(o.SigmaB, 1, o.NCases);

    % Pool of true-SST values to draw from, when T is to be sampled rather than
    % generated Gaussian. See DRAW_TRIPLES for why this cannot change any result.
    Tpool = [];
    if isnumeric(o.TrueSST)
        Tpool = o.TrueSST(:);
        tsrc  = sprintf('caller-supplied pool, %d values', numel(Tpool));
    else
        switch lower(char(o.TrueSST))
            case 'gaussian'
                tsrc = sprintf('Gaussian, sigma_T = %g degC', o.SigmaT);
            case 'buoy'
                Tpool = load_buoy_sst_pool(o.Verbose);
                tsrc  = sprintf('sampled from %d real buoy SSTs', numel(Tpool));
            otherwise
                error('correlated_sigma_simulation:trueSST', ...
                      'TrueSST must be ''gaussian'', ''buoy'', or a numeric pool.');
        end
    end

    % One stream, reset once, so the whole run is reproducible from Seed alone.
    rng(o.Seed, 'twister');

    if o.Verbose
        fprintf(['correlated_sigma_simulation: experiment %d, %d cases, ' ...
                 'N = %d, %d realizations (%d bootstrapped, B = %d)\n'], ...
                o.experiment, o.NCases, o.N, o.Realizations, nBootReal, o.Bootstrap);
    end

    R = repmat(emptyCase(), 1, o.NCases);
    tStart = tic;

    for k = 1:o.NCases
        sTrue = [sigA(k) sigM(k) sigB(k)];
        r     = rho(k);

        var2 = zeros(o.Realizations, 3);
        bSD  = nan(max(nBootReal,1), 3);
        bLo  = nan(max(nBootReal,1), 3);
        bHi  = nan(max(nBootReal,1), 3);

        for j = 1:o.Realizations
            [A, M, B] = draw_triples(o.N, sTrue, r, o.SigmaT, Tpool);

            D = [A - M, A - B, M - B];        % the only thing the inversion needs
            var2(j,:) = tc_var2(var(D, 0, 1));

            % Cross-check the fast path against the manuscript's own routine, on
            % the first realization of each case. They must agree to round-off.
            if j == 1
                [~, ref] = three_way_sigma(A, M, B);
                dRel = max(abs(var2(1,:) - ref.var2)) / max(1e-12, max(abs(ref.var2)));
                if dRel > 1e-10
                    error('correlated_sigma_simulation:mismatch', ...
                          ['Fast three-way path disagrees with three_way_sigma ' ...
                           'on case %d (relative %.3g).'], k, dRel);
                end
            end

            if j <= nBootReal
                [bSD(j,:), bLo(j,:), bHi(j,:)] = boot_sigma(D, o.Bootstrap, o.Alpha);
            end
        end

        sHat = signed_sqrt(var2);

        R(k).experiment  = o.experiment;
        R(k).iCase       = k;
        R(k).nCases      = o.NCases;
        R(k).sigmaTrue   = sTrue;
        R(k).rho         = r;
        R(k).x           = xVal(k);
        R(k).xLabel      = xLab;
        R(k).N           = o.N;
        R(k).nReal       = o.Realizations;
        R(k).nBootReal   = nBootReal;
        R(k).nBoot       = o.Bootstrap;
        R(k).alpha       = o.Alpha;
        R(k).var2        = var2;
        R(k).sigmaHat    = sHat;
        R(k).sigmaMean   = mean(sHat, 1);
        R(k).sigmaEmpSD  = std(sHat, 0, 1);
        R(k).bootSD      = bSD(1:nBootReal, :);
        R(k).bootLo      = bLo(1:nBootReal, :);
        R(k).bootHi      = bHi(1:nBootReal, :);
        R(k).bootSDMean  = mean(bSD(1:nBootReal, :), 1);
        R(k).nNegative   = sum(var2 < 0, 1);
        R(k).sigmaAsym   = asymptotic_sigma(sTrue, r);
        R(k).trueSST     = tsrc;
        R(k).name        = name;

        if o.Verbose
            fprintf(['  case %2d/%d  sigma_true = [%.3f %.3f %.3f]  r = %.3f  ' ...
                     '->  sigma_hat = [%.4f %.4f %.4f]  emp SD = [%.5f %.5f %.5f]'], ...
                    k, o.NCases, sTrue, r, R(k).sigmaMean, R(k).sigmaEmpSD);
            if nBootReal > 0
                fprintf('  boot SD = [%.5f %.5f %.5f]', R(k).bootSDMean);
            end
            if any(R(k).nNegative > 0)
                fprintf('  [negative var2 in %d/%d/%d realizations]', R(k).nNegative);
            end
            fprintf('\n');
        end
    end

    if o.Verbose
        fprintf('correlated_sigma_simulation: %.1f s\n', toc(tStart));
    end

    if o.Save
        outDir = char(o.OutDir);
        if isempty(outDir)
            outDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', ...
                              'three-way-analysis');
        end
        if ~exist(outDir, 'dir')
            mkdir(outDir);
        end
        outFile = fullfile(outDir, sprintf('correlated_sigma_%s.mat', name));
        opts = o;   % saved so a figure can always be traced back to its inputs
        save(outFile, 'R', 'opts', '-v7.3');
        if o.Verbose
            fprintf('correlated_sigma_simulation: saved to %s\n', outFile);
        end
    end
end

% ---------------------------------------------------------------------------

function [A, M, B] = draw_triples(N, sTrue, r, sigmaT, Tpool)
% Synthetic triples with the prescribed sigmas and AMSR-E/MODIS error
% correlation. The construction below is exact at r = 1.
%
% NOTE ON T. In this additive model T cancels IDENTICALLY, pointwise, from every
% pairwise difference: A - M = eA - eM, A - B = eA - eB, M - B = eM - eB. The
% three-way inversion uses nothing but the variances of those three differences,
% so the distribution of T -- Gaussian, real buoy SSTs, or anything else -- cannot
% change any recovered sigma, any bootstrap interval, or any realization spread.
% The Tpool option exists so that invariance can be DEMONSTRATED rather than
% asserted; it is not a way to make the simulation more realistic. Making T
% matter requires either a T-dependent error (sigma_i = sigma_i(T)) or an
% estimator that solves for per-instrument sensitivities, neither of which is
% what the manuscript's Equation (tc_model) does.
    if isempty(Tpool)
        T = sigmaT * randn(N, 1);
    else
        T = Tpool(randi(numel(Tpool), N, 1));
    end
    z1 = randn(N, 1);
    z2 = randn(N, 1);
    z3 = randn(N, 1);

    eA = sTrue(1) * z1;
    eM = sTrue(2) * (r * z1 + sqrt(max(0, 1 - r^2)) * z2);
    eB = sTrue(3) * z3;

    A = T + eA;
    M = T + eM;
    B = T + eB;
end

function var2 = tc_var2(v)
% Three-way inversion from the three pairwise-difference variances
% v = [Var(A-M) Var(A-B) Var(M-B)], Equation (tc_solution) of the manuscript.
% Returns the SIGNED variances; no clipping at zero.
    var2 = 0.5 * [ v(1) + v(2) - v(3), ...
                   v(1) + v(3) - v(2), ...
                   v(2) + v(3) - v(1) ];
end

function s = signed_sqrt(var2)
% sqrt that survives a negative recovered variance, so those cases stay on the
% plot instead of becoming NaN.
    s = sign(var2) .* sqrt(abs(var2));
end

function [sd, lo, hi] = boot_sigma(D, B, alpha)
% Bootstrap the three-way sigmas by resampling matchups with replacement.
% D is N x 3, holding the pairwise differences [A-M, A-B, M-B]; resampling rows
% of D is exactly resampling matchups, and it is all the inversion needs.
    N = size(D, 1);
    s = zeros(B, 3);
    for b = 1:B
        idx = randi(N, N, 1);
        s(b,:) = signed_sqrt(tc_var2(var(D(idx,:), 0, 1)));
    end
    sd = std(s, 0, 1);
    lo = prctile(s, 100 * alpha/2,       1);
    hi = prctile(s, 100 * (1 - alpha/2), 1);
end

function s = asymptotic_sigma(sTrue, r)
% Large-N limit of the recovered sigmas, for the dashed reference curve:
%   sigma_A^2 -> sigma_A(sigma_A - r sigma_M)
%   sigma_M^2 -> sigma_M(sigma_M - r sigma_A)
%   sigma_B^2 -> sigma_B^2 + r sigma_A sigma_M
    sA = sTrue(1); sM = sTrue(2); sB = sTrue(3);
    v = [ sA * (sA - r*sM), sM * (sM - r*sA), sB^2 + r*sA*sM ];
    s = signed_sqrt(v);
end

function T = load_buoy_sst_pool(verbose)
% The real buoy SST distribution, from the headline filtered matchup table.
% Cached to the Dropbox analysis folder so the parquet is read only once.
    cacheDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', ...
                        'three-way-analysis');
    cacheF   = fullfile(cacheDir, 'buoy_sst_pool_filtered.mat');
    if exist(cacheF, 'file')
        S = load(cacheF, 'T');
        T = S.T;
        if verbose
            fprintf('  buoy SST pool: %d values from cache\n', numel(T));
        end
        return
    end
    src = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2', ...
                   'matchups_filtered.parquet');
    if ~exist(src, 'file')
        error('correlated_sigma_simulation:noMatchups', ...
              'Cannot find %s; pass TrueSST as a numeric pool instead.', src);
    end
    Tt = parquetread(src, 'SelectedVariableNames', {'buoy_sst'});
    T  = Tt.buoy_sst(:);
    T  = T(~isnan(T));
    if ~exist(cacheDir, 'dir'), mkdir(cacheDir); end
    save(cacheF, 'T', '-v7.3');
    if verbose
        fprintf('  buoy SST pool: %d values read from %s and cached\n', numel(T), src);
    end
end

function s = emptyCase()
    s = struct('experiment', [], 'iCase', [], 'nCases', [], 'sigmaTrue', [], ...
               'rho', [], 'x', [], 'xLabel', '', 'N', [], 'nReal', [], ...
               'nBootReal', [], 'nBoot', [], 'alpha', [], 'var2', [], ...
               'sigmaHat', [], 'sigmaMean', [], 'sigmaEmpSD', [], 'bootSD', [], ...
               'bootLo', [], 'bootHi', [], 'bootSDMean', [], 'nNegative', [], ...
               'sigmaAsym', [], 'trueSST', '', 'name', '');
end
