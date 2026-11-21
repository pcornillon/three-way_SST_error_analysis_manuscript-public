function [T, nIn, info] = one_per_buoy_per_orbit(T, varargin)
% ONE_PER_BUOY_PER_ORBIT  Keep one matchup per buoy per orbit: the report nearest the overpass.
%
%   T = ONE_PER_BUOY_PER_ORBIT(T) is applied after ONE_PER_SATELLITE_CELL (D85). A drifter
%   reporting about hourly can drift from one L2eqa cell into the next within the +-3 h window, so
%   one buoy can still give several matchups in adjacent cells of one pass, strongly correlated
%   through the overlapping AMSR-E footprint and the shared buoy error (D87, Task #65). The tables
%   carry no buoy identifier, so the same buoy is recognised from its track: two rows of one orbit
%   are LINKED when they have the same buoy_platform_type, their buoy report times differ by at
%   least MinDt (0.1 h), and the buoy positions are no farther apart than Speed (1 m/s) times the
%   time difference plus Slack (2 km). Linked rows are grouped into connected components (one buoy
%   in one pass) and, in each, the row with the smallest |time_diff_hours| is kept (ties: smallest
%   distance_km). Row order of the survivors is preserved.
%
%   Needs the columns orbit_number, buoy_lat, buoy_lon, buoy_time_unix, buoy_platform_type,
%   time_diff_hours, distance_km. [T, nIn, info] also returns the input row count and a struct
%   with the number of linked pairs and of groups.
%
%   'Rule','id' (generation pcmask1c, D88, Task #65) replaces the track rule by the iQuam
%   platform_id of each report (BUOY_ID_OF): rows of one orbit with the same ID are one group, the
%   one nearest in time kept; rows with no ID found stay as they are. The output carries the ID
%   as a new column, buoy_id (string, the iQuam platform_id; "" where none was found). The track rule misses most
%   same-buoy pairs, because a drifter's reported position is often stale and then jumps, so the
%   implied speed exceeds 1 m/s (September 2005: 355 orbit x ID groups survived it; LOG.md P730).
%
%   Tested on the pcmask1 filtered table (ISSUE_ANALYSES/bootstrap_by_orbit/, LOG.md P723):
%   706,326 -> 525,043 rows; implied drift speed of linked pairs median 0.54 m/s; ~11 % of links
%   estimated to join two different buoys.

    p = inputParser;
    p.addParameter('Speed', 1);
    p.addParameter('MinDt', 0.1);
    p.addParameter('Slack', 2);
    p.addParameter('Rule', 'track');
    p.parse(varargin{:});  o = p.Results;
    need = {'orbit_number', 'buoy_lat', 'buoy_lon', 'buoy_time_unix', 'buoy_platform_type', ...
            'time_diff_hours', 'distance_km'};
    miss = setdiff(need, T.Properties.VariableNames);
    if ~isempty(miss)
        error('one_per_buoy_per_orbit: table lacks column(s) %s', strjoin(miss, ', '));
    end
    nIn = height(T);  info = struct('pairs', 0, 'groups', nIn);
    if nIn < 2, return, end

    if strcmpi(o.Rule, 'id')
        [id, name] = buoy_id_of(T.buoy_time_unix, T.buoy_lat, T.buoy_lon, T.buoy_platform_type);
        id = double(id);  T.buoy_id = name;   % the iQuam platform_id travels with the matchup (P737)
        none = id == 0;  id(none) = max(id) + (1:sum(none))';     % unmatched: each its own buoy
        [~, ~, g] = unique([double(T.orbit_number), id], 'rows');
        [~, k] = sortrows([g, abs(double(T.time_diff_hours)), double(T.distance_km)]);
        first = [true; g(k(2:end)) ~= g(k(1:end - 1))];
        keep = false(nIn, 1);  keep(k(first)) = true;
        T = T(keep, :);
        info = struct('pairs', nIn - max(g), 'groups', max(g), 'unmatched', sum(none));
        return
    end
    orb = double(T.orbit_number);  la = double(T.buoy_lat);  lo = double(T.buoy_lon);
    bt = double(T.buoy_time_unix) / 3600;  pt = double(T.buoy_platform_type);
    [~, ord] = sort(orb);  os = orb(ord);  edges = [0; find(diff(os)); nIn];
    I = cell(numel(edges) - 1, 1);  J = I;
    for j = 1:numel(edges) - 1
        r = ord(edges(j) + 1:edges(j + 1));
        if numel(r) < 2, continue, end
        [a, b] = find(triu(true(numel(r)), 1));
        a = r(a);  b = r(b);
        dt = abs(bt(a) - bt(b));
        ok = pt(a) == pt(b) & dt >= o.MinDt;
        a = a(ok);  b = b(ok);  dt = dt(ok);
        L = gc_km(la(a), lo(a), la(b), lo(b)) <= o.Speed * 3.6 * dt + o.Slack;
        I{j} = a(L);  J{j} = b(L);
    end
    I = vertcat(I{:});  J = vertcat(J{:});
    g = conncomp(graph(I, J, [], nIn))';
    [~, k] = sortrows([g, abs(double(T.time_diff_hours)), double(T.distance_km)]);
    first = [true; g(k(2:end)) ~= g(k(1:end - 1))];
    keep = false(nIn, 1);  keep(k(first)) = true;
    T = T(keep, :);
    info = struct('pairs', numel(I), 'groups', max(g));
end

function d = gc_km(la1, lo1, la2, lo2)
    R = 6371;  p1 = deg2rad(la1);  p2 = deg2rad(la2);
    a = sin((p2 - p1) / 2) .^ 2 + cos(p1) .* cos(p2) .* sin(deg2rad(lo2 - lo1) / 2) .^ 2;
    d = 2 * R * asin(min(1, sqrt(a)));
end
