function R = between_bin_error_covariance(varargin)
% BETWEEN_BIN_ERROR_COVARIANCE  Sign of the part of c_AM that is explained by a binning variable.
%
%   R = BETWEEN_BIN_ERROR_COVARIANCE() bins the filtered matchups by one variable X at a time and,
%   over the bins with at least MinN matchups, computes the N-weighted covariance and correlation
%   of the bin means bA = mean(A-B | X) and bM = mean(M-B | X). By the law of total covariance,
%       Cov(eA, eM) = E[ Cov(eA, eM | X) ] + Cov( E[eA | X], E[eM | X] ),
%   and if the buoy error and the representativeness term do not vary in the mean with X,
%   Cov(bA, bM) estimates the second (between-bin) term: the part of c_AM carried by errors that
%   both satellites share through X. Its sign is what the data can say about the sign of c_AM;
%   the within-bin term stays unidentified. A buoy mean error that varies with X adds
%   Var(E[eB | X]) >= 0, so a positive value is an upper estimate and a negative one is not
%   produced by it. Peter, LOG.md P746.
%
%   Prints, per binning: bins used, matchups in them, Cov(bA, bM) (degC^2), corr(bA, bM),
%   sd(bA), sd(bM); and, for scale, the pooled Cov(A-B, M-B) = c_AM + sigma_buoy^2 + sigma_delta^2
%   (under c_AB = c_MB = 0).
%
%   Also prints the bounds that hold for either sign of c_AM: sigma_A <= sd(A-B), sigma_M <= sd(M-B)
%   (c_AB = c_MB = 0), and, since sd(A-M) <= sigma_A + sigma_M, sigma_A >= sd(A-M) - sd(M-B) and
%   sigma_M >= sd(A-M) - sd(A-B). Each stratum mean is taken relative to the N-weighted mean of
%   the binned matchups (the dataset mean), P746.
%
%   Options: 'Generation' ('pcmask1c'), 'MinN' (200).
%   Issue ISSUE_ANALYSES/sign_of_cAM/.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('MinN', 200);
    p.parse(varargin{:});  o = p.Results;
    S = matchup_source(o.Generation);
    F = parquetread(fullfile(S.outDir, ['matchups_filtered' S.tag '.parquet']), 'SelectedVariableNames', ...
        {S.amsreCol, 'conv_modis_sst_cs', 'buoy_sst', 'buoy_lat', 'buoy_lon', 'l2eqa_amsre_wind_speed', ...
         'l2eqa_col', 'is_day', 'month', 'l2eqa_local_hour', 'distance_km', 'time_diff_hours', 'buoy_platform_type'});
    A = double(F.(S.amsreCol));  M = double(F.conv_modis_sst_cs);  B = double(F.buoy_sst);
    dA = A - B;  dM = M - B;
    c = cov(dA, dM);
    fprintf('filtered %s: N = %d; pooled Cov(A-B, M-B) = %.4f degC^2 (= c_AM + sigma_buoy^2 + sigma_delta^2)\n', ...
        o.Generation, numel(A), c(1, 2));
    fprintf('pooled mean(A-B) = %.3f, mean(M-B) = %.3f degC\n', mean(dA), mean(dM));
    sAB = std(dA);  sMB = std(dM);  sAM = std(A - M);
    fprintf('sd(A-B) %.4f, sd(M-B) %.4f, sd(A-M) %.4f degC\n', sAB, sMB, sAM);
    fprintf('bounds for any sign of c_AM: sigma_A in [%.3f, %.3f], sigma_M in [%.3f, %.3f] degC\n', ...
        max(sAM - sMB, 0), sAB, max(sAM - sAB, 0), sMB);
    fprintf('   (upper: c_AB = c_MB = 0; lower: sd(A-M) <= sigma_A + sigma_M, with the other upper bound)\n\n');

    lat = double(F.buoy_lat);  lon = double(F.buoy_lon);
    sst = B;  wind = double(F.l2eqa_amsre_wind_speed);  col = double(F.l2eqa_col);
    G = {
        'buoy SST, 1 degC',                     floor(sst);
        'AMSR-E wind, 1 m/s',                   floor(wind);
        'latitude, 5 deg',                      floor(lat / 5);
        'lat x lon, 10 deg',                    floor(lat / 10) * 1000 + floor(mod(lon, 360) / 10);
        'lat x lon, 3 deg',                     floor(lat / 3) * 1000 + floor(mod(lon, 360) / 3);
        'buoy SST 2 degC x wind 1 m/s',         floor(sst / 2) * 100 + floor(wind);
        'across-track, 8 L2eqa columns',        floor(col / 8);
        'month of year',                        double(F.month);
        'day / night',                          double(F.is_day);
        'local hour',                           floor(double(F.l2eqa_local_hour));
        'latitude 5 deg x day/night',           floor(lat / 5) * 10 + double(F.is_day);
        'distance, 2.5 km',                     floor(double(F.distance_km) / 2.5);
        'platform type',                        double(F.buoy_platform_type)};
    fprintf('%-34s %6s %8s %11s %8s %7s %7s\n', 'binning X', 'bins', 'N', 'Cov(bA,bM)', 'corr', 'sd bA', 'sd bM');
    R = struct('name', {}, 'nBins', {}, 'N', {}, 'cov', {}, 'corr', {}, 'sdA', {}, 'sdM', {});
    for g = 1:size(G, 1)
        x = G{g, 2};  ok = isfinite(x) & isfinite(dA) & isfinite(dM);
        [~, ~, k] = unique(x(ok));
        n = accumarray(k, 1);  mA = accumarray(k, dA(ok)) ./ n;  mM = accumarray(k, dM(ok)) ./ n;
        u = n >= o.MinN;  w = n(u) / sum(n(u));
        a = mA(u) - sum(w .* mA(u));  m = mM(u) - sum(w .* mM(u));
        cv = sum(w .* a .* m);  sa = sqrt(sum(w .* a .^ 2));  sm = sqrt(sum(w .* m .^ 2));
        fprintf('%-34s %6d %8d %11.5f %8.2f %7.3f %7.3f\n', G{g, 1}, sum(u), sum(n(u)), cv, cv / (sa * sm), sa, sm);
        R(end + 1) = struct('name', G{g, 1}, 'nBins', sum(u), 'N', sum(n(u)), 'cov', cv, ...
            'corr', cv / (sa * sm), 'sdA', sa, 'sdM', sm); %#ok<AGROW>
    end

    % the 3x3 invalid-cell count: cloudbin table (cascade without stage 2)
    C = parquetread(fullfile(S.outDir, ['matchups_cloudbin' S.tag '.parquet']), 'SelectedVariableNames', ...
        {S.amsreCol, 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan'});
    dA = double(C.(S.amsreCol)) - double(C.buoy_sst);  dM = double(C.conv_modis_sst_cs) - double(C.buoy_sst);
    [~, ~, k] = unique(double(C.n3x3_nan));
    n = accumarray(k, 1);  mA = accumarray(k, dA) ./ n;  mM = accumarray(k, dM) ./ n;
    u = n >= o.MinN;  w = n(u) / sum(n(u));
    a = mA(u) - sum(w .* mA(u));  m = mM(u) - sum(w .* mM(u));
    cv = sum(w .* a .* m);  sa = sqrt(sum(w .* a .^ 2));  sm = sqrt(sum(w .* m .^ 2));
    fprintf('%-34s %6d %8d %11.5f %8.2f %7.3f %7.3f\n', '3x3 invalid count (cloudbin table)', sum(u), sum(n(u)), cv, cv / (sa * sm), sa, sm);
    q = unique(double(C.n3x3_nan));
    for i = 1:numel(n)
        fprintf('   count %d: mean(A-B) %+.3f, mean(M-B) %+.3f, N %d\n', q(i), mA(i), mM(i), n(i));
    end
end
