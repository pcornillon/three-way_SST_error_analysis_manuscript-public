function season_trim_check
% SEASON_TRIM_CHECK  Task #38: what trimming the record to whole seasons does.
%
%   Compares Table 4 (24 region x season strata) and the pooled Table 3 sigmas on
%   the lonfix filtered matchups over the full record (Jul 2002 - Oct 2011, D65)
%   against the record trimmed to whole seasons, Sep 2002 - Aug 2011 (SON 2002
%   through JJA 2011: nine of each season). The trimmed set is a subset of the
%   filtered table; the iterative 3-sigma clip is not re-run on it.

    G = matchup_source('lonfix');
    L = load(fullfile(G.matDir, 'sigma_regions_c8_r64.mat'), 'R');  R = L.R;
    Ta = readtable(fullfile(G.matDir, 'region_season_three_way.csv'));
    inTrim = @(D) (D.year*12 + D.month >= 2002*12 + 9) & (D.year*12 + D.month <= 2011*12 + 8);
    Tt = region_season_three_way('Generation', 'lonfix', 'Regions', R, ...
        'Source', 'matchups', 'ExtraVars', {'year'}, 'Select', inTrim, ...
        'OutName', 'region_season_three_way_son2002_jja2011');

    fprintf('\n#### Table 4: full record minus Sep2002-Aug2011 (degC)\n');
    fprintf('reg sea      N_full    N_trim    dSigA    dSigM    dSigB\n');
    d = [Ta.sigA - Tt.sigA, Ta.sigM - Tt.sigM, Ta.sigB - Tt.sigB];
    for i = 1:height(Ta)
        fprintf('%s %s %9d %9d %+8.4f %+8.4f %+8.4f\n', string(Ta.region(i)), ...
            string(Ta.season(i)), Ta.N(i), Tt.N(i), d(i, :));
    end
    fprintf('max |d|: A %.4f  M %.4f  B %.4f\n', max(abs(d)));

    % months per season in the trimmed set
    f = G.derived('filtered');
    avail = alias_amsre_column(string(parquetinfo(f).VariableNames));
    want = intersect(["year" "month" "l2eqa_amsre_sst" "buoy_sst" "conv_modis_sst_cs" ...
                      "l2eqa_conv_modis_sst" "l2eqa_amsre_wind_speed"], avail, 'stable');
    D = read_matchup_table(f, cellstr(want));
    if ~ismember('conv_modis_sst_cs', D.Properties.VariableNames)
        D.conv_modis_sst_cs = D.l2eqa_conv_modis_sst - (-0.14 - 0.30 .* exp(-D.l2eqa_amsre_wind_speed ./ 3.7));
    end
    k = inTrim(D);
    ym = unique([D.year(k) D.month(k)], 'rows');
    S = struct('DJF', [12 1 2], 'MAM', [3 4 5], 'JJA', [6 7 8], 'SON', [9 10 11]);
    for s = fieldnames(S)'
        fprintf('%s: %d months in trimmed record\n', s{1}, nnz(ismember(ym(:,2), S.(s{1}))));
    end

    % pooled Table 3 sigmas, full vs trimmed
    fprintf('\n#### Table 3 (All), full vs trimmed\n');
    for lab = {'full', 'trim'}
        if strcmp(lab{1}, 'full'), m = true(height(D), 1); else, m = k; end
        A = D.l2eqa_amsre_sst(m); M = D.conv_modis_sst_cs(m); B = D.buoy_sst(m);
        sig = three_way_sigma(A, M, B);   % difference-variance form, Eq. tc_solution
        sA = sig.A;  sM = sig.M;  sB = sig.B;
        fprintf('%s N %d  sigA %.4f  sigM %.4f  sigB %.4f\n', lab{1}, nnz(m), sA, sM, sB);
    end
end
