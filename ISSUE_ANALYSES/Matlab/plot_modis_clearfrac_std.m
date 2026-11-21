function R = plot_modis_clearfrac_std(varargin)
% PLOT_MODIS_CLEARFRAC_STD  sd(MODIS - buoy) as a function of the 3x3 clear
%   fraction and the within-cell std of the central L2eqa cell.
%
%   R = PLOT_MODIS_CLEARFRAC_STD() loads the per-year caches written by
%   EXTRACT_MODIS_SUBCELL_FIELDS (2002-2011 by default) and:
%
%   1. NMAX -- the maximum number of 1 km MODIS pixels that can contribute to
%      an L2eqa cell, per across-track column (0..231): the largest
%      L2eqa_MODIS_num_SST observed at that column over all nine cells of every
%      matchup, all years, all rows.
%   2. Clear fraction of each matchup's 3x3 block:
%          f = sum(num_3x3) / sum(NMAX at each cell's own column)
%      Matchups whose block runs off the swath (l2eqa_col 0 or 231) are dropped.
%   3. Central-cell std: l2eqa_modis_std_3x3 element 5, used only where the
%      central cell holds >= 2 pixels -- with one pixel the file stores 0, which
%      is not a measured spread, and with none it is NaN.
%   4. sd of dMB (cool-skin-corrected convolved MODIS minus buoy), unclipped,
%      and 1.4826*MAD of dMB, on a 2-D grid of (f, std); bins with fewer than
%      'MinN' matchups are masked.
%
%   Name-value options:
%     'Years'     default 2002:2011
%     'FEdges'    clear-fraction bin edges, default 0:0.05:1
%     'SEdges'    std bin edges (degC), default 0:0.025:0.6; the top bin is
%                 open, collecting everything above 0.575
%     'MinN'      default 100
%     'Fraction'  'block' (default): clear fraction over the 3x3 block;
%                 'centre': num_3x3(5) / Nmax(l2eqa_col), the central cell alone
%     'AllValid'  true restricts to matchups whose nine cells all hold >= 1 pixel --
%                 exactly the manuscript's stage 2 (num == 0 <=> NaN SST, verified
%                 on 2002: 0 exceptions in 14,458,770 cells)
%     'Subset'    'all' | 'day' | 'night', day = 06:00-18:00 local as in
%                 MATCHUP_ORBIT_POSITION_MAP. Day is a high-wind subsample: the
%                 diurnal filter has removed day matchups with wind < 6 m/s.
%     'Clip'      'threeway' only: iterative n-sigma clip on A-M applied within
%                 each bin (THREE_WAY_SIGMA), default 3; [] for none
%     'Stat'      'threeway': three-way sigma_M, sigma_B, sigma_A and count per
%                 bin, on rows with AMSR-E present; bins with a negative variance
%                 are NaN.  'sd' (default): sd, 1.4826*MAD, count.  'bias': mean(dMB),
%                 quantile asymmetry (p50-p10)-(p90-p50) -- positive when the cold
%                 tail is longer -- and count
%     'OutDir'    where the PNG/PDF go (default the issue folder)
%
%   See also EXTRACT_MODIS_SUBCELL_FIELDS.

    p = inputParser;
    addParameter(p, 'Years', 2002:2011);
    addParameter(p, 'FEdges', 0:0.05:1);
    addParameter(p, 'SEdges', 0:0.025:0.6);
    addParameter(p, 'MinN', 100);
    addParameter(p, 'Fraction', 'block');   % 'block' (3x3) or 'centre' (cell 5 only)
    addParameter(p, 'AllValid', false);     % true: manuscript stage 2, all nine cells num > 0
    addParameter(p, 'Stat', 'sd');          % 'sd' | 'bias' | 'threeway'
    addParameter(p, 'Subset', 'all');       % 'all' | 'day' | 'night' (day = 06-18 local)
    addParameter(p, 'Clip', 3);             % threeway only: per-bin iterative clip, [] for none
    addParameter(p, 'OutDir', fullfile(fileparts(mfilename('fullpath')), '..', ...
                                       'modis_subcell_screening'));
    parse(p, varargin{:});
    o = p.Results;

    % ---- load and pool ----
    numhist = zeros(232, 111);
    col = []; num3 = []; std3 = []; dMB = []; A = []; M = []; B = []; hour = [];
    for y = o.Years
        S = extract_modis_subcell_fields(y);
        numhist = numhist + S.numhist;
        col  = [col,  double(S.col)];                     %#ok<AGROW>
        num3 = [num3, double(S.num3)];                    %#ok<AGROW>
        std3 = [std3, double(S.std3)];                    %#ok<AGROW>
        dMB  = [dMB,  double(S.dMB)];                     %#ok<AGROW>
        A    = [A,    double(S.A)];                       %#ok<AGROW>
        M    = [M,    double(S.M)];                       %#ok<AGROW>
        B    = [B,    double(S.B)];                       %#ok<AGROW>
        hour = [hour, double(S.hour)];                    %#ok<AGROW>
    end

    % ---- 1. NMAX per across-track column ----
    Nmax = nan(232, 1);
    for c = 1:232
        k = find(numhist(c,:) > 0, 1, 'last');
        if ~isempty(k), Nmax(c) = k - 1; end
    end

    % ---- 2. clear fraction ----
    interior = col >= 1 & col <= 230;
    dc  = repmat([-1 0 1]', 3, 1);
    C   = col + dc;                                        % 9 x n, 0-based
    C(:, ~interior) = 0;                                   % placeholder, dropped below
    den = sum(Nmax(C + 1), 1);
    f   = sum(num3, 1, 'omitnan') ./ den;
    if strcmpi(o.Fraction, 'centre')
        f = num3(5,:) ./ Nmax(col + 1)';
        where = 'central L2eqa cell';  tag = '_centre';
    else
        where = '3\times3 L2eqa block'; tag = '';
    end

    % ---- 3. central std ----
    s5 = std3(5,:);
    use = interior & num3(5,:) >= 2 & ~isnan(s5) & ~isnan(dMB);
    if o.AllValid
        use = use & all(num3 > 0, 1);
        tag = [tag '_allvalid'];
        samp = 'all nine cells valid (stage 2)';
    else
        samp = 'cascade without the 3\times3 screen';
    end
    switch lower(o.Subset)
        case 'day',   use = use & hour >= 6 & hour < 18;   tag = [tag '_day'];   samp = [samp ', day'];
        case 'night', use = use & (hour < 6 | hour >= 18); tag = [tag '_night']; samp = [samp ', night'];
    end
    if strcmpi(o.Stat, 'threeway')
        use = use & ~isnan(A);
        samp = [samp ', AMSR-E present'];
    end

    % ---- 4. binned statistics ----
    fE = o.FEdges; sE = o.SEdges;
    fi = discretize(f(use), fE);
    si = discretize(min(s5(use), sE(end) - eps), sE);
    d  = dMB(use);
    ok = ~isnan(fi) & ~isnan(si);
    sz = [numel(fE)-1, numel(sE)-1];
    sub = [fi(ok)', si(ok)'];
    N   = accumarray(sub, 1, sz);
    SD  = accumarray(sub, d(ok)', sz, @std, NaN);
    RSD = accumarray(sub, d(ok)', sz, @(x) 1.4826*median(abs(x - median(x))), NaN);
    MU  = accumarray(sub, d(ok)', sz, @mean, NaN);
    ASY = accumarray(sub, d(ok)', sz, @(x) 2*median(x) - prctile(x,10) - prctile(x,90), NaN);
    if strcmpi(o.Stat, 'threeway')
        [SM, SB, SA] = deal(nan(sz));
        Au = A(use); Mu = M(use); Bu = B(use);
        Au = Au(ok); Mu = Mu(ok); Bu = Bu(ok);
        g = sub2ind(sz, sub(:,1), sub(:,2));
        nNeg = 0;
        for b = find(N(:)' >= o.MinN)
            k = g == b;
            [sg, out] = three_way_sigma(Au(k)', Mu(k)', Bu(k)', 'Clip', o.Clip);
            if out.negative, nNeg = nNeg + 1; end
            SM(b) = sg.M;  SB(b) = sg.B;  SA(b) = sg.A;
        end
        [sgAll, ~] = three_way_sigma(Au', Mu', Bu', 'Clip', o.Clip);
    end
    SD(N < o.MinN) = NaN;  RSD(N < o.MinN) = NaN;  MU(N < o.MinN) = NaN;  ASY(N < o.MinN) = NaN;

    R = struct('Nmax', Nmax, 'FEdges', fE, 'SEdges', sE, 'N', N, 'SD', SD, 'RSD', RSD, 'MU', MU, 'ASY', ASY, ...
               'nUsed', sum(ok), 'nPooled', numel(dMB), ...
               'nDroppedEdge', sum(~interior), ...
               'nCentreLt2', sum(interior & num3(5,:) < 2), ...
               'fracAll', f(use), 'sdAll', std(d), 'rsdAll', 1.4826*median(abs(d - median(d))));
    if strcmpi(o.Stat, 'threeway')
        R.SM = SM;  R.SB = SB;  R.SA = SA;  R.nNeg = nNeg;  R.sigAll = sgAll;
    end

    % ---- figure ----
    ramp = interp1([0 1], [0.93 0.95 0.98; 0.03 0.19 0.42], linspace(0,1,256));  % one hue, light->dark blue
    fc = (fE(1:end-1) + fE(2:end)) / 2;
    sc = (sE(1:end-1) + sE(2:end)) / 2;
    nP = 3;  if strcmpi(o.Stat, 'threeway'), nP = 4; end
    fig = figure('Color','w','Position',[100 100 500*nP 460], 'Visible','off');
    tl = tiledlayout(fig, 1, nP, 'TileSpacing','compact', 'Padding','compact');
    if strcmpi(o.Stat, 'threeway')
        panels = {SM, SB, SA, log10(N)};
        ttl = {'three-way \sigma_{MODIS}', 'three-way \sigma_{buoy}', 'three-way \sigma_{AMSR-E}', 'log_{10} triples per bin'};
        cl  = {[0.1 0.6], [0.1 0.6], [0.1 0.6], []};
        stem = 'threeway_clearfrac_vs_std';
    elseif strcmpi(o.Stat, 'bias')
        panels = {MU, ASY, log10(N)};
        ttl = {'mean(MODIS - buoy)', '(p50-p10) - (p90-p50) of MODIS - buoy', 'log_{10} matchups per bin'};
        cl  = {[-0.3 0.3], [-0.2 0.2], []};   % symmetric about 0; values outside saturate
        stem = 'bias_modis_buoy_clearfrac_vs_std';
    else
        panels = {SD, RSD, log10(N)};
        ttl = {'sd(MODIS - buoy), unclipped', '1.4826 MAD(MODIS - buoy)', 'log_{10} matchups per bin'};
        cl  = {[0.25 0.75], [0.25 0.75], []};   % common scale; values outside saturate
        stem = 'sd_modis_buoy_clearfrac_vs_std';
    end
    for k = 1:nP
        ax = nexttile(tl);
        Z = panels{k}';
        if k == nP, Z(N' == 0) = NaN; end
        h = imagesc(ax, fc, sc, Z);
        set(h, 'AlphaData', ~isnan(Z));
        set(ax, 'YDir','normal', 'Color',[0.85 0.85 0.85], 'Box','on', 'TickDir','out', 'FontSize',11);
        colormap(ax, jet(256));
        if ~isempty(cl{k}), clim(ax, cl{k}); end
        cb = colorbar(ax);
        if k < nP, cb.Label.String = '\circC'; end
        xlabel(ax, ['Clear fraction of 1 km pixels in the ' where]);
        ylabel(ax, 'Within-cell std of central L2eqa cell (\circC)');
        title(ax, ttl{k}, 'FontWeight','normal');
        yticks(ax, 0:0.1:0.6);
        yticklabels(ax, [arrayfun(@(v) sprintf('%.1f', v), 0:0.1:0.5, 'UniformOutput', false), {'\geq0.6'}]);
    end
    title(tl, sprintf('Natural-neighbour matchups %d-%d, %s; N = %s; grey: fewer than %d per bin', ...
          o.Years(1), o.Years(end), samp, ...
          regexprep(sprintf('%d', R.nUsed), '(\d)(?=(\d{3})+$)', '$1,'), o.MinN), 'FontSize', 12);

    if ~isfolder(o.OutDir), mkdir(o.OutDir); end
    base = fullfile(o.OutDir, [stem tag]);
    exportgraphics(fig, [base '.png'], 'Resolution', 200);
    exportgraphics(fig, [base '.pdf'], 'ContentType', 'vector');

    % Nmax profile
    fig2 = figure('Color','w','Position',[100 100 800 320], 'Visible','off');
    ax = axes(fig2);
    stairs(ax, (0:232) - 0.5, [Nmax; Nmax(end)], 'LineWidth', 2, 'Color', [0.03 0.19 0.42]);
    set(ax, 'Box','off', 'TickDir','out', 'FontSize',11, 'XLim',[-0.5 231.5]);
    grid(ax, 'on'); ax.GridAlpha = 0.15;
    xlabel(ax, 'L2eqa across-track column (0-based)');
    ylabel(ax, 'Max 1 km pixels per cell');
    title(ax, 'Maximum contributing 1 km MODIS pixels per L2eqa cell', 'FontWeight','normal');
    exportgraphics(fig2, fullfile(o.OutDir, 'nmax_by_column.png'), 'Resolution', 200);

    save(fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis', ...
                  'modis_subcell',[stem tag '_summary.mat']), '-struct', 'R', '-v7.3');
    fprintf('used %d of %d pooled rows; dropped %d at swath edge, %d with centre num < 2\n', ...
            R.nUsed, R.nPooled, R.nDroppedEdge, R.nCentreLt2);
end
