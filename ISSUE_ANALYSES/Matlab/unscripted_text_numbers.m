function out = unscripted_text_numbers(varargin)
% UNSCRIPTED_TEXT_NUMBERS  Task #38: the numbers in the text that no script produced.
%
%   OUT = UNSCRIPTED_TEXT_NUMBERS(Name, Value) computes and prints, for one matchup
%   generation, each number the manuscript states without a table or figure behind it
%   (inventory in ISSUE_ANALYSES/lonfix_regeneration/README.md):
%
%     'platform'   Sec 5   sd(A-B), sd(M-B) by iQuam platform type, on the cascade
%                          without the platform filter (stages 2-4, cool skin), both
%                          unclipped and after the iterative 3-sigma clip within type
%     'unique'     Sec 6.1 matchups per unique buoy observation, and the share of
%                          observations matched to more than one orbit; a buoy
%                          observation is a unique (buoy_lat, buoy_lon, buoy_time_unix),
%                          counted within each year file; raw rows and filtered rows
%     'bootstrap'  Sec 7.1 95 % bootstrap CI width of the headline sigmas, B resamples
%     'bounds'     Sec 7.1 the upper bounds from a non-negative buoy variance, plus
%                          sd(A-B) and sd(M-B) on the filtered table
%     'lenient'    Sec 7.3 three-way sigma on the cloudbin table with NaN <= 4, clipped
%                          once over that whole set
%     'spread'     Sec 6.7 sd of the per-bin sigma(A-B) within each region (mean of
%                          the six) and over the whole occupied grid; R3's range
%     'windmatch'  Sec 7.2 R6's share of the 60S-10S matchups, and the day-minus-night
%                          mean wind there (Figure 7, wind_matched_day_night)
%
%   Options: 'Generation' ('lonfix' default | 'v2'), 'Parts' (cellstr, default all),
%   'Bootstrap' (1000), 'Years' (annual caches pooled for 'spread'; default 2002:2011),
%   'Seed' (42). Each part is wrapped so one failure does not stop the others.

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('Parts', {'platform', 'unique', 'bootstrap', 'bounds', 'lenient', ...
                             'spread', 'windmatch'}, @iscellstr);
    p.addParameter('Bootstrap', 1000, @(x) isscalar(x) && x > 0);
    p.addParameter('Years', 2002:2011, @isnumeric);
    p.addParameter('Seed', 42, @isscalar);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));
    fprintf('generation %s\n', G.name);
    if ~isempty(G.period), fprintf('study period %d-%02d to %d-%02d (D66)\n', G.period); end
    out = struct();
    for k = 1:numel(o.Parts)
        fprintf('\n#### %s\n', o.Parts{k});  t = tic;
        try
            out.(o.Parts{k}) = feval(['part_' o.Parts{k}], G, o);
        catch err
            fprintf(2, 'FAILED %s: %s\n', o.Parts{k}, getReport(err, 'extended'));
        end
        fprintf('TIME %s %.1f min\n', o.Parts{k}, toc(t) / 60);
    end
end

