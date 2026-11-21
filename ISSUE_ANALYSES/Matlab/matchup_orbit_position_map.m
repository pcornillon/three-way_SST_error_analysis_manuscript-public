function S = matchup_orbit_position_map(varargin)
% MATCHUP_ORBIT_POSITION_MAP  Orbit-position dependence in the FILTERED matchups.
%
%   Task #6.1. Task #5 (orbit_diff_position_map) averaged AMSR-E - MODIS over ALL
%   pixels of 100 random 2004 orbits (full-orbit fields, pre-clip) and found a clear
%   ACROSS-TRACK (scan-position) bias gradient, strongest on the ascending (day) pass
%   at ~70S-10S. This script asks the same question of the data that actually drives
%   the manuscript's headline sigma values: the fully filtered matchup table
%   (filter cascade + iterative 3-sigma clip, N ~ 2.89e6).
%
%   Matchups are SPARSE POINTS, not a dense field, so this is a BINNED map: matchups
%   are binned by [across-track column x along-track row] -- the same orbit grid used
%   in Task #5 ([232 across x ~4027 along], 0-based in the table) -- and within each
%   bin the mean of
%
%       A - M   (l2eqa_amsre_sst - conv_modis_sst_cs)
%       A - B   (l2eqa_amsre_sst - buoy_sst)
%       M - B   (conv_modis_sst_cs - buoy_sst)
%
%   is mapped, together with the matchup count. A - B and M - B are what attribute a
%   scan-position bias to an instrument (Task #6.2): the buoy has no scan position, so
%   a bias that appears in A - B but not in M - B lives in AMSR-E, and vice versa.
%
%   Why it matters (Task #6, from Sec. 6.3 Eq. tc_solution). With
%   sigma_A^2 = 0.5*(V_AM + V_AB - V_MB), a deterministic across-track bias b(x)
%   carried by one instrument inflates ONLY that instrument's three-way sigma, by
%   Var(b) over the sampled scan positions -- a systematic error mislabelled as
%   random. This script prints the count-weighted Var of each across-track profile as
%   a first-order size estimate of that term; the proper impact test (recompute sigma
%   after removing the across-track-position mean) is Task #6.3.
%
%   Sampling caveat this script is designed to expose: the filter cascade may not
%   sample the scan positions evenly (buoys cluster; the diurnal-warming filter drops
%   day + wind < 6 m/s, i.e. much of the ascending/day pass). The bottom panel is the
%   across-track sampling histogram -- if the asymmetric scan positions are barely
%   sampled in the filtered table, the Task #5 asymmetry cannot move the headline
%   sigma much, and that is itself the answer.
%
%   Presentation follows Task #5: along-track VERTICAL, labelled by (near-)nadir
%   latitude, with the equator drawn as the latitude == 0 contour of the binned
%   latitude field (it appears twice -- ascending and descending -- and is tilted by
%   the orbit inclination). The nadir column is marked in black.
%
%   Name/Value options:
%     'File'      <matchups_filtered.parquet>  Matchup table to read. Use
%                 matchups_preclip.parquet to see the same map before the 3-sigma clip.
%     'ColBin'    8      Across-track bin width in pixels (232 / 8 = 29 bins).
%     'RowBin'    64     Along-track bin width in pixels (~4027 / 64 = 63 bins).
%     'MinCount'  20     Bins with fewer matchups are blanked in the maps (they are
%                        still counted in the raw profiles, which are count-weighted).
%     'MinColCount' 500  Across-track bins with fewer matchups in total are excluded
%                        from the adjusted profile, the even/odd split and the
%                        statistics (the swath edges hold a handful of matchups whose
%                        means are meaningless but would dominate a range statistic).
%     'NAcross'   232    Across-track width of the ORBIT GRID. Do not infer this from
%     'NAlong'    4027   the matchups: AMSR-E's swath is narrower than the MODIS L2eqa
%                        grid, so matchups occupy only the central columns (~32-207)
%                        and a data-derived width would misplace nadir.
%     'Subset'    'all'  'all' | 'day' | 'night'.  Day/night from l2eqa_local_hour
%                        (day = 06:00-18:00 local). NOTE: in the filtered table the
%                        diurnal-warming filter has already removed day matchups with
%                        wind < 6 m/s, so 'day' here is a high-wind subsample.
%     'Years'     []     Restrict to these years (e.g. 2004); [] = all (2002-2011).
%     'Months'    []     Restrict to these calendar months (e.g. [12 1 2] = DJF) using
%                        the 'month' column; [] = all. Leave 'Years' empty to pool a
%                        season over the whole record (see SEASONAL_ORBIT_POSITION_DATASETS).
%     'Label'     ''     Tag used in the auto cache filename in place of the year/month
%                        tag (e.g. 'DJF'), for cleanly-named stratified datasets.
%     'NadirCols' 16     Width (in across-track pixels) of the near-nadir strip used
%                        to define the along-track latitude labels.
%     'Plot'      true   Draw the summary figure.
%     'ClipPct'   2      Colour-range percentile for the maps.
%     'Rebuild'   false  Recompute even if the cached .mat exists.
%     'OutFile'   <auto> Cache file (accumulators + means + provenance). Defaults into
%                        ~/Dropbox/Data/MODIS_L2/three-way-analysis/ (not the repo).
%
%   Returns a struct with the binned fields, the across-track profiles, and meta.
%
%   Examples:
%     matchup_orbit_position_map;                             % build + save + plot
%     matchup_orbit_position_map('Subset', 'night');
%     matchup_orbit_position_map('Years', 2004, 'ColBin', 4);
%     matchup_orbit_position_map('Plot', true);               % replot the cached run
%
%   See also ORBIT_DIFF_POSITION_MAP (Task #5, dense full-orbit version),
%   FILTER_MATCHUPS, THREE_WAY_SIGMA.

    p = inputParser;
    p.addParameter('Generation', 'v2', @(x) ischar(x) || isstring(x));   % D63; see MATCHUP_SOURCE
    p.addParameter('File',      '',    @ischar);
    p.addParameter('ColBin',    8,     @(x) isscalar(x) && x >= 1);
    p.addParameter('RowBin',    64,    @(x) isscalar(x) && x >= 1);
    p.addParameter('MinCount',  20,    @(x) isscalar(x) && x >= 0);
    p.addParameter('MinColCount', 500, @(x) isscalar(x) && x >= 0);
    p.addParameter('NAcross',   232,   @(x) isscalar(x) && x >= 1);
    p.addParameter('NAlong',    4027,  @(x) isscalar(x) && x >= 1);
    p.addParameter('Subset',    'all', @(s) any(strcmpi(s, {'all', 'day', 'night'})));
    p.addParameter('Years',     [],    @isnumeric);
    p.addParameter('Months',    [],    @isnumeric);
    p.addParameter('Label',     '',    @ischar);
    p.addParameter('NadirCols', 16,    @(x) isscalar(x) && x >= 1);
    p.addParameter('Plot',      true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('ClipPct',   2,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.addParameter('Rebuild',   false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutFile',   '',    @ischar);
    p.parse(varargin{:});
    opt = p.Results;
    opt.Subset = lower(opt.Subset);
    G      = matchup_source(char(opt.Generation));
    matDir = G.matDir;
    if ~isfolder(matDir), mkdir(matDir); end   % .mat outputs live in Dropbox, not the repo
    if isempty(opt.File), opt.File = G.derived('filtered'); end

    if isempty(opt.OutFile)
        [~, base] = fileparts(opt.File);
        if ~isempty(G.tag), base = erase(base, G.tag); end   % same cache names in G.matDir
        if ~isempty(opt.Label)
            stag = opt.Label;                       % caller-supplied stratum tag (e.g. 'DJF')
        else
            if isempty(opt.Years)
                ytag = 'allyr';
            else
                ytag = strjoin(cellstr(compose('%d', opt.Years(:)')), '-');
            end
            if isempty(opt.Months)
                mtag = '';
            else
                mtag = ['_m' strjoin(cellstr(compose('%d', opt.Months(:)')), '-')];
            end
            stag = [ytag mtag];
        end
        opt.OutFile = fullfile(matDir, sprintf('%s_orbitpos_%s_%s_c%d_r%d.mat', ...
                                base, opt.Subset, stag, opt.ColBin, opt.RowBin));
    end

    % ---- Fast path: replot a cached run ----------------------------------
    if ~opt.Rebuild && isfile(opt.OutFile)
        L = load(opt.OutFile);
        S = L.S;
        if ~isfield(S, 'okCol') || ~isfield(S, 'profAdjAM') || ~isfield(S, 'oddAmpAB')
            % Cache predates the grid-extent fix (nadir was placed from the matchup
            % extremes, not the 232-px orbit grid) and the two-way / even-odd fields.
            warning('matchup_orbit_position_map:staleCache', ...
                    'Cache %s predates the nadir/two-way fix; rebuilding.', opt.OutFile);
            opt.Rebuild = true;
        else
            fprintf('Loaded %s (%d matchups, %d occupied bins).\n', ...
                    opt.OutFile, S.meta.nMatchups, sum(S.count(:) > 0));
            report(S);
            if opt.Plot, plot_results(S, opt.ClipPct, opt.MinCount); end
            return
        end
    end

    % ---- Read only the columns we need -----------------------------------
    if ~isfile(opt.File)
        error('matchup_orbit_position_map:noFile', 'Matchup file not found: %s', opt.File);
    end
    want = {'l2eqa_col', 'l2eqa_row', 'l2eqa_lat', 'l2eqa_amsre_sst', ...
            'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_local_hour', ...
            'l2eqa_amsre_wind_speed', 'year'};
    if ~isempty(opt.Months), want{end+1} = 'month'; end
    info  = parquetinfo(opt.File);
    avail = alias_amsre_column(string(info.VariableNames));
    missing = setdiff(string(want), avail);
    if ~isempty(missing)
        % conv_modis_sst_cs is absent from the raw per-year files; rebuild it there.
        if isequal(missing, "conv_modis_sst_cs") && any(avail == "l2eqa_conv_modis_sst")
            want{strcmp(want, 'conv_modis_sst_cs')} = 'l2eqa_conv_modis_sst';
        else
            error('matchup_orbit_position_map:missingCols', ...
                  'Column(s) not in %s: %s', opt.File, strjoin(cellstr(missing), ', '));
        end
    end
    fprintf('Reading %s ...\n', opt.File);
    T = read_matchup_table(opt.File, want);
    nRead = height(T);

    if ~ismember('conv_modis_sst_cs', T.Properties.VariableNames)
        % Cool-skin correction (Donlon 2002), as in filter_matchups / build_preclip.
        dT_cs = -0.14 - 0.30 .* exp(-T.l2eqa_amsre_wind_speed ./ 3.7);
        T.conv_modis_sst_cs = T.l2eqa_conv_modis_sst - dT_cs;
    end

    % ---- Subsetting -------------------------------------------------------
    keep = true(nRead, 1);
    if ~isempty(opt.Years),  keep = keep & ismember(T.year,  opt.Years);  end
    if ~isempty(opt.Months), keep = keep & ismember(T.month, opt.Months); end
    h = T.l2eqa_local_hour;
    switch opt.Subset
        case 'day',   keep = keep & (h >= 6 & h < 18);
        case 'night', keep = keep & (h < 6 | h >= 18);
    end
    T = T(keep, :);
    nUsed = height(T);
    fprintf('  %d rows read; %d kept (subset "%s"%s%s).\n', nRead, nUsed, opt.Subset, ...
            ternary(isempty(opt.Years),  '', sprintf(', years %s',  mat2str(opt.Years(:)'))), ...
            ternary(isempty(opt.Months), '', sprintf(', months %s', mat2str(opt.Months(:)'))));
    if nUsed == 0
        error('matchup_orbit_position_map:emptySubset', 'No matchups survive the subset.');
    end

    % ---- Bin by [across-track x along-track] ------------------------------
    % The grid extent must come from the ORBIT GRID (232 x ~4027), not from the
    % matchup extremes: AMSR-E's swath is narrower than the MODIS L2eqa grid, so
    % matchups only occupy the central columns (~32-207). Sizing the grid from the
    % data would put nadir in the wrong place and destroy the symmetry test below.
    col = double(T.l2eqa_col);          % 0-based across-track (expect 0..231)
    row = double(T.l2eqa_row);          % 0-based along-track  (expect 0..~4026)
    nAcross = max(max(col) + 1, opt.NAcross);
    nAlong  = max(max(row) + 1, opt.NAlong);
    ci = floor(col / opt.ColBin) + 1;   nCB = ceil(nAcross / opt.ColBin);
    ri = floor(row / opt.RowBin) + 1;   nRB = ceil(nAlong  / opt.RowBin);
    sz = [nCB nRB];

    A = double(T.l2eqa_amsre_sst);
    M = double(T.conv_modis_sst_cs);
    B = double(T.buoy_sst);
    D = struct('AM', A - M, 'AB', A - B, 'MB', M - B);
    pairs = fieldnames(D);

    count = accumarray([ci ri], 1, sz, @sum, 0);
    S = struct();
    for k = 1:numel(pairs)
        f = pairs{k};
        s1 = accumarray([ci ri], D.(f),      sz, @sum, 0);
        s2 = accumarray([ci ri], D.(f).^2,   sz, @sum, 0);
        mn = s1 ./ count;   mn(count == 0) = NaN;
        S.(['mean' f]) = mn;
        S.(['sum'  f]) = s1;
        S.(['sumsq' f]) = s2;
    end
    S.count = count;

    % Binned latitude field (for the y-axis labels and the equator contour).
    sLat = accumarray([ci ri], double(T.l2eqa_lat), sz, @sum, 0);
    S.meanLat = sLat ./ count;   S.meanLat(count == 0) = NaN;

    % Near-nadir latitude per along-track bin -> y tick labels. Falls back to the
    % all-column mean where the near-nadir strip is unsampled.
    nadirPix  = (nAcross - 1) / 2;
    nadirBins = unique(max(1, min(nCB, floor(((nadirPix - opt.NadirCols/2) : ...
                                              (nadirPix + opt.NadirCols/2)) / opt.ColBin) + 1)));
    wN = count(nadirBins, :);
    lN = S.meanLat(nadirBins, :);
    nadirLat = sum(lN .* wN, 1, 'omitnan') ./ sum(wN .* isfinite(lN), 1);
    allLat   = sum(S.meanLat .* count, 1, 'omitnan') ./ sum(count .* isfinite(S.meanLat), 1);
    bad = ~isfinite(nadirLat);
    nadirLat(bad) = allLat(bad);
    S.nadirLat = nadirLat;

    % ---- Across-track profiles --------------------------------------------
    % Two profiles are formed, and they answer different questions:
    %
    %  prof<pair>    RAW, count-weighted over along-track: sum(d)/sum(n) over all
    %                matchups at that across-track position. Every MATCHUP gets equal
    %                weight, so it is the true whole-orbit mean at that scan position
    %                -- but matchup density varies strongly with latitude, so it
    %                CONFOUNDS scan position with which latitudes were sampled there.
    %
    %  profAdj<pair> ADJUSTED: the across-track term a_i of a count-weighted additive
    %                two-way fit  d_ij ~ a_i + s_j  (i = across-track bin,
    %                j = along-track bin, constraint: count-weighted mean of s = 0),
    %                solved by weighted alternating least squares. This is the
    %                scan-position dependence with the along-track/latitude term
    %                projected out -- the honest estimate of b(x).
    %
    % Both are then split into components EVEN and ODD about nadir. That split is the
    % instrument discriminant: a cross-track scanner's path-length/view-zenith bias is
    % EVEN in scan angle (symmetric about nadir), whereas a left-right asymmetry --
    % relative solar/spacecraft azimuth along a conical scan -- is ODD (antisymmetric,
    % zero at nadir).
    S.colCount = sum(count, 2);
    S.rowCount = sum(count, 1);
    nadirPixC  = (nAcross - 1) / 2;
    xc         = (((1:nCB)') - 0.5) * opt.ColBin - 0.5;    % across-track bin centres
    S.colCentres = xc;
    okCol      = S.colCount >= opt.MinColCount;
    S.okCol    = okCol;

    for k = 1:numel(pairs)
        f = pairs{k};
        n  = S.colCount;
        s1 = sum(S.(['sum'   f]), 2);
        s2 = sum(S.(['sumsq' f]), 2);
        mu = s1 ./ n;                              mu(n == 0) = NaN;
        vr = (s2 - (s1.^2) ./ max(n, 1)) ./ max(n - 1, 1);   vr(n < 2) = NaN;
        S.(['prof'   f]) = mu;                     % across-track mean (raw)
        S.(['profSE' f]) = sqrt(vr ./ max(n, 1));  % standard error of that mean
        S.(['profSD' f]) = sqrt(vr);               % scatter within the column bin

        adj = twoway_profile(S.(['mean' f]), count);
        adj(~okCol) = NaN;
        S.(['profAdj' f]) = adj;

        [ev, od] = even_odd(xc, adj, nadirPixC, okCol);
        S.(['even' f]) = ev;
        S.(['odd'  f]) = od;
    end

    % ---- Amplitude of the odd / even shape vs ALONG-TRACK (latitude) -------
    % The global profile above averages the whole orbit. This projects each
    % along-track bin's own across-track profile onto the GLOBAL odd (and even)
    % shape, by weighted least squares:  amp_j = <w, shape .* comp_j> / <w, shape^2>.
    % amp = 1 means that latitude shows the global asymmetry at full strength, 0 means
    % it is absent, negative means it is REVERSED. This is the direct bridge to Task #5,
    % which found the asymmetry strongest on the ascending (day) pass at ~70S-10S: a
    % solar-azimuth origin should make amp track the day side of the orbit.
    seCell = struct();
    for k = 1:numel(pairs)
        f  = pairs{k};
        vr = (S.(['sumsq' f]) - (S.(['sum' f]).^2) ./ max(count, 1)) ./ max(count - 1, 1);
        vr(count < 2) = NaN;
        seCell.(f) = sqrt(vr ./ max(count, 1));      % SE of each bin mean
    end
    % Exact index mirroring is available only when the grid divides evenly.
    exactMirror = (mod(nAcross, opt.ColBin) == 0);
    for k = 1:numel(pairs)
        f = pairs{k};
        for c = {'odd', 'even'}
            comp  = c{1};
            shape = S.([comp f]);
            [amp, ampSE] = shape_amplitude(S.(['mean' f]), count, seCell.(f), ...
                                           xc, nadirPixC, okCol, shape, comp, exactMirror);
            S.([comp 'Amp'   f]) = amp;
            S.([comp 'AmpSE' f]) = ampSE;
        end
    end

    S.opt  = opt;
    S.meta = struct('file', opt.File, 'subset', opt.Subset, 'years', opt.Years, ...
                    'months', opt.Months, 'label', opt.Label, ...
                    'nRead', nRead, 'nMatchups', nUsed, ...
                    'colBin', opt.ColBin, 'rowBin', opt.RowBin, ...
                    'minColCount', opt.MinColCount, ...
                    'nAcross', nAcross, 'nAlong', nAlong, ...
                    'nColBins', nCB, 'nRowBins', nRB, 'nadirPix', nadirPix, ...
                    'built', datestr(now, 'yyyy-mm-dd HH:MM:SS'), ...
                    'note', ['Binned matchup means by [across-track x along-track]. ' ...
                             'A = l2eqa_amsre_sst, M = conv_modis_sst_cs, B = buoy_sst. ' ...
                             'dim1 across-track bin, dim2 along-track bin. Profiles are ' ...
                             'count-weighted over along-track.']);

    save(opt.OutFile, 'S', '-v7.3');
    fprintf('Saved: %s\n', opt.OutFile);

    report(S);
    if opt.Plot, plot_results(S, opt.ClipPct, opt.MinCount); end
end

% ======================================================================
function report(S)
% Print the across-track profiles and the count-weighted Var(b) preview.
    m = S.meta;
    fprintf('\n=== Matchup orbit-position summary ===\n');
    fprintf('file      : %s\n', m.file);
    fprintf('subset    : %s   years: %s\n', m.subset, ...
            ternary(isempty(m.years), 'all', mat2str(m.years(:)')));
    fprintf('matchups  : %d (of %d rows read)\n', m.nMatchups, m.nRead);
    fprintf('grid      : %d across-track bins (%d px) x %d along-track bins (%d px)\n', ...
            m.nColBins, m.colBin, m.nRowBins, m.rowBin);
    fprintf('occupied  : %d bins (%.1f%%), median count %.0f, max %d\n', ...
            sum(S.count(:) > 0), 100*mean(S.count(:) > 0), ...
            median(S.count(S.count > 0)), max(S.count(:)));

    pairs = {'AM', 'AB', 'MB'};
    lab   = {'A-M', 'A-B', 'M-B'};
    w  = S.colCount;
    ok = S.okCol;

    fprintf('\nAcross-track profiles.  "raw" = count-weighted over along-track (every\n');
    fprintf('matchup equally weighted, so latitude sampling is folded in); "adj" = the\n');
    fprintf('across-track term of the two-way fit d ~ a(col) + s(row), i.e. with the\n');
    fprintf('along-track/latitude term projected out.  dNadir = signed distance from nadir.\n');
    fprintf('Bins with N < %d are excluded from "adj" and from the statistics below.\n\n', ...
            m.minColCount);
    fprintf('%6s %7s %8s | %18s | %18s | %18s\n', 'px', 'dNadir', 'N', ...
            'A-M raw+-SE / adj', 'A-B raw+-SE / adj', 'M-B raw+-SE / adj');
    for i = 1:m.nColBins
        if w(i) == 0, continue; end
        px = S.colCentres(i);
        fprintf('%6.0f %7.0f %8d', px, px - m.nadirPix, w(i));
        for k = 1:3
            fprintf(' | %+7.4f %6.4f %+7.4f', S.(['prof' pairs{k}])(i), ...
                    S.(['profSE' pairs{k}])(i), S.(['profAdj' pairs{k}])(i));
        end
        fprintf('\n');
    end

    fprintf('\nCount-weighted across-track statistics of the ADJUSTED profile\n');
    fprintf('(preview of the Task #6.3 term):\n');
    for k = 1:3
        b  = S.(['profAdj' pairs{k}]);
        g  = isfinite(b) & ok;
        mu = sum(w(g) .* b(g)) / sum(w(g));
        vb = sum(w(g) .* (b(g) - mu).^2) / sum(w(g));
        fprintf('  %-4s  mean %+.4f  Var(b) %.5f degC^2  sd(b) %.4f degC  range %.4f degC\n', ...
                lab{k}, mu, vb, sqrt(vb), max(b(g)) - min(b(g)));
    end
    fprintf(['  [Var(b) is the inflation a purely across-track-dependent bias adds to the\n' ...
             '   sigma^2 of whichever instrument carries it (Eq. tc_solution). Still an\n' ...
             '   upper bound: part of the spread is sampling noise (cf. the SE column).\n' ...
             '   Task #6.3 does the real test.]\n']);

    fprintf('\nEVEN / ODD decomposition of the adjusted profile about nadir (px %.1f).\n', ...
            m.nadirPix);
    fprintf('EVEN = symmetric in |scan angle| (path length / view zenith -> cross-track IR);\n');
    fprintf('ODD  = left-right antisymmetric, zero at nadir (azimuthal / conical-scan).\n');
    fprintf('%6s %10s %10s %10s %10s %10s %10s\n', 'dNadir', ...
            'A-M ev', 'A-M od', 'A-B ev', 'A-B od', 'M-B ev', 'M-B od');
    for i = 1:m.nColBins
        if ~ok(i) || S.colCentres(i) < m.nadirPix, continue; end   % half swath suffices
        fprintf('%6.0f', S.colCentres(i) - m.nadirPix);
        for k = 1:3
            fprintf(' %10.4f %10.4f', S.(['even' pairs{k}])(i), S.(['odd' pairs{k}])(i));
        end
        fprintf('\n');
    end
    fprintf('\n  count-weighted variance split:\n');
    for k = 1:3
        e = S.(['even' pairs{k}]);  o = S.(['odd' pairs{k}]);
        g = isfinite(e) & isfinite(o) & ok;
        me = sum(w(g) .* e(g)) / sum(w(g));
        ve = sum(w(g) .* (e(g) - me).^2) / sum(w(g));
        vo = sum(w(g) .* o(g).^2) / sum(w(g));            % odd part has zero mean
        fprintf('  %-4s  Var(even) %.5f  Var(odd) %.5f  degC^2   -> odd is %.0f%% of the total\n', ...
                lab{k}, ve, vo, 100 * vo / max(ve + vo, eps));
    end

    fprintf('\nAmplitude of the across-track shape vs along-track position\n');
    fprintf('(each along-track bin projected onto the GLOBAL shape; 1 = full strength,\n');
    fprintf(' 0 = absent, <0 = reversed.  Bridge to Task #5.)\n');
    lat = S.nadirLat;
    [~, jTurn] = max(lat);
    amps = {'oddAmpAB', 'evenAmpMB', 'oddAmpAM'};
    alab = {'odd A-B (AMSR-E)', 'even M-B (MODIS)', 'odd A-M'};
    for k = 1:numel(amps)
        a  = S.(amps{k});
        nw = S.rowCount;
        g  = isfinite(a) & nw > 0;
        ga = g;  ga(jTurn+1:end) = false;      % ascending half
        gd = g;  gd(1:jTurn)     = false;      % descending half
        wm = @(sel) sum(a(sel) .* nw(sel)) / max(sum(nw(sel)), eps);
        fprintf('  %-18s  all %+.2f | ascending %+.2f | descending %+.2f', ...
                alab{k}, wm(g), wm(ga), wm(gd));
        aa = a;  aa(~g) = -Inf;
        [mx, jm] = max(aa);
        fprintf('   max %+.2f at %s\n', mx, strrep(lat_str(lat(jm)), '\circ', ' deg '));
    end

    fprintf('\nAcross-track sampling (occupied bins only):\n');
    wo = w(w > 0);
    fprintf('  %d occupied of %d bins, columns %.0f-%.0f px; min %d, median %.0f, max %d\n', ...
            numel(wo), m.nColBins, S.colCentres(find(w > 0, 1, 'first')), ...
            S.colCentres(find(w > 0, 1, 'last')), min(wo), median(wo), max(wo));
    fprintf('=======================================\n\n');
end

% ======================================================================
function a = twoway_profile(Dm, W)
% Across-track term of the count-weighted additive two-way fit  Dm_ij ~ a_i + s_j,
% with the identifiability constraint (count-weighted mean of s) = 0, solved by
% weighted alternating least squares. Removes the along-track/latitude sampling
% confound from the across-track profile.
    [nC, nR] = size(Dm);
    D0 = Dm;  D0(W == 0) = 0;
    nCol = sum(W, 2);          % matchups per across-track bin
    nRow = sum(W, 1);          % matchups per along-track bin
    s = zeros(1, nR);
    a = zeros(nC, 1);
    for it = 1:200
        E = D0 - repmat(s, nC, 1);   E(W == 0) = 0;
        aNew = sum(E .* W, 2) ./ max(nCol, eps);
        F = D0 - repmat(aNew, 1, nR);  F(W == 0) = 0;
        s = sum(F .* W, 1) ./ max(nRow, eps);
        s = s - sum(s .* nRow) / max(sum(nRow), eps);      % re-centre
        if it > 1 && max(abs(aNew - a)) < 1e-9, a = aNew; break; end
        a = aNew;
    end
    a(nCol == 0) = NaN;
end

% ======================================================================
function [amp, ampSE] = shape_amplitude(Dm, W, SE, x, x0, ok, shape, comp, exactMirror)
% Project each along-track bin's across-track profile onto a fixed across-track
% SHAPE (the global odd or even component), by weighted least squares:
%     amp_j = sum_i w_ij * shape_i * comp_i(j)  /  sum_i w_ij * shape_i^2
% where comp_i(j) is the odd (or even) part of column bin i at along-track bin j.
% amp = 1 reproduces the global shape at full strength; 0 means absent; < 0 reversed.
% ampSE propagates the per-bin standard errors; it is NaN unless the across-track
% bins mirror exactly about nadir (which needs the grid width to divide evenly).
    nRB = size(Dm, 2);
    amp   = nan(1, nRB);
    ampSE = nan(1, nRB);
    g = isfinite(shape) & ok;
    if nnz(g) < 3, return; end
    nCB = size(Dm, 1);
    mir = nCB + 1 - (1:nCB)';                 % exact mirror index (validated below)

    for j = 1:nRB
        y = Dm(:, j);  w = W(:, j);
        [ev, od] = even_odd(x, y, x0, isfinite(y));
        if strcmp(comp, 'odd'), cj = od; else, cj = ev; end
        h = g & isfinite(cj) & w > 0;
        if nnz(h) < 3, continue; end
        den = sum(w(h) .* shape(h).^2);
        if den <= 0, continue; end
        amp(j) = sum(w(h) .* shape(h) .* cj(h)) / den;

        if exactMirror
            % Var of the odd/even part at i is (SE_i^2 + SE_mirror(i)^2)/4.
            sm = SE(mir, j);
            vc = (SE(:, j).^2 + sm.^2) / 4;
            hv = h & isfinite(vc);
            if nnz(hv) >= 3
                ampSE(j) = sqrt(sum((w(hv) .* shape(hv)).^2 .* vc(hv))) / den;
            end
        end
    end
end

% ======================================================================
function [ev, od] = even_odd(x, b, x0, ok)
% Split profile b(x) into components even and odd about x0. The mirrored value
% b(2*x0 - x) is interpolated, so this does not require the bins to straddle nadir
% symmetrically. Both are NaN where the mirror position is unsampled.
    ev = nan(size(b));  od = nan(size(b));
    g = isfinite(b) & ok;
    if nnz(g) < 2, return; end
    bm = interp1(x(g), b(g), 2*x0 - x, 'linear', NaN);     % mirrored profile
    ev = (b + bm) / 2;
    od = (b - bm) / 2;
    ev(~g) = NaN;  od(~g) = NaN;
end

% ======================================================================
function plot_results(S, clipPct, minCount)
% Top (rows 1-3): four maps -- mean A-M, A-B, M-B and matchup count -- with
% along-track VERTICAL (labelled by near-nadir latitude), across-track horizontal,
% overlaid with the nadir column (black) and the equator (magenta, lat == 0 contour).
% Row 4: across-track profiles with SE whiskers. Row 5: across-track sampling.
    m  = S.meta;
    phi = 100 - clipPct;
    nRB = m.nRowBins;

    shown = S.count >= minCount;                 % display mask for the maps
    pairs = {'AM', 'AB', 'MB'};
    lab   = {'AMSR-E - MODIS', 'AMSR-E - buoy', 'MODIS - buoy'};

    fig = figure('Name', 'Matchup difference vs orbit position', 'Color', 'w', ...
                 'Position', [40 30 1320 1020]);
    tl = tiledlayout(fig, 5, 4, 'Padding', 'compact', 'TileSpacing', 'compact');
    title(tl, sprintf(['Filtered matchups: differences by orbit position   (%s, subset %s, ' ...
                       'N = %s, bins %d px across \\times %d px along, blanked below %d matchups). ' ...
                       'Lines: nadir (black), equator (magenta).'], ...
                      shorten(m.file), m.subset, addcomma(m.nMatchups), ...
                      m.colBin, m.rowBin, minCount), 'Interpreter', 'tex');

    ax = gobjects(1, 4);
    for k = 1:3
        ax(k) = nexttile(tl, k, [3 1]);
        F = S.(['mean' pairs{k}]);   F(~shown) = NaN;
        mu = weighted_mean(S.(['prof' pairs{k}]), S.colCount);
        dm = pctl(abs(F(:) - mu), phi);   if ~isfinite(dm) || dm == 0, dm = 0.1; end
        imagesc(ax(k), F', 'AlphaData', ~isnan(F')); set(ax(k), 'Color', [.85 .85 .85]);
        clim(ax(k), mu + [-dm dm]); colormap(ax(k), diverging_map(256)); colorbar(ax(k));
        tag_map(ax(k), 'mean', pairs{k}, mu, mu + [-dm dm]);
        title(ax(k), sprintf('mean %s  [\\circC]   (\\mu = %+.3f)', lab{k}, mu), ...
              'Interpreter', 'tex');
        axes_dress(ax(k), S, nRB, k == 1);
    end

    ax(4) = nexttile(tl, 4, [3 1]);
    C = S.count;  C(C == 0) = NaN;
    cHi = pctl(C(:), phi);
    imagesc(ax(4), C', 'AlphaData', ~isnan(C')); set(ax(4), 'Color', [.85 .85 .85]);
    clim(ax(4), [0 cHi]); colormap(ax(4), parula); colorbar(ax(4));
    tag_map(ax(4), 'count', '', NaN, [0 cHi]);
    title(ax(4), 'matchups per bin');
    axes_dress(ax(4), S, nRB, false);

    % --- Row 4 (tiles 13-16): across-track profiles ---
    % The +-1 SE whiskers of the raw profile are ~0.001-0.002 degC against a swing of
    % ~0.1 degC, i.e. invisible as error bars -- so they are drawn as a shaded band,
    % which is the honest picture: the across-track structure is hugely significant.
    axP = nexttile(tl, 13, [1 4]);
    x  = S.colCentres;
    co = lines(3);
    hold(axP, 'on');
    hL = gobjects(1, 3);
    for k = 1:3
        b  = S.(['prof'   pairs{k}]);
        se = S.(['profSE' pairs{k}]);
        g  = isfinite(b) & isfinite(se) & S.okCol;
        if any(g)
            fill(axP, [x(g); flipud(x(g))], [b(g) - se(g); flipud(b(g) + se(g))], ...
                 co(k,:), 'FaceAlpha', 0.30, 'EdgeColor', 'none', ...
                 'HandleVisibility', 'off');
        end
        hL(k) = plot(axP, x, b, '-o', 'Color', co(k,:), 'MarkerFaceColor', co(k,:), ...
                     'MarkerSize', 3.5, 'LineWidth', 1.3);
        plot(axP, x, S.(['profAdj' pairs{k}]), '--', 'Color', co(k,:), ...
             'LineWidth', 1.1, 'HandleVisibility', 'off');
    end
    yline(axP, 0, 'k:');
    xline(axP, m.nadirPix, 'k-', 'nadir', 'LabelVerticalAlignment', 'bottom', ...
          'LabelHorizontalAlignment', 'center');
    hold(axP, 'off'); grid(axP, 'on');
    xlim(axP, [0 m.nAcross - 1]);
    ylabel(axP, '\circC', 'Interpreter', 'tex');
    legend(axP, hL, lab, 'Location', 'best', 'NumColumns', 3);
    title(axP, ['across-track profiles: solid = raw count-weighted (band = \pm1 SE), ' ...
                'dashed = latitude-adjusted (two-way fit)'], 'Interpreter', 'tex');
    set(axP, 'XTickLabel', []);

    % --- Row 5 left (tiles 17-18): across-track sampling ---
    axH = nexttile(tl, 17, [1 2]);
    bar(axH, x, S.colCount, 1, 'FaceColor', [.45 .45 .45], 'EdgeColor', 'none');
    grid(axH, 'on');
    xlim(axH, [0 m.nAcross - 1]);
    xlabel(axH, 'across-track pixel');
    ylabel(axH, 'matchups');
    title(axH, 'across-track sampling of the filtered matchups');
    linkaxes([axP axH], 'x');

    % --- Row 5 right (tiles 19-20): even / odd decomposition about nadir ---
    axE = nexttile(tl, 19, [1 2]);
    dn = x - m.nadirPix;
    hold(axE, 'on');
    hE = gobjects(1, 3);
    for k = 1:3
        hE(k) = plot(axE, dn, S.(['odd'  pairs{k}]), '-',  'Color', co(k,:), 'LineWidth', 1.4);
        plot(axE, dn, S.(['even' pairs{k}]), '--', 'Color', co(k,:), 'LineWidth', 1.1, ...
             'HandleVisibility', 'off');
    end
    yline(axE, 0, 'k:');  xline(axE, 0, 'k-');
    hold(axE, 'off'); grid(axE, 'on');
    xlabel(axE, 'signed distance from nadir  [across-track pixels]');
    ylabel(axE, '\circC', 'Interpreter', 'tex');
    legend(axE, hE, lab, 'Location', 'best', 'NumColumns', 3);
    title(axE, 'adjusted profile: odd (solid) vs even (dashed) about nadir', ...
          'Interpreter', 'tex');

    plot_amplitude_vs_latitude(S);
    plot_figure3(S, clipPct, minCount);
end

% ======================================================================
function plot_figure3(S, clipPct, minCount)
% FIGURE 3 (Task #8). Same layout as the map portion of Figure 1, but mapping the
% WITHIN-BIN STANDARD DEVIATION of each pairwise difference instead of its mean:
% std(A-M), std(A-B), std(M-B) and the matchup count per bin, along-track VERTICAL
% (labelled by near-nadir latitude), nadir + equator overlaid. These four maps occupy
% the upper ~75% of the figure. The lower ~25% is a line drawing of the across-track
% profile of each difference's standard deviation, POOLED over the whole orbit
% (S.profSD*) -- i.e. "the sigmas from the entire orbit vs scan-line position".
%
% Why this pairs with Figures 1-2: the three-way sigma of an instrument is built from
% these pairwise-difference variances (Sec. 6.3; under independence V_XY = sigma_X^2 +
% sigma_Y^2). Figures 1-2 map the across-track dependence of the MEAN difference (a
% systematic bias); Figure 3 maps the across-track dependence of its SPREAD -- i.e.
% where in the swath an instrument's random error itself changes. Everything here is
% read straight from the cached running sums, so no rebuild is needed.
    m   = S.meta;
    phi = 100 - clipPct;
    nRB = m.nRowBins;

    shown = S.count >= minCount;                 % display mask for the maps
    pairs = {'AM', 'AB', 'MB'};
    lab   = {'AMSR-E - MODIS', 'AMSR-E - buoy', 'MODIS - buoy'};

    fig = figure('Name', 'Matchup difference STD vs orbit position', 'Color', 'w', ...
                 'Position', [60 50 1320 1020]);
    tl = tiledlayout(fig, 4, 4, 'Padding', 'compact', 'TileSpacing', 'compact');
    title(tl, sprintf(['Filtered matchups: difference standard deviation by orbit position ' ...
                       '  (%s, subset %s, N = %s, bins %d px across \\times %d px along, ' ...
                       'blanked below %d matchups). Lines: nadir (black), equator (magenta).'], ...
                      shorten(m.file), m.subset, addcomma(m.nMatchups), ...
                      m.colBin, m.rowBin, minCount), 'Interpreter', 'tex');

    % --- Rows 1-3 (upper 75%): the three std maps + the count map ---
    ax = gobjects(1, 4);
    for k = 1:3
        ax(k) = nexttile(tl, k, [3 1]);
        F = std_map(S, pairs{k});   F(~shown) = NaN;
        lo = pctl(F(:), clipPct);   hi = pctl(F(:), phi);
        if ~(isfinite(lo) && isfinite(hi) && hi > lo)
            lo = 0;  hi = max([F(:); eps], [], 'omitnan');
        end
        sig = pooled_std(S, pairs{k});
        imagesc(ax(k), F', 'AlphaData', ~isnan(F')); set(ax(k), 'Color', [.85 .85 .85]);
        clim(ax(k), [lo hi]); colormap(ax(k), parula); colorbar(ax(k));
        tag_map(ax(k), 'std', pairs{k}, sig, [lo hi]);
        title(ax(k), sprintf('std %s  [\\circC]   (orbit \\sigma = %.3f)', lab{k}, sig), ...
              'Interpreter', 'tex');
        axes_dress(ax(k), S, nRB, k == 1);
    end

    ax(4) = nexttile(tl, 4, [3 1]);
    C = S.count;  C(C == 0) = NaN;
    cHi = pctl(C(:), phi);
    imagesc(ax(4), C', 'AlphaData', ~isnan(C')); set(ax(4), 'Color', [.85 .85 .85]);
    clim(ax(4), [0 cHi]); colormap(ax(4), parula); colorbar(ax(4));
    tag_map(ax(4), 'count', '', NaN, [0 cHi]);
    title(ax(4), 'matchups per bin');
    axes_dress(ax(4), S, nRB, false);

    % --- Row 4 (lower 25%): across-track std profiles, pooled over the whole orbit ---
    % profSD<pair> = sqrt of the pooled within-column variance of the difference over all
    % along-track bins at that across-track position -- the whole-orbit sigma at that scan
    % line. Masked to okCol (the well-sampled columns), matching Figure 1's profiles.
    axP = nexttile(tl, 13, [1 4]);
    x  = S.colCentres;
    co = lines(3);
    hold(axP, 'on');
    hL = gobjects(1, 3);
    for k = 1:3
        sd = S.(['profSD' pairs{k}]);
        g  = isfinite(sd) & S.okCol;
        hL(k) = plot(axP, x(g), sd(g), '-o', 'Color', co(k,:), ...
                     'MarkerFaceColor', co(k,:), 'MarkerSize', 3.5, 'LineWidth', 1.3);
    end
    xline(axP, m.nadirPix, 'k-', 'nadir', 'LabelVerticalAlignment', 'bottom', ...
          'LabelHorizontalAlignment', 'center');
    hold(axP, 'off'); grid(axP, 'on');
    xlim(axP, [0 m.nAcross - 1]);
    xlabel(axP, 'across-track pixel');
    ylabel(axP, '\circC', 'Interpreter', 'tex');
    legend(axP, hL, lab, 'Location', 'best', 'NumColumns', 3);
    title(axP, ['across-track profile of the difference standard deviation ' ...
                '(pooled over the entire orbit)'], 'Interpreter', 'tex');
end

% ======================================================================
function tag_map(ax, kind, pair, ctr, autoClim)
% Tag an image axis and stash the metadata SET_MAP_RANGE needs to (a) find it,
% (b) recentre a symmetric range on the value the panel was built around, and
% (c) reset it to its automatic percentile range.
%   Tag       'diffmap' for the three difference maps, 'countmap' for the count map.
%   mapKind   'mean' (Figure 1) | 'std' (Figure 3) | 'count'.
%   mapPair   'AM' | 'AB' | 'MB' (empty for the count map) -- for per-panel specs.
%   mapCenter the count-weighted mean (mean map) or whole-orbit pooled sigma (std map).
%   autoClim  the automatic [lo hi] this panel was drawn with (for reset).
    if strcmp(kind, 'count'), set(ax, 'Tag', 'countmap'); else, set(ax, 'Tag', 'diffmap'); end
    setappdata(ax, 'mapKind',   kind);
    setappdata(ax, 'mapPair',   pair);
    setappdata(ax, 'mapCenter', ctr);
    setappdata(ax, 'autoClim',  autoClim);
end

% ======================================================================
function F = std_map(S, f)
% Per-bin within-bin standard deviation of pairwise difference f, from the running sums
% cached in S (so it works on caches built before Task #8). NaN where the bin holds < 2
% matchups; max(.,0) guards tiny negative round-off in the sum-of-squares form.
    n = S.count;
    v = (S.(['sumsq' f]) - S.(['sum' f]).^2 ./ max(n, 1)) ./ max(n - 1, 1);
    v(n < 2) = NaN;
    F = sqrt(max(v, 0));
end

% ======================================================================
function sig = pooled_std(S, f)
% Standard deviation of difference f pooled over ALL matchups (the whole orbit), used to
% annotate each Figure-3 panel title.
    n  = sum(S.count(:));
    s1 = sum(S.(['sum'   f])(:));
    s2 = sum(S.(['sumsq' f])(:));
    sig = sqrt(max((s2 - s1.^2 / max(n, 1)) / max(n - 1, 1), 0));
end

% ======================================================================
function plot_amplitude_vs_latitude(S)
% Second figure: how strong is the across-track asymmetry at each point along the
% orbit? Each along-track bin's across-track profile is projected onto the GLOBAL odd
% (AMSR-E signature) and even (MODIS signature) shapes; amp = 1 means the global shape
% at full strength, 0 absent, < 0 reversed. This is the bridge back to Task #5, which
% found the asymmetry strongest on the ascending (day) pass at ~70S-10S.
    m   = S.meta;
    lat = S.nadirLat;
    j   = 1:m.nRowBins;

    % The along-track index is NOT monotonic in latitude: the orbit ascends to ~+82
    % then descends. Split the two halves at the turning point.
    [~, jTurn] = max(lat);

    fig = figure('Name', 'Across-track asymmetry vs position along the orbit', ...
                 'Color', 'w', 'Position', [90 70 1000 760]);
    tl = tiledlayout(fig, 3, 1, 'Padding', 'compact', 'TileSpacing', 'compact');
    title(tl, sprintf(['Amplitude of the across-track odd / even shape vs along-track ' ...
                       'position   (%s, subset %s, N = %s)'], ...
                      shorten(m.file), m.subset, addcomma(m.nMatchups)), ...
          'Interpreter', 'tex');

    ax1 = nexttile(tl);
    shade_band(ax1, j, S.oddAmpAB,  S.oddAmpSEAB,  [0.00 0.45 0.74]);
    shade_band(ax1, j, S.evenAmpMB, S.evenAmpSEMB, [0.85 0.33 0.10]);
    yline(ax1, 1, 'k:');  yline(ax1, 0, 'k-');
    xline(ax1, jTurn, 'k--', 'orbit apex', 'LabelOrientation', 'horizontal');
    grid(ax1, 'on');  xlim(ax1, [1 m.nRowBins]);
    ylabel(ax1, 'amplitude  (1 = global shape)');
    legend(ax1, {'ODD of A-B  (AMSR-E signature)', 'EVEN of M-B  (MODIS signature)'}, ...
           'Location', 'best');
    title(ax1, 'bands = \pm1 SE;  ascending half left of the apex, descending half right', ...
          'Interpreter', 'tex');
    lat_xaxis(ax1, lat, m.nRowBins, false);

    ax2 = nexttile(tl);
    shade_band(ax2, j, S.oddAmpAM, S.oddAmpSEAM, [0.47 0.67 0.19]);
    yline(ax2, 1, 'k:');  yline(ax2, 0, 'k-');
    xline(ax2, jTurn, 'k--');
    grid(ax2, 'on');  xlim(ax2, [1 m.nRowBins]);
    ylabel(ax2, 'amplitude');
    legend(ax2, {'ODD of A-M'}, 'Location', 'best');
    title(ax2, 'the same projection for A-M (the pair with no buoy)');
    lat_xaxis(ax2, lat, m.nRowBins, false);

    ax3 = nexttile(tl);
    bar(ax3, j, S.rowCount, 1, 'FaceColor', [.45 .45 .45], 'EdgeColor', 'none');
    grid(ax3, 'on');  xlim(ax3, [1 m.nRowBins]);
    ylabel(ax3, 'matchups');
    title(ax3, 'matchups per along-track bin');
    lat_xaxis(ax3, lat, m.nRowBins, true);
    linkaxes([ax1 ax2 ax3], 'x');
end

% ======================================================================
function shade_band(ax, x, y, se, col)
% Line with a shaded +-1 SE band (SE may be all NaN, in which case just the line).
    x = x(:);  y = y(:);  se = se(:);
    hold(ax, 'on');
    g = isfinite(y) & isfinite(se);
    if any(g)
        fill(ax, [x(g); flipud(x(g))], [y(g) - se(g); flipud(y(g) + se(g))], col, ...
             'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');
    end
    plot(ax, x, y, '-', 'Color', col, 'LineWidth', 1.5);
    hold(ax, 'off');
end

% ======================================================================
function lat_xaxis(ax, lat, n, withLabel)
% Label a horizontal along-track axis by near-nadir latitude.
    if isempty(lat) || ~any(isfinite(lat))
        if withLabel, xlabel(ax, 'along-track bin'); end
        return
    end
    ti = unique(round(linspace(1, n, 11)));
    set(ax, 'XTick', ti, 'XTickLabel', ...
        arrayfun(@(k) lat_str(lat(min(k, numel(lat)))), ti, 'UniformOutput', false));
    if withLabel, xlabel(ax, 'near-nadir latitude (orbit ascends, then descends)'); end
end

% ======================================================================
function axes_dress(ax, S, nRB, withYLabel)
% Latitude y-axis (along-track), across-track pixel x-axis, nadir + equator overlays.
    m = S.meta;
    xlabel(ax, 'across-track pixel');

    nx = 5;
    xt = unique(round(linspace(1, m.nColBins, nx)));
    set(ax, 'XTick', xt, 'XTickLabel', ...
        arrayfun(@(i) sprintf('%.0f', (i - 0.5) * m.colBin - 0.5), xt, 'UniformOutput', false));

    lat = S.nadirLat;
    if any(isfinite(lat))
        nt = 11;
        ti = unique(round(linspace(1, nRB, nt)));
        set(ax, 'YTick', ti, 'YTickLabel', ...
            arrayfun(@(k) lat_str(lat(min(k, numel(lat)))), ti, 'UniformOutput', false));
        if withYLabel, ylabel(ax, 'near-nadir latitude'); end
    elseif withYLabel
        ylabel(ax, 'along-track bin');
    end

    hold(ax, 'on');
    nadirBin = m.nadirPix / m.colBin + 0.5;
    plot(ax, [nadirBin nadirBin], [0.5 nRB + 0.5], 'k-', 'LineWidth', 1.2);
    if any(isfinite(S.meanLat(:)))
        contour(ax, S.meanLat', [0 0], 'LineColor', 'm', 'LineWidth', 1.4);
    end
    hold(ax, 'off');
    ylim(ax, [0.5 nRB + 0.5]);
end

% ======================================================================
function s = lat_str(x)
    if ~isfinite(x), s = ''; return; end
    if x >= 0, s = sprintf('%.0f\\circN', x); else, s = sprintf('%.0f\\circS', -x); end
end

% ======================================================================
function mu = weighted_mean(v, w)
    ok = isfinite(v) & w > 0;
    if ~any(ok), mu = 0; else, mu = sum(v(ok) .* w(ok)) / sum(w(ok)); end
end

% ======================================================================
function v = pctl(x, p)
% Percentile p of x (NaNs ignored), no toolbox dependency.
    x = sort(x(~isnan(x(:))));
    n = numel(x);
    if n == 0, v = NaN; return; end
    if n == 1, v = x; return; end
    pos = ((1:n) - 0.5) / n * 100;
    v = interp1(pos, x, p, 'linear');
    if p <= pos(1),   v = x(1);   end
    if p >= pos(end), v = x(end); end
end

% ======================================================================
function cmap = diverging_map(m)
% Simple blue-white-red diverging colormap (no toolbox dependency).
    if nargin < 1, m = 256; end
    half = floor(m/2);
    up   = linspace(0, 1, half)';
    down = linspace(1, 0, m - half)';
    cmap = [[up, up, ones(half,1)]; [ones(m-half,1), down, down]];
end

% ======================================================================
function s = shorten(f)
% Basename of a path, with underscores escaped for tex titles.
    [~, b, e] = fileparts(f);
    s = strrep([b e], '_', '\_');
end

% ======================================================================
function s = addcomma(n)
% Integer with thousands separators.
    s = regexprep(sprintf('%d', n), '(\d)(?=(\d{3})+$)', '$1,');
end

% ======================================================================
function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
