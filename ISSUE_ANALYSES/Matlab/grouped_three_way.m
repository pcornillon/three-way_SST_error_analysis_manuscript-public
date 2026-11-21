function [sig, N] = grouped_three_way(A, M, B, g, nGroups)
% GROUPED_THREE_WAY  Three-way sigma in every group of a grouping index, in one pass.
%
%   [SIG, N] = GROUPED_THREE_WAY(A, M, B, G, NGROUPS) returns an NGROUPS x 3 array
%   SIG of [sigma_A sigma_M sigma_B] and the NGROUPS x 1 count N, where G (1..NGROUPS)
%   assigns each matchup to a group (a map cell, a month x latitude bin, ...). It is
%   the same difference-variance solution as THREE_WAY_SIGMA (Eq. tc_solution), with
%   each pairwise variance accumulated by ACCUMARRAY so that thousands of cells cost
%   one pass. A negative variance gives NaN, as in THREE_WAY_SIGMA. Groups with fewer
%   than 2 matchups are NaN; masking on a minimum N is left to the caller.
%
%   See also THREE_WAY_SIGMA.

    g = g(:);
    ok = ~isnan(A) & ~isnan(M) & ~isnan(B) & g >= 1 & g <= nGroups;
    A = A(ok); M = M(ok); B = B(ok); g = g(ok);
    N = accumarray(g, 1, [nGroups 1]);
    V = zeros(nGroups, 3);
    d = [A - M, A - B, M - B];
    for j = 1:3
        s1 = accumarray(g, d(:, j),    [nGroups 1]);
        s2 = accumarray(g, d(:, j).^2, [nGroups 1]);
        V(:, j) = (s2 - s1.^2 ./ N) ./ (N - 1);
    end
    V(N < 2, :) = NaN;
    VAM = V(:, 1); VAB = V(:, 2); VMB = V(:, 3);
    v2 = 0.5 * [VAM + VAB - VMB, VAM + VMB - VAB, VAB + VMB - VAM];
    v2(v2 < 0) = NaN;
    sig = sqrt(v2);
end
