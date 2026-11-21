function build_buoy_id_lookup(varargin)
% BUILD_BUOY_ID_LOOKUP  Recover the iQuam platform_id of every buoy report used by the matchups.
%
%   BUILD_BUOY_ID_LOOKUP() reads, year by year, the buoy columns of the matchup source files of
%   generation 'pcmask' (all platform types), and joins each distinct buoy report to the iQuam
%   v2.10 monthly files on the exact key
%       [buoy_time_unix (s), round(1e3*buoy_lat), round(1e3*buoy_lon), platform_type].
%   The matchup tables carry no buoy identifier; iQuam does (platform_id, a WMO number for
%   drifters). Tested on September 2005: every matchup found its iQuam record, platform type and
%   SST (K - 273.15) agreed exactly, and 8 of 5,246 keys matched two records with different IDs
%   (LOG.md P730). Where a key matches several records the smallest ID is taken.
%
%   Writes, per year, <OutDir>/buoy_id_<yyyy>.mat with KEY (n x 4 double, sorted) and ID (n x 1
%   uint32 index into IDS), and <OutDir>/buoy_ids.mat with IDS (string array of platform_id).
%   Prints, per year, the reports matched, unmatched and ambiguous.
%
%   'Mode' splits the work between two machines, through Dropbox, when the matchup files (15 GB)
%   and the iQuam files (17 GB) are on different machines (P733):
%     'full'   (default) both on this machine;
%     'export' write only the keys, <OutDir>/keys_<yyyy>.mat (KEY, int32 n x 4), from the
%              matchup files — run where the matchups are;
%     'match'  read the keys from <OutDir>/keys_<yyyy>.mat instead of the matchup files and
%              write the lookup — run where iQuam is.
%
%   Options: 'IQuamDir' (~/Data/three-way/iQuam_v2.10), 'OutDir' (~/Dropbox/Data/MODIS_L2/three-way-analysis/iquam_buoy_id),
%   'Years' (2002:2011), 'Generation' ('pcmask').
%   Used by ONE_PER_BUOY_PER_ORBIT with 'Rule','id' (generation 'pcmask1c', D88, Task #65).

    home = getenv('HOME');
    p = inputParser;
    p.addParameter('IQuamDir', fullfile(home, 'Data', 'three-way', 'iQuam_v2.10'));
    p.addParameter('OutDir', fullfile(home, 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', 'iquam_buoy_id'));
    p.addParameter('Mode', 'full');
    p.addParameter('Years', 2002:2011);
    p.addParameter('Generation', 'pcmask');
    p.parse(varargin{:});  o = p.Results;
    if ~exist(o.OutDir, 'dir'), mkdir(o.OutDir); end
    if ~strcmpi(o.Mode, 'match'), S = matchup_source(o.Generation); end
    idFile = fullfile(o.OutDir, 'buoy_ids.mat');
    if exist(idFile, 'file'), load(idFile, 'IDS'); else, IDS = strings(0, 1); end

    for y = o.Years
        kFile = fullfile(o.OutDir, sprintf('keys_%d.mat', y));
        if strcmpi(o.Mode, 'match')
            L = load(kFile, 'KEY');  K = double(L.KEY);  clear L
        else
            F = read_matchup_table(fullfile(S.dataDir, sprintf('matchups_%d.parquet', y)), ...
                {'buoy_time_unix', 'buoy_lat', 'buoy_lon', 'buoy_platform_type'});
            K = unique(mkkey(double(F.buoy_time_unix), double(F.buoy_lat), double(F.buoy_lon), ...
                double(F.buoy_platform_type)), 'rows');
            clear F
            if strcmpi(o.Mode, 'export')
                KEY = int32(K);  save(kFile, 'KEY', '-v7.3');  d = dir(kFile);
                fprintf('%d: %d distinct buoy reports -> %s (%.0f MB)\n', y, size(K, 1), kFile, d.bytes / 1e6);
                continue
            end
        end
        % iQuam for the months of this year, plus the neighbouring months (reports near midnight
        % at a month boundary)
        QK = zeros(0, 4);  QI = strings(0, 1);
        for m = 0:13
            d = datetime(y, m, 1);
            f = fullfile(o.IQuamDir, sprintf('%s-STAR-L2i_GHRSST-SST-iQuam-V2.10-v01.0-fv01.0.nc', ...
                char(d, 'yyyyMM')));
            if ~exist(f, 'file'), continue, end
            pt = double(ncread(f, 'platform_type'));  s = true(size(pt));
            r = @(v) double(ncread(f, v));
            t = posixtime(datetime(r('year'), r('month'), r('day'), r('hour'), r('minute'), r('second'), ...
                'TimeZone', 'UTC'));
            la = double(ncread(f, 'lat'));  lo = double(ncread(f, 'lon'));  id = ncread(f, 'platform_id');
            QK = [QK; mkkey(t(s), la(s), lo(s), pt(s))];  QI = [QI; string(id(s))];  %#ok<AGROW>
        end
        % one ID per key: the smallest
        [QK, ord] = sortrows([QK, double(categorical(QI))]);  QI = QI(ord);
        [uq, first] = unique(QK(:, 1:4), 'rows', 'first');
        nRec = accumarray(cumsum([true; any(diff(QK(:, 1:4)) ~= 0, 2)]), 1);
        uid = QI(first);
        % ambiguity: keys whose records carry more than one distinct ID
        U4 = unique(QK, 'rows');            % distinct (key, ID) pairs, sorted like uq
        nDistinct = accumarray(cumsum([true; any(diff(U4(:, 1:4)) ~= 0, 2)]), 1);
        [tf, loc] = ismember(K, uq, 'rows');
        [IDS, ~, ix] = unique([IDS; uid(loc(tf))], 'stable');
        ID = zeros(size(K, 1), 1, 'uint32');
        ID(tf) = uint32(ix(end - sum(tf) + 1:end));
        KEY = K;  %#ok<NASGU>
        save(fullfile(o.OutDir, sprintf('buoy_id_%d.mat', y)), 'KEY', 'ID', '-v7.3');
        fprintf('%d: %d distinct buoy reports; matched %d (%.3f%%), unmatched %d; ambiguous keys %d; iQuam records %d (keys with >1 record %d)\n', ...
            y, size(K, 1), sum(tf), 100 * mean(tf), sum(~tf), sum(nDistinct(loc(tf)) > 1), size(QK, 1), sum(nRec > 1));
    end
    if strcmpi(o.Mode, 'export'), return, end
    save(idFile, 'IDS');
    fprintf('%d distinct platform IDs\n', numel(IDS));
end

function k = mkkey(t, la, lo, pt)
    k = [round(t), round(1e3 * la), round(1e3 * lo), round(pt)];
end
