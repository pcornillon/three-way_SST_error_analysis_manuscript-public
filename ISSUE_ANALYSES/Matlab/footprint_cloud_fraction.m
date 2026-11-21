function F = footprint_cloud_fraction(varargin)
% FOOTPRINT_CLOUD_FRACTION  Footprint-weighted invalid 1 km fraction at each matchup.
%
%   F = FOOTPRINT_CLOUD_FRACTION(Name, Value) takes the cloudbin rows (filter cascade
%   without stage 2) of a generation, visits their orbits in random order (seed 1), and
%   for every matchup in a visited orbit computes
%     ffp      sum_k W_k (1 - num_k / blk_k) / sum_k W_k
%     fnanfp   sum_k W_k [num_k == 0] / sum_k W_k
%   over the L2eqa cells k under the AMSR-E footprint kernel, where num_k is
%   L2eqa_MODIS_num_SST from the orbit file, blk_k the number of 1 km pixels in the cell
%   (per column, from CLOUD_FRACTION_3X3), and W_k the kernel weight.
%
%   The kernel and its orientation follow CONVOLVE_POINTS_EXPLICIT in
%   MODIS_L2/Main_Programs/merge_rss_from_project_with_stats.m, whose helper functions are
%   copied below unchanged. One simplification: the kernel is centred on the matchup's
%   L2eqa cell rather than on an AMSR-E sample (convolved MODIS is computed at AMSR-E
%   samples and then regridded to L2eqa), with the orientation of the nearest AMSR-E
%   sample. The offset is at most about half a 10 km cell.
%
%   Options:
%     'Generation'  default 'pcmask'
%     'Hours'       time budget; stops starting new orbits after it (default 9)
%     'MaxOrbits'   cap on orbits (default Inf); for timing tests
%     'Workers'     0 = serial (default); n > 0 = parfor over batches with n workers
%     'OutFile'     default <three-way-analysis>/<gen>/footprint_cloud_fraction.mat,
%                   rewritten after every batch so a stopped run keeps its results
%     'Cohesion'    true: also read the 1 km field regridded_sst and add, per matchup,
%                   f1fp   footprint-weighted invalid fraction from the 1 km mask itself
%                   cohP   weighted share of adjacent 1 km pixel pairs (next pixel along
%                          scan, next scan line) of the same type, cloud or clear (Peter, P687)
%                   kappa  (cohP - (1 - 2 f (1 - f))) / (2 f (1 - f)), f = f1fp: 0 for a
%                          random arrangement at that cloud fraction, 1 for fully clumped
%                   Ccld, Cclr  the same share for pairs whose first pixel is cloud (clear):
%                          C1 and C2 of Cayula and Cornillon (1992, Eqs 19-23); cohP is their C
%                   Cu, C1u, C2u  C, C1 (cloud), C2 (clear) unweighted, as in the paper: every
%                          pair counts once over the 1 km pixels of the footprint cells (W > 0)
%                   numchk share of footprint cells whose valid-pixel count recomputed from
%                          regridded_sst equals L2eqa_MODIS_num_SST (validation)
%                   default OutFile then footprint_cloud_cohesion.mat
%   Used by: ISSUE_ANALYSES/cloud_fraction_1km/ (Peter, LOG P686, P687).

    p = inputParser;
    p.addParameter('Generation', 'pcmask');
    p.addParameter('Hours', 9);
    p.addParameter('MaxOrbits', Inf);
    p.addParameter('Workers', 0);
    p.addParameter('OutFile', '');
    p.addParameter('Validate', false);   % also recompute convolved MODIS SST, column convchk
    p.addParameter('Cohesion', false);
    p.parse(varargin{:});  o = p.Results;  gen = char(o.Generation);
    cache = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', gen);
    if isempty(o.OutFile)
        o.OutFile = fullfile(cache, 'footprint_cloud_fraction.mat');
        if o.Cohesion, o.OutFile = fullfile(cache, 'footprint_cloud_cohesion.mat'); end
    end
    addpath(fullfile(getenv('HOME'), 'Git_Repos', 'MODIS_L2', 'Functions', 'build_and_fix_orbits_Functions'));
    t0 = tic;

    % kernel, as in merge_rss_from_project_with_stats
    S = load(fullfile(getenv('HOME'), 'Dropbox', 'ComputerPrograms', 'Satellite_Model_SST_Processing', ...
        'Deconvolution', 'footprint_on_10x10_km_grid.mat'));
    K = double(S.AMSR_E_footprint_on_10x10_km_grid);  K(K < 0) = 0;  K = K / sum(K(:));
    Ki = kernel_principal_coords(K);

    % 1 km pixels per cell, per column
    Q = load(fullfile(cache, 'cloud_fraction_3x3.mat'));
    blk = Q.R.blk(:)';  g = isnan(blk);  blk(g) = Q.R.blkGeo(g);

    % matchup rows with their orbit and cell
    M = matchup_rows(gen);
    [orbits, ~, gi] = unique(M.orbit_name);
    rng(1);  order = randperm(numel(orbits));
    nOrb = min(numel(order), o.MaxOrbits);
    fprintf('%d matchups in %d orbits; budget %.2f h, cap %g orbits\n', height(M), numel(orbits), o.Hours, o.MaxOrbits);

    res = cell(numel(orbits), 1);  done = false(numel(orbits), 1);  tOrb = nan(numel(orbits), 1);
    batch = max(1, o.Workers) * 10;
    if o.Workers > 0 && isempty(gcp('nocreate')), parpool(o.Workers); end
    for b0 = 1:batch:nOrb
        if toc(t0) > o.Hours * 3600, break, end
        idx = order(b0:min(nOrb, b0 + batch - 1));
        rows = arrayfun(@(i) find(gi == i), idx, 'UniformOutput', false);
        names = orbits(idx);  out = cell(numel(idx), 1);  tt = nan(numel(idx), 1);
        sub = cellfun(@(r) M(r, {'l2eqa_row', 'l2eqa_col'}), rows, 'UniformOutput', false);
        if o.Workers > 0
            parfor q = 1:numel(idx)
                tq = tic;  out{q} = one_orbit(names(q), sub{q}, K, Ki, blk, o.Validate, o.Cohesion);  tt(q) = toc(tq);
            end
        else
            for q = 1:numel(idx)
                tq = tic;  out{q} = one_orbit(names(q), sub{q}, K, Ki, blk, o.Validate, o.Cohesion);  tt(q) = toc(tq);
            end
        end
        for q = 1:numel(idx)
            res{idx(q)} = [rows{q}, out{q}];  done(idx(q)) = true;  tOrb(idx(q)) = tt(q);
        end
        if mod(b0 - 1, 10 * batch) == 0 || b0 + batch > nOrb
            save_out(o.OutFile, M, res, done, tOrb, toc(t0));
            fprintf('%6d orbits, %7.0f s, %.2f s per orbit (wall)\n', nnz(done), toc(t0), toc(t0) / nnz(done));
        end
    end
    F = save_out(o.OutFile, M, res, done, tOrb, toc(t0));
    fprintf('done: %d orbits, %d matchups, %.0f s\n', nnz(done), height(F.rows), toc(t0));
