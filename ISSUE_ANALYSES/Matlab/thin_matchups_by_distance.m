function thin_matchups_by_distance(varargin)
% THIN_MATCHUPS_BY_DISTANCE  How much survives if matchups in one orbit must be >= D km apart.
%
%   THIN_MATCHUPS_BY_DISTANCE() reads the pcmask1 filtered table (706,326 matchups, D85) and, for
%   each separation D in 'Dist' (default [100 200] km), thins the matchups of each orbit so that
%   no two kept matchups of the same orbit lie closer than D (great-circle distance between L2eqa
%   cell centres). Matchups of different orbits are never compared. The thinning is greedy: within
%   a group the matchups are taken in order of latitude (roughly along-track) and one is kept if it
%   is at least D from every matchup already kept.
%
%   It is done two ways:
%     global  - groups are orbits; one thinned table, then binned.
%     per bin - groups are orbit x bin, so a matchup is removed only by a neighbour in the same
%               bin (the "new dataset for each bin" of Peter's question, P722); keeps more.
%   For each binning of the paper (5-degree map cells; Hovmoller 5 deg x 3 months from SON 2002;
%   latitude band x season, bands [-70 -60 -50 -40:5:40 50 60 70 80]; buoy SST [-1:2:33] x
%   wind [0:2:20]) it prints the number of bins with N >= 200 and N >= 500, the matchups they
%   hold, and the median fraction of a bin's matchups kept. For the global thinning it also prints
%   the three-way sigma and its orbit- and matchup-bootstrap SD.
%
%   Options: 'Generation' ('pcmask1'), 'Dist' ([100 200]).
%   Issue: ISSUE_ANALYSES/bootstrap_by_orbit/ (2026-11-05, LOG.md P722).

    p = inputParser;
    p.addParameter('Generation', 'pcmask1');
    p.addParameter('Dist', [100 200]);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(o.Generation);
    F = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', ...
        'l2eqa_lat', 'l2eqa_lon', 'orbit_number', 'l2eqa_amsre_wind_speed', 'month', 'year'});
    A = double(F.l2eqa_amsre_sst);  M = double(F.conv_modis_sst_cs);  B = double(F.buoy_sst);
    lat = double(F.l2eqa_lat);  lon = double(F.l2eqa_lon);  orb = double(F.orbit_number);
    mo = double(F.month);  yr = double(F.year);  n = numel(A);

    % --- binnings ---
    bins = struct('name', {}, 'id', {});
    c = floor((lat + 90) / 5) * 72 + floor(mod(lon + 180, 360) / 5);
    bins(end + 1) = struct('name', 'map 5x5', 'id', c);
    tb = floor(((yr - 2002) * 12 + mo - 9) / 3);
    bins(end + 1) = struct('name', 'Hovmoller 5deg x 3mo', 'id', floor((lat + 90) / 5) * 1000 + tb);
    e = [-70 -60 -50 -40:5:40 50 60 70 80];  zb = discretize(lat, e);
    se = zeros(n, 1);  sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};
    for s = 1:4, se(ismember(mo, sm{s})) = s; end
    bins(end + 1) = struct('name', 'band x season', 'id', zb * 10 + se);
    is = discretize(B, -1:2:33);  iw = discretize(double(F.l2eqa_amsre_wind_speed), 0:2:20);
    bins(end + 1) = struct('name', 'SST x wind', 'id', is * 100 + iw);

    % --- matchups per orbit and their spacing ---
    [~, ~, go] = unique(orb);  npo = accumarray(go, 1);
    fprintf('%d matchups in %d orbits; per orbit median %d, mean %.1f, max %d\n', n, numel(npo), ...
        median(npo), mean(npo), max(npo));
    nn = nearest_km(lat, lon, go);
    fprintf('distance to nearest other matchup of the same orbit (km): p10 %.0f, median %.0f, p90 %.0f; within 100 km %.1f%%, within 200 km %.1f%%\n', ...
        prctile(nn, [10 50 90]), 100 * mean(nn < 100), 100 * mean(nn < 200));

    report('none (all matchups)', true(n, 1), bins, A, M, B, orb, true);
    for D = o.Dist
        kg = thin(lat, lon, go, D);
        report(sprintf('global, %d km', D), kg, bins, A, M, B, orb, true);
        for b = 1:numel(bins)
            ok = ~isnan(bins(b).id);
            [~, ~, gb] = unique([orb(ok), bins(b).id(ok)], 'rows');
            kb = false(n, 1);  kb(ok) = thin(lat(ok), lon(ok), gb, D);
            report(sprintf('per bin, %d km', D), kb, bins(b), A, M, B, orb, false);
        end
    end
