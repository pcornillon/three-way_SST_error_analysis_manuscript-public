function c = gentemann_vapor_correction(v)
% GENTEMANN_VAPOR_CORRECTION  Additive correction to RSS AMSR-E v7 SST at low water vapour.
%
%   C = GENTEMANN_VAPOR_CORRECTION(V) returns, for columnar water vapour V (mm), the
%   correction of Gentemann (2014), J. Geophys. Res. Oceans 119, 2583-2598, Eqs. (2)-(3),
%   p. 2593, such that the corrected SST is SST_v7 + C:
%
%     C = (0.7/64) (8 - V)^2                                    10 <= V < 12 mm   (2)
%     C = (0.7/64) (8 - V)^2 - (1.15 / 10^1.52) (10 - V)^1.52          V < 10 mm   (3)
%     C = 0                                                      V >= 12 mm
%     C = NaN                                                    V is NaN
%
%   The paper's correction is discontinuous at 12 mm (C = 0.175 just below, 0 at and
%   above), as written. Equations transcribed from the rendered page (2026-11-21, D99).

    c = zeros(size(v));
    c(isnan(v)) = NaN;
    a = v >= 10 & v < 12;
    c(a) = (0.7/64) * (8 - v(a)).^2;
    b = v < 10;
    c(b) = (0.7/64) * (8 - v(b)).^2 - (1.15 / 10^1.52) * (10 - v(b)).^1.52;
end
