function R = cloud_fraction_3x3(varargin)
% CLOUD_FRACTION_3X3  Three-way sigma against the invalid 1 km fraction of the 3x3 L2eqa block.
%
%   R = CLOUD_FRACTION_3X3(Name, Value) rebuilds the cloudbin rows (the filter cascade
%   without stage 2, as BUILD_CLOUDBIN_MATCHUPS) with two extra quantities per matchup:
%     valid1km  the number of valid 1 km MODIS pixels in the nine L2eqa cells of the
%               3x3 neighbourhood, from l2eqa_modis_num_3x3 (L2eqa_MODIS_num_SST in the
%               orbit files);
%     total1km  the number of 1 km pixels those nine cells contain, valid or not.
%   and f1km = 1 - valid1km/total1km, the invalid (cloud, glint, land, rejected) fraction.
%
%   total1km is exact, not estimated. In REGRID_MODIS_ORBITS (MODIS_L2 repo) an L2eqa
%   cell is a fixed block of the bow-tie-regridded 1 km array: 11 scan lines by the
%   along-scan pixels pixStart:pixEnd of its column, which GET_MODIS_ELEMENTS_FOR_L2EQA_GRID
%   sets from one near-equatorial scan line. The block size therefore depends only on the
%   column. It is computed here from 'WidthOrbit', but some stored counts exceed that value
%   (the builder took pixStart/pixEnd from its own first orbit), so the block size used is
%   the largest count stored for any cell in the column; both are saved (blk, blkGeo).
%
%   The three-way sigmas are then solved in bins of f1km ('Edges'), with the iterative
%   3-sigma clip of A-M applied within each bin, as PLOT_CLOUD_PROXIMITY 'perbin'; and
%   the same within the 0-NaN bin alone, by latitude zone and by season.
%
%   Options: 'Generation' (default 'pcmask'), 'Edges', 'WidthOrbit', 'MinN' (default 2000).
%   Saves R to <three-way-analysis>/<Generation>/cloud_fraction_3x3.mat, and the per-matchup
%   rows (A, M, B, nnan, f1km, fc, fminvalid, lat, month, day) to cloud_fraction_3x3_rows.mat:
%   fc = invalid 1 km fraction of the centre cell alone; fminvalid = smallest valid fraction
%   among the nine cells that hold any valid pixel.
%   Used by: ISSUE_ANALYSES/cloud_fraction_1km/ (Peter, LOG P681).
%   See also BUILD_CLOUDBIN_MATCHUPS, PLOT_CLOUD_PROXIMITY.

    p = inputParser;
    p.addParameter('Generation', 'pcmask', @(x) ischar(x) || isstring(x));
    p.addParameter('Edges', [0 0.005 0.01 0.02 0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0001]);
    p.addParameter('WidthOrbit', ['/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/2005/03/' ...
        'AQUA_MODIS_orbit_015025_20050301T001853_L2_SST-URI_24-2.nc4'], @ischar);
    p.addParameter('MinN', 2000);
    p.parse(varargin{:});  o = p.Results;
    gen = char(o.Generation);

    %% Block size of each of the 232 L2eqa columns
    w = column_widths(o.WidthOrbit);              % 1 x 232, along-scan pixels per cell
    blk = 11 * w;                                 % 1 km pixels per cell

    %% Cloudbin rows with the 1 km counts
    S = matchup_source(gen);  aCol = S.amsreCol;
    parts = cell(1, 10);
    for k = 1:10
        T = read_matchup_year(S, 2001 + k);
        if isempty(T), continue, end
        T = T(ismember(T.buoy_platform_type, [2 3]), :);
        T = T(~isnan(T.buoy_sst) & ~isnan(T.(aCol)) & ~isnan(T.l2eqa_conv_modis_sst) ...
            & ~isnan(T.l2eqa_amsre_wind_speed), :);
        h = T.l2eqa_local_hour;  ws = T.l2eqa_amsre_wind_speed;
        T = T(~((h >= 10 & h <= 16) & (ws < 6)), :);
        dT = -0.14 - 0.30 .* exp(-ws(~((h >= 10 & h <= 16) & (ws < 6))) ./ 3.7);
        X = reshape(cell2mat(T.l2eqa_modis_3x3), 9, [])';
        Nm = reshape(double(cell2mat(T.l2eqa_modis_num_3x3)), 9, [])';
        parts{k} = table(double(T.(aCol)), double(T.l2eqa_conv_modis_sst) - dT, double(T.buoy_sst), ...
            sum(isnan(X), 2), Nm, double(T.l2eqa_col), double(T.l2eqa_lat), double(T.month), ...
            logical(T.is_day), 'VariableNames', {'A', 'M', 'B', 'nnan', 'num', 'col', 'lat', 'month', 'day'});
        fprintf('%d: %d rows\n', 2001 + k, height(parts{k}));
    end
    C = vertcat(parts{:});  clear parts T X Nm

    %% Which of the nine entries lies in which column: test both flattening orders
    c = C.col + 1;                                % MATLAB column (matchup_index_convention)
    ok = c >= 2 & c <= 231;
    off.rowmajor = repmat([-1 0 1], 1, 3);        % entries 1-3 = first row, columns c-1..c+1
    off.colmajor = kron([-1 0 1], [1 1 1]);       % entries 1-3 = first column
    for nm = {'rowmajor', 'colmajor'}
        cc = c(ok) + off.(nm{1});  bb = blk(cc);
        viol.(nm{1}) = nnz(C.num(ok, :) > bb);
    end
    [~, best] = min([viol.rowmajor viol.colmajor]);  ord = {'rowmajor', 'colmajor'};  ord = ord{best};
    fprintf('counts above block size: row-major %d, column-major %d -> %s\n', viol.rowmajor, viol.colmajor, ord);
    cc = nan(height(C), 9);  cc(ok, :) = c(ok) + off.(ord);
    % The geometric block sizes of one orbit are exceeded by some stored counts (the
    % builder set pixStart/pixEnd from its own first orbit), so the block size used is
    % the largest count stored for any cell of that column; with ~10^5 cells per column
    % some are fully clear. The geometric value is kept for comparison.
    blkGeo = blk;  v = C.num(ok, :);  q = cc(ok, :);
    blk = accumarray(q(:), v(:), [232 1], @max, NaN)';
    fprintf('\ncolumn  geometric  empirical  (every 10th column with data)\n');
    u = find(~isnan(blk));  fprintf('%5d %9d %9d\n', [u(1:10:end); blkGeo(u(1:10:end)); blk(u(1:10:end))]);
    tot = nan(height(C), 1);  tot(ok) = sum(blk(cc(ok, :)), 2);
    C.valid1km = sum(C.num, 2);  C.total1km = tot;  C.f1km = 1 - C.valid1km ./ C.total1km;
    % centre cell alone (Peter, P685), and the least-filled valid cell of the nine
    bc = nan(height(C), 9);  bc(ok, :) = blk(cc(ok, :));
    C.fc = 1 - C.num(:, 5) ./ bc(:, 5);
    fv = C.num ./ bc;  fv(C.num == 0) = NaN;  C.fminvalid = min(fv, [], 2);
    % largest observed count per column vs block size (centre entries only)
    mx = accumarray(c(ok), C.num(ok, 5), [232 1], @max, NaN);
    used = find(~isnan(mx));
    chk = [used, mx(used), blk(used)'];
    fprintf('columns where the largest centre count equals the block size: %d of %d\n', ...
        nnz(chk(:, 2) == chk(:, 3)), numel(used));
    C = C(ok, :);

    %% Sigma by f1km: all rows, and the 0-NaN rows only
    e = o.Edges;  nb = numel(e) - 1;
    R.all = solve_bins(C, true(height(C), 1), e, o.MinN);
    R.zero = solve_bins(C, C.nnan == 0, e, o.MinN);
    % sigma_MODIS by NaN count within f1km bins (which measure carries the information)
    R.cross = nan(9, nb);  R.crossN = zeros(9, nb);
    fb = discretize(C.f1km, e);
    for n = 0:8
        for j = 1:nb
            k = C.nnan == n & fb == j;
            if nnz(k) < o.MinN, R.crossN(n + 1, j) = nnz(k); continue, end
            [s, N] = clip_solve(C(k, :));  R.cross(n + 1, j) = s(2);  R.crossN(n + 1, j) = N;
        end
    end
    % 0-NaN rows: lowest vs highest f1km, by latitude zone and by season
    Z = C(C.nnan == 0, :);
    lo = Z.f1km <= 0.01;  hi = Z.f1km > 0.2;
    zones = [-70 -40; -40 -20; -20 20; 20 40; 40 80];
    seas = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};  sn = {'DJF', 'MAM', 'JJA', 'SON'};
    rows = {};
    for z = 1:size(zones, 1)
        in = Z.lat >= zones(z, 1) & Z.lat < zones(z, 2);
        rows(end + 1, :) = [{sprintf('%d..%d', zones(z, :))}, pair(Z, in & lo, in & hi)]; %#ok<AGROW>
    end
    for s = 1:4
        in = ismember(Z.month, seas{s});
        rows(end + 1, :) = [sn(s), pair(Z, in & lo, in & hi)]; %#ok<AGROW>
    end
    R.strata = cell2table(rows, 'VariableNames', {'stratum', 'N_lo', 'sigM_lo', 'N_hi', 'sigM_hi'});
    R.blk = blk;  R.blkGeo = blkGeo;  R.edges = e;  R.order = ord;  R.viol = viol;  R.widthcheck = chk;  R.gen = gen;
    R.f1km_by_nnan = splitapply(@(x) prctile(x, [10 50 90]), C.f1km, C.nnan + 1);

    out = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', gen);
    if ~isfolder(out), mkdir(out); end
    save(fullfile(out, 'cloud_fraction_3x3.mat'), 'R');
    rows = C(:, {'A', 'M', 'B', 'nnan', 'f1km', 'fc', 'fminvalid', 'lat', 'month', 'day'});   % for CLOUD_FRACTION_CUTS
    save(fullfile(out, 'cloud_fraction_3x3_rows.mat'), 'rows', '-v7.3');
    report(R);
