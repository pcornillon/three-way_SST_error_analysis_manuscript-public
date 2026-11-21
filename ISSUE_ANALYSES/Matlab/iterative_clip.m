function [keep, nIter, mu, sd] = iterative_clip(x, nsigma)
% ITERATIVE_CLIP  Iterative n-sigma outlier rejection to convergence.
%
%   keep = ITERATIVE_CLIP(x, nsigma) returns a logical mask the same size as x
%   flagging the elements retained after iterative nsigma clipping. At each
%   iteration the mean MU and standard deviation SD of the surviving elements
%   are recomputed, and every element with |x - MU| >= nsigma*SD is removed;
%   the process repeats until the surviving set stops changing. This is the
%   iterative-3sigma procedure of Section 6.4 of the manuscript (applied there
%   to the A-M residual), generalised to any nsigma.
%
%   [keep, nIter, mu, sd] = ITERATIVE_CLIP(...) also returns the number of
%   iterations to convergence and the final MU, SD of the surviving set.
%
%   nsigma defaults to 3. NaN elements are never retained.
%
%   Note: MU and SD are recomputed over all valid elements each pass (not only
%   the previous survivors), matching filter_matchups.m; because the threshold
%   tightens monotonically as tails are removed, the survivor set shrinks
%   monotonically to a fixed point.
%
%   See also THREE_WAY_SIGMA.

    if nargin < 2 || isempty(nsigma)
        nsigma = 3;
    end

    x     = x(:);
    valid = ~isnan(x);
    keep  = valid;
    prev  = -1;
    nIter = 0;
    mu    = NaN;
    sd    = NaN;

    while sum(keep) ~= prev
        prev = sum(keep);
        mu   = mean(x(keep));
        sd   = std(x(keep));
        keep = valid & (abs(x - mu) < nsigma * sd);
        nIter = nIter + 1;
    end
end
