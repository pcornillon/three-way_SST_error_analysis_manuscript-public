function A = annual_orbit_position_datasets(varargin)
%ANNUAL_ORBIT_POSITION_DATASETS  One orbit-position dataset per year (Task #9).
%
%   Builds the per-YEAR binned datasets needed to reproduce Figure 1 (across-track
%   biases: mean A-M, A-B, M-B) and Figure 3 (across-track standard deviations of the
%   same three pairs) of MATCHUP_ORBIT_POSITION_MAP, one dataset for each year of the
%   AMSR-E record, so trends in the biases and the stds over the years can be examined.
%
%   It is simply a loop over MATCHUP_ORBIT_POSITION_MAP('Years', y): that function reads
%   matchups_filtered.parquet (the fully filtered headline table, N ~ 2.89e6), keeps the
%   rows for year y, and bins them by [across-track x along-track] -- the binning that
%   produces the two figures. Each year uses ALL of its matchups; there is no orbit
%   sub-sampling. (The parquet is read once and filtered per year, so sub-sampling to a
%   fixed orbit count would only discard data and inflate the per-bin noise. Per-bin
%   sampling is recorded in each dataset's count map.)
%
%   Because MATCHUP_ORBIT_POSITION_MAP already caches to a per-year filename
%   (matchups_filtered_orbitpos_all_<year>_c8_r64.mat), a re-run with the same options
%   reloads instantly; pass 'Rebuild', true to force recomputation.
%
%   Name/Value options ('Years' and 'Plot' are consumed here; everything else is passed
%   straight through to MATCHUP_ORBIT_POSITION_MAP):
%     'Years'    2002:2011   Years to build. The record runs Jul 2002 - Oct 2011, so
%                            2002 and 2011 are PARTIAL years; pass 2003:2010 for the
%                            eight full years. Each year's N is printed so short years
%                            are obvious.
%     'Plot'     false       Draw Figures 1-3 for each year as it is built (this opens
%                            three windows PER year -- e.g. 24 for eight years). Default
%                            false: build the datasets only, then replot any single year
%                            with matchup_orbit_position_map('Years', y, 'Plot', true).
%     'Rebuild'  false       Passed through: rebuild each year even if its cache exists.
%     ... 'File','ColBin','RowBin','MinCount','MinColCount','Subset','NAcross','NAlong',
%         'ClipPct' ...       Passed through to MATCHUP_ORBIT_POSITION_MAP unchanged.
%
%   Returns a struct array A with one element per year:
%     A(k).year   the year
%     A(k).S      the dataset struct returned by MATCHUP_ORBIT_POSITION_MAP for that year
%   and prints a per-year summary table (matchups kept, occupied bins, cache file).
%
%   Examples:
%     A = annual_orbit_position_datasets;                       % all years, datasets only
%     A = annual_orbit_position_datasets('Years', 2003:2010);   % the eight full years
%     A = annual_orbit_position_datasets('Years', 2004, 'Plot', true);
%
%   See also MATCHUP_ORBIT_POSITION_MAP, SEASONAL_ORBIT_POSITION_DATASETS.

    p = inputParser;
    p.KeepUnmatched = true;                              % forward extra opts to the mapper
    p.addParameter('Years', 2002:2011, @isnumeric);
    p.addParameter('Plot',  false, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    years   = p.Results.Years(:)';
    doPlot  = logical(p.Results.Plot);
    passArg = unmatched2args(p.Unmatched);

    if isempty(years)
        error('annual_orbit_position_datasets:noYears', 'Years must be non-empty.');
    end

    A = struct('year', num2cell(years), 'S', cell(1, numel(years)));
    for i = 1:numel(years)
        y = years(i);
        fprintf('\n===== Year %d (%d of %d) =====\n', y, i, numel(years));
        A(i).S = matchup_orbit_position_map('Years', y, 'Plot', doPlot, passArg{:});
    end

    % ---- Per-year summary --------------------------------------------------
    fprintf('\n=== Annual orbit-position datasets ===\n');
    fprintf('%6s %14s %11s   %s\n', 'year', 'matchups', 'occ.bins', 'cache file');
    for i = 1:numel(A)
        S = A(i).S;
        [~, b, e] = fileparts(S.opt.OutFile);
        fprintf('%6d %14s %11d   %s\n', A(i).year, commas(S.meta.nMatchups), ...
                sum(S.count(:) > 0), [b e]);
    end
    fprintf(['\nReplot any year with: matchup_orbit_position_map(''Years'', <y>, ' ...
             '''Plot'', true)\n']);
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
