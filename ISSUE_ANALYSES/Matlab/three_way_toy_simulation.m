function R = three_way_toy_simulation(varargin)
% THREE_WAY_TOY_SIMULATION  Three co-located sensors, independent errors, no
% mismatch: does the three-way inversion recover the prescribed sigmas? (Task #43)
%
%   R = THREE_WAY_TOY_SIMULATION() draws N true temperatures T uniformly on
%   [Tmin, Tmax] and three measurements of the SAME T,
%
%       A = T + eA,   B = T + eB,   C = T + eC,
%
%   with eA, eB, eC independent, zero-mean Gaussian of standard deviation
%   sigmaA, sigmaB, sigmaC. All mismatches delta are zero and all error
%   covariances are zero, so every assumption of the three-way method holds.
%   The three pair variances are
%
%       V_AB = var(A - B),   V_AC = var(A - C),   V_BC = var(B - C)
%
%   and the estimates are
%
%       sigmaA_hat^2 = (V_AB + V_AC - V_BC) / 2
%       sigmaB_hat^2 = (V_AB + V_BC - V_AC) / 2
%       sigmaC_hat^2 = (V_AC + V_BC - V_AB) / 2
%
%   NOTE: A, B, C here are three generic sensors, not AMSR-E / buoy / MODIS.
%
%   Name-value options (defaults in brackets):
%     'N'       number of matchups per realisation        [1e6]
%     'Sigma'   [sigmaA sigmaB sigmaC], degC              [1.0 0.5 0.75]
%     'TRange'  [Tmin Tmax] for uniform T, degC           [0 30]
%     'NRep'    independent realisations, for the spread  [1]
%     'Seed'    rng seed                                  [1]
%
%   Returns struct R with fields sigma_true, V (NRep x 3: V_AB V_AC V_BC),
%   sigma_hat (NRep x 3: A B C), and the inputs.

p = inputParser;
addParameter(p, 'N',      1e6);
addParameter(p, 'Sigma',  [1.0 0.5 0.75]);
addParameter(p, 'TRange', [0 30]);
addParameter(p, 'NRep',   1);
addParameter(p, 'Seed',   1);
parse(p, varargin{:});
o = p.Results;

rng(o.Seed);
V         = zeros(o.NRep, 3);
sigma_hat = zeros(o.NRep, 3);

for k = 1:o.NRep
    T = o.TRange(1) + diff(o.TRange) * rand(o.N, 1);
    A = T + o.Sigma(1) * randn(o.N, 1);
    B = T + o.Sigma(2) * randn(o.N, 1);
    C = T + o.Sigma(3) * randn(o.N, 1);

    V_AB = var(A - B);
    V_AC = var(A - C);
    V_BC = var(B - C);

    V(k, :)         = [V_AB V_AC V_BC];
    sigma_hat(k, :) = sqrt([V_AB + V_AC - V_BC, ...
                            V_AB + V_BC - V_AC, ...
                            V_AC + V_BC - V_AB] / 2);
end

R = struct('sigma_true', o.Sigma, 'V', V, 'sigma_hat', sigma_hat, ...
           'N', o.N, 'TRange', o.TRange, 'NRep', o.NRep, 'Seed', o.Seed);

fprintf('N = %g per realisation, T ~ U[%g, %g] degC, %d realisation(s)\n', ...
        o.N, o.TRange(1), o.TRange(2), o.NRep);
fprintf('          true    estimate (realisation 1)');
if o.NRep > 1, fprintf('    mean     sd over realisations'); end
fprintf('\n');
names = 'ABC';
for j = 1:3
    fprintf('sigma_%c   %.4f  %.4f', names(j), o.Sigma(j), sigma_hat(1, j));
    if o.NRep > 1
        fprintf('                    %.4f   %.4f', mean(sigma_hat(:, j)), std(sigma_hat(:, j)));
    end
    fprintf('\n');
end
fprintf('V_AB = %.4f (expect %.4f)   V_AC = %.4f (expect %.4f)   V_BC = %.4f (expect %.4f)\n', ...
        V(1,1), o.Sigma(1)^2 + o.Sigma(2)^2, V(1,2), o.Sigma(1)^2 + o.Sigma(3)^2, ...
        V(1,3), o.Sigma(2)^2 + o.Sigma(3)^2);
end
