function [T, nIn] = one_per_satellite_cell(T)
% ONE_PER_SATELLITE_CELL  Keep one matchup per satellite cell: the buoy report nearest in time.
%
%   T = ONE_PER_SATELLITE_CELL(T) groups the rows of a matchup table by satellite cell
%   (orbit_number, l2eqa_row, l2eqa_col) and keeps, in each, the row with the smallest
%   |time_diff_hours|, ties broken by the smallest distance_km. The matchup builder pairs
%   every buoy report within +-3 h with the overpass, so a drifter reporting hourly gives
%   ~3.5 rows that share one AMSR-E and one MODIS value (5.4 for moored buoys). Keeping
%   one row per cell makes every row an independent satellite sample and stops moored
%   buoys being over-weighted (D85, Task #64). Row order of the survivors is preserved.

    nIn = height(T);
    if nIn == 0, return, end
    [~, ~, g] = unique([double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col)], 'rows');
    [~, o] = sortrows([g abs(double(T.time_diff_hours)) double(T.distance_km)]);
    first = true(numel(o), 1);  first(2:end) = g(o(2:end)) ~= g(o(1:end - 1));
    keep = false(nIn, 1);  keep(o(first)) = true;
    T = T(keep, :);
end