end

function F = save_out(f, M, res, done, tOrb, el)
    R = vertcat(res{done});
    rows = M(R(:, 1), :);  rows.ffp = R(:, 2);  rows.fnanfp = R(:, 3);  rows.convchk = R(:, 4);
    if size(R, 2) > 4
        rows.f1fp = R(:, 5);  rows.cohP = R(:, 6);  rows.kappa = R(:, 7);  rows.numchk = R(:, 8);
        rows.Ccld = R(:, 9);  rows.Cclr = R(:, 10);
        rows.Cu = R(:, 11);  rows.C1u = R(:, 12);  rows.C2u = R(:, 13);
    end
    F.rows = rows;  F.nOrbits = nnz(done);  F.secPerOrbit = tOrb(done);  F.elapsed = el;
    save(f, 'F', '-v7.3');
end

function v = one_orbit(name, sub, K, Ki, blk, validate, coh)
% [ffp fnanfp convchk (f1fp cohP kappa numchk)] per matchup row of one orbit; NaN if unreadable
    n = height(sub);  v = nan(n, 3 + 9 * coh);
    nm = char(name);  k = strfind(nm, '_orbit_');  ds = nm(k + 14:k + 21);
    fn = fullfile('/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits', ds(1:4), ds(5:6), nm);
    try
        N   = double(ncread(fn, '/Regrid_to_L2eqa/L2eqa_MODIS_num_SST'))';
        Lla = double(ncread(fn, '/Regrid_to_L2eqa/L2eqaLat'))';
        Llo = double(ncread(fn, '/Regrid_to_L2eqa/L2eqaLon'))';
        Ala = double(ncread(fn, '/Regrid_to_L2eqa/AMSR_E_lat'))';
        Alo = double(ncread(fn, '/Regrid_to_L2eqa/AMSR_E_lon'))';
        if validate, Sst = double(ncread(fn, '/Regrid_to_L2eqa/L2eqa_MODIS_SST'))'; end
        if coh
            I = isnan(ncread(fn, 'regridded_sst'));                  % pixel x scan, true = invalid
            la = ncread(fn, 'latitude', [677 20000], [1 Inf]);  [~, iEq] = min(abs(la));  iEq = iEq + 19999;
            [sm, em, sp, ep] = get_MODIS_elements_for_L2eqa_grid(double(ncread(fn, 'latitude', [1 iEq], [Inf 1])), ...
                double(ncread(fn, 'longitude', [1 iEq], [Inf 1])));
            P0 = [fliplr(sm(:)'), sp(:)'];  P1 = [fliplr(em(:)'), ep(:)'];   % per L2eqa column
            [P0, P1] = fit_boundaries(I, N', P0, P1);   % the regrid's boundaries can differ by 1 pixel
        end
    catch ME
        fprintf('skip %s: %s\n', nm, ME.message);  return
    end
    [nr, nc] = size(N);
    Fr = 1 - N ./ repmat(blk, nr, 1);  Fr(~isfinite(Lla)) = NaN;  Fr = min(max(Fr, 0), 1);
    Z = double(N == 0);  Z(~isfinite(Lla)) = NaN;
    % nearest AMSR-E sample to each matchup cell, for the scan orientation
    ok = isfinite(Ala) & isfinite(Alo);  ai = find(ok);
    r = sub.l2eqa_row + 1;  c = sub.l2eqa_col + 1;
    lt = Lla(sub2ind([nr nc], r, c));  ln = Llo(sub2ind([nr nc], r, c));
    good = isfinite(lt);
    if ~any(good), return, end
    x0 = mean(lt(good));
    j = knnsearch([wrapTo180(Alo(ai) - mean(ln(good), 'omitnan')) .* cosd(x0), Ala(ai)], ...
        [wrapTo180(ln(good) - mean(ln(good), 'omitnan')) .* cosd(x0), lt(good)]);
    [ia, ja] = ind2sub(size(Ala), ai(j));
    gi = find(good);
    [kr, kc] = size(K);  hr = floor(kr / 2);  hc = floor(kc / 2);
    for q = 1:numel(gi)
        m = gi(q);  r0 = r(m);  c0 = c(m);
        [vs, okS] = amsre_scan_tangent_geo(ia(q), ja(q), Alo, Ala);  if ~okS, continue, end
        [J, okJ] = local_jacobian_rc_to_geo(Llo, Lla, r0, c0, deg2rad(lt(m)));  if ~okJ, continue, end
        w = J.' * vs;  eL = [-w(2); w(1)];  nrm = hypot(eL(1), eL(2));  if nrm <= 0, continue, end
        eL = eL / nrm;  eS = [eL(2); -eL(1)];
        r_lo = max(1, r0 - hr); r_hi = min(nr, r0 + hr); c_lo = max(1, c0 - hc); c_hi = min(nc, c0 + hc);
        [rr, cc] = ndgrid(r_lo:r_hi, c_lo:c_hi);  dr = rr - r0;  dc = cc - c0;
        SL = eL(1) .* dr + eL(2) .* dc;  SS = eS(1) .* dr + eS(2) .* dc;
        rK = max(1, min(kr, round((kr + 1) / 2 + Ki.eK_long_rc(1) .* SL + Ki.eK_short_rc(1) .* SS)));
        cK = max(1, min(kc, round((kc + 1) / 2 + Ki.eK_long_rc(2) .* SL + Ki.eK_short_rc(2) .* SS)));
        W = K(sub2ind([kr kc], rK, cK));
        f = Fr(r_lo:r_hi, c_lo:c_hi);  z = Z(r_lo:r_hi, c_lo:c_hi);  u = isfinite(f) & W > 0;
        if ~any(u(:)), continue, end
        v(m, 1:2) = [sum(W(u) .* f(u)) / sum(W(u)), sum(W(u) .* z(u)) / sum(W(u))];
        if coh
            v(m, 4:12) = cohesion(I, P0, P1, N, r_lo:r_hi, c_lo:c_hi, W .* u);
        end
        if validate
            s = Sst(r_lo:r_hi, c_lo:c_hi);  us = isfinite(s) & W > 0;
            if sum(W(us)) / Ki.sumK >= 0.30, v(m, 3) = sum(W(us) .* s(us)) / sum(W(us)); end
        end
    end
end

function M = matchup_rows(gen)
% cloudbin rows (cascade without stage 2) with keys, A, M, B, nnan, f1km inputs
    S = matchup_source(gen);  aCol = S.amsreCol;  parts = cell(1, 10);
    for k = 1:10
        T = read_matchup_year(S, 2001 + k);  if isempty(T), continue, end
        T = T(ismember(T.buoy_platform_type, [2 3]), :);
        T = T(~isnan(T.buoy_sst) & ~isnan(T.(aCol)) & ~isnan(T.l2eqa_conv_modis_sst) ...
            & ~isnan(T.l2eqa_amsre_wind_speed), :);
        h = T.l2eqa_local_hour;  ws = T.l2eqa_amsre_wind_speed;
        T = T(~((h >= 10 & h <= 16) & (ws < 6)), :);
        dT = -0.14 - 0.30 .* exp(-T.l2eqa_amsre_wind_speed ./ 3.7);
        X = reshape(cell2mat(T.l2eqa_modis_3x3), 9, [])';
        parts{k} = table(string(T.orbit_name), double(T.l2eqa_row), double(T.l2eqa_col), ...
            double(T.(aCol)), double(T.l2eqa_conv_modis_sst) - dT, double(T.buoy_sst), double(T.l2eqa_conv_modis_sst), ...
            sum(isnan(X), 2), double(T.l2eqa_lat), double(T.month), logical(T.is_day), ...
            'VariableNames', {'orbit_name', 'l2eqa_row', 'l2eqa_col', 'A', 'M', 'B', 'conv', 'nnan', 'lat', 'month', 'day'});
    end
    M = vertcat(parts{:});
end

% ---- copied unchanged from MODIS_L2/Main_Programs/merge_rss_from_project_with_stats.m ----
function c = cohesion(I, P0, P1, N, rr, cc, W)
% weighted 1 km invalid fraction, same-type pair share, clumping index, count check
    c = nan(1, 9);
    p0 = min(P0(cc));  p1 = max(P1(cc));  s0 = 10 * (rr(1) - 1) + 1;  s1 = min(size(I, 2), 10 * (rr(end) - 1) + 11);
    if p1 > size(I, 1) || s0 > s1, return, end
    Wp = zeros(p1 - p0 + 1, s1 - s0 + 1);  ok = 0;  nk = 0;
    Msub = I(p0:p1, s0:s1);
    for a = 1:numel(rr)
        for b = 1:numel(cc)
            if W(a, b) <= 0, continue, end
            ip = (P0(cc(b)):P1(cc(b))) - p0 + 1;  is = (10 * (rr(a) - 1) + (1:11)) - s0 + 1;  is = is(is <= size(Wp, 2));
            Wp(ip, is) = W(a, b);
            nk = nk + 1;  ok = ok + (nnz(~Msub(ip, is)) == N(rr(a), cc(b)));
        end
    end
    if nk == 0, return, end
    M = double(Msub);  f = sum(Wp(:) .* M(:)) / sum(Wp(:));
    wh = min(Wp(1:end - 1, :), Wp(2:end, :));  sh = M(1:end - 1, :) == M(2:end, :);
    wv = min(Wp(:, 1:end - 1), Wp(:, 2:end));  sv = M(:, 1:end - 1) == M(:, 2:end);
    cp = (sum(wh(:) .* sh(:)) + sum(wv(:) .* sv(:))) / (sum(wh(:)) + sum(wv(:)));
    e = 2 * f * (1 - f);  k = NaN;  if e > 0, k = (cp - (1 - e)) / e; end
    c1 = (sum(wh(:) .* sh(:) .* reshape(M(1:end - 1, :), [], 1)) + sum(wv(:) .* sv(:) .* reshape(M(:, 1:end - 1), [], 1))) / ...
        (sum(wh(:) .* reshape(M(1:end - 1, :), [], 1)) + sum(wv(:) .* reshape(M(:, 1:end - 1), [], 1)));
    c2 = (sum(wh(:) .* sh(:) .* reshape(1 - M(1:end - 1, :), [], 1)) + sum(wv(:) .* sv(:) .* reshape(1 - M(:, 1:end - 1), [], 1))) / ...
        (sum(wh(:) .* reshape(1 - M(1:end - 1, :), [], 1)) + sum(wv(:) .* reshape(1 - M(:, 1:end - 1), [], 1)));
    U = double(Wp > 0);  [cu, c1u, c2u] = cc3(M, U, U);
    c = [f cp k ok / nk c1 c2 cu c1u c2u];
end

function [c, c1, c2] = cc3(M, Wa, Wb)
% C, C1 (population M == 1), C2 (M == 0) over right and lower neighbour pairs, pair weight
% min(Wa, Wb) of its two pixels
    wh = min(Wa(1:end - 1, :), Wb(2:end, :));  sh = M(1:end - 1, :) == M(2:end, :);  mh = M(1:end - 1, :);
    wv = min(Wa(:, 1:end - 1), Wb(:, 2:end));  sv = M(:, 1:end - 1) == M(:, 2:end);  mv = M(:, 1:end - 1);
    t = @(w, x) sum(w(:) .* x(:));
    c = (t(wh, sh) + t(wv, sv)) / (t(wh, 1 + 0 * sh) + t(wv, 1 + 0 * sv));
    c1 = (t(wh, sh .* mh) + t(wv, sv .* mv)) / (t(wh, mh) + t(wv, mv));
    c2 = (t(wh, sh .* (1 - mh)) + t(wv, sv .* (1 - mv))) / (t(wh, 1 - mh) + t(wv, 1 - mv));
end

function [P0, P1] = fit_boundaries(I, N, P0, P1)
% shift each boundary between adjacent L2eqa columns by -1, 0 or +1 pixel so that the counts
% recomputed from the 1 km mask I (pixel x scan) best match the stored counts N (column x row)
    nr = size(N, 2);  rr = find(any(N > 0, 1));
    if numel(rr) > 400, rr = rr(round(linspace(1, numel(rr), 400))); end
    rr = rr(10 * (rr - 1) + 11 <= size(I, 2));
    G = zeros(size(I, 1), numel(rr));                  % valid pixels per pixel column, per sampled row
    for q = 1:numel(rr), G(:, q) = sum(~I(:, 10 * (rr(q) - 1) + (1:11)), 2); end
    cs = [zeros(1, numel(rr)); cumsum(G, 1)];
    cnt = @(a, b) cs(b + 1, :) - cs(a, :);
    for c = 1:numel(P0) - 1
        best = -1;  b0 = P1(c);
        for d = -1:1
            b = b0 + d;  if b < P0(c) || b + 1 > P1(c + 1), continue, end
            e = nnz(cnt(P0(c), b) == N(c, rr)) + nnz(cnt(b + 1, P1(c + 1)) == N(c + 1, rr));
            if e > best, best = e;  bb = b; end
        end
        P1(c) = bb;  P0(c + 1) = bb + 1;
    end
end

function [v_scan_geo, ok] = amsre_scan_tangent_geo(i, j, AElon, AElat)
nx = size(AElon,1);
im = max(1, i-1); ip = min(nx, i+1);
lon_c = AElon(i,j); lat_c = AElat(i,j);
lon_m = wrap_to_center(AElon(im,j), lon_c);
lon_p = wrap_to_center(AElon(ip,j), lon_c);
lat_m = AElat(im,j); lat_p = AElat(ip,j);
phi0 = deg2rad(lat_c);
dx = (lon_p - lon_m)*cos(phi0)/(ip-im);
dy = (lat_p - lat_m)/(ip-im);
v_scan_geo = [dx; dy];
ok = all(isfinite(v_scan_geo)) && (abs(dx)+abs(dy) > 0);
end

function [J_geo, ok] = local_jacobian_rc_to_geo(L2lon, L2lat, r0, c0, phi0)
[nr,nc]=size(L2lon); ok=false;
rm=max(1,r0-1); rp=min(nr,r0+1); cm=max(1,c0-1); cp=min(nc,c0+1);
lonc=L2lon(r0,c0); if ~isfinite(lonc), J_geo=nan(2); return, end
wrap=@(L,c0) c0 + mod(L - c0 + 180, 360) - 180;
lon_rp=wrap(L2lon(rp,c0),lonc); lon_rm=wrap(L2lon(rm,c0),lonc);
lon_cp=wrap(L2lon(r0,cp),lonc); lon_cm=wrap(L2lon(r0,cm),lonc);
lat_rp=L2lat(rp,c0); lat_rm=L2lat(rm,c0);
lat_cp=L2lat(r0,cp); lat_cm=L2lat(r0,cm);
if ~all(isfinite([lon_rp,lon_rm,lon_cp,lon_cm,lat_rp,lat_rm,lat_cp,lat_cm]))
    J_geo=nan(2); return
end
dr=(rp-rm); dc=(cp-cm);
dlon_dr=(lon_rp-lon_rm)/dr; dlon_dc=(lon_cp-lon_cm)/dc;
dlat_dr=(lat_rp-lat_rm)/dr; dlat_dc=(lat_cp-lat_cm)/dc;
J_geo=[dlon_dr*cos(phi0), dlon_dc*cos(phi0); dlat_dr, dlat_dc];
ok = isfinite(rcond(J_geo)) && rcond(J_geo)>1e-10;
end

function Kinfo = kernel_principal_coords(K)
[kr,kc] = size(K);
[RR,CC] = ndgrid( (1:kr)-(kr+1)/2, (1:kc)-(kc+1)/2 );
w = K(:)/sum(K(:));
dr = RR(:); dc = CC(:);
mu_r = sum(w.*dr); mu_c = sum(w.*dc);
dr0 = dr - mu_r; dc0 = dc - mu_c;
C = [sum(w.*dr0.*dr0), sum(w.*dr0.*dc0); sum(w.*dr0.*dc0), sum(w.*dc0.*dc0)];
[vec, val] = eig((C+C.')/2);
[~,ix] = max(diag(val));
e_long = vec(:,ix); e_long = e_long / hypot(e_long(1), e_long(2));
e_short = [ e_long(2); -e_long(1) ];
Kinfo.eK_long_rc  = e_long;
Kinfo.eK_short_rc = e_short;
Kinfo.sumK = sum(K(:));
end

function L = wrap_to_center(L, lon0)
L = lon0 + mod(L - lon0 + 180, 360) - 180;
end
