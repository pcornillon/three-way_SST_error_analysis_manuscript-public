function R = amsre_regrid_noise_split(varargin)
%AMSRE_REGRID_NOISE_SPLIT  What the AMSR-E regridding does to sigma_AMSR-E.
%
%   R = AMSRE_REGRID_NOISE_SPLIT() uses the two AMSR-E columns the matchup table
%   already carries -- native_amsre_sst, the raw nearest AMSR-E sample, and
%   l2eqa_amsre_sst, the natural-neighbour value on the L2eqa grid (provenance
%   confirmed by VERIFY_AMSRE_REGRID_METHOD) -- to answer two questions without
%   reprocessing anything:
%
%     1. How much of AMSR-E's error is INDEPENDENT between neighbouring samples?
%        Only that part can be suppressed by an interpolant. The difference
%        between the raw sample and the interpolated value splits into a term
%        that grows with the local SST gradient and a term that does not:
%
%            var(native - L2eqa)  =  a^2  +  (b * dT3x3)^2
%
%        fitted over fixed dT3x3 bins. The gradient-free part a bounds the
%        independent per-sample noise; the gradient part b is the positional
%        term that a nearest-neighbour assignment would have carried.
%
%     2. What does the regridding actually cost? The three-way system is solved
%        twice, once on each column, and the difference in sigma_AMSR-E is the
%        answer -- measured rather than modelled.
%
%   The bound in (1) is loose in a known direction: anything gradient-free but
%   real, such as sub-grid structure that does not scale with dT3x3, is counted
%   as noise, so a is an UPPER bound on the independent part and the implied
%   suppression is an upper bound too.
%
%   See also VERIFY_AMSRE_REGRID_METHOD, BUILD_PRECLIP_MATCHUPS.

    p = inputParser;
    p.addParameter('Width', 0.05, @isscalar);
    p.addParameter('MinN', 2000, @isscalar);
    p.parse(varargin{:});
    opt = p.Results;

    P  = build_preclip_matchups();
    An = P.native_amsre_sst;  Ag = P.l2eqa_amsre_sst;
    M  = P.conv_modis_sst_cs; B = P.buoy_sst;
    X  = reshape(cell2mat(P.l2eqa_modis_3x3), 9, [])';
    dT = max(X, [], 2) - min(X, [], 2);
    ok = isfinite(An) & isfinite(Ag) & isfinite(M) & isfinite(B) & isfinite(dT);
    An=An(ok); Ag=Ag(ok); M=M(ok); B=B(ok); dT=dT(ok);
    k = iterative_clip(Ag - M, 3);
    An=An(k); Ag=Ag(k); M=M(k); B=B(k); dT=dT(k);
    R.N = numel(Ag);

    d = An - Ag;
    R.frac_identical = mean(d == 0);
    fprintf('\namsre_regrid_noise_split: %d clipped triples\n', R.N);
    fprintf('  native minus regridded: sd %.4f, median |d| %.4f, identical %.1f%%\n', ...
            std(d), median(abs(d)), 100*R.frac_identical);
    fprintf('  (the spike at zero is the interpolant evaluated near a sample, not\n');
    fprintf('   evidence of a nearest-neighbour copy -- see VERIFY_AMSRE_REGRID_METHOD)\n');

    e = min(dT) : opt.Width : prctile(dT, 99);
    r = [];
    for j = 1:numel(e)-1
        m = dT >= e(j) & dT < e(j+1);
        if sum(m) < opt.MinN, continue; end
        r(end+1,:) = [median(dT(m)) std(d(m)) sum(m)]; %#ok<AGROW>
    end
    R.bins = r;
    q = polyfit(r(:,1).^2, r(:,2).^2, 1);
    R.gradient_free = sqrt(max(q(2), 0));
    R.gradient_slope = sqrt(max(q(1), 0));
    R.sigma_ind = R.gradient_free / sqrt(2);
    fprintf('\n  var(native - regridded) = %.5f + %.5f dT3x3^2  over %d bins\n', ...
            q(2), q(1), size(r,1));
    fprintf('    gradient-free part  %.4f degC -> independent per-sample noise <= %.4f\n', ...
            R.gradient_free, R.sigma_ind);
    fprintf('    gradient part       %.4f * dT3x3\n', R.gradient_slope);

    for nm = ["regridded (natural)" "native (raw sample)"]
        if nm == "native (raw sample)", A = An; else, A = Ag; end
        s = solve3(var(A-M), var(A-B), var(M-B));
        R.(matlab.lang.makeValidName(nm)) = s;
        fprintf('  %-22s  sigma_A %.4f  sigma_M %.4f  sigma_B %.4f\n', nm, s);
    end
    sa = R.native_rawSample_(1); sg = R.regridded_natural_(1);
    fprintf(['\n  the regridding lowers sigma_AMSR-E by %.4f degC, %.1f%% -- which is\n' ...
             '  what an interpolant can take from the %.1f%% of sigma_A''s variance that\n' ...
             '  is independent between neighbouring samples.\n'], ...
            sa - sg, 100*(1 - sg/sa), 100*R.sigma_ind^2/sa^2);
end

function v = solve3(VAM, VAB, VMB)
    v = sqrt(max(0.5*[VAM+VAB-VMB, VAM+VMB-VAB, VAB+VMB-VAM], NaN));
end
