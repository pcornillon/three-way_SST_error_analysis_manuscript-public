function S = binned_error_correlation(varargin)
% BINNED_ERROR_CORRELATION  Can the AMSR-E/MODIS error correlation be recovered
% by binning on near-constant SST?  (Task #14 ASK 1 / Task #15.)
%
%   S = BINNED_ERROR_CORRELATION() builds a synthetic triple population whose
%   three-way solution reproduces the manuscript's headline sigmas while
%   carrying a KNOWN error covariance c = Cov(e_A, e_M), then asks how well the
%   error correlation r = c/(sigma_A sigma_M) can be read back out of the
%   measurements -- first from the raw measurement correlation, then from
%   residuals after binning on a near-constant SST.
%
%   THE QUANTITY PETER ASKED ABOUT. For SST_A = T + e_A and SST_M = T + e_M with
%   T independent of the errors,
%
%       Corr(SST_A, SST_M) = ( Var(T) + Cov(e_A,e_M) )
%                            / sqrt( (Var(T)+Var(e_A)) (Var(T)+Var(e_M)) )
%
%   which is exactly right. The difficulty it exposes is that Var(T) ~ 45 degC^2
%   for the real buoy population while Cov(e_A,e_M) <= 0.06 degC^2, so the term
%   of interest is a part in a thousand of the numerator.
%
%   THE BINNED ESTIMATOR. Bin so that the residual within-bin SST variance is v,
%   subtract the bin mean, and pool. The demeaned measurements then have
%   Cov = v + c and variances v + sigma_A^2, v + sigma_M^2, so
%
%       rhat(v) = (v + c) / sqrt( (v + sigma_A^2) (v + sigma_M^2) )        (*)
%
%   which -> r as v -> 0. That single formula is the whole story: v is the only
%   thing that matters, and the additive bias is ~ v/(sigma_A sigma_M).
%
%   THE CATCH, MADE QUANTITATIVE. Binning on a MEASUREMENT rather than on truth
%   does not give v ~ 0. Binning on the buoy pins B = T + e_B, so within a bin
%   T varies as -e_B and the residual variance is v = sigma_B^2, which enters (*)
%   exactly like a floor: the estimate is inflated by sigma_B^2/(sigma_A sigma_M)
%   no matter how narrow the bin. Binning on MODIS is worse still, since the bin
%   variable then shares e_M with one of the two series being correlated.
%
%   Name/Value options:
%
%     'N'          2000000  synthetic triples
%     'SigmaA'     0.420    TRUE AMSR-E error sd, degC
%     'SigmaM'     0.331    TRUE MODIS  error sd
%     'SigmaB'     0.150    TRUE buoy   error sd
%     'Cov'        []       TRUE Cov(e_A,e_M); [] -> the value that makes the
%                           three-way solution reproduce the manuscript headline
%                           (see below)
%     'BinWidths'  [...]    SST bin widths to test, degC
%     'TrueSST'    'buoy'   'buoy' (real buoy_sst pool) | 'gaussian'
%     'Seed'       11
%     'Verbose'    true
%
%   DEFAULT PARAMETER CHOICE. sigma_B = 0.15 degC is a nominal drifter accuracy.
%   Given the manuscript's recovered 0.374/0.270/0.243, the bias identities
%
%       sigmahat_A^2 = sigma_A^2 - c,  sigmahat_M^2 = sigma_M^2 - c,
%       sigmahat_B^2 = sigma_B^2 + c
%
%   fix c = sigmahat_B^2 - sigma_B^2 = 0.243^2 - 0.15^2 = 0.0365 degC^2, and hence
%   sigma_A = 0.420, sigma_M = 0.331. So the defaults are not arbitrary: they are
%   the unique population consistent with the published numbers at that buoy
%   accuracy. The run checks that the three-way solution returns the headline
%   values.
%
%   See also THREE_WAY_SIGMA, CORRELATED_SIGMA_SIMULATION.

    p = inputParser;
    p.addParameter('N',         2000000, @(x) isscalar(x) && x > 1000);
    p.addParameter('SigmaA',    0.420,   @isscalar);
    p.addParameter('SigmaM',    0.331,   @isscalar);
    p.addParameter('SigmaB',    0.150,   @isscalar);
    p.addParameter('Cov',       [],      @(x) isempty(x) || isscalar(x));
    p.addParameter('BinWidths', [0.02 0.05 0.1 0.2 0.3 0.5 1 2 5], @isnumeric);
    p.addParameter('TrueSST',   'buoy',  @(x) ischar(x) || isstring(x));
    p.addParameter('Seed',      11,      @isscalar);
    p.addParameter('Verbose',   true,    @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    o = p.Results;

    sA = o.SigmaA;  sM = o.SigmaM;  sB = o.SigmaB;
    c  = o.Cov;
    if isempty(c)
        c = 0.243^2 - sB^2;      % see the header: fixed by the published sigma_B
    end
    rTrue = c / (sA * sM);

    rng(o.Seed, 'twister');

    % ---- true SST -------------------------------------------------------------
    if strcmpi(char(o.TrueSST), 'buoy')
        pool = load_pool();
        T    = pool(randi(numel(pool), o.N, 1));
    else
        T = 5 * randn(o.N, 1);
    end

    % ---- errors with the prescribed covariance --------------------------------
    rho = c / (sA * sM);
    z1  = randn(o.N,1);  z2 = randn(o.N,1);  z3 = randn(o.N,1);
    eA  = sA * z1;
    eM  = sM * (rho*z1 + sqrt(max(0,1-rho^2))*z2);
    eB  = sB * z3;

    A = T + eA;  M = T + eM;  B = T + eB;

    % ---- what the three-way solution makes of it ------------------------------
    [~, tw] = three_way_sigma(A, M, B);
    twSigma = sqrt(max(tw.var2, 0));

    % ---- the raw measurement correlation --------------------------------------
    vT      = var(T);
    rawCorr = corr(A, M);
    rawPred = (vT + c) / sqrt((vT + sA^2) * (vT + sM^2));
    rawZero = (vT + 0) / sqrt((vT + sA^2) * (vT + sM^2));   % same population, c = 0

    if o.Verbose
        fprintf('\n=== population ===\n');
        fprintf('TRUE      sigma_A %.4f  sigma_M %.4f  sigma_B %.4f  Cov %.5f  r %.4f\n', ...
                sA, sM, sB, c, rTrue);
        fprintf('three-way sigma_A %.4f  sigma_M %.4f  sigma_B %.4f   (manuscript: 0.374 0.270 0.243)\n', ...
                twSigma);
        fprintf('Var(T) = %.3f degC^2   sd(T) = %.3f degC\n', vT, sqrt(vT));
        fprintf('\n=== raw measurement correlation ===\n');
        fprintf('measured  Corr(SST_A,SST_M) = %.6f\n', rawCorr);
        fprintf('predicted by Peter''s formula = %.6f\n', rawPred);
        fprintf('the same population with Cov = 0 would give = %.6f\n', rawZero);
        fprintf('=> the ENTIRE error covariance moves it by %.6f\n', rawPred - rawZero);
        fprintf('\n=== binned on the TRUE SST (the idealized case) ===\n');
        fprintf('%-10s %-12s %-10s %-10s %s\n', 'width', 'v=Var(T|bin)', 'r_hat', ...
                'predicted', 'bias');
    end

    % ---- binned on true T ------------------------------------------------------
    nw = numel(o.BinWidths);
    S.width = o.BinWidths(:);
    S.vTrue = nan(nw,1); S.rTrue_ = nan(nw,1); S.rPred = nan(nw,1);
    for i = 1:nw
        [rHat, v] = binned_corr(T, A, M, o.BinWidths(i));
        pred = (v + c) / sqrt((v + sA^2) * (v + sM^2));
        S.vTrue(i) = v;  S.rTrue_(i) = rHat;  S.rPred(i) = pred;
        if o.Verbose
            fprintf('%-10.2f %-12.5f %-10.4f %-10.4f %+.4f\n', ...
                    o.BinWidths(i), v, rHat, pred, rHat - rTrue);
        end
    end

    % ---- binned on a measurement -----------------------------------------------
    if o.Verbose
        fprintf('\n=== binned on a MEASUREMENT (what you can actually do) ===\n');
        fprintf('%-14s %-10s %-12s %-10s %s\n', 'bin variable', 'width', ...
                'v=Var(T|bin)', 'r_hat', 'bias vs r=0.263');
    end
    binVars = {'buoy', B; 'MODIS', M; 'AMSR-E', A};
    S.binOn = binVars(:,1);
    S.rBinOn = nan(3,1); S.vBinOn = nan(3,1);
    for i = 1:3
        % v here must be the residual variance of the TRUE SST within the bin --
        % that is what enters equation (*). The bin variable's own residual
        % variance is ~0 by construction and says nothing.
        [rHat, ~, v] = binned_corr(binVars{i,2}, A, M, 0.05, T);
        S.rBinOn(i) = rHat;  S.vBinOn(i) = v;
        if o.Verbose
            fprintf('%-14s %-10.2f %-12.5f %-10.4f %+.4f\n', ...
                    binVars{i,1}, 0.05, v, rHat, rHat - rTrue);
        end
    end

    if o.Verbose
        fprintf('\nfloor set by binning on the buoy: sigma_B^2/(sigma_A sigma_M) = %.4f\n', ...
                sB^2/(sA*sM));
        need = 0.05 * sA * sM;
        fprintf('for a bias below 0.05 in r you need v < %.5f degC^2, i.e. an\n', need);
        fprintf('independent SST estimate accurate to better than %.3f degC.\n', sqrt(need));
    end

    S.sigmaTrue = [sA sM sB];
    S.cov = c;  S.r = rTrue;  S.threeWay = twSigma;
    S.rawCorr = rawCorr;  S.rawPred = rawPred;  S.rawZeroCov = rawZero;
end

% ---------------------------------------------------------------------------

function [rHat, v, vT] = binned_corr(binVar, A, M, w, Ttrue)
% Correlation of A and M after removing the mean of each within bins of binVar
% of width w. v is the residual within-bin variance of the BIN VARIABLE; vT, if
% Ttrue is supplied, is the residual within-bin variance of the TRUE SST -- and
% vT is the quantity that enters equation (*) in the header. The two coincide
% only when the bin variable IS the truth.
    if nargin < 5, Ttrue = []; end
    g = floor(binVar / w);
    [gs, ord] = sort(g);
    a = A(ord);  m = M(ord);  b = binVar(ord);
    if isempty(Ttrue), t = []; else, t = Ttrue(ord); end

    % Bin edges in the sorted arrays.
    newBin = [true; diff(gs) ~= 0];
    idx    = find(newBin);
    stop   = [idx(2:end)-1; numel(gs)];
    cnt    = stop - idx + 1;

    keep = cnt >= 10;                     % a bin of 1 has no residual at all
    idx = idx(keep); stop = stop(keep); cnt = cnt(keep);

    ra = zeros(sum(cnt),1); rm = ra; rb = ra; rt = ra;
    at = 1;
    for k = 1:numel(idx)
        s = idx(k):stop(k);
        n = numel(s);
        ra(at:at+n-1) = a(s) - mean(a(s));
        rm(at:at+n-1) = m(s) - mean(m(s));
        rb(at:at+n-1) = b(s) - mean(b(s));
        if ~isempty(t)
            rt(at:at+n-1) = t(s) - mean(t(s));
        end
        at = at + n;
    end
    rHat = corr(ra, rm);
    v    = var(rb);
    if isempty(t), vT = v; else, vT = var(rt); end
end

function T = load_pool()
    f = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', ...
                 'three-way-analysis', 'buoy_sst_pool_filtered.mat');
    if ~exist(f, 'file')
        error('binned_error_correlation:noPool', ...
              ['Buoy SST pool not cached. Run ' ...
               'correlated_sigma_simulation(1,''TrueSST'',''buoy'') once first.']);
    end
    S = load(f, 'T');
    T = S.T;
end
