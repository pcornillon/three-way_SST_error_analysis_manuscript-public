function R = outlier_attribution(varargin)
% OUTLIER_ATTRIBUTION  Which of the three sources is anomalous at each matchup.
%
%   R = OUTLIER_ATTRIBUTION() asks, on the pre-clip table, how often an
%   anomalous MODIS value coincides with an anomalous AMSR-E value, and where
%   those matchups are.
%
%   The three pairwise differences are turned into robust z-scores using the
%   median and the scaled MAD of each difference over the whole pre-clip table:
%
%       zAM = (A-M - med)/smad,   zAB = ...,   zMB = ...
%
%   A triple in which one source is anomalous shows up as TWO large z's and one
%   small one -- the two differences that contain the odd source are large, and
%   the difference between the two agreeing sources is not. That is the whole
%   attribution rule:
%
%       A odd :  |zAM|>t  &  |zAB|>t  &  |zMB|<=t
%       M odd :  |zAM|>t  &  |zMB|>t  &  |zAB|<=t
%       B odd :  |zAB|>t  &  |zMB|>t  &  |zAM|<=t
%
%   with 'all three large' left as a separate, unattributable category. Note
%   that a large |zAB| and |zMB| of the SAME sign is what a buoy problem looks
%   like; opposite signs would instead mean both satellites are off in opposite
%   directions, which is not a buoy explanation.
%
%   Reported for each category: how many, what fraction the A-M iterative-3sigma
%   clip removes (this is what drives the Unclipped/Iterative sigma ratios of
%   Table 3), the local SST heterogeneity of the 3x3 MODIS neighbourhood, the
%   collocation distance and time offset, wind speed, and the geography.
%
%   Name/value arguments:
%     'Thresh'   robust-z threshold                     (default 3)
%     'Cell'     map cell size in degrees               (default 2)
%     'Plot'     draw the maps                          (default true)
%     'MinN'     minimum matchups in a cell to report a rate (default 200)
%
%     'Generation'  matchup generation, 'v2' or 'lonfix' (default 'v2', Task #38)
%
%   See also PAIRWISE_ESTIMATOR_STATS, SIGMA_RATIO_BOOTSTRAP, ITERATIVE_CLIP.

    p = inputParser;
    p.addParameter('Thresh', 3, @isscalar);
    p.addParameter('Cell', 2, @isscalar);
    p.addParameter('Plot', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('MinN', 200, @isscalar);
    p.addParameter('Generation', 'v2', @(s) ischar(s) || isstring(s));   % Task #38
    p.parse(varargin{:});
    t    = p.Results.Thresh;
    dcel = p.Results.Cell;
    minN = p.Results.MinN;

    P = build_preclip_matchups('Generation', p.Results.Generation);

    A = P.l2eqa_amsre_sst;
    M = P.conv_modis_sst_cs;
    B = P.buoy_sst;
    ok = isfinite(A) & isfinite(M) & isfinite(B);
    P = P(ok, :);
    A = A(ok); M = M(ok); B = B(ok);
    N = numel(A);

    dAM = A - M;  dAB = A - B;  dMB = M - B;
    zAM = rz(dAM); zAB = rz(dAB); zMB = rz(dMB);

    oAM = abs(zAM) > t;
    oAB = abs(zAB) > t;
    oMB = abs(zMB) > t;

    keep = iterative_clip(dAM, 3);          % the Equation-(11) clip
    R.N = N;  R.thresh = t;
    R.frac_clipped = 1 - sum(keep)/N;

    fprintf('\noutlier_attribution: N = %d, robust-z threshold %g\n', N, t);
    fprintf('  marginal anomaly rates:  |zAM|>t %.3f%%   |zAB|>t %.3f%%   |zMB|>t %.3f%%\n', ...
            100*mean(oAM), 100*mean(oAB), 100*mean(oMB));
    fprintf('  the A-M iterative-3sigma clip removes %.2f%% of the table\n', 100*R.frac_clipped);

    % ---- the question as asked ---------------------------------------------
    % Of the matchups where MODIS is anomalous relative to the buoy, how many
    % also have AMSR-E anomalous relative to the buoy?
    fracMA = sum(oMB & oAB) / sum(oMB);
    fracAM = sum(oMB & oAB) / sum(oAB);
    indep  = mean(oAB);                      % expected if the two were independent
    same   = sign(dAB) == sign(dMB);
    fprintf('\n  of the %d matchups with MODIS anomalous vs. buoy (|zMB|>t):\n', sum(oMB));
    fprintf('    %.1f%% also have AMSR-E anomalous vs. buoy   (%.3f%% if independent; enrichment x%.0f)\n', ...
            100*fracMA, 100*indep, fracMA/indep);
    fprintf('    of those co-anomalous, %.1f%% are SAME-signed (buoy is the odd one out)\n', ...
            100*mean(same(oMB & oAB)));
    fprintf('    and %.1f%% of the co-anomalous have |zAM|<=t, i.e. the two satellites agree\n', ...
            100*mean(~oAM(oMB & oAB)));
    fprintf('  of the %d with AMSR-E anomalous vs. buoy, %.1f%% also have MODIS anomalous\n', ...
            sum(oAB), 100*fracAM);
    R.frac_MODISanom_also_AMSREanom = fracMA;
    R.frac_AMSREanom_also_MODISanom = fracAM;
    R.independent_rate = indep;
    R.frac_coanom_same_sign = mean(same(oMB & oAB));

    % ---- attribution --------------------------------------------------------
    cat = zeros(N,1,'uint8');               % 0 = no z above threshold
    cat(oAM & oAB & ~oMB) = 1;              % A odd
    cat(oAM & oMB & ~oAB) = 2;              % M odd
    cat(oAB & oMB & ~oAM) = 3;              % B odd
    cat(oAM & oAB &  oMB) = 4;              % all three large
    lone = (oAM + oAB + oMB) == 1;
    cat(lone) = 5;                          % exactly one large (inconsistent)
    names = ["clean" "A odd" "M odd" "B odd" "all three" "single-pair"];
    R.cat = cat;  R.catnames = names;

    % heterogeneity of the local MODIS field: std of the 3x3 neighbourhood
    X   = reshape(cell2mat(P.l2eqa_modis_3x3), 9, [])';
    het = std(X, 0, 2);
    R.het_all = median(het);

    fprintf('\n  attribution (a source is "odd" when the two differences containing it\n');
    fprintf('  are both large and the third is not):\n');
    fprintf('    category      count     %% of N   %% clipped by A-M   med 3x3 std   med dist   med |dt|   med wind\n');
    S = struct();
    for c = 0:5
        m = cat == c;
        if ~any(m), continue; end
        S(c+1).name = names(c+1);
        S(c+1).n = sum(m);
        S(c+1).frac = mean(m);
        S(c+1).frac_clipped = 1 - sum(keep & m)/sum(m);
        S(c+1).het = median(het(m));
        S(c+1).dist = median(P.distance_km(m));
        S(c+1).dt = median(abs(P.time_diff_hours(m)));
        S(c+1).wind = median(P.l2eqa_amsre_wind_speed(m));
        fprintf('    %-11s %8d   %7.4f   %14.1f   %11.3f   %8.1f   %8.2f   %8.1f\n', ...
                names(c+1), S(c+1).n, 100*S(c+1).frac, 100*S(c+1).frac_clipped, ...
                S(c+1).het, S(c+1).dist, S(c+1).dt, S(c+1).wind);
    end
    R.table = S;

    % ---- is it spatial structure? rate vs local MODIS heterogeneity --------
    edges = [0 prctile(het, 10:10:90) inf];
    bin   = discretize(het, edges);
    fprintf('\n  category rate by decile of the 3x3 MODIS std (a local-gradient proxy):\n');
    fprintf('    decile   3x3 std range      N        A odd     M odd     B odd\n');
    R.decile.edges = edges;
    R.decile.rate  = nan(10,3);
    for d = 1:10
        m = bin == d;
        r = [mean(cat(m)==1) mean(cat(m)==2) mean(cat(m)==3)];
        R.decile.rate(d,:) = r;
        fprintf('    %5d   %5.3f - %5.3f  %8d   %7.3f%%  %7.3f%%  %7.3f%%\n', ...
                d, edges(d), edges(d+1), sum(m), 100*r(1), 100*r(2), 100*r(3));
    end

    % ---- export the co-anomalous matchups ----------------------------------
    co = oMB & oAB;
    E = table(P.l2eqa_lat(co), lonwrap(P.l2eqa_lon(co)), P.l2eqa_datetime(co), ...
              A(co), M(co), B(co), zAM(co), zAB(co), zMB(co), het(co), ...
              P.distance_km(co), P.time_diff_hours(co), ...
              P.l2eqa_amsre_wind_speed(co), cat(co), ...
              'VariableNames', {'lat','lon','datetime_utc','amsre_sst', ...
              'modis_sst_cs','buoy_sst','zAM','zAB','zMB','modis3x3_std', ...
              'distance_km','time_diff_hours','wind_speed','category'});
    outdir = matchup_source(char(p.Results.Generation)).matDir;   % per generation (Task #48)
    if ~isfolder(outdir), mkdir(outdir); end
    csv = fullfile(outdir, 'coanomalous_matchups.csv');
    writetable(E, csv);
    fprintf('\n  wrote %d co-anomalous matchups (|zAB|>t & |zMB|>t) to %s\n', ...
            height(E), csv);
    R.coanomalous_csv = csv;

    % ---- geography ----------------------------------------------------------
    lat = P.l2eqa_lat;
    lon = lonwrap(P.l2eqa_lon);                 % l2eqa_lon runs past -180
    ri = floor((lat + 90)/dcel) + 1;
    ci = floor((lon + 180)/dcel) + 1;
    nr = ceil(180/dcel); nc = ceil(360/dcel);
    ri = min(max(ri,1),nr); ci = min(max(ci,1),nc);
    Ntot = accumarray([ri ci], 1, [nr nc], @sum, 0);

    R.grid.cell = dcel;
    R.grid.lat  = (-90 + dcel/2) : dcel : (90 - dcel/2);
    R.grid.lon  = (-180 + dcel/2) : dcel : (180 - dcel/2);
    R.grid.N    = Ntot;

    for c = [2 3 4]                              % M odd, B odd, all three
        m = cat == c;
        Cnt = accumarray([ri(m) ci(m)], 1, [nr nc], @sum, 0);
        rate = Cnt ./ Ntot;
        rate(Ntot < minN) = NaN;
        fn = matlab.lang.makeValidName(names(c+1));
        R.grid.count.(fn) = Cnt;
        R.grid.rate.(fn)  = rate;
        fprintf('\n  hottest 2-deg cells for "%s" (>= %d matchups in cell):\n', names(c+1), minN);
        [~, ord] = sort(rate(:), 'descend', 'MissingPlacement', 'last');
        for k = 1:10
            [rr, cc] = ind2sub([nr nc], ord(k));
            if ~isfinite(rate(ord(k))), break; end
            fprintf('    %6.1f N  %7.1f E   rate %6.3f%%   (%d of %d)\n', ...
                    R.grid.lat(rr), R.grid.lon(cc), 100*rate(ord(k)), ...
                    Cnt(ord(k)), Ntot(ord(k)));
        end
    end

    % latitude profile of each category
    R.latprofile.edges = -90:5:90;
    hAll = histcounts(lat, R.latprofile.edges);
    for c = [2 3 4]
        fn = matlab.lang.makeValidName(names(c+1));
        R.latprofile.rate.(fn) = histcounts(lat(cat==c), R.latprofile.edges) ./ hAll;
    end

    if p.Results.Plot
        draw_maps(R, names);
    end

    out = matchup_source(char(p.Results.Generation)).matDir;   % per generation (Task #48)
    if ~isfolder(out), mkdir(out); end
    save(fullfile(out,'outlier_attribution.mat'), '-struct', 'R', '-v7.3');
    fprintf('\nsaved to %s\n', fullfile(out,'outlier_attribution.mat'));
end

% ---------------------------------------------------------------------------
function lon = lonwrap(lon)
    lon = mod(lon + 180, 360) - 180;
end

function z = rz(d)
    md = median(d);
    z  = (d - md) ./ (1.4826 * median(abs(d - md)));
end

function draw_maps(R, names)
    fig = figure('Position', [100 100 900 900], 'Color', 'w');
    tl  = tiledlayout(fig, 3, 1, 'Padding', 'compact', 'TileSpacing', 'compact');
    for c = [2 3 4]
        fn = matlab.lang.makeValidName(names(c+1));
        F  = 100 * R.grid.rate.(fn);
        ax = nexttile(tl);
        imagesc(ax, R.grid.lon, R.grid.lat, F, 'AlphaData', ~isnan(F));
        set(ax, 'YDir', 'normal', 'Color', [0.85 0.85 0.85]);
        cl = prctile(F(isfinite(F)), [1 99]);
        if diff(cl) > 0, clim(ax, cl); end
        colorbar(ax); colormap(ax, parula);
        title(ax, sprintf('"%s" rate (%% of matchups in cell), robust-z > %g', ...
                          names(c+1), R.thresh));
        ylabel(ax, 'latitude'); 
    end
    xlabel(ax, 'longitude');
    outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
    if isfolder(outdir)
        exportgraphics(fig, fullfile(outdir, 'outlier_attribution_maps.pdf'), ...
                       'ContentType', 'vector');
        fprintf('  wrote %s\n', fullfile(outdir, 'outlier_attribution_maps.pdf'));
    end
end
