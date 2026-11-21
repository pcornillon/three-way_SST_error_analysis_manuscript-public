function [id, name] = buoy_id_of(t, la, lo, pt)
% BUOY_ID_OF  iQuam platform_id index of buoy reports, from the BUILD_BUOY_ID_LOOKUP tables.
%
%   ID = BUOY_ID_OF(T, LAT, LON, PT) returns, for buoy reports at unix time T (s), position
%   LAT, LON (deg) and platform type PT, the uint32 index into IDS of ~/Dropbox/Data/MODIS_L2/three-way-analysis/iquam_buoy_id/buoy_ids.mat;
%   0 where the report is not in the lookup. [ID, NAME] also returns the platform_id itself
%   (string; "" where not found). Yearly tables are cached between calls.
%   D88, Task #65.

    persistent cache IDS
    if isempty(cache), cache = containers.Map('KeyType', 'double', 'ValueType', 'any'); end
    dir_ = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', 'iquam_buoy_id');
    t = double(t(:));  k = [round(t), round(1e3 * double(la(:))), round(1e3 * double(lo(:))), round(double(pt(:)))];
    yr = year(datetime(t, 'ConvertFrom', 'posixtime', 'TimeZone', 'UTC'));
    id = zeros(numel(t), 1, 'uint32');
    for y = unique(yr)'
        if ~isKey(cache, y)
            L = load(fullfile(dir_, sprintf('buoy_id_%d.mat', y)), 'KEY', 'ID');  cache(y) = L;
        end
        L = cache(y);  s = yr == y;
        [tf, loc] = ismember(k(s, :), L.KEY, 'rows');
        v = zeros(sum(s), 1, 'uint32');  v(tf) = L.ID(loc(tf));  id(s) = v;
    end
    if nargout > 1
        if isempty(IDS), L = load(fullfile(dir_, 'buoy_ids.mat'), 'IDS');  IDS = string(L.IDS); end
        name = strings(numel(id), 1);  name(id > 0) = IDS(id(id > 0));
    end
end
