function T = dT3x3_aggregation_bias(varargin)
%DT3X3_AGGREGATION_BIAS  Predicted bias from reporting a bin's sigma at its median.
%
%   T = DT3X3_AGGREGATION_BIAS() computes, for each equal-count decile of
%   dT3x3, how much the recovered sigma_buoy should exceed the sigma belonging
%   to the decile's median, given the decile's own distribution of dT3x3 and a
%   linear sigma(dT3x3). It is Peter's correction, done exactly rather than
%   histogram-by-histogram: the distribution used is the matchups themselves, so
%   no binning of the binning is involved.
%
%   THE ARITHMETIC. Solving the three-way system on a pooled bin gives pairwise
%   variances that are weighted means over the bin, so to the extent that the
%   mean differences are constant within it,
%
%       sigma_bin^2  =  < sigma(t)^2 >   over the matchups t in the bin,
%
%   where sigma(t) = a + b*t is the relation measured on fixed-width bins, which
%   are narrow enough for this effect to be negligible in them. Hence
%
%       predicted bias  =  sqrt( < (a + b*t)^2 > )  -  ( a + b*median(t) ),
%
%   which is positive whenever the bin has any spread at all -- by Jensen for the
%   square, plus whatever the mean-minus-median contributes. The equivalent
%   statement on the other axis is that the point belongs not at median(t) but at
%
%       t_eff  =  ( sqrt( < (a + b*t)^2 > ) - a ) / b,
%
%   which is what the function also reports.
%
%   The check that matters is the last column: the predicted bias against the one
%   actually measured, sigma_bin - (a + b*median). If they agree, the curvature
%   seen on equal-count deciles is fully accounted for by the binning.
%
%   Name/value arguments:
%     'Slope', 'Intercept'  the sigma(dT3x3) relation to use. Defaults are the
%                           fixed-0.05-degC-bin fit of THREE_WAY_BY_3X3_RANGE,
%                           b = 0.2436 and a = 0.1175.
%     'Edges'               bin edges; default the deciles of the clipped table.
%
%   See also THREE_WAY_BY_3X3_RANGE, MODIS_3X3_RANGE_HIST.

    p = inputParser;
    p.addParameter('Slope', 0.2436, @isscalar);
    p.addParameter('Intercept', 0.1175, @isscalar);
    p.addParameter('Edges', [], @isnumeric);
    p.parse(varargin{:});
    a = p.Results.Intercept;
    b = p.Results.Slope;

    P = build_preclip_matchups();
    A = P.l2eqa_amsre_sst;  M = P.conv_modis_sst_cs;  B = P.buoy_sst;
    ok = isfinite(A) & isfinite(M) & isfinite(B);
    X  = reshape(cell2mat(P.l2eqa_modis_3x3), 9, [])';
    dT = max(X, [], 2) - min(X, [], 2);
    idx = find(ok);
    k   = iterative_clip(A(ok) - M(ok), 3);
    keep = false(size(ok));  keep(idx(k)) = true;
    A = A(keep); M = M(keep); B = B(keep); dT = dT(keep);

    e = p.Results.Edges;
    if isempty(e), e = [0 prctile(dT, 10:10:90) inf]; end

    fprintf('\ndT3x3_aggregation_bias: sigma(t) = %.4f + %.4f t\n', a, b);
    fprintf(['  bin        N   median    t_eff   sigma at    sigma      predicted   ' ...
             'measured\n']);
    fprintf(['                            median   predicted   measured    bias      ' ...
             'bias\n']);
    rows = cell(0,1);
    for j = 1:numel(e)-1
        m = dT >= e(j) & dT < e(j+1);
        if ~any(m), continue; end
        t   = dT(m);
        sPred = sqrt(mean((a + b*t).^2));       % what the pooled bin should give
        sMed  = a + b*median(t);                % what is plotted against
        tEff  = (sPred - a) / b;
        sMeas = three_way_buoy(A(m), M(m), B(m));
        rows{end+1,1} = table(j, sum(m), median(t), tEff, sMed, sPred, sMeas, ...
                              sPred - sMed, sMeas - sMed, ...
                              'VariableNames', {'bin','N','median','t_eff', ...
                              'sigma_at_median','sigma_predicted','sigma_measured', ...
                              'bias_predicted','bias_measured'}); %#ok<AGROW>
        fprintf('  %3d %9d  %6.3f  %7.3f   %7.4f   %7.4f   %7.4f   %+8.4f  %+8.4f\n', ...
                j, sum(m), median(t), tEff, sMed, sPred, sMeas, ...
                sPred - sMed, sMeas - sMed);
    end
    T = vertcat(rows{:});
    fprintf(['\n  the last two columns are the test: predicted bias is what the ' ...
             'binning alone should\n  produce, measured bias is what the data ' ...
             'actually show above the line.\n']);
end

% ---------------------------------------------------------------------------
function s = three_way_buoy(A, M, B)
    v2 = 0.5 * (var(A-B) + var(M-B) - var(A-M));
    s  = sqrt(max(v2, NaN));
end
