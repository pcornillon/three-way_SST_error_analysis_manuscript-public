function D = diagnose_lost_amsre_cases(T, nWin)
% DIAGNOSE_LOST_AMSRE_CASES  Why is L2eqa_AMSR_E_SST NaN where the old
%   nearest-neighbour l2eqa_amsre_sst had a value?
%
%   D = DIAGNOSE_LOST_AMSRE_CASES(T) takes the case table written by
%   pick_lost_amsre_cases (one row per matchup, carrying orbit_name,
%   l2eqa_row, l2eqa_col and the two AMSR-E values) and, for each case,
%   reproduces REGRID_AMSRE_TO_L2EQA's griddata call locally from the orbit
%   file's own /Regrid_to_L2eqa/AMSR_E_{lon,lat,SST} arrays.
%
%   The production regrid is
%       griddata(AMSR_E_lon_to_use, AMSR_E_lat_to_use, AMSR_E_SST_to_use, ...
%                qx, qy, 'natural')
%   with the FULL SST array passed in -- NaNs included.  So there are two
%   distinct ways the result can come back NaN, and they mean different
%   things:
%
%     (a) the query point lies outside the convex hull of the AMSR-E sample
%         LOCATIONS -- the L2eqa cell is off the end or side of the AMSR-E
%         swath.  Nearest-neighbour still returns the closest cell, however
%         far away, so the old field has a value here and the new one cannot.
%
%     (b) the query point is inside the hull, but its natural-neighbour
%         stencil includes at least one sample whose SST is NaN, and the NaN
%         propagates through the interpolation weights.  This is "not enough
%         good surrounding values", and it is the hypothesis under test.
%
%   The two are separated by interpolating twice: once with every sample, as
%   production does, and once with the NaN-SST samples removed.  If the
%   second call returns a finite value the cause is (b); if it is still NaN
%   the cause is (a) or a hull that the valid samples no longer span.
%
%   Everything is done in a local lon/lat window around the query point
%   (default +/- 2.5 deg), which preserves any real swath boundary near the
%   point while keeping the Delaunay triangulation small.  Longitude is
%   unwrapped about the query point so dateline-crossing orbits behave.
%
%   See also COMPARE_NATURAL_VS_NEAREST_SIGMA, REGRID_AMSRE_TO_L2EQA.

    if nargin < 2 || isempty(nWin), nWin = 2.5; end
    orbRoot = '/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits';

    n = height(T);
    D = table();

    for k = 1:n
        nm  = char(T.orbit_name(k));
        tok = regexp(nm, '_(\d{4})(\d{2})\d{2}T', 'tokens', 'once');
        yr  = tok{1};  mo = tok{2};
        f   = fullfile(orbRoot, yr, mo, nm);
        if ~isfile(f)
            g = dir(fullfile(orbRoot, yr, '*', nm));
            if isempty(g), warning('missing orbit file %s', nm); continue; end
            f = fullfile(g(1).folder, g(1).name);
        end

        c = double(T.l2eqa_col(k)) + 1;    % parquet indices are 0-based
        r = double(T.l2eqa_row(k)) + 1;

        % ---- the L2eqa query point, exactly as the production code forms it
        L2lon = ncread(f, '/Regrid_to_L2eqa/L2eqaLon');
        L2lat = ncread(f, '/Regrid_to_L2eqa/L2eqaLat');
        L2A   = ncread(f, '/Regrid_to_L2eqa/L2eqa_AMSR_E_SST');
        L2lon_med = medfilt2(L2lon);
        qx = double(L2lon_med(c, r));
        qy = double(L2lat(c, r));
        storedNaN = isnan(L2A(c, r));

        % ---- the AMSR-E samples, exactly as the production code selects them
        alon = double(ncread(f, '/Regrid_to_L2eqa/AMSR_E_lon'));
        alat = double(ncread(f, '/Regrid_to_L2eqa/AMSR_E_lat'));
        asst = double(ncread(f, '/Regrid_to_L2eqa/AMSR_E_SST'));
        alon = medfilt2(alon);
        [nS, nP] = size(alon);
        if nP > nS                       % scansFirst == false
            rr   = find(~isnan(alon(122, :)));
            alon = alon(:, rr); alat = alat(:, rr); asst = asst(:, rr);
        else
            rr   = find(~isnan(alon(:, 122)));
            alon = alon(rr, :); alat = alat(rr, :); asst = asst(rr, :);
        end

        % ---- raw-frame check: is the query on the same 360-deg longitude
        %      branch as the AMSR-E samples near it?  AMSR_E_lon is stored
        %      unwrapped (observed range well outside -180..180) while
        %      L2eqaLon is -180..180, and the production griddata call mixes
        %      the two without reconciling them.
        ddRaw   = hypot((alon - qx).*cosd(qy), alat - qy) * 111.195;
        dNearRaw = min(ddRaw(:));
        lonLoA  = min(alon(:));  lonHiA = max(alon(:));
        lonLoQ  = min(L2lon(:)); lonHiQ = max(L2lon(:));

        % ---- unwrap longitude about the query point, then take a window
        alon = alon - 360*round((alon - qx)/360);
        in   = abs(alon - qx) <= nWin & abs(alat - qy) <= nWin;
        wx = alon(in); wy = alat(in); ws = asst(in);
        good = ~isnan(ws) & ~isnan(wx) & ~isnan(wy);
        locOK = ~isnan(wx) & ~isnan(wy);

        % ---- reproduce production, then repeat without the NaN-SST samples
        vAll = NaN; vGood = NaN;
        if sum(locOK) > 3
            vAll  = griddata(wx(locOK), wy(locOK), ws(locOK), qx, qy, 'natural');
        end
        if sum(good) > 3
            vGood = griddata(wx(good), wy(good), ws(good), qx, qy, 'natural');
        end

        % ---- hull membership, of all sample locations and of the good ones
        inHullAll  = inhull(wx(locOK), wy(locOK), qx, qy);
        inHullGood = inhull(wx(good),  wy(good),  qx, qy);

        % ---- nearest AMSR-E sample, and the local density of good SST
        dd  = hypot((wx - qx).*cosd(qy), wy - qy) * 111.195;   % km
        [dNear, iNear] = min(dd);
        nearSSTisNaN = isnan(ws(iNear));
        r50  = dd <= 50;   r25 = dd <= 25;
        branchBad = dNearRaw > 100 && dNear < 25;   % same point, wrong branch
        D = [D; table(string(nm), T.orbit_number(k), c-1, r-1, T.buoy_lat(k), T.buoy_lon(k), ...
            T.l2eqa_amsre_sst(k), storedNaN, vAll, vGood, inHullAll, inHullGood, ...
            dNear, dNearRaw, branchBad, lonLoA, lonHiA, lonLoQ, lonHiQ, ...
            nearSSTisNaN, sum(r25), sum(r25 & good), sum(r50), sum(r50 & good), ...
            'VariableNames', {'orbit_name','orbit','l2eqa_col','l2eqa_row','buoy_lat','buoy_lon', ...
            'Aold','storedNaN','vAll','vGood','inHullAll','inHullGood', ...
            'dNear_km','dNearRaw_km','branchBad','amsreLonMin','amsreLonMax', ...
            'l2eqaLonMin','l2eqaLonMax','nearIsNaN','n25','n25good','n50','n50good'})];
        fprintf(['  case %2d  orbit %5d  col %3d  Aold %6.2f | unwrapped: vAll %s vGood %s ' ...
                 'good/total 50km %3d/%3d | raw-frame nearest %8.1f km  branchBad %d\n'], ...
            k, T.orbit_number(k), c-1, T.l2eqa_amsre_sst(k), fmt(vAll), fmt(vGood), ...
            sum(r50 & good), sum(r50), dNearRaw, branchBad);
    end
end

function s = fmt(v)
    if isnan(v), s = '    NaN'; else, s = sprintf('%7.2f', v); end
end

function tf = inhull(x, y, qx, qy)
% Convex-hull membership by Delaunay point location -- the same test natural-
% neighbour interpolation applies before it will return a value.
    tf = false;
    if numel(x) < 3, return; end
    try
        dt = delaunayTriangulation(x(:), y(:));
        tf = ~isnan(pointLocation(dt, qx, qy));
    catch
        tf = false;
    end
end
