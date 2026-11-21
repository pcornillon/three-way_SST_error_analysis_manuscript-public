function R = rotation_angle_vs_latitude(orbitFile, bands, outMat)
% ROTATION_ANGLE_VS_LATITUDE  Does the footprint rotation angle depend on latitude?
%
%   R = ROTATION_ANGLE_VS_LATITUDE(orbitFile) computes, for every L2eqa MODIS cell
%   of one orbit, the angle between the AMSR-E and MODIS scan-line normals -- the
%   angle by which MODIS_L2's build_angles_and_kernels.m rotates the AMSR-E
%   footprint -- and averages it by MODIS along-scan index separately in bands of
%   nadir latitude.  The manuscript (Section 3.2) states the angle depends only on
%   distance from nadir; if so, the band profiles coincide.
%
%   Normals as in build_angles_and_kernels.m (local tangent over +-2 samples in a
%   cos(lat)-scaled lon/lat plane, normal = tangent + 90 deg).  Unlike that code,
%   each MODIS cell is paired with its NEAREST AMSR-E sample (3-D Cartesian
%   k-d tree), not with the AMSR-E scan line of the same index, so the
%   comparison is position-matched at every latitude.
%
%   bands: K x 2 [lo hi] in |nadir latitude| (deg); default equator to 70.
%   Used by: ISSUE_ANALYSES/footprint_rotation_angle/.

    if nargin < 2 || isempty(bands), bands = [0 15; 25 35; 45 55; 60 70]; end
    if nargin < 3 || isempty(outMat)
        outMat = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis', ...
                          'rotation_angle_vs_latitude.mat');
    end
    mLon = double(ncread(orbitFile, '/Regrid_to_L2eqa/L2eqaLon'));
    mLat = double(ncread(orbitFile, '/Regrid_to_L2eqa/L2eqaLat'));
    aLon = double(ncread(orbitFile, '/Regrid_to_L2eqa/AMSR_E_lon'));
    aLat = double(ncread(orbitFile, '/Regrid_to_L2eqa/AMSR_E_lat'));

    mN = normals(mLon, mLat);
    aN = normals(aLon, aLat);

    okA = isfinite(aN) & isfinite(aLon) & isfinite(aLat);
    tree = KDTreeSearcher(xyz(aLon(okA), aLat(okA)));
    okM = isfinite(mN) & isfinite(mLon) & isfinite(mLat) & abs(mLat) < 75;
    [idx, d] = knnsearch(tree, xyz(mLon(okM), mLat(okM)));
    aNv = aN(okA);
    diffAng = nan(size(mLon));
    dd = aNv(idx) - mN(okM);
    dd(d * 6371 > 15) = NaN;                       % no AMSR-E sample within 15 km
    diffAng(okM) = mod(dd + 180, 360) - 180;
    distKm = nan(size(mLon));  distKm(okM) = d * 6371;
    % AMSR-E along-scan index of the paired sample, to locate the AMSR-E swath edge
    [aRow, ~] = ind2sub(size(aLon), find(okA));
    aIdx = nan(size(mLon));  aIdx(okM) = aRow(idx);

    nadirLat = mLat(round(size(mLat,1)/2), :);      % middle along-scan index ~ nadir
    nScan = size(mLon, 1);
    R = struct('orbitFile', orbitFile, 'bands', bands, 'profile', nan(nScan, size(bands,1)), ...
               'n', zeros(nScan, size(bands,1)), 'dist', nan(nScan, size(bands,1)), ...
               'aRow', nan(nScan, size(bands,1)));
    for k = 1:size(bands,1)
        cols = abs(nadirLat) >= bands(k,1) & abs(nadirLat) < bands(k,2);
        D = diffAng(:, cols);  Dk = distKm(:, cols);  Ak = aIdx(:, cols);
        for i = 1:nScan
            v = D(i, isfinite(D(i,:)));
            if numel(v) >= 5
                R.profile(i,k) = rad2deg(atan2(mean(sind(v)), mean(cosd(v))));
                R.n(i,k) = numel(v);
                ok = isfinite(D(i,:));
                R.dist(i,k) = median(Dk(i,ok));  R.aRow(i,k) = median(Ak(i,ok));
            end
        end
    end
    ref = R.profile(:,1);
    fprintf('Orbit %s\n', orbitFile);
    fprintf('band |nadir lat|   n scan cols   profile range (deg)   max |diff from 0-15| (deg)   rms diff\n');
    for k = 1:size(bands,1)
        p = R.profile(:,k);  ok = isfinite(p) & isfinite(ref);
        dk = p(ok) - ref(ok);
        fprintf('  %2d-%2d            %5d        %7.2f to %7.2f       %6.3f                    %6.3f\n', ...
                bands(k,1), bands(k,2), sum(abs(nadirLat) >= bands(k,1) & abs(nadirLat) < bands(k,2)), ...
                min(p), max(p), max(abs(dk)), sqrt(mean(dk.^2)));
    end
    save(outMat, '-struct', 'R');
    fprintf('Saved %s\n', outMat);
end

function N = normals(lon, lat)
    hw = 2;  [nS, nT] = size(lon);  N = nan(nS, nT);
    lonU = rad2deg(unwrap(deg2rad(lon), [], 1));
    for i = 1:nS
        lo = max(1, i-hw);  hi = min(nS, i+hw);
        t  = (lo:hi)' - mean(lo:hi);
        x  = (lonU(lo:hi,:) - mean(lonU(lo:hi,:),1)) .* cosd(mean(lat(lo:hi,:),1));
        y  = lat(lo:hi,:) - mean(lat(lo:hi,:),1);
        sx = sum(t .* x, 1);  sy = sum(t .* y, 1);  % least-squares slopes (common denominator)
        N(i,:) = atan2d(sy, sx) + 90;
    end
    N = mod(N + 180, 360) - 180;
end

function P = xyz(lon, lat)
    P = [cosd(lat).*cosd(lon), cosd(lat).*sind(lon), sind(lat)];
end
