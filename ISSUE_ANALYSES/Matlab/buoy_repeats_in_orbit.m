function buoy_repeats_in_orbit(varargin)
% BUOY_REPEATS_IN_ORBIT  Are near neighbours in one orbit the same drifter seen at different times?
%
%   BUOY_REPEATS_IN_ORBIT() reads the pcmask1 filtered table (706,326 matchups, D85). The tables
%   carry no buoy identifier, so the same buoy is recognised from its track: two matchups of one
%   orbit are LINKED when they have the same platform type, their buoy report times differ by at
%   least 'MinDt' (0.1 h, so they are distinct reports), and the buoy positions are no farther
%   apart than 'Speed' (m/s, default [1 2]) times the time difference, plus 'Slack' (2 km). Pairs
%   of SIMULTANEOUS reports (|dt| < MinDt) must come from different buoys; their count at small
%   separations is the background against which the linked pairs are read.
%
%   It prints, per orbit: the pair statistics (buoy separation vs time difference; implied drift
%   speed of the linked pairs; the separation of the L2eqa cells involved), then groups linked
%   matchups into connected components ("one buoy in one pass"), keeps the member whose buoy report
%   is nearest in time to the overpass, and prints the matchups kept, the three-way sigma with its
%   orbit-bootstrap SD, and the bins with N >= 200 and >= 500 for the four binnings of the paper
%   (as in THIN_MATCHUPS_BY_DISTANCE).
%
%   Issue: ISSUE_ANALYSES/bootstrap_by_orbit/ (2026-11-05, LOG.md P723).

    p = inputParser;
    p.addParameter('Generation', 'pcmask1');
    p.addParameter('Speed', [1 2]);
    p.addParameter('MinDt', 0.1);
    p.addParameter('Slack', 2);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(o.Generation);
    F = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', ...
        'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'buoy_platform_type', 'l2eqa_lat', 'l2eqa_lon', ...
        'orbit_number', 'time_diff_hours', 'l2eqa_amsre_wind_speed', 'month', 'year'});
    A = double(F.l2eqa_amsre_sst);  M = double(F.conv_modis_sst_cs);  B = double(F.buoy_sst);
    blat = double(F.buoy_lat);  blon = double(F.buoy_lon);  bt = double(F.buoy_time_unix) / 3600;
    pt = double(F.buoy_platform_type);  clat = double(F.l2eqa_lat);  clon = double(F.l2eqa_lon);
    orb = double(F.orbit_number);  tdh = abs(double(F.time_diff_hours));
    mo = double(F.month);  yr = double(F.year);  n = numel(A);
    bins = make_bins(clat, clon, mo, yr, B, double(F.l2eqa_amsre_wind_speed));

    % --- all within-orbit pairs ---
    [~, ord] = sort(orb);  os = orb(ord);  edges = [0; find(diff(os)); n];
    I = cell(numel(edges) - 1, 1);  J = I;
    for j = 1:numel(edges) - 1
        r = ord(edges(j) + 1:edges(j + 1));
        if numel(r) < 2, continue, end
        [a, b] = find(triu(true(numel(r)), 1));  I{j} = r(a);  J{j} = r(b);
    end
    I = vertcat(I{:});  J = vertcat(J{:});
    dB = gc_km(blat(I), blon(I), blat(J), blon(J));  dC = gc_km(clat(I), clon(I), clat(J), clon(J));
    dt = abs(bt(I) - bt(J));  same = pt(I) == pt(J);
    fprintf('%d within-orbit pairs; same platform type %d\n', numel(I), sum(same));
    simu = same & dt < o.MinDt;  dist = same & dt >= o.MinDt;
    for d = [5 10 20 40]
        fprintf('  buoy separation < %2d km: simultaneous reports %6d pairs | distinct report times %7d pairs\n', ...
            d, sum(simu & dB < d), sum(dist & dB < d));
    end
    fprintf('  distinct-time pairs with buoy separation < 20 km: dt (h) p10/50/90 %.2f %.2f %.2f\n', ...
        prctile(dt(dist & dB < 20), [10 50 90]));

    for s = o.Speed
        L = dist & dB <= s * 3.6 * dt + o.Slack;
        v = dB(L) ./ dt(L) / 3.6;
        fprintf('\n=== link rule: speed <= %g m/s (+%g km) ===\n', s, o.Slack);
        fprintf('linked pairs %d (involving %d matchups); implied drift speed m/s p10/50/90 %.2f %.2f %.2f\n', ...
            sum(L), numel(unique([I(L); J(L)])), prctile(v, [10 50 90]));
        fprintf('L2eqa cell separation of linked pairs (km) p10/50/90 %.1f %.1f %.1f; buoy separation p50 %.1f\n', ...
            prctile(dC(L), [10 50 90]), median(dB(L)));
        % Different buoys: closeness does not depend on report-time difference, so the expected
        % number of different-buoy pairs passing the rule is the simultaneous pairs passing it
        % (dt taken as each linked pair's dt is not available; use the separation limit at the
        % median linked dt) scaled by the overall ratio of distinct-time to simultaneous pairs.
        mdt = median(dt(L));  ratio = sum(dist) / max(1, sum(simu));
        bg = sum(simu & dB <= s * 3.6 * mdt + o.Slack) * ratio;
        fprintf('background (different buoys expected to pass): ~%.0f pairs (%.1f%% of linked); ratio %.1f\n', ...
            bg, 100 * bg / sum(L), ratio);
        g = conncomp(graph(I(L), J(L), [], n))';
        [~, k1] = sortrows([g, tdh]);  first = [true; diff(g(k1)) ~= 0];
        keep = false(n, 1);  keep(k1(first)) = true;
        csz = accumarray(g, 1);
        fprintf('groups: %d (one buoy in one pass); size 1: %d, 2: %d, 3: %d, >=4: %d\n', numel(csz), ...
            sum(csz == 1), sum(csz == 2), sum(csz == 3), sum(csz >= 4));
        report(sprintf('one per buoy per orbit (%g m/s)', s), keep, bins, A, M, B, orb);
    end
    report('all matchups', true(n, 1), bins, A, M, B, orb);
