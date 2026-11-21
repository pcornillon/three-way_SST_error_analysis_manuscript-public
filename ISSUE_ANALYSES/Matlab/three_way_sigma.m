function [sig, out] = three_way_sigma(A, M, B, varargin)
% THREE_WAY_SIGMA  Triple-collocation random-error std of three co-located sources.
%
%   sig = THREE_WAY_SIGMA(A, M, B) returns a struct with fields A, M, B giving
%   the per-source random-error standard deviations (same units as the inputs,
%   here deg C) from the standard three-way (triple-collocation) decomposition
%   of Equations (pair_var)-(tc_solution) of the manuscript:
%
%       V_AM = Var(A-M),  V_AB = Var(A-B),  V_MB = Var(M-B)
%       sigma_A^2 = 1/2 (V_AM + V_AB - V_MB)
%       sigma_M^2 = 1/2 (V_AM + V_MB - V_AB)
%       sigma_B^2 = 1/2 (V_AB + V_MB - V_AM)
%
%   A, M, B are equal-length vectors of the three SST estimates at each matchup
%   (A = AMSR-E, M = cool-skin-corrected convolved MODIS, B = buoy, by
%   convention). Rows in which any of the three is NaN are dropped pairwise
%   before anything else.
%
%   [sig, out] = THREE_WAY_SIGMA(A, M, B, Name, Value, ...) accepts:
%
%     'Estimator'  'std' (default) | 'mad'
%         How each pairwise-difference variance is estimated:
%           'std' : ordinary sample variance (var, N-1 normalisation).
%           'mad' : (1.4826 * median-absolute-deviation)^2 of the pairwise
%                   difference -- a robust variance used for the MAD column of
%                   Table 2.
%
%     'Clip'       [] (default) | nsigma
%         If nonempty, iterative nsigma clipping is first applied to (A-M) to
%         convergence (see ITERATIVE_CLIP) and all three series are restricted
%         to the surviving rows before the variances are computed. Use [] to
%         skip clipping (the pre-clip "Unclipped"/"MAD" columns); use 3 to
%         reproduce the iterative-3sigma headline.
%
%   Output struct OUT contains:
%     out.N      number of triples actually used
%     out.V      struct with pairwise variances VAM, VAB, VMB
%     out.var2   [sigma_A^2 sigma_M^2 sigma_B^2] (may be negative in pathological
%                strata; sig fields are then NaN and out.negative is set true)
%     out.keep   logical mask (into the NaN-cleaned rows) of rows retained
%     out.nIter  number of clip iterations (0 if 'Clip' is empty)
%     out.negative  true if any recovered variance was < 0
%
%   See also ITERATIVE_CLIP.

    p = inputParser;
    p.addParameter('Estimator', 'std', @(s) any(strcmpi(s, {'std','mad'})));
    p.addParameter('Clip', [], @(x) isempty(x) || (isscalar(x) && x > 0));
    p.parse(varargin{:});
    estimator = lower(p.Results.Estimator);
    clip      = p.Results.Clip;

    A = A(:); M = M(:); B = B(:);
    if ~isequal(numel(A), numel(M), numel(B))
        error('three_way_sigma:sizeMismatch', 'A, M, B must be the same length.');
    end

    % Drop rows with any NaN among the three sources.
    good = ~isnan(A) & ~isnan(M) & ~isnan(B);
    A = A(good); M = M(good); B = B(good);

    % Optional iterative nsigma clip on the A-M residual.
    nIter = 0;
    if ~isempty(clip)
        [keep, nIter] = iterative_clip(A - M, clip);
    else
        keep = true(size(A));
    end
    A = A(keep); M = M(keep); B = B(keep);

    % Pairwise-difference dispersion via the requested estimator.
    dAM = A - M;  dAB = A - B;  dMB = M - B;
    switch estimator
        case 'std'
            VAM = var(dAM);  VAB = var(dAB);  VMB = var(dMB);
        case 'mad'
            VAM = (1.4826 * mad(dAM, 1))^2;
            VAB = (1.4826 * mad(dAB, 1))^2;
            VMB = (1.4826 * mad(dMB, 1))^2;
    end

    % Three-way inversion.
    var2 = [ 0.5*(VAM + VAB - VMB), ...
             0.5*(VAM + VMB - VAB), ...
             0.5*(VAB + VMB - VAM) ];

    negative = any(var2 < 0);
    s = sqrt(max(var2, 0));
    if negative
        s(var2 < 0) = NaN;
    end

    sig = struct('A', s(1), 'M', s(2), 'B', s(3));
    out = struct('N', numel(A), ...
                 'V', struct('VAM', VAM, 'VAB', VAB, 'VMB', VMB), ...
                 'var2', var2, ...
                 'keep', keep, ...
                 'nIter', nIter, ...
                 'negative', negative);
end