end

function w = column_widths(f)
% along-scan pixel count of each L2eqa column, as GET_MODIS_ELEMENTS_FOR_L2EQA_GRID
    lat = ncread(f, 'latitude');  lon = ncread(f, 'longitude');          % 1354 x ny
    j0 = 20000;  [~, i] = min(abs(lat(677, j0:end)));  iEq = i + j0 - 1;
    [sm, em, sp, ep] = get_MODIS_elements_for_L2eqa_grid(double(lat(:, iEq)), double(lon(:, iEq)));
    nm = numel(sm);
    w = nan(1, 2 * nm);
    w(1:nm) = fliplr(em - sm + 1);                % columns 1..nm hold iPix nm..1 (numNewPixsm-iPix+1)
    w(nm + 1:end) = ep - sp + 1;
end

function B = solve_bins(C, sel, e, minN)
    nb = numel(e) - 1;  fb = discretize(C.f1km, e);
    B = table(e(1:end-1)', e(2:end)', zeros(nb, 1), nan(nb, 3), nan(nb, 1), ...
        'VariableNames', {'f_lo', 'f_hi', 'N', 'sigma_AMB', 'mean_nnan'});
    for j = 1:nb
        k = sel & fb == j;
        B.mean_nnan(j) = mean(C.nnan(k));
        if nnz(k) < minN, B.N(j) = nnz(k); continue, end
        [s, N] = clip_solve(C(k, :));  B.N(j) = N;  B.sigma_AMB(j, :) = s;
    end
end

function [s, N] = clip_solve(T)
    keep = iterative_clip(T.A - T.M, 3);
    g = three_way_sigma(T.A(keep), T.M(keep), T.B(keep));
    s = [g.A g.M g.B];  N = nnz(keep);
end

function c = pair(Z, a, b)
    [sa, na] = clip_solve(Z(a, :));  [sb, nb] = clip_solve(Z(b, :));
    c = {na, sa(2), nb, sb(2)};
end

function report(R)
    fprintf('\nflattening order of the 3x3: %s\n', R.order);
    fprintf('\nf1km percentiles (10/50/90) by NaN count 0..8:\n');  disp(R.f1km_by_nnan)
    fprintf('\nAll cloudbin rows, sigma by invalid 1 km fraction (clip within bin):\n');  disp(R.all)
    fprintf('\n0-NaN rows only:\n');  disp(R.zero)
    fprintf('\nsigma_MODIS by NaN count (rows 0..8) x f1km bin (columns), N >= MinN:\n');
    disp(round(R.cross, 3))
    fprintf('\n0-NaN rows, f1km <= 0.01 vs f1km > 0.2:\n');  disp(R.strata)
end