end

function bins = make_bins(lat, lon, mo, yr, B, ws)
    n = numel(lat);
    bins = struct('name', {}, 'id', {});
    bins(end + 1) = struct('name', 'map 5x5', 'id', floor((lat + 90) / 5) * 72 + floor(mod(lon + 180, 360) / 5));
    tb = floor(((yr - 2002) * 12 + mo - 9) / 3);
    bins(end + 1) = struct('name', 'Hovmoller 5deg x 3mo', 'id', floor((lat + 90) / 5) * 1000 + tb);
    zb = discretize(lat, [-70 -60 -50 -40:5:40 50 60 70 80]);
    se = zeros(n, 1);  sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};
    for s = 1:4, se(ismember(mo, sm{s})) = s; end
    bins(end + 1) = struct('name', 'band x season', 'id', zb * 10 + se);
    bins(end + 1) = struct('name', 'SST x wind', 'id', discretize(B, -1:2:33) * 100 + discretize(ws, 0:2:20));
end

function report(tag, k, bins, A, M, B, orb)
    [sdo, sg] = cluster_bootstrap_sigma(A(k), M(k), B(k), orb(k), 500, 1);
    sdm = cluster_bootstrap_sigma(A(k), M(k), B(k), (1:sum(k))', 500, 1);
    fprintf('\n--- %s: %d matchups kept (%.1f%%)\n', tag, sum(k), 100 * mean(k));
    fprintf('    sigma A/M/B %.4f %.4f %.4f | orbit-boot SD %.4f %.4f %.4f | matchup-boot SD %.4f %.4f %.4f\n', ...
        sg, sdo, sdm);
    for b = 1:numel(bins)
        id = bins(b).id;  ok = ~isnan(id);
        [~, ~, g] = unique(id(ok));  Nk = accumarray(g, double(k(ok)));
        fprintf('    %-22s bins N>=200: %4d (%7d matchups)  N>=500: %4d\n', bins(b).name, ...
            sum(Nk >= 200), sum(Nk(Nk >= 200)), sum(Nk >= 500));
    end
end

function d = gc_km(la1, lo1, la2, lo2)
    R = 6371;  p1 = deg2rad(la1);  p2 = deg2rad(la2);
    a = sin((p2 - p1) / 2) .^ 2 + cos(p1) .* cos(p2) .* sin(deg2rad(lo2 - lo1) / 2) .^ 2;
    d = 2 * R * asin(min(1, sqrt(a)));
end
