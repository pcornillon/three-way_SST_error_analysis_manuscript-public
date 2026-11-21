function A = seasonal_orbit_position_datasets(varargin)
%SEASONAL_ORBIT_POSITION_DATASETS  One orbit-position dataset per season (Task #9).
%
%   Builds four binned datasets -- DJF, MAM, JJA, SON -- each pooling all matchups of
%   that meteorological season over the ENTIRE record, binned by orbit position, so
%   SEASONAL differences in the across-track biases (Figure 1) and standard deviations
%   (Figure 3) of MATCHUP_ORBIT_POSITION_MAP can be examined alongside the annual trends
%   from ANNUAL_ORBIT_POSITION_DATASETS.
%
%   It loops MATCHUP_ORBIT_POSITION_MAP('Months', season_months, 'Years', <all>) and
%   caches each season under a clean label:
%       DJF = [12 1 2]   MAM = [3 4 5]   JJA = [6 7 8]   SON = [9 10 11]
%       -> matchups_filtered_orbitpos_all_DJF_c8_r64.mat, ..._MAM_..., etc.
%   Each season uses ALL of its matchups over all years (no orbit sub-sampling -- see
%   ANNUAL_ORBIT_POSITION_DATASETS for why: sub-sampling would only discard data). The
%   per-bin count map records the sampling.
%
%   NOTE ON DJF: a "season" here is defined purely by calendar month, so DJF pools
%   December of one year with January-February of the same calendar year (standard
%   month-of-year compositing). If instead you want DJF to span the *winter* (Dec of
%   year Y with Jan-Feb of Y+1) that is a different grouping -- say so and I will adjust.
%
%   Name/Value options ('Seasons', 'Years' and 'Plot' are consumed here; everything else
%   is forwarded to MATCHUP_ORBIT_POSITION_MAP):
%     'Seasons'  {'DJF','MAM','JJA','SON'}  Which seasons to build (subset/reorder ok).
%     'Years'    []          Restrict the pool to these years ([] = the whole record).
%                            Use this to build, say, only-full-year seasonal composites.
%     'Plot'     false       Draw Figures 1-3 for each season as it is built (three
%                            windows per season). Default false: build datasets only,
%                            then replot a season with its cache via the mapper's fast
%                            path, e.g.
%                              matchup_orbit_position_map('Months',[12 1 2],'Label','DJF','Plot',true)
%     'Rebuild'  false       Passed through: rebuild even if a season's cache exists.
%     ... 'File','ColBin','RowBin','MinCount','MinColCount','Subset','NAcross','NAlong',
%         'ClipPct' ...       Passed through to MATCHUP_ORBIT_POSITION_MAP unchanged.
%
%   Returns a struct array A with one element per season:
%     A(k).season   'DJF' | 'MAM' | 'JJA' | 'SON'
%     A(k).months   the month numbers pooled
%     A(k).S        the dataset struct returned by MATCHUP_ORBIT_POSITION_MAP
%   and prints a per-season summary table.
%
%   Examples:
%     A = seasonal_orbit_position_datasets;                       % all four seasons
%     A = seasonal_orbit_position_datasets('Seasons', {'JJA','DJF'});
%     A = seasonal_orbit_position_datasets('Years', 2003:2010);   % full-year composites
%
%   See also MATCHUP_ORBIT_POSITION_MAP, ANNUAL_ORBIT_POSITION_DATASETS.

    seasonMonths = struct('DJF', [12 1 2], 'MAM', [3 4 5], ...
                          'JJA', [6 7 8],  'SON', [9 10 11]);

    p = inputParser;
    p.KeepUnmatched = true;                              % forward extra opts to the mapper
    p.addParameter('Seasons', {'DJF','MAM','JJA','SON'}, ...
                   @(c) iscellstr(c) || isstring(c));
    p.addParameter('Years', [], @isnumeric);
    p.addParameter('Plot',  false, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    seasons = cellstr(p.Results.Seasons(:)');
    years   = p.Results.Years;
    doPlot  = logical(p.Results.Plot);
    passArg = unmatched2args(p.Unmatched);

    A = struct('season', {}, 'months', {}, 'S', {});
    for i = 1:numel(seasons)
        sName = upper(strtrim(seasons{i}));
        if ~isfield(seasonMonths, sName)
            error('seasonal_orbit_position_datasets:badSeason', ...
                  'Unknown season "%s" (use DJF, MAM, JJA or SON).', sName);
        end
        mon = seasonMonths.(sName);
        fprintf('\n===== Season %s  (months %s;  %d of %d) =====\n', ...
                sName, mat2str(mon), i, numel(seasons));
        S = matchup_orbit_position_map('Months', mon, 'Years', years, ...
                                       'Label', sName, 'Plot', doPlot, passArg{:});
        A(i) = struct('season', sName, 'months', mon, 'S', S);
    end

    % ---- Per-season summary ------------------------------------------------
    fprintf('\n=== Seasonal orbit-position datasets ===\n');
    if isempty(years), ytxt = 'all years'; else, ytxt = mat2str(years(:)'); end
    fprintf('(pool: %s)\n', ytxt);
    fprintf('%7s %14s %11s   %s\n', 'season', 'matchups', 'occ.bins', 'cache file');
    for i = 1:numel(A)
        S = A(i).S;
        [~, b, e] = fileparts(S.opt.OutFile);
        fprintf('%7s %14s %11d   %s\n', A(i).season, commas(S.meta.nMatchups), ...
                sum(S.count(:) > 0), [b e]);
    end
end

% ======================================================================
function args = unmatched2args(u)
% Convert an inputParser Unmatched struct into a {name, value, ...} cell for forwarding.
    f = fieldnames(u);
    args = cell(1, 2 * numel(f));
    for i = 1:numel(f)
        args{2*i - 1} = f{i};
        args{2*i}     = u.(f{i});
    end
end

% ======================================================================
function s = commas(n)
% Integer with thousands separators.
    s = regexprep(sprintf('%d', n), '(\d)(?=(\d{3})+$)', '$1,');
end
