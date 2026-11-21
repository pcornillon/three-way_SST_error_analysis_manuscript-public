function R = subfootprint_covariances(years)
% SUBFOOTPRINT_COVARIANCES  Covariances that bound the spatial-scale terms.
%
%   R = SUBFOOTPRINT_COVARIANCES(2002:2011)
%
%   Task #41, Peter 2026-10-01 (session 48e37de8, P15): Cov(B,A) and Cov(B,MA), day
%   and night, for matchups whose 9x9 block of regridded_sst has no invalid pixel.
%   Notation of DOCS/three_way_algebra.md; assumptions 1-3 there, c_{A,MA} kept.
%
%   What each quantity is in the model:
%
%     Cov(B,A)  = Var(T_A) + Cov(T_A, d_BA)
%     Cov(B,MA) = Var(T_A) + Cov(T_A, d_BA)            same as Cov(B,A)
%     Cov(A,MA) = Var(T_A) + c_{A,MA}
%
%   Var(T_A), the true SST variance across matchups, dominates all three, so the two
%   requested covariances cannot bound a scale term by themselves. Differences cancel it:
%
%     Cov(B,A)  - Cov(A,MA) = Cov(T_A, d_BA) - c_{A,MA}    (a)
%     Cov(B,MA) - Cov(A,MA) = Cov(T_A, d_BA) - c_{A,MA}    (b)  same as (a)
%     Cov(B,A)  - Cov(B,MA) = 0                            (c)  model check
%
%   With c_{A,MA} >= 0, (a) and (b) are LOWER bounds on Cov(T_A, d_BA), the term
%   assumption 4 of the algebra document sets to zero. (c) is not zero if the two
%   satellites respond differently to the same SST (a gain mismatch); that, times
%   Var(T_A), is what defeated the covariance-matrix estimator of c in Section 2.5.
%
%   The covariance of the two scale bands, c_delta = Cov(d_{B,M1}, d_{M1,A}), from
%   differences only, so Var(T_A) never enters:
%
%     Cov(B - M1, M1 - MA)  = c_delta - (sigma_M1^2 - c_{M1,MA})          (d)
%
%   sigma_M1^2 >= c_{M1,MA} whenever sigma_M1 >= sigma_MA, so (d) is a LOWER bound on
%   c_delta. (e) is the same with M10 in place of M1.
%
%   An UPPER bound on c_delta comes from the section 3.4 transfer (P16): the change in
%   the recovered AMSR-E variance when MA is replaced by M1,
%
%     sA2(M1) - sA2(MA) = s_{M1,A}^2 + c_delta + (c_{A,MA} - c_{A,M1})     (f)
%
%   With c_{A,M1} = c_{A,MA} (section 3.5) and s_{M1,A}^2 >= 0, c_delta <= (f).
%   (g), the matching fall in the buoy variance, equals (f) up to rounding: it is
%   forced by V_AB being common to both configurations, so it is a check, not a
%   second estimate. (h) is (f) for M10. No clip is applied: these are the cascade
%   rows before the iterative 3-sigma clip, unlike the clipped 0.018 of section 3.4.
%
%   Uncertainty: sd of the ten per-year values / sqrt(10), as for the skewness figure.

    if nargin < 1 || isempty(years), years = 2002:2011; end
    cacheDir = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis');
    P = struct('B',[],'Anat',[],'Mconv',[],'Ml2',[],'Mreg',[],'isDay',[],'yr',[]);  nBad = [];
    f = fieldnames(P);
    for y = years
        S = load(fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y)), f{:});
        for k = 1:numel(f), P.(f{k}) = [P.(f{k}); S.(f{k})]; end
        C = load(fullfile(cacheDir, sprintf('subfootprint_nbad81_%d.mat', y)), 'nBad');
        nBad = [nBad; double(C.nBad)]; %#ok<AGROW>
    end

    lab = {'Var(B)','Var(A)','Var(MA)','Cov(B,A)','Cov(B,MA)','Cov(A,MA)', ...
           '(a) Cov(B,A)-Cov(A,MA)','(b) Cov(B,MA)-Cov(A,MA)','(c) Cov(B,A)-Cov(B,MA)', ...
           '(d) Cov(B-M1, M1-MA)','(e) Cov(B-M10, M10-MA)', ...
           'corr(B,A)','corr(B,MA)', ...
           '(f) sA2(M1) - sA2(MA)','(g) sB2(MA) - sB2(M1)', ...
           '(h) sA2(M10) - sA2(MA)','sB2 (MA config)','sB2 (M1 config)'};
    strata = {'day', nBad==0 & P.isDay==1; 'night', nBad==0 & P.isDay==0};
    R.label = lab; R.years = years;
    for s = 1:2
        m = strata{s,2};
        v = quantities(P, m);
        py = cell2mat(arrayfun(@(y) quantities(P, m & P.yr==y), years(:), 'UniformOutput', false));
        se = std(py, 0, 1) / sqrt(numel(years));
        R.(strata{s,1}) = struct('value', v, 'seYear', se, 'perYear', py, 'n', sum(m));
        fprintf('\n[%s, clear 9x9] N = %d   (units degC^2; +/- = 1.96 x year-to-year SE)\n', ...
                strata{s,1}, sum(m));
        for k = 1:numel(lab)
            fprintf('  %-26s %+10.4f  +/- %.4f\n', lab{k}, v(k), 1.96*se(k));
        end
    end
    save(fullfile(cacheDir, 'subfootprint_covariances.mat'), '-struct', 'R');
end

% ===================================================================== %
function v = quantities(P, m)
    B = P.B(m);  A = P.Anat(m);  MA = P.Mconv(m);  M10 = P.Ml2(m);  M1 = P.Mreg(m);
    c = @(x,y) mean((x - mean(x)) .* (y - mean(y)));
    v = [c(B,B), c(A,A), c(MA,MA), c(B,A), c(B,MA), c(A,MA), ...
         c(B,A) - c(A,MA), c(B,MA) - c(A,MA), c(B,A) - c(B,MA), ...
         c(B-M1, M1-MA), c(B-M10, M10-MA), ...
         c(B,A)/sqrt(c(B,B)*c(A,A)), c(B,MA)/sqrt(c(B,B)*c(MA,MA)), ...
         sA2(A,M1,B) - sA2(A,MA,B), sB2(A,MA,B) - sB2(A,M1,B), ...
         sA2(A,M10,B) - sA2(A,MA,B), sB2(A,MA,B), sB2(A,M1,B)];
end

function v = sA2(A, M, B)
    v = 0.5 * (var(A-M) + var(A-B) - var(M-B));
end

function v = sB2(A, M, B)
    v = 0.5 * (var(A-B) + var(M-B) - var(A-M));
end
