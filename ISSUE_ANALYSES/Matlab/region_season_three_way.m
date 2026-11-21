function T = region_season_three_way(varargin)
%REGION_SEASON_THREE_WAY  Three-way sigma in 6 sigma-homogeneous regions x 4 seasons.
%
%   Task #12, steps 2 and 3. Selects the filtered matchups falling in each of the six
%   orbit-position regions of DEFINE_SIGMA_REGIONS in each meteorological season
%   (DJF / MAM / JJA / SON) -- 24 geographically and temporally constrained subsets --
%   and returns the three-way (triple-collocation) random-error standard deviations of
%   AMSR-E, MODIS and the buoys for each, using Eq. (tc_solution) of the manuscript:
%
%       sigma_A^2 = 1/2 (V_AM + V_AB - V_MB)
%       sigma_M^2 = 1/2 (V_AM + V_MB - V_AB)
%       sigma_B^2 = 1/2 (V_AB + V_MB - V_AM)      V_XY = Var(X - Y)
%
%   Two sources, giving the SAME numbers:
%
%     'Source','cache'    (default) reads the four cached seasonal orbit-position
%                         datasets built by SEASONAL_ORBIT_POSITION_DATASETS,
%                             matchups_filtered_orbitpos_all_<SEASON>_c8_r64.mat
%                         and sums their additive per-bin sum / sumsq / count over each
%                         region's bins. Because variance is exactly recoverable from
%                         those sums, this reproduces what re-reading the matchups gives,
%                         in seconds and with no 214 MB parquet read. The four seasonal
%                         caches partition the whole filtered table (689,175 + 710,531 +
%                         779,755 + 713,209 = 2,892,670 = N of the headline set), so no
%                         matchup is missed or double counted.
%
%     'Source','matchups' re-reads matchups_filtered.parquet, assigns every matchup to a
%                         region (from l2eqa_col / l2eqa_row) and a season (from month),
%                         and calls THREE_WAY_SIGMA on each of the 24 subsets. Slower,
%                         but it is the independent check, it is what you need for
%                         anything the sums cannot give -- bootstrap CIs ('Bootstrap'),
%                         a robust MAD variance ('Estimator','mad'), a per-region
%                         iterative clip ('Clip'), distributions -- and it can write the
%                         24 subsets out ('SaveSubsets') for further work.
%
%   Caveats worth carrying into any interpretation:
%     * Regions are ORBIT-POSITION boxes, not lat/lon polygons (see the header of
%       DEFINE_SIGMA_REGIONS): each pools all longitudes, and an along-track row range
%       fixes a latitude band AND the ascending(day)/descending(night) branch.
%     * The input is the POST-clip filtered table, so the global iterative-3sigma clip
%       has already been applied over the whole record, not per region.
%     * The diurnal-warming filter removed day matchups with wind < 6 m/s, so the
%       ascending/day regions (R4, R5, R6) are a high-wind subsample.
%     * Pooling bins within a region puts the between-bin spread of the mean difference
%       into V_XY, exactly as running the three-way on the region's matchups would.
%       That is intended, but it means a region-internal bias gradient inflates the
%       sigma of whichever instrument carries it (Task #6).
%
%   Name/Value options:
%     'Regions'     []       Struct array from DEFINE_SIGMA_REGIONS; [] builds it
%                            (with 'Plot',false,'Save',false).
%     'DataDir'     <Dropbox three-way-analysis>
%     'Seasons'     {'DJF','MAM','JJA','SON'}
%     'Pattern'     'matchups_filtered_orbitpos_all_%s_c8_r64.mat'  cache template.
%     'Source'      'cache' | 'matchups'
%     'File'        <matchups_v2/matchups_filtered.parquet>   'matchups' source only.
%     'Estimator'   'std' | 'mad'    'matchups' source only (passed to THREE_WAY_SIGMA).
%     'Clip'        []               'matchups' source only: per-subset iterative
%                                    n-sigma clip on A-M before the variances.
%     'Bootstrap'   0                'matchups' source only: number of bootstrap
%                                    resamples for percentile CIs on each sigma.
%     'Alpha'       0.05             Bootstrap CI level (0.05 -> 95 %).
%     'Seed'        42               RNG seed for the bootstrap.
%     'ExtraVars'   {}               'matchups' source only: extra columns to read
%                                    from the parquet, for use by 'Select'.
%     'Select'      []               'matchups' source only: function handle taking the
%                                    read table and returning a logical row mask, applied
%                                    BEFORE the region/season assignment. Use it to
%                                    restrict the analysis to a subset of the post-clip
%                                    table -- e.g. the most spatially homogeneous decile:
%                                       X  = @(T) reshape(cell2mat(T.l2eqa_modis_3x3),9,[])';
%                                       sel= @(T) (max(X(T),[],2)-min(X(T),[],2)) < 0.155;
%                                       region_season_three_way('Source','matchups', ...
%                                          'ExtraVars',{'l2eqa_modis_3x3'},'Select',sel, ...
%                                          'OutName','region_season_three_way_dT10');
%                                    The clip is NOT re-run on the subset (D49): the
%                                    global iterative-3sigma clip is already baked into
%                                    matchups_filtered.parquet and the subset partitions it.
%     'OutName'     'region_season_three_way'   Basename of the saved .mat/.csv. Change
%                                    it whenever 'Select' is used, or the subset result
%                                    overwrites the full-table one.
%     'SaveSubsets' false            'matchups' source only: write the 24 subsets to
%                                    <DataDir>/region_season_matchups_c8_r64.mat.
%     'Save'        true             Save the result table to
%                                    <DataDir>/region_season_three_way.mat (+ .csv).
%
%   Returns a 24-row table T: region, season, N, sdAM, sdAB, sdMB, sigA, sigM, sigB,
%   meanAM, meanAB, meanMB (plus sigX_lo/sigX_hi CI columns and sigX_sd, the standard
%   deviation of the bootstrap distribution, when 'Bootstrap' > 0), ordered region-major.
%   A row's sigma is NEGATIVE-flagged (NaN with a warning) if the recovered variance is
%   negative, which the uncorrelated-error assumption cannot produce but a correlated
%   pair can.
%
%   Examples:
%     T = region_season_three_way;                                    % fast, exact
%     T = region_season_three_way('Source','matchups','Bootstrap',500);
%     T = region_season_three_way('Source','matchups','SaveSubsets',true);
%
%   See also DEFINE_SIGMA_REGIONS, THREE_WAY_SIGMA, SEASONAL_ORBIT_POSITION_DATASETS.

    p = inputParser;
    p.addParameter('Generation',  'v2',   @(x) ischar(x) || isstring(x));   % D63; MATCHUP_SOURCE
    p.addParameter('Regions',     [],     @(x) isempty(x) || isstruct(x));
    p.addParameter('DataDir',     '',     @ischar);
    p.addParameter('Seasons',     {'DJF','MAM','JJA','SON'}, @(c) iscellstr(c) || isstring(c));
    p.addParameter('Pattern',     'matchups_filtered_orbitpos_all_%s_c8_r64.mat', @ischar);
    p.addParameter('Source',      'cache', @(s) any(strcmpi(s, {'cache','matchups'})));
    p.addParameter('File',        '',     @ischar);
    p.addParameter('Estimator',   'std',  @(s) any(strcmpi(s, {'std','mad'})));
    p.addParameter('Clip',        [],     @(x) isempty(x) || (isscalar(x) && x > 0));
    p.addParameter('Bootstrap',   0,      @(x) isscalar(x) && x >= 0);
    p.addParameter('Alpha',       0.05,   @(x) isscalar(x) && x > 0 && x < 1);
    p.addParameter('Seed',        42,     @isscalar);
    p.addParameter('ExtraVars',   {},     @(c) iscellstr(c) || isstring(c) || isempty(c));
    p.addParameter('Select',      [],     @(x) isempty(x) || isa(x, 'function_handle'));
    p.addParameter('OutName',     'region_season_three_way', @ischar);
    p.addParameter('SaveSubsets', false,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('Save',        true,   @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;
    G = matchup_source(char(opt.Generation));
    if isempty(opt.DataDir), opt.DataDir = G.matDir; end
    if isempty(opt.File),    opt.File    = G.derived('filtered'); end
    opt.Source  = lower(opt.Source);
    opt.Seasons = cellstr(opt.Seasons(:)');

    if ~isempty(opt.Select) && ~strcmp(opt.Source, 'matchups')
        error('region_season_three_way:selectNeedsMatchups', ...
              ['''Select'' filters individual matchups, which the cached per-bin ' ...
               'accumulators cannot do. Use ''Source'',''matchups''.']);
    end
    if ~isempty(opt.Select) && strcmp(opt.OutName, 'region_season_three_way')
        warning('region_season_three_way:outNameClash', ...
                ['''Select'' is set but ''OutName'' is the default, so this subset ' ...
                 'result will overwrite the full-table one. Pass ''OutName''.']);
    end

    if isempty(opt.Regions)
        opt.Regions = define_sigma_regions('DataDir', opt.DataDir, 'Plot', false, 'Save', false);
    end
    R  = opt.Regions;
    nR = numel(R);
    nS = numel(opt.Seasons);

    seasonMonths = struct('DJF', [12 1 2], 'MAM', [3 4 5], 'JJA', [6 7 8], 'SON', [9 10 11]);

    switch opt.Source
        case 'cache',    [T, extra] = from_cache(R, opt);
        case 'matchups', [T, extra] = from_matchups(R, opt, seasonMonths);
    end

    print_table(T, R, opt);

    if opt.Save
        outMat = fullfile(opt.DataDir, [opt.OutName '.mat']);
        save(outMat, 'T', 'R', 'opt', 'extra', '-v7.3');
        fprintf('Saved %s\n', outMat);
        outCsv = fullfile(opt.DataDir, [opt.OutName '.csv']);
        writetable(T, outCsv);
        fprintf('Saved %s\n', outCsv);
    end
    fprintf('(%d regions x %d seasons = %d subsets)\n', nR, nS, nR * nS);
end

% ======================================================================
function [T, extra] = from_cache(R, opt)
% Exact three-way sigmas from the additive per-bin accumulators of the seasonal caches.
    pairs = {'AM', 'AB', 'MB'};
    nS = numel(opt.Seasons);
    A  = cell(1, nS);
    for s = 1:nS
        f = fullfile(opt.DataDir, sprintf(opt.Pattern, opt.Seasons{s}));
        if ~isfile(f)
            error('region_season_three_way:missingCache', ...
                  ['Seasonal cache not found: %s\nBuild it with ' ...
                   'seasonal_orbit_position_datasets.'], f);
        end
        L = load(f, 'S');
        A{s} = L.S;
        fprintf('Loaded %-3s : %s   (N = %d)\n', opt.Seasons{s}, f, L.S.meta.nMatchups);
    end

    rows = {};
    for k = 1:numel(R)
        m = R(k).mask;
        for s = 1:nS
            S = A{s};
            n = sum(S.count(m));
            st = struct('N', n);
            for q = 1:numel(pairs)
                pr  = pairs{q};
                s1  = sum(S.(['sum'   pr])(m));
                s2  = sum(S.(['sumsq' pr])(m));
                st.(['V'    pr]) = (s2 - s1^2 / max(n, 1)) / max(n - 1, 1);
                st.(['mean' pr]) = s1 / max(n, 1);
            end
            rows{end+1} = make_row(R(k).name, opt.Seasons{s}, st);   %#ok<AGROW>
        end
    end
    T = vertcat(rows{:});
    extra = struct('source', 'cache', 'seasonalN', cellfun(@(S) S.meta.nMatchups, A));
end

% ======================================================================
function [T, extra] = from_matchups(R, opt, seasonMonths)
% Independent path: re-read the filtered matchups, build the 24 subsets, run
% THREE_WAY_SIGMA on each (with the optional clip / estimator / bootstrap).
    here = fileparts(mfilename('fullpath'));
    tw   = fullfile(here, '..', '..', 'Reproduce_manuscript_tables', 'Matlab');
    if isfolder(tw), addpath(tw); end
    if ~exist('three_way_sigma', 'file')
        error('region_season_three_way:noThreeWay', ...
              'three_way_sigma.m not found (expected in %s).', tw);
    end
    if ~isfile(opt.File)
        error('region_season_three_way:noFile', 'Matchup file not found: %s', opt.File);
    end

    g    = R(1).grid;
    want = {'l2eqa_col', 'l2eqa_row', 'l2eqa_lat', 'l2eqa_lon', 'month', 'year', ...
            'l2eqa_local_hour', 'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', ...
            'l2eqa_amsre_wind_speed'};
    info  = parquetinfo(opt.File);
    avail = alias_amsre_column(string(info.VariableNames));
    want  = [want, cellstr(string(opt.ExtraVars(:)'))];
    want  = want(ismember(string(want), avail));
    want  = unique(want, 'stable');
    need  = ["l2eqa_col", "l2eqa_row", "month", "l2eqa_amsre_sst", "buoy_sst"];
    miss  = setdiff(need, string(want));
    if ~isempty(miss)
        error('region_season_three_way:missingCols', 'Column(s) not in %s: %s', ...
              opt.File, strjoin(cellstr(miss), ', '));
    end
    fprintf('Reading %s ...\n', opt.File);
    D = read_matchup_table(opt.File, want);
    fprintf('  %d rows.\n', height(D));

    if ~isempty(opt.Select)
        selMask = logical(opt.Select(D));
        if numel(selMask) ~= height(D)
            error('region_season_three_way:badSelect', ...
                  '''Select'' returned %d elements for a %d-row table.', ...
                  numel(selMask), height(D));
        end
        D = D(selMask, :);
        fprintf('  ''Select'' retained %d of %d rows (%.2f %%).\n', ...
                height(D), numel(selMask), 100 * mean(selMask));
    end

    if ~ismember('conv_modis_sst_cs', D.Properties.VariableNames)
        % Cool-skin correction (Donlon 2002), as in filter_matchups / build_preclip.
        dT = -0.14 - 0.30 .* exp(-D.l2eqa_amsre_wind_speed ./ 3.7);
        D.conv_modis_sst_cs = D.l2eqa_conv_modis_sst - dT;
    end

    ci = floor(double(D.l2eqa_col) / g.colBin) + 1;
    ri = floor(double(D.l2eqa_row) / g.rowBin) + 1;
    inGrid = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;
    lin = nan(height(D), 1);
    lin(inGrid) = sub2ind([g.nColBins g.nRowBins], ci(inGrid), ri(inGrid));

    regIdx = zeros(height(D), 1);
    for k = 1:numel(R)
        idx = find(R(k).mask);
        hit = inGrid & ismember(lin, idx);
        if any(regIdx(hit) ~= 0)
            warning('region_season_three_way:overlap', ...
                    'Region %s overlaps an earlier region for %d matchups.', ...
                    R(k).name, nnz(regIdx(hit) ~= 0));
        end
        regIdx(hit) = k;
    end
    fprintf('  assigned to a region: %d of %d (%.2f %%); unassigned bins are the\n', ...
            nnz(regIdx > 0), height(D), 100 * mean(regIdx > 0));
    fprintf('  sparse along-track ends and the polar rows the regions leave out.\n');

    rng(opt.Seed);
    rows  = {};
    subs  = struct('region', {}, 'season', {}, 'N', {}, 'table', {});
    geoRows = {};
    for k = 1:numel(R)
        for s = 1:numel(opt.Seasons)
            sea = opt.Seasons{s};
            sel = regIdx == k & ismember(D.month, seasonMonths.(sea));
            Ds  = D(sel, :);
            [sig, out] = three_way_sigma(Ds.l2eqa_amsre_sst, Ds.conv_modis_sst_cs, ...
                                         Ds.buoy_sst, 'Estimator', opt.Estimator, ...
                                         'Clip', opt.Clip);
            st = struct('N', out.N, 'VAM', out.V.VAM, 'VAB', out.V.VAB, 'VMB', out.V.VMB, ...
                        'meanAM', mean(Ds.l2eqa_amsre_sst - Ds.conv_modis_sst_cs, 'omitnan'), ...
                        'meanAB', mean(Ds.l2eqa_amsre_sst - Ds.buoy_sst,          'omitnan'), ...
                        'meanMB', mean(Ds.conv_modis_sst_cs - Ds.buoy_sst,        'omitnan'));
            row = make_row(R(k).name, sea, st);
            row.sigA = sig.A;  row.sigM = sig.M;  row.sigB = sig.B;   % honour NaN-on-negative

            if opt.Bootstrap > 0
                [lo, hi, sd] = boot_ci(Ds.l2eqa_amsre_sst, Ds.conv_modis_sst_cs, Ds.buoy_sst, ...
                                   opt.Bootstrap, opt.Alpha, opt.Estimator, opt.Clip);
                row.sigA_lo = lo(1);  row.sigA_hi = hi(1);  row.sigA_sd = sd(1);
                row.sigM_lo = lo(2);  row.sigM_hi = hi(2);  row.sigM_sd = sd(2);
                row.sigB_lo = lo(3);  row.sigB_hi = hi(3);  row.sigB_sd = sd(3);
            end
            rows{end+1} = row;                                        %#ok<AGROW>

            if opt.SaveSubsets
                subs(end+1) = struct('region', R(k).name, 'season', sea, ...
                                     'N', height(Ds), 'table', Ds);    %#ok<AGROW>
            end
            % Empirical geography of the subset: the evidence that a region is NOT a
            % lat/lon polygon (latitude is banded, longitude is global).
            if ismember('l2eqa_lat', Ds.Properties.VariableNames) && ~isempty(Ds)
                geoRows{end+1} = table(string(R(k).name), string(sea), ...
                    min(Ds.l2eqa_lat), max(Ds.l2eqa_lat), ...
                    min(Ds.l2eqa_lon), max(Ds.l2eqa_lon), ...
                    'VariableNames', {'region','season','latMin','latMax','lonMin','lonMax'}); %#ok<AGROW>
            end
        end
    end
    T = vertcat(rows{:});
    extra = struct('source', 'matchups', 'file', opt.File, ...
                   'estimator', opt.Estimator, 'clip', opt.Clip, ...
                   'bootstrap', opt.Bootstrap, 'geo', {vertcat(geoRows{:})});

    if opt.SaveSubsets
        outFile = fullfile(opt.DataDir, 'region_season_matchups_c8_r64.mat');
        save(outFile, 'subs', 'R', '-v7.3');
        fprintf('Saved the 24 subsets: %s\n', outFile);
    end
end

% ======================================================================
function row = make_row(name, season, st)
% One result row from N, the three pairwise variances and the three mean differences.
    vA = 0.5 * (st.VAM + st.VAB - st.VMB);
    vM = 0.5 * (st.VAM + st.VMB - st.VAB);
    vB = 0.5 * (st.VAB + st.VMB - st.VAM);
    if min([vA vM vB]) < 0
        warning('region_season_three_way:negativeVariance', ...
                '%s %s: recovered variance < 0 (%.5f, %.5f, %.5f degC^2).', ...
                name, season, vA, vM, vB);
    end
    sq = @(v) sqrt(max(v, 0)) * sign_or_nan(v);
    row = table(string(name), string(season), st.N, ...
                sqrt(st.VAM), sqrt(st.VAB), sqrt(st.VMB), ...
                sq(vA), sq(vM), sq(vB), ...
                st.meanAM, st.meanAB, st.meanMB, ...
                'VariableNames', {'region','season','N','sdAM','sdAB','sdMB', ...
                                  'sigA','sigM','sigB','meanAM','meanAB','meanMB'});
end

% ======================================================================
function s = sign_or_nan(v)
% 1 for a usable variance, NaN for a negative one (so a bad stratum is visibly NaN
% rather than silently clamped to 0).
    if v >= 0, s = 1; else, s = NaN; end
end

% ======================================================================
function [lo, hi, sd] = boot_ci(A, M, B, nBoot, alpha, estimator, clip)
% Percentile bootstrap CI for [sigma_A sigma_M sigma_B] of one subset, plus the standard
% deviation of the bootstrap distribution -- the "sigma of the sigmas" Peter asked for on
% 2026-08-07 for the Section 7.4 table. The SD is reported rather than the CI half-width
% because it is the sampling uncertainty on the estimate itself and does not assume the
% bootstrap distribution is symmetric.
    n = numel(A);
    S = nan(nBoot, 3);
    if n < 10, lo = nan(1,3); hi = nan(1,3); sd = nan(1,3); return; end
    for b = 1:nBoot
        j = randi(n, n, 1);
        s = three_way_sigma(A(j), M(j), B(j), 'Estimator', estimator, 'Clip', clip);
        S(b, :) = [s.A s.M s.B];
    end
    lo = prctile(S, 100 * alpha / 2,       1);
    hi = prctile(S, 100 * (1 - alpha / 2), 1);
    sd = std(S, 0, 1, 'omitnan');
end

% ======================================================================
function print_table(T, R, opt)
    fprintf('\n=== Three-way sigma by region x season  (source: %s', opt.Source);
    if strcmp(opt.Source, 'matchups')
        fprintf(', estimator %s', opt.Estimator);
        if ~isempty(opt.Clip), fprintf(', clip %g sigma', opt.Clip); end
    end
    fprintf(') ===\n');
    hasCI = ismember('sigA_lo', T.Properties.VariableNames);
    fprintf('%-4s %-4s %10s  %8s %8s %8s   %7s %7s %7s   %9s %9s %9s\n', ...
            'reg', 'sea', 'N', 'sd(A-M)', 'sd(A-B)', 'sd(M-B)', ...
            'sig_A', 'sig_M', 'sig_B', 'mean A-M', 'mean A-B', 'mean M-B');
    for k = 1:numel(R)
        rows = find(T.region == R(k).name);
        for i = rows'
            fprintf('%-4s %-4s %10s  %8.4f %8.4f %8.4f   %7.4f %7.4f %7.4f   %+9.4f %+9.4f %+9.4f\n', ...
                    T.region(i), T.season(i), addcomma(T.N(i)), ...
                    T.sdAM(i), T.sdAB(i), T.sdMB(i), T.sigA(i), T.sigM(i), T.sigB(i), ...
                    T.meanAM(i), T.meanAB(i), T.meanMB(i));
            if hasCI
                fprintf('%-4s %-4s %10s  %8s %8s %8s   %7s %7s %7s   [%.4f-%.4f] [%.4f-%.4f] [%.4f-%.4f]\n', ...
                        '', '', '', '', '', '', '', '', '', ...
                        T.sigA_lo(i), T.sigA_hi(i), T.sigM_lo(i), T.sigM_hi(i), ...
                        T.sigB_lo(i), T.sigB_hi(i));
            end
        end
        fprintf('%-4s %-4s %10s  (%s; %s)\n', '', 'all', addcomma(sum(T.N(rows))), ...
                R(k).desc, sprintf('lat %.0f to %.0f', R(k).latRange(1), R(k).latRange(2)));
        fprintf('\n');
    end
end

% ======================================================================
function s = addcomma(n)
    s = regexprep(sprintf('%d', round(n)), '(\d)(?=(\d{3})+$)', '$1,');
end