end

function report(tag, k, bins, A, M, B, orb, glob)
    fprintf('\n--- %s: %d matchups kept (%.1f%%)\n', tag, sum(k), 100 * mean(k));
    if glob
        [sdo, sg] = cluster_bootstrap_sigma(A(k), M(k), B(k), orb(k), 500, 1);
        sdm = cluster_bootstrap_sigma(A(k), M(k), B(k), (1:sum(k))', 500, 1);
        fprintf('    sigma A/M/B %.4f %.4f %.4f | orbit-boot SD %.4f %.4f %.4f | matchup-boot SD %.4f %.4f %.4f\n', ...
            sg, sdo, sdm);
    end
    for b = 1:numel(bins)
        id = bins(b).id;  ok = ~isnan(id);
        [u, ~, g] = unique(id(ok));  Nall = accumarray(g, 1);  Nk = accumarray(g, double(k(ok)));
        fprintf('    %-22s bins N>=200: %4d (%7d matchups)  N>=500: %4d | median kept fraction (bins with full N>=200) %.2f\n', ...
            bins(b).name, sum(Nk >= 200), sum(Nk(Nk >= 200)), sum(Nk >= 500), median(Nk(Nall >= 200) ./ Nall(Nall >= 200)));
    end
end

function keep = thin(lat, lon, g, D)
% Greedy thinning within each group g: in latitude order, keep a matchup if it is >= D km from
% every matchup already kept in its group.
    keep = false(numel(lat), 1);
    [~, ord] = sortrows([g, lat]);
    gs = g(ord);  edges = [0; find(diff(gs)); numel(gs)];
    for j = 1:numel(edges) - 1
        r = ord(edges(j) + 1:edges(j + 1));
        if numel(r) == 1, keep(r) = true; continue, end
        la = lat(r);  lo = lon(r);  kk = false(numel(r), 1);  kk(1) = true;
        for i = 2:numel(r)
            q = find(kk);
            if all(gc_km(la(i), lo(i), la(q), lo(q)) >= D), kk(i) = true; end
        end
        keep(r(kk)) = true;
    end
end

function nn = nearest_km(lat, lon, g)
% Distance from each matchup to the nearest other matchup of the same group (Inf if alone).
    nn = Inf(numel(lat), 1);
    [~, ord] = sort(g);  gs = g(ord);  edges = [0; find(diff(gs)); numel(gs)];
    for j = 1:numel(edges) - 1
        r = ord(edges(j) + 1:edges(j + 1));
        if numel(r) < 2, continue, end
        for i = 1:numel(r)
            d = gc_km(lat(r(i)), lon(r(i)), lat(r), lon(r));  d(i) = Inf;  nn(r(i)) = min(d);
        end
    end
end

function d = gc_km(la1, lo1, la2, lo2)
    R = 6371;  p1 = deg2rad(la1);  p2 = deg2rad(la2);
    a = sin((p2 - p1) / 2) .^ 2 + cos(p1) .* cos(p2) .* sin(deg2rad(lo2 - lo1) / 2) .^ 2;
    d = 2 * R * asin(min(1, sqrt(a)));
end
