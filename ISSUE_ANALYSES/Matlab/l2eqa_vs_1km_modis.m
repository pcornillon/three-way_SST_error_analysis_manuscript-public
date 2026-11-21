function R = l2eqa_vs_1km_modis(varargin)
% L2EQA_VS_1KM_MODIS  How much does averaging onto the 10 km L2eqa cell remove from 1 km MODIS?
%
%   Diagnostic for Peter's question of 2026-10-11: near nadir an L2eqa cell averages
%   ~8 (across) x ~10 (along) 1 km pixels, so if the 1 km error were independent pixel
%   to pixel the L2eqa sigma_MODIS should be far below the 1 km one, yet the
%   across-track figures show only ~0.04 degC between them. Per 8-px L2eqa column bin:
%
%   (1) filtered lonfix matchups (D66): sd(M1 - Me), M1 = regridded_sst_center,
%       Me = l2eqa_modis_sst; sigma_MODIS for each from the three-way inversion
%       (A = AMSR-E, B = buoy), and the variance difference sigM1^2 - sigMe^2.
%   (2) one year of the raw per-year file ('Year', default 2005), rows with a complete
%       regridded_sst_9x9 block and a finite l2eqa_modis_sst, NOT restricted to the
%       filtered set: the rms within-block sd of the 81 1 km pixels. That is pixel
%       noise plus <9 km geophysical structure, so its square is an upper bound on the
%       white-noise variance an average of those pixels can remove.
%
%   Cool-skin correction is omitted: it is the same additive term for M1 and Me, so it
%   cancels in M1 - Me and does not change either sigma_MODIS... except through the
%   inversion's A - M and M - B, where it is a per-matchup shift shared by both M; it is
%   applied there as in ACROSS_TRACK_INSTRUMENT_PROFILES.

    p = inputParser;
    p.addParameter('Year', 2005, @isscalar);
    p.addParameter('MinCount', 500, @isscalar);
    p.parse(varargin{:});  opt = p.Results;
    G = matchup_source('lonfix');

    % ---- (1) filtered matchups -------------------------------------------
    T = read_matchup_table(G.derived('filtered'), {'l2eqa_col', 'l2eqa_amsre_sst', 'l2eqa_modis_sst', ...
                           'regridded_sst_center', 'buoy_sst', 'l2eqa_amsre_wind_speed'});
    dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
    A = double(T.l2eqa_amsre_sst);  B = double(T.buoy_sst);
    Me = double(T.l2eqa_modis_sst) - dT;  M1 = double(T.regridded_sst_center) - dT;
    ci = floor(double(T.l2eqa_col) / 8) + 1;  clear T
    g = isfinite(A) & isfinite(B) & isfinite(Me) & isfinite(M1);
    A = A(g); B = B(g); Me = Me(g); M1 = M1(g); ci = ci(g);
    nCB = 29;  xc = (((1:nCB)') - 0.5) * 8 - 0.5 - 115.5;
    n = accumarray(ci, 1, [nCB 1]);  ok = n >= opt.MinCount;
    R.x = xc;  R.n = n;  R.sdDiff = nan(nCB, 1);  R.sigMe = nan(nCB, 1);  R.sigM1 = nan(nCB, 1);
    R.sdMeB = nan(nCB, 1);  R.sdM1B = nan(nCB, 1);
    for c = find(ok)'
        k = ci == c;
        R.sdDiff(c) = std(M1(k) - Me(k));
        R.sigMe(c) = sigM(A(k), Me(k), B(k));  R.sigM1(c) = sigM(A(k), M1(k), B(k));
        R.sdMeB(c) = std(Me(k) - B(k));  R.sdM1B(c) = std(M1(k) - B(k));
    end

    % ---- (2) within-9x9 spread, one year -------------------------------------
    f = fullfile(G.dataDir, sprintf('matchups_%d.parquet', opt.Year));
    S = parquetread(f, 'SelectedVariableNames', {'l2eqa_col', 'l2eqa_modis_sst', 'regridded_sst_center'});
    ds = parquetDatastore(f, 'SelectedVariableNames', {'regridded_sst_9x9'}, 'ReadSize', 'rowgroup');
    nr = height(S);  wsd = nan(nr, 1);  bm = nan(nr, 1);  r = 0;
    while hasdata(ds)
        Tb = read(ds);  cc = Tb.regridded_sst_9x9;  m = numel(cc);
        for i = 1:m
            x = cc{i};
            if numel(x) == 81 && ~any(isnan(x(:))), wsd(r + i) = std(x(:));  bm(r + i) = mean(x(:)); end
        end
        r = r + m;
    end
    if r ~= nr, error('9x9 column has %d rows, table %d', r, nr); end
    c2 = floor(double(S.l2eqa_col) / 8) + 1;
    g2 = isfinite(wsd) & isfinite(S.l2eqa_modis_sst) & c2 >= 1 & c2 <= nCB;
    R.n9 = accumarray(c2(g2), 1, [nCB 1]);
    R.rmsWithin9 = sqrt(accumarray(c2(g2), wsd(g2).^2, [nCB 1]) ./ max(R.n9, 1));
    R.sdBlockMeanMinusMe = nan(nCB, 1);
    d = bm - double(S.l2eqa_modis_sst);
    for c = 1:nCB
        k = g2 & c2 == c;
        if nnz(k) >= opt.MinCount, R.sdBlockMeanMinusMe(c) = std(d(k)); end
    end
    R.rmsWithin9(R.n9 < opt.MinCount) = NaN;

    fprintf('\nPer 8-px column bin (x = px from nadir). (1) filtered lonfix, N=%d; (2) raw %d, complete 9x9 blocks %d\n', ...
            numel(A), opt.Year, nnz(g2));
    fprintf('%6s %8s | %8s %8s %8s %10s | %8s %8s | %7s %9s %9s\n', 'x', 'N', 'sd(M1-Me)', 'sigM1', 'sigMe', ...
            'sqrt(dVar)', 'sdM1B', 'sdMeB', 'N9', 'rms sd9x9', 'sd(m9-Me)');
    for c = 1:nCB
        if ~ok(c) && R.n9(c) < opt.MinCount, continue; end
        fprintf('%6.0f %8d | %8.4f %8.4f %8.4f %10.4f | %8.4f %8.4f | %7d %9.4f %9.4f\n', xc(c), n(c), ...
            R.sdDiff(c), R.sigM1(c), R.sigMe(c), sqrt(max(R.sigM1(c)^2 - R.sigMe(c)^2, 0)), ...
            R.sdM1B(c), R.sdMeB(c), R.n9(c), R.rmsWithin9(c), R.sdBlockMeanMinusMe(c));
    end
end

function s = sigM(A, M, B)
    V = [var(A - M), var(A - B), var(M - B)];
    s = sqrt(max(0.5 * (V(1) + V(3) - V(2)), 0));
end
