function S = matchup_source(name)
% MATCHUP_SOURCE  Where a matchup generation lives and which AMSR-E column it uses.
%
%   S = MATCHUP_SOURCE(NAME) returns a struct describing one generation of the
%   per-year matchup parquets, so the builders and the scripts downstream of them
%   can switch generation with a single 'Source' option (Task #38, D63).
%
%   NAME is one of
%     'v2'      nearest-neighbour matchups_v2 in Dropbox -- the generation the
%               manuscript's numbers rest on until Task #38 is done (D56).
%     'lonfix'  natural-neighbour, longitude-fixed PCC-matchups_natural_lonfix,
%               read from the local copy on cornillon-laptop (D57, D63).
%     'pcmask'  PCC-matchups_natural_pcmask: the lonfix rows, in the same order, with
%               AMSR-E SST and wind NaN where any AMSR-E sample in the regrid has
%               proximity_confidence < 4 (MODIS_L2 Task #16, D25-D28); local copy on
%               cornillon-laptop (Task #48).
%     'v2rerun' matchups_v2 read as 'v2' (full record, nearest-neighbour column), but its
%               derived tables and caches go to their own folders, so a rerun never
%               overwrites the v2 headline files (Task #48, column (a)).
%     'lonfixrerun'  the lonfix files again, derived tables and caches in their own
%               folders: column (b) recomputed with the same code as (c) (Task #48).
%     'pcmask5' the headline (D75, D76, Task #49): the pcmask matchups and derived tables,
%               read only, with the five-region scheme; caches in their own folder.
%     'pcmask1' the pcmask matchups with one row per satellite cell, the buoy report nearest
%               in time (ONE_PER_SATELLITE_CELL; D85, Task #64); five regions; own derived
%               tables and caches. The headline from 2026-11-04.
%     'pcmask1b' as 'pcmask1', then one row per buoy per orbit (ONE_PER_BUOY_PER_ORBIT, D87,
%               Task #65); outputs in ~/Data/three-way/pcmask1b_derived/.
%     'pcmask1c' as 'pcmask1b', but "same buoy" is the same iQuam platform_id (D88, Task #65);
%               outputs in ~/Data/three-way/pcmask1c_derived/.
%     'pcmask1v' as 'pcmask1c', with the Gentemann (2014) vapour correction added to both AMSR-E
%               SST columns (BUILD_VAPOR_MATCHUPS, Task #78, D99, D100); source
%               PCC-matchups_natural_pcmask_vapor/, outputs in ~/Data/three-way/pcmask1v_derived/.
%     'jaxa'    the pcmask rows with JAXA's AMSR-E SST in L2eqa_AMSR_E_SST and
%               native_amsre_sst, and RSS wind without RSS's mask (BUILD_JAXA_MATCHUPS,
%               Task #60); five regions, as the headline. Its own derived tables and caches.
%     'jaxawind' as 'jaxa', but with JAXA's own wind (masked as its SST) in
%               l2eqa_amsre_wind_speed (BUILD_JAXA_MATCHUPS 'Wind','jaxa'; MODIS_L2 Task #18).
%     'pcmask5check' the headline rebuilt from the MODIS_L2 share on another machine, into
%               its own derived tables and caches, to check that RUN_JAXA_FIGURES
%               reproduces the installed figures (Task #60).
%
%   Fields of S:
%     name      the NAME given
%     dataDir   folder holding matchups_yyyy.parquet
%     outDir    folder the derived tables (preclip, filtered, cloudbin) go to
%     tag       suffix for derived file names and .mat caches ('' for v2)
%     amsreCol  the AMSR-E SST column: 'l2eqa_amsre_sst' (nearest) or
%               'L2eqa_AMSR_E_SST' (natural)
%     dropCols  columns not carried into the derived tables (the 81-element
%               1 km blocks of the lonfix files, which nothing here reads)
%     matDir    folder for this generation's .mat caches: the Dropbox
%               three-way-analysis folder (v2) or its lonfix/ or pcmask/ subfolder. Cache
%               file names are the same in both, so downstream scripts switch
%               generation through their 'DataDir' alone.
%     period    [y0 m0 y1 m1], the study period READ_MATCHUP_YEAR keeps, or [] for
%               everything in the files. lonfix: Sep 2002 - Aug 2011, SON 2002 through
%               JJA 2011, nine complete instances of every season (D66). v2: [].
%     regions   region scheme the caches are built with: 'six' (D64) or 'five' (D76)
%     derived   function handle: S.derived('preclip') -> full path of the
%               derived parquet for this generation
%
%   The derived lonfix tables go next to their source in ~/Data/three-way/, outside
%   Dropbox, like the source itself. The v2 paths are unchanged from before.

    if nargin < 1 || isempty(name), name = 'v2'; end
    home = getenv('HOME');

    switch lower(name)
        case 'v2'
            S.dataDir  = fullfile(home, 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2');
            S.outDir   = S.dataDir;
            S.tag      = '';
            S.amsreCol = 'l2eqa_amsre_sst';
            S.dropCols = {};
            S.period   = [];
        case 'lonfix'
            S.dataDir  = fullfile(home, 'Data', 'three-way', 'PCC-matchups_natural_lonfix');
            S.outDir   = fullfile(home, 'Data', 'three-way', 'lonfix_derived');
            S.tag      = '_lonfix';
            S.amsreCol = 'L2eqa_AMSR_E_SST';
            S.dropCols = {'regridded_sst_9x9', 'SST_In_9x9'};
            S.period   = [2002 9 2011 8];                       % D66
        case 'pcmask'
            S.dataDir  = fullfile(home, 'Data', 'three-way', 'PCC-matchups_natural_pcmask');
            S.outDir   = fullfile(home, 'Data', 'three-way', 'pcmask_derived');
            S.tag      = '_pcmask';
            S.amsreCol = 'L2eqa_AMSR_E_SST';
            S.dropCols = {'regridded_sst_9x9', 'SST_In_9x9'};
            S.period   = [2002 9 2011 8];                       % D66
        case 'pcmask5'
            S          = matchup_source('pcmask');              % same rows, same tables
            S          = rmfield(S, {'matDir', 'name', 'derived', 'regions'});
        case 'pcmask1'                                          % D85, Task #64
            S          = matchup_source('pcmask');              % same source files
            S          = rmfield(S, {'matDir', 'name', 'derived', 'regions'});
            S.outDir   = fullfile(home, 'Data', 'three-way', 'pcmask1_derived');
            S.tag      = '_pcmask1';
        case 'pcmask1b'                                         % D87, Task #65
            S          = matchup_source('pcmask');              % same source files
            S          = rmfield(S, {'matDir', 'name', 'derived', 'regions'});
            S.outDir   = fullfile(home, 'Data', 'three-way', 'pcmask1b_derived');
            S.tag      = '_pcmask1b';
        case 'pcmask1c'                                         % D88, Task #65
            S          = matchup_source('pcmask');              % same source files
            S          = rmfield(S, {'matDir', 'name', 'derived', 'regions'});
            S.outDir   = fullfile(home, 'Data', 'three-way', 'pcmask1c_derived');
            S.tag      = '_pcmask1c';
        case 'pcmask1v'                                         % Task #78, D99, D100
            S          = matchup_source('pcmask1c');            % the headline, with the vapour-
            S          = rmfield(S, {'matDir', 'name', 'derived', 'regions', ...   % corrected AMSR-E SST
                                     'onePerCell', 'onePerBuoy', 'buoyRule'});     % (BUILD_VAPOR_MATCHUPS)
            S.dataDir  = fullfile(home, 'Data', 'three-way', 'PCC-matchups_natural_pcmask_vapor');
            S.outDir   = fullfile(home, 'Data', 'three-way', 'pcmask1v_derived');
            S.tag      = '_pcmask1v';
            S.dropCols = {};                                    % built without them
        case 'jaxa'                                             % Task #60
            S.dataDir  = fullfile(home, 'Data', 'three-way', 'PCC-matchups_natural_jaxa');
            S.outDir   = fullfile(home, 'Data', 'three-way', 'jaxa_derived');
            S.tag      = '_jaxa';
            S.amsreCol = 'L2eqa_AMSR_E_SST';
            S.dropCols = {};                                    % built without them
            S.period   = [2002 9 2011 8];                       % D66
        case 'jaxawind'                                         % Task #60, JAXA wind
            S.dataDir  = fullfile(home, 'Data', 'three-way', 'PCC-matchups_natural_jaxawind');
            S.outDir   = fullfile(home, 'Data', 'three-way', 'jaxawind_derived');
            S.tag      = '_jaxawind';
            S.amsreCol = 'L2eqa_AMSR_E_SST';
            S.dropCols = {};
            S.period   = [2002 9 2011 8];                       % D66
        case 'pcmask5check'                                     % Task #60
            S          = matchup_source('pcmask');              % the headline, read from the share
            S          = rmfield(S, {'matDir', 'name', 'derived', 'regions'});
            S.dataDir  = '/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask';
            S.outDir   = fullfile(home, 'Data', 'three-way', 'pcmask5check_derived');
            S.tag      = '_pcmask5check';
        case 'lonfixrerun'
            S.dataDir  = fullfile(home, 'Data', 'three-way', 'PCC-matchups_natural_lonfix');
            S.outDir   = fullfile(home, 'Data', 'three-way', 'lonfixrerun_derived');
            S.tag      = '_lonfixrerun';
            S.amsreCol = 'L2eqa_AMSR_E_SST';
            S.dropCols = {'regridded_sst_9x9', 'SST_In_9x9'};
            S.period   = [2002 9 2011 8];                       % D66
        case 'v2rerun'
            S.dataDir  = fullfile(home, 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2');
            S.outDir   = fullfile(home, 'Data', 'three-way', 'v2rerun_derived');
            S.tag      = '_v2rerun';
            S.amsreCol = 'l2eqa_amsre_sst';
            S.dropCols = {};
            S.period   = [];
        otherwise
            error('matchup_source:unknown', 'Unknown matchup source ''%s''.', name);
    end
    S.matDir = fullfile(home, 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');
    if ~strcmpi(name, 'v2'), S.matDir = fullfile(S.matDir, lower(name)); end
    S.name = lower(name);
    S.regions = 'six';
    if any(strcmpi(name, {'pcmask5', 'pcmask1', 'pcmask1b', 'pcmask1c', 'pcmask1v', 'jaxa', 'jaxawind', 'pcmask5check'})), S.regions = 'five'; end
    S.onePerCell = any(strcmpi(name, {'pcmask1', 'pcmask1b', 'pcmask1c', 'pcmask1v'}));   % D85: one matchup per satellite cell
    S.onePerBuoy = any(strcmpi(name, {'pcmask1b', 'pcmask1c', 'pcmask1v'}));             % D87: then one per buoy per orbit
    S.buoyRule = 'track';  if any(strcmpi(name, {'pcmask1c', 'pcmask1v'})), S.buoyRule = 'id'; end   % D88: by iQuam platform_id
    outDir = S.outDir; tag = S.tag;
    S.derived = @(kind) fullfile(outDir, sprintf('matchups_%s%s.parquet', kind, tag));
end