% ---------------------------------------------------------------------------------
function T = part_platform(G, ~)
    aCol = G.amsreCol;  parts = {};
    for yr = 2002:2011
        X = read_matchup_year(G, yr);
        if isempty(X), continue, end
        X = X(cellfun(@(c) ~any(isnan(c)), X.l2eqa_modis_3x3), :);
        X = X(~isnan(X.buoy_sst) & ~isnan(X.(aCol)) & ~isnan(X.l2eqa_conv_modis_sst) ...
              & ~isnan(X.l2eqa_amsre_wind_speed), :);
        X = X(~((X.l2eqa_local_hour >= 10 & X.l2eqa_local_hour <= 16) ...
                & X.l2eqa_amsre_wind_speed < 6), :);
        parts{end+1} = table(X.(aCol), ...
            X.l2eqa_conv_modis_sst - (-0.14 - 0.30 .* exp(-X.l2eqa_amsre_wind_speed ./ 3.7)), ...
            X.buoy_sst, double(X.buoy_platform_type), X.orbit_number, X.l2eqa_row, X.l2eqa_col, ...
            X.time_diff_hours, X.distance_km, X.buoy_lat, X.buoy_lon, X.buoy_time_unix, ...
            double(X.buoy_platform_type), 'VariableNames', {'A', 'M', 'B', 'pt', ...
            'orbit_number', 'l2eqa_row', 'l2eqa_col', 'time_diff_hours', 'distance_km', ...
            'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'buoy_platform_type'}); %#ok<AGROW>
    end
    D = vertcat(parts{:});
    if isfield(G, 'onePerCell') && G.onePerCell        % D85: one row per satellite cell, within each type
        P = {};
        for t = unique(D.pt)'
            Q = one_per_satellite_cell(D(D.pt == t, :));
            if isfield(G, 'onePerBuoy') && G.onePerBuoy, Q = one_per_buoy_per_orbit(Q, 'Rule', G.buoyRule); end   % D87
            P{end+1} = Q; %#ok<AGROW>
        end
        D = vertcat(P{:});
    end
    types = unique(D.pt)';
    T = table('Size', [numel(types) 6], 'VariableTypes', repmat({'double'}, 1, 6), ...
        'VariableNames', {'type', 'N', 'sdAB', 'sdMB', 'sdAB_clip', 'sdMB_clip'});
    fprintf('type          N    sd(A-B)  sd(M-B)  | clipped within type: sd(A-B)  sd(M-B)\n');
    for i = 1:numel(types)
        k = D.pt == types(i);  A = D.A(k);  M = D.M(k);  B = D.B(k);
        kc = iterative_clip(A - M, 3);
        T(i, :) = {types(i), nnz(k), std(A - B), std(M - B), std(A(kc) - B(kc)), std(M(kc) - B(kc))};
        fprintf('%4d %10d %9.3f %8.3f  | %26.3f %8.3f\n', T{i, :});
    end
end

% ---------------------------------------------------------------------------------
function S = part_unique(G, ~)
    nRaw = 0; uRaw = 0; multRaw = 0;
    for yr = 2002:2011
        X = read_matchup_year(G, yr);
        if isempty(X), continue, end
        [~, ~, j] = unique([X.buoy_lat X.buoy_lon X.buoy_time_unix], 'rows');
        c = accumarray(j, 1);
        o = accumarray(j, double(X.orbit_number), [], @(v) numel(unique(v)));
        nRaw = nRaw + height(X);  uRaw = uRaw + numel(c);  multRaw = multRaw + nnz(o > 1);
    end
    F = read_matchup_table(G.derived('filtered'), {'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'orbit_number'});
    [~, ~, j] = unique([F.buoy_lat F.buoy_lon F.buoy_time_unix], 'rows');
    o = accumarray(j, double(F.orbit_number), [], @(v) numel(unique(v)));
    S = struct('rawRows', nRaw, 'rawObs', uRaw, 'rawPerObs', nRaw / uRaw, 'rawMultiOrbit', multRaw / uRaw, ...
               'filtRows', height(F), 'filtObs', numel(o), 'filtPerObs', height(F) / numel(o), ...
               'filtMultiOrbit', nnz(o > 1) / numel(o));
    fprintf('raw:      %d rows, %d buoy observations, %.4f per observation, %.2f %% on >1 orbit\n', ...
        S.rawRows, S.rawObs, S.rawPerObs, 100 * S.rawMultiOrbit);
    fprintf('filtered: %d rows, %d buoy observations, %.4f per observation, %.2f %% on >1 orbit\n', ...
        S.filtRows, S.filtObs, S.filtPerObs, 100 * S.filtMultiOrbit);
end

% ---------------------------------------------------------------------------------
function S = part_bootstrap(G, o)
    [A, M, B] = headline(G);  n = numel(A);  rng(o.Seed);
    s = zeros(o.Bootstrap, 3);
    for b = 1:o.Bootstrap
        i = randi(n, n, 1);
        sig = three_way_sigma(A(i), M(i), B(i));
        s(b, :) = [sig.A sig.M sig.B];
    end
    q = quantile(s, [0.025 0.975]);
    S = struct('lo', q(1, :), 'hi', q(2, :), 'width', diff(q), 'sd', std(s));
    fprintf('B = %d, N = %d\n95%% CI width: A %.4f  M %.4f  B %.4f degC (bootstrap sd %.4f %.4f %.4f)\n', ...
        o.Bootstrap, n, S.width, S.sd);
end

% ---------------------------------------------------------------------------------
function S = part_bounds(G, ~)
    [A, M, B] = headline(G);
    sig = three_way_sigma(A, M, B);
    sA2 = sig.A^2;  sM2 = sig.M^2;  c = sig.B^2;
    S.sigma = [sig.A sig.M sig.B];
    S.sdAB = std(A - B);  S.sdMB = std(M - B);
    S.c = c;  S.sAmax = sqrt(sA2 + c);  S.sMmax = sqrt(sM2 + c);  S.rmax = c / (S.sAmax * S.sMmax);
    c15 = c - 0.15^2;
    S.c15 = c15;  S.sAmax15 = sqrt(sA2 + c15);  S.sMmax15 = sqrt(sM2 + c15);
    S.rmax15 = c15 / (S.sAmax15 * S.sMmax15);
    fprintf('recovered sigma A %.4f  M %.4f  B %.4f;  sd(A-B) %.4f  sd(M-B) %.4f\n', S.sigma, S.sdAB, S.sdMB);
    fprintf('c <= %.4f degC^2: sigma_A <= %.4f  sigma_M <= %.4f  r_AM <= %.4f\n', c, S.sAmax, S.sMmax, S.rmax);
    fprintf('buoy 0.15 degC: c <= %.4f: sigma_A <= %.4f  sigma_M <= %.4f  r_AM <= %.4f\n', ...
        c15, S.sAmax15, S.sMmax15, S.rmax15);
end

% ---------------------------------------------------------------------------------
function S = part_lenient(G, ~)
    D = read_matchup_table(G.derived('cloudbin'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan'});
    for lim = [0 4]
        k = double(D.n3x3_nan) <= lim;
        A = D.l2eqa_amsre_sst(k);  M = D.conv_modis_sst_cs(k);  B = D.buoy_sst(k);
        [kc, nIt] = iterative_clip(A - M, 3);
        sig = three_way_sigma(A(kc), M(kc), B(kc));
        fprintf('NaN <= %d: pre-clip %d, post-clip %d (%d iterations); sigma %.4f  %.4f  %.4f\n', ...
            lim, nnz(k), nnz(kc), nIt, sig.A, sig.M, sig.B);
        S.(sprintf('nan%d', lim)) = struct('Npre', nnz(k), 'N', nnz(kc), 'sigma', [sig.A sig.M sig.B]);
    end
end

% ---------------------------------------------------------------------------------
function S = part_spread(G, o)
    L = load(fullfile(G.matDir, 'sigma_regions_c8_r64.mat'), 'R');  R = L.R;
    cnt = 0;  s1 = 0;  s2 = 0;
    for y = o.Years
        f = fullfile(G.matDir, sprintf('matchups_filtered_orbitpos_all_%d_c8_r64.mat', y));
        if ~isfile(f), fprintf('  no annual cache for %d\n', y); continue, end
        C = load(f, 'S');
        cnt = cnt + C.S.count;  s1 = s1 + C.S.sumAB;  s2 = s2 + C.S.sumsqAB;
    end
    v = (s2 - s1.^2 ./ max(cnt, 1)) ./ max(cnt - 1, 1);  v(v < 0) = 0;
    sd = sqrt(v);  sd(cnt < R(1).grid.minCount) = NaN;
    occ = isfinite(sd);
    within = nan(1, numel(R));  rng3 = [NaN NaN];
    for k = 1:numel(R)
        x = sd(R(k).mask & occ);
        within(k) = std(x);
        fprintf('%s: %4d bins, per-bin sigma(A-B) %.3f-%.3f, sd %.4f\n', R(k).name, numel(x), min(x), max(x), within(k));
        if strcmp(R(k).name, 'R3'), rng3 = [min(x) max(x)]; end
    end
    S = struct('within', within, 'meanWithin', mean(within), 'whole', std(sd(occ)), 'R3range', rng3, ...
               'nOccupied', nnz(occ), 'nInRegions', nnz(occ & any(cat(3, R.mask), 3)));
    fprintf('years %d-%d, bins with >= %d matchups: %d (%d inside a region)\n', ...
        o.Years([1 end]), R(1).grid.minCount, S.nOccupied, S.nInRegions);
    fprintf('mean within-region sd %.4f   whole occupied grid sd %.4f   R3 %.3f-%.3f\n', ...
        S.meanWithin, S.whole, S.R3range);
end

% ---------------------------------------------------------------------------------
function S = part_windmatch(G, ~)
    L = load(fullfile(G.matDir, 'sigma_regions_c8_r64.mat'), 'R');  R = L.R;  g = R(1).grid;
    D = read_matchup_table(G.derived('filtered'), {'l2eqa_lat', 'month', 'is_day', ...
        'l2eqa_amsre_wind_speed', 'l2eqa_col', 'l2eqa_row'});
    ci = floor(double(D.l2eqa_col) / g.colBin) + 1;  ri = floor(double(D.l2eqa_row) / g.rowBin) + 1;
    okb = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;
    inR6 = false(height(D), 1);  m6 = false(g.nColBins, g.nRowBins);   % no R6 under D76
    if any(strcmp({R.name}, 'R6')), m6 = R(strcmp({R.name}, 'R6')).mask; end
    inR6(okb) = m6(sub2ind([g.nColBins g.nRowBins], ci(okb), ri(okb)));
    W = D.l2eqa_amsre_wind_speed;  day = logical(D.is_day);  mon = double(D.month);
    band = D.l2eqa_lat >= -60 & D.l2eqa_lat <= -10 & isfinite(W);
    S.R6share = nnz(band & inR6) / nnz(band);
    S.R6shareDay = nnz(band & inR6) / nnz(band & day);
    S.R6share6 = nnz(band & inR6 & W >= 6) / nnz(band & W >= 6);
    S.dW = mean(W(band & day)) - mean(W(band & ~day));
    S.dWmonthly = mean(arrayfun(@(m) mean(W(band & day & mon == m)) - mean(W(band & ~day & mon == m)), 1:12));
    fprintf('60S-10S: %d matchups; R6 holds %.1f %% of them (%.1f %% of daytime; %.1f %% of those >= 6 m/s)\n', ...
        nnz(band), 100 * S.R6share, 100 * S.R6shareDay, 100 * S.R6share6);
    fprintf('mean wind day - night: %.2f m/s overall, %.2f m/s averaged over the 12 monthly differences\n', ...
        S.dW, S.dWmonthly);
end

% ---------------------------------------------------------------------------------
function [A, M, B] = headline(G)
    D = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst'});
    A = D.l2eqa_amsre_sst;  M = D.conv_modis_sst_cs;  B = D.buoy_sst;
end
